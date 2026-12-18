import "dart:ui" show PlatformDispatcher;

import "package:flutter/widgets.dart";
import "package:intl/intl.dart";
import "package:shared_preferences/shared_preferences.dart";

const Locale simplifiedChineseLocale = Locale('zh', 'CN');
const Locale englishLocale = Locale('en');

const List<Locale> appSupportedLocales = <Locale>[
  englishLocale,
  simplifiedChineseLocale,
];

const String _savedLocaleKey = 'locale';

final ValueNotifier<Locale?> appLocaleOverride = ValueNotifier<Locale?>(null);

Locale? autoDetectedLocale;

String? _primaryLanguageSubtag(String? rawTag) {
  if (rawTag == null) {
    return null;
  }
  final normalized = rawTag.trim().replaceAll('-', '_').toLowerCase();
  if (normalized.isEmpty) {
    return null;
  }
  final subtag = normalized.split('_').first;
  return subtag.isEmpty ? null : subtag;
}

/// Maps a single locale tag using only its language subtag:
/// `zh*` (any region/script, including Traditional Chinese) -> `zh_CN`,
/// `en*` -> `en`, anything else or empty -> `en`.
Locale resolvePrimaryLocaleTag(String? rawTag) {
  final lang = _primaryLanguageSubtag(rawTag);
  if (lang == 'zh') {
    return simplifiedChineseLocale;
  }
  return englishLocale;
}

/// Maps a single [Locale] strictly by its primary language subtag.
Locale resolvePrimaryLocale(Locale? locale) {
  if (locale == null) {
    return englishLocale;
  }
  return resolvePrimaryLocaleTag(locale.languageCode);
}

/// Resolves the app locale using ONLY the first entry of the system's
/// preferred language list. Subsequent candidate locales are never scanned.
Locale resolvePrimarySystemLocale([Iterable<Locale>? deviceLocales]) {
  final locales = deviceLocales ?? PlatformDispatcher.instance.locales;
  final iterator = locales.iterator;
  if (!iterator.moveNext()) {
    return englishLocale;
  }
  return resolvePrimaryLocale(iterator.current);
}

void syncIntlLocale(Locale locale) {
  final canonical = resolvePrimaryLocale(locale);
  Intl.defaultLocale = canonical == simplifiedChineseLocale ? 'zh_CN' : 'en';
}

String localizedAppName(Locale? locale) {
  return resolvePrimaryLocale(locale) == simplifiedChineseLocale
      ? '恩特照片'
      : 'Ente Photos';
}

String localizedNotificationChannelName(Locale? locale) {
  return localizedAppName(locale);
}

String localizedNotificationChannelDescription(Locale? locale) {
  return resolvePrimaryLocale(locale) == simplifiedChineseLocale
      ? '恩特照片提醒'
      : 'Ente Photos alerts';
}

String localizedBackgroundDebugChannelName(Locale? locale) {
  return resolvePrimaryLocale(locale) == simplifiedChineseLocale
      ? '后台调试'
      : 'Background debug';
}

Locale localResolutionCallBack(
  List<Locale>? deviceLocales,
  Iterable<Locale> supportedLocales,
) {
  final resolved = resolvePrimarySystemLocale(deviceLocales);
  autoDetectedLocale = resolved;
  if (appLocaleOverride.value == null) {
    syncIntlLocale(resolved);
  }
  return resolved;
}

Locale? _parseSavedLocale(String? savedValue) {
  final lang = _primaryLanguageSubtag(savedValue);
  if (lang == 'zh') {
    return simplifiedChineseLocale;
  }
  if (lang == 'en') {
    return englishLocale;
  }
  return null;
}

Future<Locale> getFormatLocale() async {
  return resolvePrimaryLocale(await getLocale());
}

Future<Locale?> getLocale({bool noFallback = false}) async {
  final String? savedValue = (await SharedPreferences.getInstance()).getString(
    _savedLocaleKey,
  );
  final savedLocale = _parseSavedLocale(savedValue);
  if (savedLocale != null) {
    appLocaleOverride.value = savedLocale;
    syncIntlLocale(savedLocale);
    return savedLocale;
  }
  appLocaleOverride.value = null;
  if (noFallback) {
    return null;
  }
  final resolved = resolvePrimarySystemLocale();
  autoDetectedLocale = resolved;
  syncIntlLocale(resolved);
  return resolved;
}

Future<bool> hasSavedLocale() async {
  final String? savedValue = (await SharedPreferences.getInstance()).getString(
    _savedLocaleKey,
  );
  return _parseSavedLocale(savedValue) != null;
}

Future<void> setLocale(Locale locale) async {
  final normalized = resolvePrimaryLocale(locale);
  final String encoded = normalized == simplifiedChineseLocale ? 'zh_CN' : 'en';
  await (await SharedPreferences.getInstance()).setString(
    _savedLocaleKey,
    encoded,
  );
  appLocaleOverride.value = normalized;
  syncIntlLocale(normalized);
}

Future<void> clearSavedLocale() async {
  await (await SharedPreferences.getInstance()).remove(_savedLocaleKey);
  appLocaleOverride.value = null;
  final resolved = resolvePrimarySystemLocale();
  autoDetectedLocale = resolved;
  syncIntlLocale(resolved);
}
