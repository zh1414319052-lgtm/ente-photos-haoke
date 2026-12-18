import 'package:ente_components/theme/colors.dart'
    show ColorTokens, ComponentApp;
import 'package:ente_components/theme/text_styles.dart' as component;
import 'package:ente_components/theme/theme.dart'
    show ComponentColorTokens, ComponentTheme;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:photos/theme/colors.dart';
import 'package:photos/theme/ente_theme.dart';

final lightThemeData = ThemeData(
  fontFamily: 'Inter',
  brightness: Brightness.light,
  popupMenuTheme: PopupMenuThemeData(
    color: ColorTokens.light.fillLight.withValues(alpha: 0.98),
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: BorderSide(color: ColorTokens.light.strokeDark),
    ),
  ),
  hintColor: textFaintLight,
  primaryColor: const Color(0xFFB85B20),
  primaryColorLight: textMutedLight,
  iconTheme: const IconThemeData(color: textBaseLight),
  primaryIconTheme: const IconThemeData(
    color: Color(0xFFB85B20),
    opacity: 1.0,
    size: 50.0,
  ),
  colorScheme: const ColorScheme.light(
    primary: Color(0xFFB85B20),
    onPrimary: Color(0xFFFBF9F5),
    secondary: Color(0xFF6B6257),
    onSecondary: Color(0xFFFBF9F5),
    surface: backgroundColorLight,
    onSurface: textBaseLight,
    onSurfaceVariant: textMutedLight,
    surfaceContainerLowest: Color(0xFFFBF9F5),
    surfaceContainerLow: Color(0xFFF5F1EA),
    surfaceContainer: Color(0xFFECE6DC),
    surfaceContainerHigh: Color(0xFFE3DCD0),
    surfaceContainerHighest: Color(0xFFD7CEC0),
    outline: Color(0xFFC9BFAE),
    outlineVariant: Color(0xFFDDD5C7),
    surfaceTint: Colors.transparent,
    error: Color(0xFFC94444),
  ),
  outlinedButtonTheme: buildOutlinedButtonThemeData(
    bgDisabled: textFaintLight,
    bgEnabled: textBaseLight,
    fgDisabled: backgroundElevatedLight,
    fgEnabled: backgroundElevatedLight,
  ),
  elevatedButtonTheme: buildElevatedButtonThemeData(
    onPrimary: backgroundElevatedLight,
    primary: const Color(0xFFB85B20),
  ),
  switchTheme: getSwitchThemeData(const Color(0xFFB85B20)),
  scaffoldBackgroundColor: backgroundColorLight,
  dividerTheme: const DividerThemeData(
    color: Color(0xFFDDD5C7),
    thickness: 1,
    space: 1,
  ),
  appBarTheme: const AppBarTheme().copyWith(
    backgroundColor: backgroundElevatedLight,
    foregroundColor: textBaseLight,
    surfaceTintColor: Colors.transparent,
    iconTheme: const IconThemeData(color: textBaseLight),
    elevation: 0,
    scrolledUnderElevation: 0,
    systemOverlayStyle: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: backgroundColorLight,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    ),
  ),
  textTheme: _buildTextTheme(textBaseLight),
  primaryTextTheme: const TextTheme().copyWith(
    bodyMedium: const TextStyle(color: Color(0xFFB85B20)),
    bodyLarge: const TextStyle(color: Color(0xFFB85B20)),
  ),
  cardColor: backgroundElevatedLight,
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: backgroundElevatedLight,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      side: BorderSide(color: Color(0xFFC9BFAE)),
    ),
  ),
  tabBarTheme: const TabBarThemeData(
    labelColor: textBaseLight,
    unselectedLabelColor: textMutedLight,
    indicatorColor: Color(0xFFB85B20),
    dividerColor: Color(0xFFDDD5C7),
  ),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: const Color(0xFF231F1B),
    contentTextStyle: const TextStyle(color: Color(0xFFF4EFE6), fontSize: 13.5),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
      side: const BorderSide(color: Color(0xFF38312A)),
    ),
    behavior: SnackBarBehavior.floating,
  ),
  dialogTheme: const DialogThemeData(
    backgroundColor: backgroundElevatedLight,
    surfaceTintColor: Colors.transparent,
    titleTextStyle: TextStyle(
      color: textBaseLight,
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
    contentTextStyle: TextStyle(
      fontFamily: 'Inter-Medium',
      color: textBaseLight,
      fontSize: 15,
      fontWeight: FontWeight.w400,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
      side: BorderSide(color: Color(0xFFC9BFAE)),
    ),
  ),
  inputDecorationTheme: const InputDecorationTheme().copyWith(
    focusedBorder: const UnderlineInputBorder(
      borderSide: BorderSide(color: Color(0xFFB85B20)),
    ),
  ),
  checkboxTheme: CheckboxThemeData(
    side: const BorderSide(color: textMutedLight, width: 1.8),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
    fillColor: WidgetStateProperty.resolveWith((states) {
      return states.contains(WidgetState.selected)
          ? const Color(0xFFB85B20)
          : backgroundElevatedLight;
    }),
    checkColor: WidgetStateProperty.resolveWith((states) {
      return states.contains(WidgetState.selected)
          ? backgroundElevatedLight
          : textBaseLight;
    }),
  ),
  extensions: [
    ComponentColorTokens(
      ComponentTheme.colorsForApp(
        ComponentApp.photos,
        brightness: Brightness.light,
      ),
    ),
  ],
);

final darkThemeData = ThemeData(
  fontFamily: 'Inter',
  brightness: Brightness.dark,
  popupMenuTheme: PopupMenuThemeData(
    color: const Color(0xFA231F1B),
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: const BorderSide(color: Color(0xFF4A4138)),
    ),
  ),
  primaryColor: const Color(0xFFD97736),
  primaryColorLight: textMutedDark,
  iconTheme: const IconThemeData(color: textBaseDark),
  primaryIconTheme: const IconThemeData(
    color: Color(0xFFD97736),
    opacity: 1.0,
    size: 50.0,
  ),
  hintColor: textFaintDark,
  colorScheme: const ColorScheme.dark(
    primary: Color(0xFFD97736),
    onPrimary: Color(0xFF171411),
    secondary: Color(0xFF9C9286),
    onSecondary: Color(0xFF171411),
    surface: backgroundColorDark,
    onSurface: textBaseDark,
    onSurfaceVariant: textMutedDark,
    surfaceContainerLowest: Color(0xFF120F0D),
    surfaceContainerLow: Color(0xFF171411),
    surfaceContainer: Color(0xFF201C18),
    surfaceContainerHigh: Color(0xFF231F1B),
    surfaceContainerHighest: Color(0xFF2C2722),
    outline: Color(0xFF38312A),
    outlineVariant: Color(0xFF302A24),
    surfaceTint: Colors.transparent,
    error: Color(0xFFE05252),
  ),
  buttonTheme: const ButtonThemeData().copyWith(
    buttonColor: const Color(0xFFD97736),
  ),
  textTheme: _buildTextTheme(textBaseDark),
  switchTheme: getSwitchThemeData(const Color(0xFFD97736)),
  outlinedButtonTheme: buildOutlinedButtonThemeData(
    bgDisabled: textFaintDark,
    bgEnabled: backgroundElevatedDark,
    fgDisabled: textMutedDark,
    fgEnabled: textBaseDark,
  ),
  elevatedButtonTheme: buildElevatedButtonThemeData(
    onPrimary: const Color(0xFF171411),
    primary: const Color(0xFFD97736),
    elevation: 0,
  ),
  scaffoldBackgroundColor: backgroundColorDark,
  dividerTheme: const DividerThemeData(
    color: Color(0xFF302A24),
    thickness: 1,
    space: 1,
  ),
  appBarTheme: const AppBarTheme().copyWith(
    backgroundColor: const Color(0xFF1B1713),
    foregroundColor: textBaseDark,
    surfaceTintColor: Colors.transparent,
    iconTheme: const IconThemeData(color: textBaseDark),
    elevation: 0,
    scrolledUnderElevation: 0,
    systemOverlayStyle: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: backgroundColorDark,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarContrastEnforced: false,
    ),
  ),
  cardColor: const Color(0xFF201C18),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: backgroundElevatedDark,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      side: BorderSide(color: Color(0xFF4A4138)),
    ),
  ),
  tabBarTheme: const TabBarThemeData(
    labelColor: textBaseDark,
    unselectedLabelColor: textMutedDark,
    indicatorColor: Color(0xFFD97736),
    dividerColor: Color(0xFF302A24),
  ),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: const Color(0xFA231F1B),
    contentTextStyle: const TextStyle(color: textBaseDark, fontSize: 13.5),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
      side: const BorderSide(color: Color(0xFF4A4138)),
    ),
    behavior: SnackBarBehavior.floating,
  ),
  dialogTheme: const DialogThemeData(
    backgroundColor: Color(0xFA231F1B),
    surfaceTintColor: Colors.transparent,
    titleTextStyle: TextStyle(
      color: textBaseDark,
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
    contentTextStyle: TextStyle(
      fontFamily: 'Inter-Medium',
      color: textBaseDark,
      fontSize: 15,
      fontWeight: FontWeight.w400,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
      side: BorderSide(color: Color(0xFF4A4138)),
    ),
  ),
  inputDecorationTheme: const InputDecorationTheme().copyWith(
    focusedBorder: const UnderlineInputBorder(
      borderSide: BorderSide(color: Color(0xFFD97736)),
    ),
  ),
  checkboxTheme: CheckboxThemeData(
    side: const BorderSide(color: textMutedDark, width: 1.8),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
    fillColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return const Color(0xFFD97736);
      }
      return const Color(0xFF171411);
    }),
    checkColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return const Color(0xFF171411);
      }
      return textMutedDark;
    }),
  ),
  extensions: [
    ComponentColorTokens(
      ComponentTheme.colorsForApp(
        ComponentApp.photos,
        brightness: Brightness.dark,
      ),
    ),
  ],
);

TextTheme _buildTextTheme(Color textColor) {
  return const TextTheme().copyWith(
    headlineMedium: TextStyle(
      color: textColor,
      fontSize: 32,
      fontWeight: FontWeight.w600,
      fontFamily: 'Inter',
    ),
    headlineSmall: TextStyle(
      color: textColor,
      fontSize: 24,
      fontWeight: FontWeight.w600,
      fontFamily: 'Inter',
    ),
    titleLarge: component.TextStyles.h2.copyWith(color: textColor),
    titleMedium: component.TextStyles.large.copyWith(color: textColor),
    titleSmall: component.TextStyles.body.copyWith(color: textColor),
    bodyLarge: component.TextStyles.large.copyWith(color: textColor),
    bodyMedium: component.TextStyles.body.copyWith(color: textColor),
    bodySmall: component.TextStyles.body.copyWith(
      color: textColor.withValues(alpha: 0.6),
    ),
    labelSmall: component.TextStyles.bodyLink.copyWith(color: textColor),
  );
}

extension CustomColorScheme on ColorScheme {
  Color get videoPlayerPrimaryColor => brightness == Brightness.light
      ? const Color(0xFFB85B20)
      : const Color(0xFFD97736);

  Color get videoPlayerBorderColor => brightness == Brightness.light
      ? const Color(0xFF6B6257)
      : const Color(0xFFF4EFE6);

  Color get imageEditorPrimaryColor => const Color(0xFFD97736);

  Color get editorBackgroundColor => brightness == Brightness.light
      ? const Color(0xFFF5F1EA)
      : const Color(0xFF171411);

  Color get defaultBackgroundColor => brightness == Brightness.light
      ? backgroundColorLight
      : backgroundColorDark;

  Color get inverseBackgroundColor => brightness != Brightness.light
      ? backgroundColorLight
      : backgroundColorDark;

  Color get defaultTextColor =>
      brightness == Brightness.light ? textBaseLight : textBaseDark;

  Color get inverseTextColor =>
      brightness != Brightness.light ? textBaseLight : textBaseDark;

  Color get boxSelectColor => brightness == Brightness.light
      ? const Color(0xFFB85B20)
      : const Color(0xFF2B2017);

  Color get boxUnSelectColor => brightness == Brightness.light
      ? const Color(0xFFECE6DC)
      : const Color.fromRGBO(23, 20, 17, 0.5);

  Color get greenAlternative => const Color(0xFFD97736);

  Color get dynamicFABBackgroundColor => brightness == Brightness.light
      ? const Color(0xFF1E1A16)
      : const Color(0xFF231F1B);

  Color get dynamicFABTextColor => const Color(0xFFF4EFE6);

  // todo: use brightness == Brightness.light for changing color for dark/light theme
  ButtonStyle? get optionalActionButtonStyle => buildElevatedButtonThemeData(
    onPrimary: const Color(0xFF6B6257),
    primary: const Color(0xFFECE6DC),
    elevation: 0,
  ).style;

  Color get recoveryKeyBoxColor => brightness == Brightness.light
      ? const Color(0xFFF5E7DC)
      : const Color(0xFF2B2017);

  Color get frostyBlurBackdropFilterColor => brightness == Brightness.light
      ? const Color.fromRGBO(251, 249, 245, 0.85)
      : const Color.fromRGBO(35, 31, 27, 0.88);

  Color get iconColor => brightness == Brightness.light
      ? textBaseLight
      : textBaseDark;

  Color get bgColorForQuestions => brightness == Brightness.light
      ? backgroundElevatedLight
      : backgroundElevatedDark;

  Color get greenText => brightness == Brightness.light
      ? const Color(0xFFB85B20)
      : const Color(0xFFD97736);

  Color get cupertinoPickerTopColor => brightness == Brightness.light
      ? const Color.fromARGB(255, 238, 238, 238)
      : const Color.fromRGBO(255, 255, 255, 1).withValues(alpha: 0.1);

  Color get stepProgressUnselectedColor => brightness == Brightness.light
      ? const Color.fromRGBO(196, 196, 196, 0.6)
      : const Color.fromRGBO(255, 255, 255, 0.7);

  Color get galleryThumbBackgroundColor => brightness == Brightness.light
      ? const Color.fromRGBO(240, 240, 240, 1)
      : const Color.fromRGBO(20, 20, 20, 1);

  Color get galleryThumbDrawColor => brightness == Brightness.light
      ? const Color.fromRGBO(0, 0, 0, 1).withValues(alpha: 0.8)
      : const Color.fromRGBO(255, 255, 255, 1).withValues(alpha: 0.5);

  Color get backupEnabledBgColor => brightness == Brightness.light
      ? const Color.fromRGBO(230, 230, 230, 0.95)
      : const Color.fromRGBO(10, 40, 40, 0.3);

  Color get dotsIndicatorActiveColor => brightness == Brightness.light
      ? const Color.fromRGBO(0, 0, 0, 1).withValues(alpha: 0.5)
      : const Color.fromRGBO(255, 255, 255, 1).withValues(alpha: 0.5);

  Color get dotsIndicatorInactiveColor => brightness == Brightness.light
      ? const Color.fromRGBO(0, 0, 0, 1).withValues(alpha: 0.12)
      : const Color.fromRGBO(255, 255, 255, 1).withValues(alpha: 0.12);

  Color get toastTextColor => brightness == Brightness.light
      ? const Color(0xFFF4EFE6)
      : const Color(0xFFF4EFE6);

  Color get toastBackgroundColor => brightness == Brightness.light
      ? const Color.fromRGBO(35, 31, 27, 0.96)
      : const Color.fromRGBO(35, 31, 27, 0.96);

  Color get subTextColor => brightness == Brightness.light
      ? const Color.fromRGBO(180, 180, 180, 1)
      : const Color.fromRGBO(100, 100, 100, 1);

  Color get searchResultsColor => brightness == Brightness.light
      ? const Color.fromRGBO(245, 245, 245, 1.0)
      : const Color.fromRGBO(30, 30, 30, 1.0);

  Color get searchResultsCountTextColor => brightness == Brightness.light
      ? const Color.fromRGBO(80, 80, 80, 1)
      : const Color.fromRGBO(150, 150, 150, 1);

  Color get searchResultsBackgroundColor => brightness == Brightness.light
      ? Colors.black.withValues(alpha: 0.32)
      : Colors.black.withValues(alpha: 0.64);

  EnteTheme get enteTheme =>
      brightness == Brightness.light ? lightTheme : darkTheme;

  EnteTheme get inverseEnteTheme =>
      brightness == Brightness.light ? darkTheme : lightTheme;
}

OutlinedButtonThemeData buildOutlinedButtonThemeData({
  required Color bgDisabled,
  required Color bgEnabled,
  required Color fgDisabled,
  required Color fgEnabled,
}) {
  return OutlinedButtonThemeData(
    style:
        OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          alignment: Alignment.center,
          padding: const EdgeInsets.fromLTRB(50, 16, 50, 16),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter-SemiBold',
            fontSize: 18,
          ),
        ).copyWith(
          backgroundColor: WidgetStateProperty.resolveWith<Color>((
            Set<WidgetState> states,
          ) {
            if (states.contains(WidgetState.disabled)) {
              return bgDisabled;
            }
            return bgEnabled;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color>((
            Set<WidgetState> states,
          ) {
            if (states.contains(WidgetState.disabled)) {
              return fgDisabled;
            }
            return fgEnabled;
          }),
          alignment: Alignment.center,
        ),
  );
}

ElevatedButtonThemeData buildElevatedButtonThemeData({
  required Color onPrimary,
  required Color primary,
  double elevation = 2,
}) {
  return ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      foregroundColor: onPrimary,
      backgroundColor: primary,
      elevation: elevation,
      alignment: Alignment.center,
      textStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        fontFamily: 'Inter-SemiBold',
        fontSize: 18,
      ),
      padding: const EdgeInsets.symmetric(vertical: 18),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
    ),
  );
}

SwitchThemeData getSwitchThemeData(Color activeColor) {
  return SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith<Color?>((
      Set<WidgetState> states,
    ) {
      if (states.contains(WidgetState.disabled)) {
        return null;
      }
      if (states.contains(WidgetState.selected)) {
        return const Color(0xFFF4EFE6);
      }
      return const Color(0xFF9C9286);
    }),
    trackColor: WidgetStateProperty.resolveWith<Color?>((
      Set<WidgetState> states,
    ) {
      if (states.contains(WidgetState.disabled)) {
        return null;
      }
      if (states.contains(WidgetState.selected)) {
        return activeColor;
      }
      return const Color(0xFF2C2722);
    }),
    trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((
      Set<WidgetState> states,
    ) {
      if (states.contains(WidgetState.selected)) {
        return activeColor;
      }
      return const Color(0xFF4A4138);
    }),
  );
}
