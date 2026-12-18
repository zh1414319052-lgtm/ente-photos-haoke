import "package:ente_components/ente_components.dart";
import "package:ente_components/hugeicons.dart";
import "package:ente_strings/ente_strings.dart";
import "package:ente_ui/components/settings/about_settings_section.dart";
import "package:flutter/material.dart";
import "package:photos/locale.dart";
import "package:photos/service_locator.dart";
import "package:photos/services/haoke_update_service.dart";
import "package:photos/ui/notification/toast.dart";
import "package:photos/ui/notification/update/change_log_page.dart";
import "package:photos/ui/settings/app_update_sheet.dart";
import "package:url_launcher/url_launcher.dart";

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  static final Uri _haokeToolsUri = Uri.parse("https://haoke.org");
  static final Uri _haokeSourceUri = Uri.parse(
    "https://github.com/zh1414319052-lgtm/ente-photos-haoke",
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.strings;
    final appName = localizedAppName(Localizations.maybeLocaleOf(context));

    return SettingsPageScaffold(
      title: l10n.about,
      children: [
        SettingsItem(
          title: l10n.whatsNew,
          icon: HugeIcons.strokeRoundedParty,
          showOnlyLoadingState: true,
          onTap: () => showChangeLogPage(context),
        ),
        const SizedBox(height: Spacing.sm),
        AboutSettingsSection(
          onCheckForUpdates: updateService.isIndependent()
              ? () => _checkForUpdates(context)
              : null,
        ),
        if (updateService.isHaokeFlavor()) ...[
          const SizedBox(height: Spacing.sm),
          SettingsItem(
            title: l10n.checkHaokeUpdates,
            subtitle: "haoke.org",
            icon: HugeIcons.strokeRoundedDownload04,
            onTap: () => HaokeUpdateController.instance.checkManually(context),
          ),
          const SizedBox(height: Spacing.sm),
          SettingsItem(
            title: l10n.haokeTools,
            subtitle: "haoke.org",
            icon: HugeIcons.strokeRoundedGlobe02,
            onTap: () => _openExternalUri(context, _haokeToolsUri),
          ),
          const SizedBox(height: Spacing.sm),
          SettingsItem(
            title: l10n.haokeSourceCode,
            subtitle: "github.com/zh1414319052-lgtm/ente-photos-haoke",
            icon: HugeIcons.strokeRoundedGithub,
            onTap: () => _openExternalUri(context, _haokeSourceUri),
          ),
          const SizedBox(height: Spacing.sm),
          SettingsItem(
            title: appName,
            subtitle: l10n.haokeCommunityAttribution,
            subtitleMaxLines: 3,
            icon: HugeIcons.strokeRoundedInformationCircle,
            showChevron: false,
          ),
        ],
      ],
    );
  }

  Future<void> _openExternalUri(BuildContext context, Uri uri) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        showShortToast(context, context.strings.unableToOpenLink);
      }
    } catch (_) {
      if (context.mounted) {
        showShortToast(context, context.strings.unableToOpenLink);
      }
    }
  }

  Future<void> _checkForUpdates(BuildContext context) async {
    final shouldUpdate = await updateService.shouldUpdate();
    final latestVersion = updateService.getLatestVersionInfo();
    if (!context.mounted) return;
    if (latestVersion == null) {
      showShortToast(context, context.strings.unableToCheckForUpdatesRightNow);
      return;
    }
    if (!shouldUpdate) {
      showShortToast(context, context.strings.youAreOnTheLatestVersion);
      return;
    }
    await showAppUpdateSheet(context, latestVersionInfo: latestVersion);
  }
}
