import "dart:io";

import "package:adaptive_theme/adaptive_theme.dart";
import "package:ente_components/ente_components.dart";
import "package:ente_components/hugeicons.dart";
import "package:ente_pure_utils/ente_pure_utils.dart";
import "package:ente_strings/ente_strings.dart";
import "package:ente_ui/components/settings/theme_selector.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:photos/app.dart";
import "package:photos/locale.dart";
import "package:photos/ui/settings/app_icon_selection_screen.dart";
import "package:photos/ui/settings/gallery_settings_screen.dart";

class AppearanceSettingsPage extends StatefulWidget {
  const AppearanceSettingsPage({super.key});

  @override
  State<AppearanceSettingsPage> createState() => _AppearanceSettingsPageState();
}

class _AppearanceSettingsPageState extends State<AppearanceSettingsPage> {
  AdaptiveThemeMode? _currentThemeMode;

  @override
  void initState() {
    super.initState();
    AdaptiveTheme.getThemeMode().then((value) {
      _currentThemeMode = value ?? AdaptiveThemeMode.system;
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.strings;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SettingsPageScaffold(
      title: l10n.appearance,
      children: [
        if (Platform.isAndroid || kDebugMode) ...[
          SettingsItem(
            title: l10n.theme,
            icon: isDarkMode
                ? HugeIcons.strokeRoundedMoon02
                : HugeIcons.strokeRoundedSun03,
            onTap: () async => _showThemePicker(context),
          ),
          const SizedBox(height: 8),
        ],
        SettingsItem(
          title: context.strings.appIcon,
          icon: HugeIcons.strokeRoundedImage02,
          onTap: () async {
            await routeToPage(context, const AppIconSelectionScreen());
          },
        ),
        const SizedBox(height: 8),
        SettingsItem(
          title: l10n.language,
          icon: HugeIcons.strokeRoundedTranslation,
          onTap: () async => _onLanguageTap(context),
        ),
        const SizedBox(height: 8),
        SettingsItem(
          title: l10n.gallery,
          icon: HugeIcons.strokeRoundedImage01,
          onTap: () async {
            await routeToPage(
              context,
              const GallerySettingsScreen(fromGalleryLayoutSettingsCTA: false),
            );
          },
        ),
      ],
    );
  }

  Future<void> _showThemePicker(BuildContext context) async {
    await showBottomSheetComponent<void>(
      context: context,
      builder: (context) => _ThemePickerSheet(
        currentThemeMode: _currentThemeMode,
        onThemeChanged: (themeMode) {
          AdaptiveTheme.of(context).setThemeMode(themeMode);
          setState(() {
            _currentThemeMode = themeMode;
          });
        },
      ),
    );
  }

  Future<void> _onLanguageTap(BuildContext context) async {
    final savedLocale = await getLocale(noFallback: true);
    if (!context.mounted) return;
    await routeToPage(
      context,
      _PhotosLanguageSelectorPage(
        initialSavedLocale: savedLocale,
        onSelected: (selected) async {
          if (selected == null) {
            await clearSavedLocale();
          } else {
            await setLocale(selected);
          }
          if (!context.mounted) return;
          EnteApp.setLocale(context, selected);
        },
      ),
    );
  }
}

class _PhotosLanguageSelectorPage extends StatefulWidget {
  const _PhotosLanguageSelectorPage({
    required this.initialSavedLocale,
    required this.onSelected,
  });

  final Locale? initialSavedLocale;
  final Future<void> Function(Locale? locale) onSelected;

  @override
  State<_PhotosLanguageSelectorPage> createState() =>
      _PhotosLanguageSelectorPageState();
}

class _PhotosLanguageSelectorPageState
    extends State<_PhotosLanguageSelectorPage> {
  Locale? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialSavedLocale;
  }

  Future<void> _choose(Locale? locale) async {
    setState(() => _selected = locale);
    await widget.onSelected(locale);
  }

  Widget _buildOption({
    required Key key,
    required String title,
    required bool selected,
    required Future<void> Function() onTap,
  }) {
    return Semantics(
      key: key,
      selected: selected,
      child: MenuComponent(
        title: title,
        trailing: selected
            ? Icon(Icons.check, color: context.componentColors.primary)
            : null,
        showOnlyLoadingState: true,
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.strings;
    return SettingsPageScaffold(
      title: l10n.selectLanguage,
      children: [
        Semantics(
          identifier: 'language_selector_list',
          child: MenuGroupComponent(
            showDividers: true,
            dividerPadding: const EdgeInsets.only(left: Spacing.lg),
            items: [
              _buildOption(
                key: const ValueKey('system'),
                title: l10n.followSystemLanguage,
                selected: _selected == null,
                onTap: () => _choose(null),
              ),
              _buildOption(
                key: const ValueKey('zh_CN'),
                title: getLocaleDisplayName(simplifiedChineseLocale),
                selected: _selected == simplifiedChineseLocale,
                onTap: () => _choose(simplifiedChineseLocale),
              ),
              _buildOption(
                key: const ValueKey('en'),
                title: getLocaleDisplayName(englishLocale),
                selected: _selected == englishLocale,
                onTap: () => _choose(englishLocale),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _ThemePickerSheet extends StatelessWidget {
  const _ThemePickerSheet({
    required this.currentThemeMode,
    required this.onThemeChanged,
  });

  final AdaptiveThemeMode? currentThemeMode;
  final ValueChanged<AdaptiveThemeMode> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    return BottomSheetComponent(
      title: context.strings.theme,
      showCloseButton: false,
      content: ThemeSelector(
        currentMode: currentThemeMode,
        systemMode: AdaptiveThemeMode.system,
        lightMode: AdaptiveThemeMode.light,
        darkMode: AdaptiveThemeMode.dark,
        onChanged: (themeMode) => _selectTheme(context, themeMode),
      ),
    );
  }

  void _selectTheme(BuildContext context, AdaptiveThemeMode themeMode) {
    onThemeChanged(themeMode);
    Navigator.pop(context);
  }
}
