import 'dart:ui';

import 'package:flutter/material.dart';

class EnteColorScheme {
  final Color backgroundColour;
  final Color backgroundElevated;
  final Color backgroundElevated2;

  final Color backdropBase;
  final Color backdropMuted;
  final Color backdropFaint;

  final Color textBase;
  final Color textMuted;
  final Color textFaint;
  final Color blurTextBase;

  final Color fillBase;
  final Color fillBasePressed;
  final Color fillStrong;
  final Color fillMuted;
  final Color fillFaint;
  final Color fillFaintPressed;
  final Color fillBaseGrey;

  final Color strokeBase;
  final Color strokeMuted;
  final Color strokeFaint;
  final Color strokeFainter;
  final Color blurStrokeBase;
  final Color blurStrokeFaint;
  final Color blurStrokePressed;

  final Color primary700;
  final Color primary500;
  final Color primary400;
  final Color primary300;

  final Color warning700;
  final Color warning500;
  final Color warning400;
  final Color warning800;
  final Color caution500;

  final Color golden700;
  final Color golden500;

  final Color tabIcon;

  final Color menuItemIconStroke;

  final Color fill;
  final Color fillDark;
  final Color fillDarker;
  final Color fillDarkest;
  final Color fillReverse;

  final Color content;
  final Color contentDark;
  final Color contentDarker;
  final Color contentLight;
  final Color contentLighter;
  final Color contentLightest;
  final Color contentReverse;

  final Color strokeSolid;
  final Color strokeDark;

  final Color greenBase;
  final Color greenDark;
  final Color greenDarker;
  final Color greenLight;
  final Color greenStroke;

  final Color redBase;
  final Color redDark;
  final Color redDarker;
  final Color redLight;

  const EnteColorScheme(
    this.backgroundColour,
    this.backgroundElevated,
    this.backgroundElevated2,
    this.backdropBase,
    this.backdropMuted,
    this.backdropFaint,
    this.textBase,
    this.textMuted,
    this.textFaint,
    this.blurTextBase,
    this.fillBase,
    this.fillBasePressed,
    this.fillStrong,
    this.fillMuted,
    this.fillFaint,
    this.fillFaintPressed,
    this.fillBaseGrey,
    this.strokeBase,
    this.strokeMuted,
    this.strokeFaint,
    this.strokeFainter,
    this.blurStrokeBase,
    this.blurStrokeFaint,
    this.blurStrokePressed,
    this.tabIcon,
    this.menuItemIconStroke,
    this.fill,
    this.fillDark,
    this.fillDarker,
    this.fillDarkest,
    this.fillReverse,
    this.content,
    this.contentDark,
    this.contentDarker,
    this.contentLight,
    this.contentLighter,
    this.contentLightest,
    this.contentReverse,
    this.strokeSolid,
    this.strokeDark,
    this.greenBase,
    this.greenDark,
    this.greenDarker,
    this.greenLight,
    this.greenStroke,
    this.redBase,
    this.redDark,
    this.redDarker,
    this.redLight, {
    this.primary700 = _primary700,
    this.primary500 = _primary500,
    this.primary400 = _primary400,
    this.primary300 = _primary300,
    this.warning800 = _warning800,
    this.warning700 = _warning700,
    this.warning500 = _warning500,
    this.warning400 = _warning400,
    this.caution500 = _caution500,
    this.golden700 = _golden700,
    this.golden500 = _golden500,
  });
}

const EnteColorScheme lightScheme = EnteColorScheme(
  backgroundColorLight,
  backgroundElevatedLight,
  backgroundElevated2Light,
  backdropBaseLight,
  backdropMutedLight,
  backdropFaintLight,
  textBaseLight,
  textMutedLight,
  textFaintLight,
  blurTextBaseLight,
  fillBaseLight,
  fillBasePressedLight,
  fillStrongLight,
  fillMutedLight,
  fillFaintLight,
  fillFaintPressedLight,
  fillBaseGreyLight,
  strokeBaseLight,
  strokeMutedLight,
  strokeFaintLight,
  strokeFainterLight,
  blurStrokeBaseLight,
  blurStrokeFaintLight,
  blurStrokePressedLight,
  tabIconLight,
  menuItemIconStrokeLight,
  fillLight,
  fillDarkLight,
  fillDarkerLight,
  fillDarkestLight,
  fillReverseLight,
  contentLight,
  contentDarkLight,
  contentDarkerLight,
  contentLightLight,
  contentLighterLight,
  contentLightestLight,
  contentReverseLight,
  strokeLight,
  strokeDarkLight,
  green,
  greenDark,
  greenDarker,
  greenLightLight,
  greenStrokeLight,
  red,
  redDark,
  redDarker,
  redLightLight,
);

const EnteColorScheme darkScheme = EnteColorScheme(
  backgroundColorDark,
  backgroundElevatedDark,
  backgroundElevated2Dark,
  backdropBaseDark,
  backdropMutedDark,
  backdropFaintDark,
  textBaseDark,
  textMutedDark,
  textFaintDark,
  blurTextBaseDark,
  fillBaseDark,
  fillBasePressedDark,
  fillStrongDark,
  fillMutedDark,
  fillFaintDark,
  fillFaintPressedDark,
  fillBaseGreyDark,
  strokeBaseDark,
  strokeMutedDark,
  strokeFaintDark,
  strokeFainterDark,
  blurStrokeBaseDark,
  blurStrokeFaintDark,
  blurStrokePressedDark,
  tabIconDark,
  menuItemIconStrokeDark,
  fillDark,
  fillDarkDark,
  fillDarkerDark,
  fillDarkestDark,
  fillReverseDark,
  contentDark,
  contentDarkDark,
  contentDarkerDark,
  contentLightDark,
  contentLighterDark,
  contentLightestDark,
  contentReverseDark,
  strokeDark,
  strokeDarkDark,
  green,
  greenDark,
  greenDarker,
  greenLightDark,
  greenStrokeDark,
  red,
  redDark,
  redDarker,
  redLightDark,
);

const Color backgroundColorLight = Color(0xFFF5F1EA);
const Color backgroundColorDark = Color(0xFF171411);

const Color backgroundElevatedLight = Color(0xFFFBF9F5);
const Color backgroundElevated2Light = Color(0xFFECE6DC);

const Color backgroundElevatedDark = Color(0xFF231F1B);
const Color backgroundElevated2Dark = Color(0xFF2C2722);

const Color backdropBaseLight = Color.fromRGBO(245, 241, 234, 0.94);
const Color backdropMutedLight = Color.fromRGBO(245, 241, 234, 0.78);
const Color backdropFaintLight = Color.fromRGBO(245, 241, 234, 0.30);

const Color backdropBaseDark = Color.fromRGBO(9, 7, 6, 0.88);
const Color backdropMutedDark = Color.fromRGBO(9, 7, 6, 0.66);
const Color backdropFaintDark = Color.fromRGBO(9, 7, 6, 0.24);

const Color textBaseLight = Color(0xFF1E1A16);
const Color textMutedLight = Color(0xFF6B6257);
const Color textFaintLight = Color(0xFF857A6D);
const Color blurTextBaseLight = Color.fromRGBO(30, 26, 22, 0.75);

const Color textBaseDark = Color(0xFFF4EFE6);
const Color textMutedDark = Color(0xFF9C9286);
const Color textFaintDark = Color(0xFF6F665C);
const Color blurTextBaseDark = Color.fromRGBO(244, 239, 230, 0.95);

const Color fillBaseLight = Color.fromRGBO(0, 0, 0, 1);
const Color fillBasePressedLight = Color.fromRGBO(0, 0, 0, 0.87);
const Color fillStrongLight = Color.fromRGBO(0, 0, 0, 0.24);
const Color fillMutedLight = Color.fromRGBO(0, 0, 0, 0.12);
const Color fillFaintLight = Color.fromRGBO(0, 0, 0, 0.04);
const Color fillFaintPressedLight = Color.fromRGBO(0, 0, 0, 0.08);
const Color fillBaseGreyLight = Color.fromRGBO(242, 242, 242, 1);

const Color fillBaseDark = Color.fromRGBO(255, 255, 255, 1);
const Color fillBasePressedDark = Color.fromRGBO(255, 255, 255, 0.9);
const Color fillStrongDark = Color.fromRGBO(255, 255, 255, 0.32);
const Color fillMutedDark = Color.fromRGBO(255, 255, 255, 0.16);
const Color fillFaintDark = Color.fromRGBO(255, 255, 255, 0.12);
const Color fillFaintPressedDark = Color.fromRGBO(255, 255, 255, 0.06);
const Color fillBaseGreyDark = Color.fromRGBO(66, 66, 66, 1);

const Color strokeBaseLight = Color.fromRGBO(0, 0, 0, 1);
const Color strokeMutedLight = Color.fromRGBO(0, 0, 0, 0.24);
const Color strokeFaintLight = Color.fromRGBO(0, 0, 0, 0.12);
const Color strokeFainterLight = Color.fromRGBO(0, 0, 0, 0.06);
const Color blurStrokeBaseLight = Color.fromRGBO(0, 0, 0, 0.65);
const Color blurStrokeFaintLight = Color.fromRGBO(0, 0, 0, 0.08);
const Color blurStrokePressedLight = Color.fromRGBO(0, 0, 0, 0.50);

const Color strokeBaseDark = Color.fromRGBO(255, 255, 255, 1);
const Color strokeMutedDark = Color.fromRGBO(255, 255, 255, 0.24);
const Color strokeFaintDark = Color.fromRGBO(255, 255, 255, 0.16);
const Color strokeFainterDark = Color.fromRGBO(255, 255, 255, 0.08);
const Color blurStrokeBaseDark = Color.fromRGBO(255, 255, 255, 0.90);
const Color blurStrokeFaintDark = Color.fromRGBO(255, 255, 255, 0.06);
const Color blurStrokePressedDark = Color.fromRGBO(255, 255, 255, 0.50);

const Color tabIconLight = Color.fromRGBO(0, 0, 0, 0.85);
const Color tabIconDark = Color.fromRGBO(255, 255, 255, 0.80);

const Color menuItemIconStrokeLight = Color(0xFF979797);
const Color menuItemIconStrokeDark = Color.fromRGBO(255, 255, 255, 1);

const Color fixedStrokeMutedWhite = Color.fromRGBO(255, 255, 255, 0.50);
const Color strokeSolidMutedLight = Color.fromRGBO(147, 147, 147, 1);
const Color strokeSolidFaintLight = Color.fromRGBO(221, 221, 221, 1);

// Keep light for scanability.
const Color qrBoxColor = Color.fromRGBO(245, 245, 247, 1);

const Color _primary700 = Color(0xFFB85E24);
const Color _primary500 = Color(0xFFD97736);
const Color _primary400 = Color(0xFFE38B4D);
const Color _primary300 = Color(0xFFF0A463);

const Color _warning700 = Color(0xFFC94444);
const Color _warning500 = Color(0xFFE05252);
const Color warning500 = Color(0xFFE05252);
const Color _warning400 = Color(0xFFEA6B6B);
const Color _warning800 = Color(0xFFB03434);

const Color _caution500 = Color(0xFFE5A93B);

const Color _golden700 = Color(0xFFD97736);
const Color _golden500 = Color(0xFFF0A463);

const Color green = Color(0xFFD97736);
const Color greenLightLight = Color(0xFFF5E7DC);
const Color greenLightDark = Color(0xFF2B2017);
const Color greenDark = Color(0xFFB85E24);
const Color greenDarker = Color(0xFF8F4618);
const Color greenStrokeLight = Color(0xFFE5C4AC);
const Color greenStrokeDark = Color(0xFF5E3B22);

const Color red = Color(0xFFE05252);
const Color redLightLight = Color(0xFFF8E6E4);
const Color redLightDark = Color(0xFF2C1D1B);
const Color redDark = Color(0xFFC94444);
const Color redDarker = Color(0xFFA83434);

const Color fillLight = Color(0xFFFBF9F5);
const Color fillDark = Color(0xFF231F1B);

const Color fillDarkLight = Color(0xFFECE6DC);
const Color fillDarkDark = Color(0xFF120F0D);

const Color fillDarkerLight = Color(0xFFE3DCD0);
const Color fillDarkerDark = Color(0xFF1C1815);

const Color fillDarkestLight = Color(0xFFD7CEC0);
const Color fillDarkestDark = Color(0xFF2C2722);

const Color fillReverseLight = Color(0xFF1E1A16);
const Color fillReverseDark = Color(0xFFF4EFE6);

const Color contentLight = Color(0xFF1E1A16);
const Color contentDark = Color(0xFFF4EFE6);

const Color contentDarkLight = Color(0xFF2B251F);
const Color contentDarkDark = Color(0xFFE9E2D7);

const Color contentDarkerLight = Color(0xFF38312A);
const Color contentDarkerDark = Color(0xFFDDD5C7);

const Color contentLightLight = Color(0xFF6B6257);
const Color contentLightDark = Color(0xFF9C9286);

const Color contentLighterLight = Color(0xFF857A6D);
const Color contentLighterDark = Color(0xFF857B70);

const Color contentLightestLight = Color(0xFFC2B8A6);
const Color contentLightestDark = Color(0xFF120F0D);

const Color contentReverseLight = Color(0xFFFBF9F5);
const Color contentReverseDark = Color(0xFF171411);

const Color strokeLight = Color(0xFFDDD5C7);
const Color strokeDark = Color(0xFF302A24);

const Color strokeDarkLight = Color(0xFFC9BFAE);
const Color strokeDarkDark = Color(0xFF38312A);
