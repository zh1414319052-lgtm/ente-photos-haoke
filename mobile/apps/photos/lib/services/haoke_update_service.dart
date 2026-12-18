import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:ente_components/theme/theme.dart';
import 'package:ente_strings/ente_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:photos/core/ed25519_verify.dart';
import 'package:photos/service_locator.dart';
import 'package:photos/ui/notification/toast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

/// Verified production trust configuration for 恩特照片 (Ente Photos) on haoke.org.
/// Public key ID & raw 32-byte Ed25519 public key only (never private keys).
const String kHaokeSoftwareId = 'ae629c702a1a6d13';
const Map<String, String> kHaokeNotificationPublicKeys = {
  'haoke-updates-000ef7a45a5a58d5':
      '+8cSV1C+t+6GipgPi3a2zjZ4T3W/Z+tZDKzzO4tQXOY=',
};

const int kHaokeDayMs = 86400000;
const int kHaokeAutoDebounceMs = 60000;
const int kHaokeMaxEnvelopeBytes = 65536;
const int kHaokeMaxPayloadBytes = 32768;
const int kHaokeClockSkewMs = 300000;
const Duration kHaokeNetworkTimeout = Duration(seconds: 12);

class HaokeUpdateError implements Exception {
  final String code;
  const HaokeUpdateError(this.code);

  @override
  String toString() => 'HaokeUpdateError($code)';
}

class HaokeUpdateConfig {
  final String softwareId;
  final String applicationId;
  final String platform;
  final String channel;
  final Map<String, dynamic> identity;
  final Map<String, String> publicKeys;

  const HaokeUpdateConfig({
    required this.softwareId,
    required this.applicationId,
    required this.platform,
    required this.channel,
    required this.identity,
    required this.publicKeys,
  });

  String get feedUrl =>
      'https://haoke.org/api/client-updates/v2/$platform/${Uri.encodeComponent(applicationId)}/$channel';

  String get storageNamespace =>
      'haoke_upd_v2_${sha256.convert(utf8.encode('$softwareId|$platform|$applicationId|$channel|${canonicalJson(identity)}')).toString().substring(0, 20)}';
}

class HaokeDeviceRuntime {
  final int versionCode;
  final String osVersion;
  final List<String> architectures;

  const HaokeDeviceRuntime({
    required this.versionCode,
    required this.osVersion,
    required this.architectures,
  });
}

class HaokeUpdateCheckpoint {
  final int revision;
  final String digest;
  final int maxVersionCode;

  const HaokeUpdateCheckpoint({
    required this.revision,
    required this.digest,
    required this.maxVersionCode,
  });

  Map<String, dynamic> toJson() => {
    'revision': revision,
    'digest': digest,
    'maxVersionCode': maxVersionCode,
  };

  static HaokeUpdateCheckpoint? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final rev = raw['revision'];
    final dig = raw['digest'];
    final maxVc = raw['maxVersionCode'];
    if (rev is! int || rev < 0) return null;
    if (dig is! String || !RegExp(r'^[a-f0-9]{64}$').hasMatch(dig)) return null;
    if (maxVc is! int || maxVc < 0) return null;
    return HaokeUpdateCheckpoint(
      revision: rev,
      digest: dig,
      maxVersionCode: maxVc,
    );
  }
}

class HaokeReleaseOffer {
  final String releaseId;
  final String softwareId;
  final int versionCode;
  final String versionName;
  final String publishedAt;
  final String notesZh;
  final String notesEn;
  final String pageUrl;
  final String actionUrl;
  final String? sha256Hex;
  final int? sizeBytes;
  final String minOS;
  final List<String> architectures;
  final int expiresAtMs;

  const HaokeReleaseOffer({
    required this.releaseId,
    required this.softwareId,
    required this.versionCode,
    required this.versionName,
    required this.publishedAt,
    required this.notesZh,
    required this.notesEn,
    required this.pageUrl,
    required this.actionUrl,
    required this.sha256Hex,
    required this.sizeBytes,
    required this.minOS,
    required this.architectures,
    required this.expiresAtMs,
  });

  String localizedNotes(bool isZh) => isZh
      ? (notesZh.trim().isNotEmpty ? notesZh : notesEn)
      : (notesEn.trim().isNotEmpty ? notesEn : notesZh);
}

enum HaokeUpdateAvailability {
  available,
  upToDate,
  incompatible,
  none,
  withdrawn,
}

class HaokeVerifiedResult {
  final HaokeUpdateAvailability availability;
  final HaokeUpdateCheckpoint checkpoint;
  final HaokeReleaseOffer? release;

  const HaokeVerifiedResult({
    required this.availability,
    required this.checkpoint,
    required this.release,
  });
}

String canonicalJson(dynamic value) {
  if (value is List) {
    return '[${value.map(canonicalJson).join(',')}]';
  }
  if (value is Map) {
    final sortedKeys = value.keys.map((e) => e.toString()).toList()..sort();
    return '{${sortedKeys.map((k) => '${jsonEncode(k)}:${canonicalJson(value[k])}').join(',')}}';
  }
  return jsonEncode(value);
}

/// Pure, deterministic Haoke v2 signed envelope verifier.
class HaokeUpdateVerifier {
  const HaokeUpdateVerifier._();

  static final RegExp _idRe = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_-]{0,79}$');
  static final RegExp _androidAppIdRe = RegExp(
    r'^[a-z][a-z0-9_]*(?:\.[a-z][a-z0-9_]*)+$',
  );
  static final RegExp _hex64Re = RegExp(r'^[a-f0-9]{64}$');
  static final RegExp _isoUtcRe = RegExp(
    r'^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{3}Z$',
  );
  static final RegExp _osVerRe = RegExp(r'^\d{1,5}(?:\.\d{1,5}){0,3}$');
  static final RegExp _forbiddenCharsRe = RegExp(
    r'[\u0000-\u0008\u000b\u000c\u000e-\u001f\u007f<>]',
  );
  static final RegExp _canonicalBase64Re = RegExp(
    r'^(?:[A-Za-z0-9+/]{4})*(?:[A-Za-z0-9+/]{2}==|[A-Za-z0-9+/]{3}=)?$',
  );

  static const Map<String, List<String>> _platformArchs = {
    'Android': ['arm64-v8a', 'armeabi-v7a', 'x86', 'x86_64'],
    'Windows': ['x86', 'x64', 'arm64'],
    'macOS': ['x64', 'arm64'],
    'iOS': ['arm64'],
  };

  static void _req(bool cond, String code) {
    if (!cond) throw HaokeUpdateError(code);
  }

  static void _exactKeys(dynamic value, List<String> expected) {
    _req(value is Map<String, dynamic>, 'INVALID_FIELDS');
    final actual = (value as Map<String, dynamic>).keys.toList()..sort();
    final want = List<String>.from(expected)..sort();
    _req(actual.length == want.length, 'INVALID_FIELDS');
    for (var i = 0; i < actual.length; i++) {
      _req(actual[i] == want[i], 'INVALID_FIELDS');
    }
  }

  static bool _isPlain(dynamic value, {int max = 4000}) {
    return value is String &&
        value.length <= max &&
        !_forbiddenCharsRe.hasMatch(value);
  }

  static Uint8List _strictBase64(dynamic raw, {int? exactLen, required int max}) {
    _req(raw is String, 'INVALID_BASE64');
    final s = raw as String;
    _req(
      s.length <= ((max + 2) ~/ 3) * 4 && _canonicalBase64Re.hasMatch(s),
      'INVALID_BASE64',
    );
    Uint8List decoded;
    try {
      decoded = base64.decode(s);
    } catch (_) {
      throw const HaokeUpdateError('INVALID_BASE64');
    }
    _req(
      base64.encode(decoded) == s &&
          decoded.length <= max &&
          (exactLen == null || decoded.length == exactLen),
      'INVALID_BASE64',
    );
    return decoded;
  }

  static int _parseStrictIsoUtcMs(dynamic raw) {
    _req(raw is String && _isoUtcRe.hasMatch(raw), 'INVALID_TIME');
    final dt = DateTime.tryParse(raw as String);
    _req(dt != null && dt.isUtc && dt.toIso8601String() == raw, 'INVALID_TIME');
    return dt!.millisecondsSinceEpoch;
  }

  static List<int> _parseOsParts(dynamic raw) {
    _req(raw is String && _osVerRe.hasMatch(raw), 'INVALID_OS_VERSION');
    return (raw as String).split('.').map(int.parse).toList();
  }

  static bool supportsOs(String actual, String minimum) {
    final a = _parseOsParts(actual);
    final b = _parseOsParts(minimum);
    final len = a.length > b.length ? a.length : b.length;
    for (var i = 0; i < len; i++) {
      final av = i < a.length ? a[i] : 0;
      final bv = i < b.length ? b[i] : 0;
      if (av != bv) return av > bv;
    }
    return true;
  }

  static void _validateIdentity(dynamic raw, String platform, String channel) {
    _req(raw is Map<String, dynamic>, 'INVALID_IDENTITY');
    final map = raw as Map<String, dynamic>;
    final kind = map['kind'];
    final allowedFields = <String, List<String>>{
      'android': ['kind', 'certificateSha256'],
      'authenticode': ['kind', 'publisher', 'certificateSha256'],
      'website': ['kind', 'bundleId'],
      'apple-developer-id': ['kind', 'teamId', 'bundleId', 'certificateSha256'],
      'app-store': ['kind', 'teamId', 'bundleId', 'storeId'],
      'testflight': ['kind', 'teamId', 'bundleId', 'joinCode'],
    }[kind];
    _req(allowedFields != null, 'INVALID_IDENTITY');
    _exactKeys(map, allowedFields!);
    if (platform == 'Android') {
      _req(kind == 'android', 'INVALID_IDENTITY');
    }
    if (map.containsKey('certificateSha256')) {
      _req(
        map['certificateSha256'] is String &&
            _hex64Re.hasMatch(map['certificateSha256'] as String),
        'INVALID_IDENTITY',
      );
    }
  }

  static void validateConfig(
    HaokeUpdateConfig config,
    HaokeDeviceRuntime device,
  ) {
    _req(_idRe.hasMatch(config.softwareId), 'INVALID_CONFIGURATION');
    _req(_platformArchs.containsKey(config.platform), 'INVALID_CONFIGURATION');
    _req(
      config.channel == 'stable' || config.channel == 'qa',
      'INVALID_CONFIGURATION',
    );
    if (config.platform == 'Android') {
      _req(
        _androidAppIdRe.hasMatch(config.applicationId),
        'INVALID_CONFIGURATION',
      );
    }
    _validateIdentity(config.identity, config.platform, config.channel);
    _req(config.publicKeys.isNotEmpty, 'MISSING_PIN');
    for (final keyB64 in config.publicKeys.values) {
      _strictBase64(keyB64, exactLen: 32, max: 32);
    }
    _req(device.versionCode >= 0, 'INVALID_DEVICE');
    _parseOsParts(device.osVersion);
    if (config.platform == 'Android') {
      _req(RegExp(r'^\d{1,3}$').hasMatch(device.osVersion), 'INVALID_DEVICE');
    }
    _req(device.architectures.isNotEmpty, 'INVALID_DEVICE');
  }

  static ({String pageUrl, String actionUrl}) expectedReleaseUrls(
    HaokeUpdateConfig config,
    String releaseId,
  ) {
    final sId = Uri.encodeComponent(config.softwareId);
    final plat = Uri.encodeComponent(config.platform);
    final chan = Uri.encodeComponent(config.channel);
    final rId = Uri.encodeComponent(releaseId);
    return (
      pageUrl: 'https://haoke.org/software/$sId/releases/v2/$plat/$chan/$rId',
      actionUrl:
          'https://haoke.org/api/client-updates/v2/releases/$sId/$plat/$chan/$rId/download',
    );
  }

  static HaokeVerifiedResult verifyEnvelope({
    required String envelopeText,
    required HaokeUpdateConfig config,
    required HaokeDeviceRuntime device,
    HaokeUpdateCheckpoint? checkpoint,
    int? nowMs,
  }) {
    validateConfig(config, device);
    final now = nowMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;
    _req(
      utf8.encode(envelopeText).length <= kHaokeMaxEnvelopeBytes,
      'INVALID_ENVELOPE',
    );

    dynamic decodedEnv;
    try {
      decodedEnv = jsonDecode(envelopeText);
    } catch (_) {
      throw const HaokeUpdateError('INVALID_ENVELOPE');
    }
    _exactKeys(decodedEnv, ['algorithm', 'keyId', 'payload', 'signature']);
    final env = decodedEnv as Map<String, dynamic>;
    _req(
      env['algorithm'] == 'Ed25519' &&
          env['keyId'] is String &&
          config.publicKeys.containsKey(env['keyId']),
      'UNTRUSTED_KEY',
    );

    final payloadBytes = _strictBase64(
      env['payload'],
      max: kHaokeMaxPayloadBytes,
    );
    final sigBytes = _strictBase64(env['signature'], exactLen: 64, max: 64);
    final pubKeyBytes = _strictBase64(
      config.publicKeys[env['keyId']]!,
      exactLen: 32,
      max: 32,
    );

    _req(
      Ed25519Verifier.verify(
        message: payloadBytes,
        signature: sigBytes,
        publicKey: pubKeyBytes,
      ),
      'INVALID_SIGNATURE',
    );

    dynamic decodedPayload;
    try {
      decodedPayload = jsonDecode(utf8.decode(payloadBytes));
    } catch (_) {
      throw const HaokeUpdateError('INVALID_PAYLOAD');
    }
    _exactKeys(decodedPayload, [
      'schemaVersion',
      'platform',
      'softwareId',
      'applicationId',
      'channel',
      'identity',
      'revision',
      'issuedAt',
      'expiresAt',
      'status',
      'release',
    ]);
    final payload = decodedPayload as Map<String, dynamic>;
    _req(payload['schemaVersion'] == 2, 'UNKNOWN_SCHEMA');
    _req(
      payload['softwareId'] == config.softwareId &&
          payload['applicationId'] == config.applicationId &&
          payload['platform'] == config.platform &&
          payload['channel'] == config.channel,
      'IDENTITY_MISMATCH',
    );
    _validateIdentity(
      payload['identity'],
      payload['platform'] as String,
      payload['channel'] as String,
    );
    _req(
      canonicalJson(payload['identity']) == canonicalJson(config.identity),
      'IDENTITY_MISMATCH',
    );

    final revision = payload['revision'];
    final status = payload['status'];
    _req(
      revision is int &&
          revision >= 0 &&
          (status == 'none' || status == 'published' || status == 'withdrawn'),
      'INVALID_STATE',
    );

    final issuedMs = _parseStrictIsoUtcMs(payload['issuedAt']);
    final expiresMs = _parseStrictIsoUtcMs(payload['expiresAt']);
    _req(
      issuedMs <= now + kHaokeClockSkewMs &&
          expiresMs > now &&
          expiresMs > issuedMs &&
          expiresMs - issuedMs <= 2 * kHaokeDayMs,
      'EXPIRED_OR_FUTURE',
    );

    HaokeUpdateAvailability availability;
    HaokeReleaseOffer? offer;

    if (status != 'published') {
      _req(
        payload['release'] == null &&
            (status == 'none' ? revision == 0 : (revision as int) > 0),
        'INVALID_STATE',
      );
      availability = status == 'none'
          ? HaokeUpdateAvailability.none
          : HaokeUpdateAvailability.withdrawn;
    } else {
      _req((revision as int) > 0, 'INVALID_STATE');
      final release = payload['release'];
      _exactKeys(release, [
        'releaseId',
        'softwareId',
        'versionCode',
        'versionName',
        'publishedAt',
        'notes',
        'pageUrl',
        'artifact',
      ]);
      final rel = release as Map<String, dynamic>;
      _req(
        rel['releaseId'] is String &&
            _idRe.hasMatch(rel['releaseId'] as String) &&
            rel['softwareId'] == config.softwareId &&
            rel['versionCode'] is int &&
            (rel['versionCode'] as int) >= 1 &&
            _isPlain(rel['versionName'], max: 80) &&
            (rel['versionName'] as String).trim().isNotEmpty,
        'INVALID_RELEASE',
      );
      final pubMs = _parseStrictIsoUtcMs(rel['publishedAt']);
      _req(pubMs <= issuedMs + kHaokeClockSkewMs, 'INVALID_TIME');

      final notes = rel['notes'];
      _exactKeys(notes, ['zh', 'en']);
      final notesMap = notes as Map<String, dynamic>;
      _req(
        _isPlain(notesMap['zh']) && _isPlain(notesMap['en']),
        'INVALID_NOTES',
      );

      final artifact = rel['artifact'];
      _exactKeys(artifact, [
        'distribution',
        'sha256',
        'sizeBytes',
        'minOS',
        'architectures',
        'actionUrl',
      ]);
      final art = artifact as Map<String, dynamic>;
      final expectedUrls = expectedReleaseUrls(
        config,
        rel['releaseId'] as String,
      );
      _req(
        rel['pageUrl'] == expectedUrls.pageUrl &&
            art['actionUrl'] == expectedUrls.actionUrl,
        'UNTRUSTED_URL',
      );

      final kind = config.identity['kind'];
      final expectedDist =
          (kind == 'app-store' || kind == 'testflight') ? kind : 'direct';
      _req(art['distribution'] == expectedDist, 'DISTRIBUTION_MISMATCH');

      if (art['distribution'] == 'direct') {
        _req(
          art['sha256'] is String &&
              _hex64Re.hasMatch(art['sha256'] as String) &&
              art['sizeBytes'] is int &&
              (art['sizeBytes'] as int) >= 1,
          'INVALID_ARTIFACT',
        );
      } else {
        _req(
          art['sha256'] == null && art['sizeBytes'] == null,
          'INVALID_ARTIFACT',
        );
      }

      _parseOsParts(art['minOS']);
      final rawArchs = art['architectures'];
      _req(rawArchs is List && rawArchs.isNotEmpty, 'INVALID_ARTIFACT');
      final allowedArchs = _platformArchs[config.platform]!;
      final archs = <String>[];
      for (final a in rawArchs as List) {
        _req(a is String && allowedArchs.contains(a), 'INVALID_ARTIFACT');
        archs.add(a as String);
      }

      offer = HaokeReleaseOffer(
        releaseId: rel['releaseId'] as String,
        softwareId: rel['softwareId'] as String,
        versionCode: rel['versionCode'] as int,
        versionName: rel['versionName'] as String,
        publishedAt: rel['publishedAt'] as String,
        notesZh: notesMap['zh'] as String,
        notesEn: notesMap['en'] as String,
        pageUrl: rel['pageUrl'] as String,
        actionUrl: art['actionUrl'] as String,
        sha256Hex: art['sha256'] as String?,
        sizeBytes: art['sizeBytes'] as int?,
        minOS: art['minOS'] as String,
        architectures: archs,
        expiresAtMs: expiresMs,
      );

      final osOk = supportsOs(device.osVersion, offer.minOS);
      final archOk = device.architectures.any(offer.architectures.contains);
      if (offer.versionCode <= device.versionCode) {
        availability = HaokeUpdateAvailability.upToDate;
      } else if (!osOk || !archOk) {
        availability = HaokeUpdateAvailability.incompatible;
      } else {
        availability = HaokeUpdateAvailability.available;
      }
    }

    final businessMap = Map<String, dynamic>.from(payload)
      ..remove('issuedAt')
      ..remove('expiresAt');
    final digest = sha256
        .convert(utf8.encode(canonicalJson(businessMap)))
        .toString();

    if (checkpoint != null) {
      _req((revision as int) >= checkpoint.revision, 'REVISION_ROLLBACK');
      _req(
        revision != checkpoint.revision || digest == checkpoint.digest,
        'REVISION_CONTENT_CHANGED',
      );
      if (offer != null) {
        _req(
          offer.versionCode >= checkpoint.maxVersionCode,
          'VERSION_ROLLBACK',
        );
      }
    }

    final nextCheckpoint = HaokeUpdateCheckpoint(
      revision: revision as int,
      digest: digest,
      maxVersionCode: offer != null &&
              offer.versionCode > (checkpoint?.maxVersionCode ?? 0)
          ? offer.versionCode
          : (checkpoint?.maxVersionCode ?? 0),
    );

    return HaokeVerifiedResult(
      availability: availability,
      checkpoint: nextCheckpoint,
      release: availability == HaokeUpdateAvailability.available ? offer : null,
    );
  }
}

typedef HaokeEnvelopeFetcher = Future<String> Function(Uri url);

/// Single-flight foreground update policy controller for Haoke edition builds.
class HaokeUpdateController {
  HaokeUpdateController._();
  static final HaokeUpdateController instance = HaokeUpdateController._();

  static const MethodChannel _channel = MethodChannel(
    'io.ente.photos/haoke_updates',
  );

  int _generation = 0;
  bool _inFlight = false;
  bool _dialogShowing = false;
  bool _foregroundSafe = false;
  int _failureRetryCount = 0;
  Timer? _retryTimer;

  static Future<String> defaultFetchEnvelope(Uri url) async {
    if (url.scheme != 'https' || url.host != 'haoke.org') {
      throw const HaokeUpdateError('UNTRUSTED_URL');
    }
    final client = HttpClient()..connectionTimeout = kHaokeNetworkTimeout;
    try {
      final req = await client.getUrl(url).timeout(kHaokeNetworkTimeout);
      req.followRedirects = false;
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');
      req.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
      final res = await req.close().timeout(kHaokeNetworkTimeout);
      if (res.isRedirect || (res.statusCode >= 300 && res.statusCode < 400)) {
        throw const HaokeUpdateError('REDIRECT_BLOCKED');
      }
      if (res.statusCode != 200) {
        throw HaokeUpdateError('HTTP_${res.statusCode}');
      }
      final builder = BytesBuilder(copy: false);
      await for (final chunk in res.timeout(kHaokeNetworkTimeout)) {
        builder.add(chunk);
        if (builder.length > kHaokeMaxEnvelopeBytes) {
          throw const HaokeUpdateError('ENVELOPE_TOO_LARGE');
        }
      }
      return utf8.decode(builder.takeBytes());
    } on TimeoutException {
      throw const HaokeUpdateError('NETWORK_TIMEOUT');
    } finally {
      client.close(force: true);
    }
  }

  Future<({HaokeUpdateConfig config, HaokeDeviceRuntime device})?>
  _resolveRuntime() async {
    if (!Platform.isAndroid || !updateService.isHaokeFlavor()) return null;
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'getAppIdentity',
      );
      if (raw == null) return null;
      final pkg = (raw['packageName'] as String?) ?? '';
      final vc = (raw['versionCode'] as int?) ?? 0;
      final cert = ((raw['certificateSha256'] as String?) ?? '').toLowerCase();
      final sdk = (raw['sdkInt'] as int?) ?? 26;
      final abis = ((raw['supportedAbis'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList();
      if (pkg.isEmpty || cert.length != 64 || abis.isEmpty) return null;

      final channel = pkg.endsWith('.qa') ? 'qa' : 'stable';
      return (
        config: HaokeUpdateConfig(
          softwareId: kHaokeSoftwareId,
          applicationId: pkg,
          platform: 'Android',
          channel: channel,
          identity: {'kind': 'android', 'certificateSha256': cert},
          publicKeys: kHaokeNotificationPublicKeys,
        ),
        device: HaokeDeviceRuntime(
          versionCode: vc,
          osVersion: sdk.toString(),
          architectures: abis,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  void setForegroundSafe(bool safe, {BuildContext? context}) {
    _foregroundSafe = safe;
    if (!safe) {
      _generation++;
      _retryTimer?.cancel();
      _retryTimer = null;
      return;
    }
    if (context != null) {
      unawaited(checkAutomatic(context));
    }
  }

  Future<void> checkAutomatic(
    BuildContext context, {
    HaokeEnvelopeFetcher? fetcher,
  }) async {
    if (!_foregroundSafe || _inFlight || _dialogShowing) return;
    final gen = ++_generation;
    final runtime = await _resolveRuntime();
    if (runtime == null || !_foregroundSafe || gen != _generation) return;

    final prefs = await SharedPreferences.getInstance();
    final ns = runtime.config.storageNamespace;
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    final lastCheckMs = prefs.getInt('${ns}_last_check_ms') ?? 0;
    if (nowMs >= lastCheckMs && nowMs - lastCheckMs < kHaokeAutoDebounceMs) {
      return;
    }

    _inFlight = true;
    try {
      final result = await _performCheck(
        prefs: prefs,
        config: runtime.config,
        device: runtime.device,
        nowMs: nowMs,
        fetcher: fetcher ?? defaultFetchEnvelope,
      );
      _failureRetryCount = 0;
      if (!_foregroundSafe || gen != _generation || !context.mounted) return;
      if (result.availability == HaokeUpdateAvailability.available &&
          result.release != null) {
        final offer = result.release!;
        if (_shouldAutoPrompt(prefs, ns, offer.versionCode, nowMs)) {
          await _presentDialog(
            context: context,
            prefs: prefs,
            ns: ns,
            offer: offer,
            manual: false,
          );
        }
      }
    } catch (_) {
      if (_foregroundSafe && gen == _generation && _failureRetryCount < 2) {
        final delay = _failureRetryCount == 0
            ? const Duration(minutes: 1)
            : const Duration(minutes: 5);
        _failureRetryCount++;
        _retryTimer?.cancel();
        _retryTimer = Timer(delay, () {
          if (_foregroundSafe && context.mounted) {
            unawaited(checkAutomatic(context, fetcher: fetcher));
          }
        });
      }
    } finally {
      _inFlight = false;
    }
  }

  Future<void> checkManually(
    BuildContext context, {
    HaokeEnvelopeFetcher? fetcher,
  }) async {
    if (_inFlight || _dialogShowing) return;
    final l10n = context.strings;
    showShortToast(context, l10n.haokeUpdatesChecking);

    final runtime = await _resolveRuntime();
    if (runtime == null) {
      if (context.mounted) {
        showShortToast(context, context.strings.haokeUpdatesUnavailable);
      }
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final ns = runtime.config.storageNamespace;
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;

    _inFlight = true;
    try {
      final result = await _performCheck(
        prefs: prefs,
        config: runtime.config,
        device: runtime.device,
        nowMs: nowMs,
        fetcher: fetcher ?? defaultFetchEnvelope,
      );
      if (!context.mounted) return;
      switch (result.availability) {
        case HaokeUpdateAvailability.available:
          if (result.release != null) {
            await _presentDialog(
              context: context,
              prefs: prefs,
              ns: ns,
              offer: result.release!,
              manual: true,
            );
          }
          break;
        case HaokeUpdateAvailability.upToDate:
        case HaokeUpdateAvailability.none:
        case HaokeUpdateAvailability.withdrawn:
          showShortToast(context, context.strings.haokeUpdatesUpToDate);
          break;
        case HaokeUpdateAvailability.incompatible:
          showShortToast(context, context.strings.haokeUpdatesIncompatible);
          break;
      }
    } catch (_) {
      if (context.mounted) {
        showShortToast(context, context.strings.haokeUpdatesCheckFailed);
      }
    } finally {
      _inFlight = false;
    }
  }

  Future<HaokeVerifiedResult> _performCheck({
    required SharedPreferences prefs,
    required HaokeUpdateConfig config,
    required HaokeDeviceRuntime device,
    required int nowMs,
    required HaokeEnvelopeFetcher fetcher,
  }) async {
    final ns = config.storageNamespace;
    final rawCp = prefs.getString('${ns}_checkpoint');
    HaokeUpdateCheckpoint? cp;
    if (rawCp != null) {
      cp = HaokeUpdateCheckpoint.fromJson(jsonDecode(rawCp));
      if (cp == null) throw const HaokeUpdateError('CORRUPT_STATE');
    }
    final envelopeText = await fetcher(Uri.parse(config.feedUrl));
    final verified = HaokeUpdateVerifier.verifyEnvelope(
      envelopeText: envelopeText,
      config: config,
      device: device,
      checkpoint: cp,
      nowMs: nowMs,
    );
    final okSave =
        await prefs.setString(
          '${ns}_checkpoint',
          jsonEncode(verified.checkpoint.toJson()),
        ) &&
        await prefs.setInt('${ns}_last_check_ms', nowMs);
    if (!okSave) throw const HaokeUpdateError('STORAGE_WRITE_FAILED');
    return verified;
  }

  static bool shouldAutoPrompt({
    required int versionCode,
    required int nowMs,
    int? acknowledgedVersionCode,
    int? ignoredVersionCode,
    int? snoozedVersionCode,
    int? snoozedUntilMs,
  }) {
    if (ignoredVersionCode != null && versionCode <= ignoredVersionCode) {
      return false;
    }
    if (snoozedVersionCode == versionCode &&
        snoozedUntilMs != null &&
        nowMs < snoozedUntilMs) {
      return false;
    }
    if (acknowledgedVersionCode != null &&
        versionCode <= acknowledgedVersionCode &&
        snoozedVersionCode != versionCode) {
      return false;
    }
    return true;
  }

  bool _shouldAutoPrompt(
    SharedPreferences prefs,
    String ns,
    int versionCode,
    int nowMs,
  ) {
    return shouldAutoPrompt(
      versionCode: versionCode,
      nowMs: nowMs,
      acknowledgedVersionCode: prefs.getInt('${ns}_ack_vc'),
      ignoredVersionCode: prefs.getInt('${ns}_ignored_vc'),
      snoozedVersionCode: prefs.getInt('${ns}_snooze_vc'),
      snoozedUntilMs: prefs.getInt('${ns}_snooze_until'),
    );
  }

  Future<void> _presentDialog({
    required BuildContext context,
    required SharedPreferences prefs,
    required String ns,
    required HaokeReleaseOffer offer,
    required bool manual,
  }) async {
    if (_dialogShowing || !context.mounted) return;
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    if (nowMs >= offer.expiresAtMs) return;

    if (!manual) {
      final persisted = await prefs.setInt('${ns}_ack_vc', offer.versionCode);
      if (!persisted || !context.mounted || !_foregroundSafe) return;
    }

    _dialogShowing = true;
    final isZh =
        (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en')
            .toLowerCase() ==
        'zh';
    final notes = offer.localizedNotes(isZh);

    try {
      await showDialog<void>(
        context: context,
        barrierColor: const Color(0xA8090706),
        builder: (dialogContext) {
          final colors = dialogContext.componentColors;
          final l10n = dialogContext.strings;
          return AlertDialog(
            backgroundColor: colors.fillLight.withValues(alpha: 0.98),
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: colors.strokeDark),
            ),
            title: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.haokeUpdatesDialogTitle(version: offer.versionName),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colors.textBase,
                    ),
                  ),
                ),
              ],
            ),
            content: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(dialogContext).size.height * 0.42,
              ),
              child: SingleChildScrollView(
                child: Container(
                  width: double.maxFinite,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.fillDark,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: colors.strokeFaint),
                  ),
                  child: Text(
                    notes,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: colors.textLight,
                    ),
                  ),
                ),
              ),
            ),
            actionsAlignment: MainAxisAlignment.spaceBetween,
            actions: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () async {
                      await prefs.setInt('${ns}_ignored_vc', offer.versionCode);
                      if (dialogContext.mounted) {
                        Navigator.of(dialogContext).pop();
                      }
                    },
                    child: Text(
                      l10n.haokeUpdatesIgnoreVersion,
                      style: TextStyle(fontSize: 12.5, color: colors.textLight),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      await prefs.setInt('${ns}_snooze_vc', offer.versionCode);
                      await prefs.setInt(
                        '${ns}_snooze_until',
                        DateTime.now().toUtc().millisecondsSinceEpoch +
                            kHaokeDayMs,
                      );
                      if (dialogContext.mounted) {
                        Navigator.of(dialogContext).pop();
                      }
                    },
                    child: Text(
                      l10n.haokeUpdatesLater,
                      style: TextStyle(fontSize: 12.5, color: colors.textLight),
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.of(dialogContext).pop();
                  final uri = Uri.tryParse(offer.pageUrl);
                  if (uri != null) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.textReverse,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  l10n.haokeUpdatesViewVersionPage,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          );
        },
      );
    } finally {
      _dialogShowing = false;
    }
  }
}
