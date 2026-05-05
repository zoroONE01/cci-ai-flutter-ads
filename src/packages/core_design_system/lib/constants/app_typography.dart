import 'package:flutter/material.dart';

/// App typography constants
class AppTypography {
  const AppTypography._();

  // Font families - matching design tokens (SF Pro)
  static const String fontFamily = 'SF Pro Display';
  static const String fontFamilySecondary = 'SF Pro Text';
  static const String fontFamilyMono = 'SF Mono';

  // Font weights
  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  // Font sizes
  static const double fontSize10 = 10.0;
  static const double fontSize11 = 11.0;
  static const double fontSize12 = 12.0;
  static const double fontSize13 = 13.0;
  static const double fontSize14 = 14.0;
  static const double fontSize16 = 16.0;
  static const double fontSize18 = 18.0;
  static const double fontSize20 = 20.0;
  static const double fontSize22 = 22.0;
  static const double fontSize24 = 24.0;
  static const double fontSize28 = 28.0;
  static const double fontSize32 = 32.0;
  static const double fontSize36 = 36.0;
  static const double fontSize48 = 48.0;

  // Font size aliases matching design tokens
  static const double fontSizeXs = 12.0;   // design: xs=12px
  static const double fontSizeSm = 14.0;   // design: sm=14px
  static const double fontSizeBase = 16.0; // design: base=16px
  static const double fontSizeLg = 18.0;   // design: lg=18px
  static const double fontSizeXl = 20.0;   // design: xl=20px
  static const double fontSize2xl = 24.0;  // design: 2xl=24px
  static const double fontSize3xl = 30.0;  // design: 3xl=30px
  static const double fontSize4xl = 36.0;  // design: 4xl=36px
  static const double fontSize5xl = 48.0;  // design: 5xl=48px

  // Line heights
  static const double lineHeight1 = 1.0;
  static const double lineHeight1_2 = 1.2;
  static const double lineHeight1_5 = 1.5;
  static const double lineHeight2 = 2.0;

  // Line height aliases matching design tokens
  static const double lineHeightTight = 1.25;   // design: tight=1.25
  static const double lineHeightNormal = 1.5;   // design: normal=1.5
  static const double lineHeightRelaxed = 1.75; // design: relaxed=1.75

  // Letter spacing
  static const double letterSpacingTight = -0.02; // design: tight=-0.02em
  static const double letterSpacingNormal = 0.0;
  static const double letterSpacingWide = 0.5;
}
