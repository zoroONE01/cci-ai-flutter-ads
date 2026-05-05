import 'package:flutter/material.dart';

/// App color palette - Sourced from tokens.json
/// Source: design-system/tokens/tokens.json
class AppColors {
  AppColors._();

  // ============================================================
  // BRAND COLORS
  // ============================================================
  static const Color primary = Color(0xFFF21E78);
  static const Color secondary = Color(0xFF9747FF);
  static const Color ctaOrange = Color(0xFFFF810A);
  static const Color accentPink = Color(0xFFFF379B);
  static const Color secondaryWarm = Color(0xFFF26922);
  static const Color primaryBlue = Color(0xFF0079C0);
  static const Color warning = Color(0xFFFFE500);
  static const Color brandWarm = Color(0xFFFF6400);
  static const Color brandTintedPink = Color(0xFFFFE9FD);
  static const Color brandTintedCyan = Color(0xFFD1F4FF);
  static const Color brandDarkPink = Color(0xFFAE0258);
  static const Color brandRose = Color(0xFFFF50C8);
  static const Color brandTeal = Color(0xFF00A59B);
  static const Color brandSky = Color(0xFF10AAFF);

  // ============================================================
  // TEXT COLORS (Light Mode)
  // ============================================================
  static const Color textPrimary = Color(0xFF202020);
  static const Color textSecondary = Color(0xFF404040);
  static const Color textTertiary = Color(0xFF636363);
  static const Color textMuted = Color(0xFF67686C);
  static const Color textPlaceholder = Color(0xFF9C9C9C);
  static const Color textDisabled = Color(0xFFB6B6B6);
  static const Color textDark = Color(0xFF231F20);
  static const Color textDarkSecondary = Color(0xFF464646);
  static const Color textDarkMuted = Color(0xFF616264);
  static const Color textDarkTertiary = Color(0xFF626366);
  static const Color textInverse = Color(0xFF000000);

  // ============================================================
  // SURFACE COLORS
  // ============================================================
  static const Color surfaceDefault = Color(0xFFF5F7FD);
  static const Color surfaceSubtle = Color(0xFFF8F8F8);
  static const Color surfaceRaised = Color(0xFFF2F2F2);
  static const Color surfaceInverse = Color(0xFFFFFFFF);

  // ============================================================
  // GRADIENT COLORS
  // ============================================================
  static const Color gradientStart = Color(0xFF004B88);
  static const Color gradientMid = Color(0xFF3763AE);
  static const Color gradientMid2 = Color(0xFF2E5795);
  static const Color gradientEnd = Color(0xFF1E417C);

  // ============================================================
  // BORDER COLORS
  // ============================================================
  static const Color borderDefault = Color(0xFFD9D9D9);
  static const Color borderLight = Color(0xFFE1E1E1);
  static const Color borderMedium = Color(0xFFCCCCCC);

  // ============================================================
  // FEEDBACK COLORS - ERROR
  // ============================================================
  static const Color feedbackError = Color(0xFFEE0033);
  static const Color feedbackErrorAlt = Color(0xFFFA0101);
  static const Color feedbackErrorDeep = Color(0xFFDC0049);
  static const Color feedbackErrorOrange = Color(0xFFFF5624);

  // ============================================================
  // FEEDBACK COLORS - SUCCESS
  // ============================================================
  static const Color feedbackSuccess = Color(0xFF63D08C);
  static const Color feedbackSuccessDeep = Color(0xFF008C44);

  // ============================================================
  // FEEDBACK COLORS - WARNING
  // ============================================================
  static const Color feedbackWarning = Color(0xFFBB8D0B);
  static const Color feedbackWarningOrange = Color(0xFFFF7800);
  static const Color feedbackWarningLight = Color(0xFFFF9E40);

  // ============================================================
  // FEEDBACK COLORS - INFO
  // ============================================================
  static const Color feedbackInfo = Color(0xFF25A8E0);
  static const Color feedbackInfoDark = Color(0xFF0A70B8);
  static const Color feedbackInfoNavy = Color(0xFF06519F);
  static const Color feedbackInfoLight = Color(0xFF5BB0FF);
  static const Color feedbackInfoSky = Color(0xFF009BFF);

  // ============================================================
  // LEGACY / ALIAS TOKENS (widely used in codebase)
  // ============================================================
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color surface = Color(0xFFF5F7FD); // alias for surfaceDefault
  static const Color background = Color(0xFFF5F7FD);
  static const Color backgroundSubtle = Color(0xFFF8F8F8);
  static const Color backgroundDark = Color(0xFF202020);
  static const Color surfaceDark = Color(0xFF2C2C2C);
  static const Color error = Color(0xFFEE0033); // alias for feedbackError
  static const Color success = Color(0xFF63D08C); // alias for feedbackSuccess
  static const Color info = Color(0xFF25A8E0); // alias for feedbackInfo
  static const Color warningDeep = Color(0xFFBB8D0B); // alias for feedbackWarning
  static const Color accent = Color(0xFFFF379B); // alias for accentPink
  static const Color ctaBlue = Color(0xFF0079C0); // alias for primaryBlue
  static const Color ctaPink = Color(0xFFF21E78); // alias for primary
  static const Color primaryLight = Color(0xFFFF80C0); // lighter tint of primary
  static const Color primaryDark = Color(0xFFD4005E); // darker tint of primary
  static const Color secondaryDark = Color(0xFF6B2FCC); // darker tint of secondary

  // Text dark mode
  static const Color textPrimaryDark = Color(0xFFFAFAFA);
  static const Color textSecondaryDark = Color(0xFFE0E0E0);

  // ============================================================
  // GREY SCALE (Material Design — utility/placeholder colors)
  // ============================================================
  static const Color grey50 = Color(0xFFFAFAFA);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey200 = Color(0xFFEEEEEE);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color grey400 = Color(0xFFBDBDBD);
  static const Color grey500 = Color(0xFF9E9E9E);
  static const Color grey600 = Color(0xFF757575);
  static const Color grey700 = Color(0xFF616161);
  static const Color grey800 = Color(0xFF424242);
  static const Color grey900 = Color(0xFF212121);

  // ============================================================
  // BADGE / MEDAL COLORS
  // ============================================================
  static const Color goldMedal = Color(0xFFFFD700);
  static const Color silverMedal = Color(0xFFC0C0C0);
  static const Color bronzeMedal = Color(0xFFCD7F32);
  static const Color badgeHotPink = Color(0xFFFF379B);
  static const Color badgeHotPinkDeep = Color(0xFFAE0258);
  static const Color badgeOrange = Color(0xFFFF810A);
  static const Color badgeYellow = Color(0xFFFFD700);
  static const Color badgeGold = Color(0xFFFFD700);
  static const Color badgeBlue = Color(0xFF10AAFF);
  static const Color badgeTeal = Color(0xFF00A59B);
  static const Color badgeLightGreen = Color(0xFF63D08C);
  static const Color badgePurple = Color(0xFF9747FF);
  static const Color badgeLightPurple = Color(0xFFE9B8FF);
}
