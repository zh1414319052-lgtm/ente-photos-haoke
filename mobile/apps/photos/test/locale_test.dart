import 'package:ente_strings/ente_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photos/locale.dart';

void main() {
  setUp(() {
    autoDetectedLocale = null;
    appLocaleOverride.value = null;
  });

  test("memory lane translations retain the styled now placeholder", () {
    for (final locale in appSupportedLocales) {
      final strings = lookupStringsLocalizations(locale);
      final caption = strings.memoryLaneCaptionNow(
        name: "Ashil",
        now: "\uFFFC",
      );
      expect(caption.split("\uFFFC"), hasLength(2), reason: "$locale");
      expect(caption, contains("Ashil"), reason: "$locale");
      expect(strings.memoryLaneNow, isNotEmpty, reason: "$locale");
    }
  });

  test('maps all Chinese primary language variants to Simplified Chinese', () {
    const variants = <Locale>[
      Locale('zh'),
      Locale('zh', 'CN'),
      Locale('zh', 'SG'),
      Locale('zh', 'MY'),
      Locale('zh', 'TW'),
      Locale('zh', 'HK'),
      Locale('zh', 'MO'),
      Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hans',
        countryCode: 'TW',
      ),
      Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hant',
        countryCode: 'HK',
      ),
    ];
    for (final locale in variants) {
      expect(_resolveList([locale]), simplifiedChineseLocale, reason: '$locale');
    }
  });

  test('maps English and all non-Chinese primary languages to English', () {
    expect(_resolveList(const [Locale('en')]), englishLocale);
    expect(_resolveList(const [Locale('en', 'US')]), englishLocale);
    expect(_resolveList(const [Locale('en', 'GB')]), englishLocale);
    expect(_resolveList(const [Locale('ja', 'JP')]), englishLocale);
    expect(_resolveList(const [Locale('ko', 'KR')]), englishLocale);
    expect(_resolveList(const [Locale('fr', 'FR')]), englishLocale);
    expect(_resolveList(const [Locale('pt', 'BR')]), englishLocale);
    expect(_resolveList(const []), englishLocale);
  });

  test('inspects only the first preferred system locale', () {
    expect(
      _resolveList(const [Locale('en', 'US'), Locale('zh', 'CN')]),
      englishLocale,
    );
    expect(
      _resolveList(const [Locale('ja', 'JP'), Locale('zh', 'TW')]),
      englishLocale,
    );
    expect(
      _resolveList(const [Locale('zh', 'TW'), Locale('en', 'US')]),
      simplifiedChineseLocale,
    );
    // Switching from zh to non-zh must not keep a stale autoDetectedLocale.
    expect(_resolveList(const [Locale('zh', 'CN')]), simplifiedChineseLocale);
    expect(
      _resolveList(const [Locale('de', 'DE'), Locale('zh', 'CN')]),
      englishLocale,
    );
    expect(autoDetectedLocale, englishLocale);
  });

  test('normalizes language tag case and separators', () {
    expect(resolvePrimaryLocaleTag('ZH-Hant-HK'), simplifiedChineseLocale);
    expect(resolvePrimaryLocaleTag('zh_tw'), simplifiedChineseLocale);
    expect(resolvePrimaryLocaleTag('EN-us'), englishLocale);
    expect(resolvePrimaryLocaleTag('ja-JP'), englishLocale);
    expect(resolvePrimaryLocaleTag(''), englishLocale);
    expect(resolvePrimaryLocaleTag(null), englishLocale);
  });

  test('resolves localized app display names', () {
    expect(localizedAppName(const Locale('zh', 'CN')), '恩特照片');
    expect(localizedAppName(const Locale('zh', 'TW')), '恩特照片');
    expect(localizedAppName(const Locale('en')), 'Ente Photos');
    expect(localizedAppName(const Locale('ja', 'JP')), 'Ente Photos');
    expect(localizedAppName(null), 'Ente Photos');
  });

  testWidgets('loads Simplified Chinese strings for zh-TW system primary', (
    tester,
  ) async {
    late Locale resolvedLocale;
    late String value;

    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: appSupportedLocales,
        localeListResolutionCallback: (locales, supported) =>
            localResolutionCallBack(const [Locale('zh', 'TW')], supported),
        localizationsDelegates: StringsLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) {
            resolvedLocale = Localizations.localeOf(context);
            value = context.strings.ok;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(resolvedLocale, simplifiedChineseLocale);
    expect(value, lookupStringsLocalizations(simplifiedChineseLocale).ok);
  });
}

Locale _resolveList(List<Locale> locales) =>
    localResolutionCallBack(locales, appSupportedLocales);
