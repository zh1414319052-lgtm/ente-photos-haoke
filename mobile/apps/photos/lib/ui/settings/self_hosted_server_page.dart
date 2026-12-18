import "dart:async";

import "package:dio/dio.dart";
import "package:ente_components/ente_components.dart";
import "package:ente_components/hugeicons.dart";
import "package:ente_strings/ente_strings.dart";
import "package:flutter/material.dart";
import "package:logging/logging.dart";
import "package:photos/core/constants.dart";
import "package:photos/core/network/network.dart";
import "package:photos/service_locator.dart";
import "package:photos/ui/notification/toast.dart";

class SelfHostedServerPage extends StatefulWidget {
  const SelfHostedServerPage({super.key});

  @override
  State<SelfHostedServerPage> createState() => _SelfHostedServerPageState();
}

class _SelfHostedServerPageState extends State<SelfHostedServerPage> {
  static final _logger = Logger("SelfHostedServerPage");
  final _urlController = TextEditingController();
  List<String> _savedEndpoints = const [];
  String? _statusMessage;
  bool _statusIsError = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _urlController.text = endpointConfig.isProduction
        ? ""
        : endpointConfig.endpoint;
    _savedEndpoints = localSettings.savedServerEndpoints;
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  String? _normalizeUrl(String raw) {
    var trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return null;
    }
    if (uri.scheme != 'https' && uri.scheme != 'http') {
      return null;
    }
    return trimmed;
  }

  Future<int> _pingServer(String baseUrl) async {
    final sw = Stopwatch()..start();
    final response = await NetworkClient.instance.getDio().get(
      '$baseUrl/ping',
      options: Options(
        sendTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
    sw.stop();
    final data = response.data;
    if (data is Map && data['message'] == 'pong') {
      return sw.elapsedMilliseconds;
    }
    throw const FormatException('Unexpected /ping response');
  }

  Future<void> _onTestConnection() async {
    final l10n = context.strings;
    final url = _normalizeUrl(_urlController.text);
    if (url == null) {
      setState(() {
        _statusMessage = l10n.selfHostedInvalidUrl;
        _statusIsError = true;
      });
      return;
    }
    setState(() {
      _busy = true;
      _statusMessage = l10n.selfHostedTesting;
      _statusIsError = false;
    });
    try {
      final ms = await _pingServer(url);
      if (!mounted) return;
      final isHttp = url.startsWith('http://');
      setState(() {
        _statusMessage = isHttp
            ? l10n.selfHostedTestSuccessHttp(ms: ms)
            : l10n.selfHostedTestSuccess(ms: ms);
        _statusIsError = false;
      });
    } catch (e) {
      _logger.warning("Self-hosted ping failed", e);
      if (!mounted) return;
      setState(() {
        _statusMessage = l10n.selfHostedTestFailed(error: e.toString());
        _statusIsError = true;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _onSaveAndSwitch([String? overrideUrl]) async {
    final l10n = context.strings;
    final url = _normalizeUrl(overrideUrl ?? _urlController.text);
    if (url == null) {
      setState(() {
        _statusMessage = l10n.selfHostedInvalidUrl;
        _statusIsError = true;
      });
      return;
    }
    setState(() {
      _busy = true;
      _statusMessage = l10n.selfHostedTesting;
      _statusIsError = false;
    });
    try {
      await _pingServer(url);
      await endpointConfig.setEndpoint(url);
      if (url != kDefaultProductionEndpoint) {
        await localSettings.addSavedServerEndpoint(url);
      }
      if (!mounted) return;
      setState(() {
        _urlController.text = url;
        _savedEndpoints = localSettings.savedServerEndpoints;
        _statusMessage = l10n.endpointUpdatedMessage;
        _statusIsError = false;
      });
      showShortToast(context, l10n.endpointUpdatedMessage);
    } catch (e) {
      _logger.warning("Failed to switch self-hosted endpoint", e);
      if (!mounted) return;
      setState(() {
        _statusMessage = l10n.selfHostedTestFailed(error: e.toString());
        _statusIsError = true;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _onResetOfficial() async {
    final l10n = context.strings;
    setState(() => _busy = true);
    try {
      await endpointConfig.setEndpoint(kDefaultProductionEndpoint);
      if (!mounted) return;
      setState(() {
        _urlController.clear();
        _statusMessage = l10n.selfHostedResetSuccess;
        _statusIsError = false;
      });
      showShortToast(context, l10n.selfHostedResetSuccess);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _onRemoveSaved(String url) async {
    await localSettings.removeSavedServerEndpoint(url);
    if (!mounted) return;
    setState(() {
      _savedEndpoints = localSettings.savedServerEndpoints;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.strings;
    final colors = context.componentColors;
    final isOfficial = endpointConfig.isProduction;
    final currentEndpoint = endpointConfig.endpoint;

    return SettingsPageScaffold(
      title: l10n.selfHostedServer,
      children: [
        SettingsItem(
          title: isOfficial
              ? l10n.selfHostedStatusOfficial
              : l10n.selfHostedStatusCustom,
          subtitle: currentEndpoint,
          subtitleMaxLines: 2,
          icon: HugeIcons.strokeRoundedDatabase,
          showChevron: false,
          trailing: Icon(
            isOfficial ? Icons.cloud_done_outlined : Icons.dns_outlined,
            color: isOfficial ? colors.textLight : colors.primary,
          ),
        ),
        const SizedBox(height: Spacing.md),
        TextInputComponent(
          label: l10n.serverEndpoint,
          hintText: "https://photos.example.com",
          controller: _urlController,
          autocorrect: false,
          keyboardType: TextInputType.url,
        ),
        const SizedBox(height: Spacing.xs),
        Text(
          l10n.selfHostedHint,
          style: TextStyles.mini.copyWith(color: colors.textLight),
        ),
        if (_statusMessage != null) ...[
          const SizedBox(height: Spacing.sm),
          Text(
            _statusMessage!,
            style: TextStyles.mini.copyWith(
              color: _statusIsError ? colors.warning : colors.primary,
            ),
          ),
        ],
        const SizedBox(height: Spacing.md),
        Row(
          children: [
            Expanded(
              child: ButtonComponent(
                label: l10n.selfHostedTestButton,
                variant: ButtonComponentVariant.neutral,
                isDisabled: _busy,
                shouldSurfaceExecutionStates: false,
                onTap: _onTestConnection,
              ),
            ),
            const SizedBox(width: Spacing.sm),
            Expanded(
              child: ButtonComponent(
                label: l10n.selfHostedSaveAndUse,
                isDisabled: _busy,
                shouldSurfaceExecutionStates: false,
                onTap: () => _onSaveAndSwitch(),
              ),
            ),
          ],
        ),
        if (!isOfficial) ...[
          const SizedBox(height: Spacing.sm),
          ButtonComponent(
            label: l10n.selfHostedResetOfficial,
            variant: ButtonComponentVariant.neutral,
            isDisabled: _busy,
            shouldSurfaceExecutionStates: false,
            onTap: _onResetOfficial,
          ),
        ],
        if (_savedEndpoints.isNotEmpty) ...[
          const SizedBox(height: Spacing.lg),
          Text(
            l10n.selfHostedSavedServers,
            style: TextStyles.bodyBold.copyWith(color: colors.textLight),
          ),
          const SizedBox(height: Spacing.xs),
          MenuGroupComponent(
            showDividers: true,
            items: [
              for (final ep in _savedEndpoints)
                MenuComponent(
                  title: ep,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (ep == currentEndpoint)
                        Icon(Icons.check, color: colors.primary, size: 18),
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: colors.textLight,
                        ),
                        onPressed: _busy ? null : () => _onRemoveSaved(ep),
                      ),
                    ],
                  ),
                  onTap: _busy
                      ? null
                      : () {
                          _urlController.text = ep;
                          unawaited(_onSaveAndSwitch(ep));
                        },
                ),
            ],
          ),
        ],
      ],
    );
  }
}
