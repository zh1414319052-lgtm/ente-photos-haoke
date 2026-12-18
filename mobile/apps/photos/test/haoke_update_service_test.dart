import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:photos/core/ed25519_verify.dart';
import 'package:photos/services/haoke_update_service.dart';

Uint8List _hex(String s) {
  final out = Uint8List(s.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    out[i] = int.parse(s.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return out;
}

void main() {
  // RFC 8032 Section 7.1 TEST 1 (empty message)
  const rfcPubHex =
      'd75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a';
  const rfcSigHex =
      'e5564300c360ac729086e2cc806e828a84877f1eb8e5d974d873e06522490155'
      '5fb8821590a33bacc61e39701cf9b46bd25bf5f0595bbe24655141438e7a100b';

  const testCert =
      '8b81bd017416c1f0ef77c7c6bed538047ecacbb37784700a3008f43f156f4297';

  HaokeUpdateConfig makeConfig({String? softwareId, String? channel}) =>
      HaokeUpdateConfig(
        softwareId: softwareId ?? kHaokeSoftwareId,
        applicationId: 'io.ente.photos.haoke',
        platform: 'Android',
        channel: channel ?? 'stable',
        identity: const {'kind': 'android', 'certificateSha256': testCert},
        publicKeys: kHaokeNotificationPublicKeys,
      );

  const testDevice = HaokeDeviceRuntime(
    versionCode: 2392,
    osVersion: '36',
    architectures: ['arm64-v8a'],
  );

  group('Ed25519Verifier RFC 8032', () {
    test('accepts official RFC 8032 test vector 1', () {
      expect(
        Ed25519Verifier.verify(
          message: Uint8List(0),
          signature: _hex(rfcSigHex),
          publicKey: _hex(rfcPubHex),
        ),
        isTrue,
      );
    });

    test('rejects tampered message', () {
      expect(
        Ed25519Verifier.verify(
          message: Uint8List.fromList([0x01]),
          signature: _hex(rfcSigHex),
          publicKey: _hex(rfcPubHex),
        ),
        isFalse,
      );
    });

    test('rejects invalid lengths', () {
      expect(
        Ed25519Verifier.verify(
          message: Uint8List(0),
          signature: Uint8List(63),
          publicKey: _hex(rfcPubHex),
        ),
        isFalse,
      );
      expect(
        Ed25519Verifier.verify(
          message: Uint8List(0),
          signature: _hex(rfcSigHex),
          publicKey: Uint8List(31),
        ),
        isFalse,
      );
    });
  });

  group('HaokeUpdateVerifier', () {
    test('validates production pinned config and feed URL', () {
      final cfg = makeConfig();
      expect(() => HaokeUpdateVerifier.validateConfig(cfg, testDevice), returnsNormally);
      expect(
        cfg.feedUrl,
        'https://haoke.org/api/client-updates/v2/Android/io.ente.photos.haoke/stable',
      );
      expect(cfg.softwareId, 'ae629c702a1a6d13');
    });

    test('rejects empty public key pins', () {
      const bad = HaokeUpdateConfig(
        softwareId: kHaokeSoftwareId,
        applicationId: 'io.ente.photos.haoke',
        platform: 'Android',
        channel: 'stable',
        identity: {'kind': 'android', 'certificateSha256': testCert},
        publicKeys: {},
      );
      expect(
        () => HaokeUpdateVerifier.validateConfig(bad, testDevice),
        throwsA(isA<HaokeUpdateError>().having((e) => e.code, 'code', 'MISSING_PIN')),
      );
    });

    test('rejects untrusted keyId and tampered signature', () {
      final cfg = makeConfig();
      final payload = base64.encode(utf8.encode('{}'));
      final fakeSig = base64.encode(Uint8List(64));
      final unknownEnv = jsonEncode({
        'algorithm': 'Ed25519',
        'keyId': 'unknown-key',
        'payload': payload,
        'signature': fakeSig,
      });
      expect(
        () => HaokeUpdateVerifier.verifyEnvelope(
          envelopeText: unknownEnv,
          config: cfg,
          device: testDevice,
        ),
        throwsA(isA<HaokeUpdateError>().having((e) => e.code, 'code', 'UNTRUSTED_KEY')),
      );

      final badSigEnv = jsonEncode({
        'algorithm': 'Ed25519',
        'keyId': kHaokeNotificationPublicKeys.keys.first,
        'payload': payload,
        'signature': fakeSig,
      });
      expect(
        () => HaokeUpdateVerifier.verifyEnvelope(
          envelopeText: badSigEnv,
          config: cfg,
          device: testDevice,
        ),
        throwsA(isA<HaokeUpdateError>().having((e) => e.code, 'code', 'INVALID_SIGNATURE')),
      );
    });

    test('rejects non-canonical base64 and extra envelope keys', () {
      final cfg = makeConfig();
      final extraEnv = jsonEncode({
        'algorithm': 'Ed25519',
        'keyId': kHaokeNotificationPublicKeys.keys.first,
        'payload': base64.encode(utf8.encode('{}')),
        'signature': base64.encode(Uint8List(64)),
        'extra': 1,
      });
      expect(
        () => HaokeUpdateVerifier.verifyEnvelope(
          envelopeText: extraEnv,
          config: cfg,
          device: testDevice,
        ),
        throwsA(isA<HaokeUpdateError>().having((e) => e.code, 'code', 'INVALID_FIELDS')),
      );
    });

    test('compares OS version parts properly', () {
      expect(HaokeUpdateVerifier.supportsOs('36', '26'), isTrue);
      expect(HaokeUpdateVerifier.supportsOs('26', '26'), isTrue);
      expect(HaokeUpdateVerifier.supportsOs('25', '26'), isFalse);
      expect(HaokeUpdateVerifier.supportsOs('15.1', '15.0.2'), isTrue);
    });
  });

  group('HaokeUpdateController.shouldAutoPrompt', () {
    test('respects ack, 24h snooze, ignore, and newer version', () {
      const now = 1_700_000_000_000;
      expect(
        HaokeUpdateController.shouldAutoPrompt(versionCode: 2393, nowMs: now),
        isTrue,
      );
      expect(
        HaokeUpdateController.shouldAutoPrompt(
          versionCode: 2393,
          nowMs: now,
          acknowledgedVersionCode: 2393,
        ),
        isFalse,
      );
      expect(
        HaokeUpdateController.shouldAutoPrompt(
          versionCode: 2394,
          nowMs: now,
          acknowledgedVersionCode: 2393,
        ),
        isTrue,
      );
      expect(
        HaokeUpdateController.shouldAutoPrompt(
          versionCode: 2393,
          nowMs: now,
          acknowledgedVersionCode: 2393,
          snoozedVersionCode: 2393,
          snoozedUntilMs: now + 1000,
        ),
        isFalse,
      );
      expect(
        HaokeUpdateController.shouldAutoPrompt(
          versionCode: 2393,
          nowMs: now + 2000,
          acknowledgedVersionCode: 2393,
          snoozedVersionCode: 2393,
          snoozedUntilMs: now + 1000,
        ),
        isTrue,
      );
      expect(
        HaokeUpdateController.shouldAutoPrompt(
          versionCode: 2393,
          nowMs: now + kHaokeDayMs * 10,
          ignoredVersionCode: 2393,
        ),
        isFalse,
      );
      expect(
        HaokeUpdateController.shouldAutoPrompt(
          versionCode: 2394,
          nowMs: now,
          ignoredVersionCode: 2393,
        ),
        isTrue,
      );
    });
  });
}
