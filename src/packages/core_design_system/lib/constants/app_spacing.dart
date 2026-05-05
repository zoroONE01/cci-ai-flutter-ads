/// App spacing and sizing constants - Sourced from tokens.json
/// Source: design-system/tokens/tokens.json
class AppSpacing {
  AppSpacing._();

  // ============================================================
  // SPACING TOKENS (from tokens.json)
  // ============================================================
  static const double space4xs = 1;
  static const double space3xs = 2;
  static const double space2xs = 4;
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double space4xl = 48;
  static const double space5xl = 64;

  // ============================================================
  // LEGACY ALIASES (for backwards compatibility)
  // ============================================================
  static const double xxxs = space3xs;
  static const double xxs = space2xs;
  static const double spacing1 = space2xs;
  static const double spacing2 = sm;
  static const double spacing3 = md;
  static const double spacing4 = lg;
  static const double spacing5 = xl;
  static const double spacing6 = xxl;
  static const double spacing8 = xxxl;
  static const double spacing10 = 40.0;
  static const double spacing12 = space4xl;
  static const double spacing16 = space5xl;
  static const double spacing20 = 80.0;
  static const double spacing24 = 96.0;
  static const double spacing0 = 0.0;

  // ============================================================
  // BORDER RADIUS TOKENS (from tokens.json)
  // ============================================================
  static const double radiusNone = 0;
  static const double radiusXs = 2;
  static const double radiusSm = 4;
  static const double radiusMd = 8;
  static const double radiusLg = 12;
  static const double radiusXl = 16;
  static const double radius2xl = 24;
  static const double radiusPill = 50;
  static const double radiusFull = 100;

  // ============================================================
  // LEGACY RADIUS ALIASES (for backwards compatibility)
  // ============================================================
  static const double borderRadiusNone = radiusNone;
  static const double borderRadiusSm = radiusSm;
  static const double borderRadiusMd = radiusMd;
  static const double borderRadiusLg = radiusLg;
  static const double borderRadiusXl = radiusXl;
  static const double borderRadius2xl = radius2xl;
  static const double borderRadiusFull = radiusFull;
  static const double radiusRound = radiusPill; // alias for pill-shaped corners

  // ============================================================
  // ICON SIZES
  // ============================================================
  static const double iconXs = 16;
  static const double iconSm = 20;
  static const double iconMd = 24;
  static const double iconLg = 32;
  static const double iconXl = 48;

  // ============================================================
  // BUTTON SIZES
  // ============================================================
  static const double buttonHeightSm = 32;
  static const double buttonHeightMd = 44;
  static const double buttonHeightLg = 56;
  static const double buttonWidthMd = 116;
  static const double buttonWidthLg = 128;

  // ============================================================
  // AVATAR SIZES
  // ============================================================
  static const double avatarXs = 24;
  static const double avatarSm = 32;
  static const double avatarMd = 48;
  static const double avatarLg = 64;
  static const double avatarXl = 96;

  // ============================================================
  // COMPONENT-SPECIFIC SIZES
  // ============================================================
  static const double tangKemWidth335 = 335;
  static const double tangKemWidth355 = 355;
  static const double tangKemHeight = 105;
  static const double tangKemImageSize = 94;
  static const double comboWidth = 375;
  static const double comboHeight = 52;
  static const double comboCheckboxSize = 20;
  static const double comboBorderWidth = 1;
  static const double comboBadgePaddingH = 5;
  static const double xemThemPaddingH = 18;
  static const double separatedLineWidthCart = 318;
  static const double separatedLineWidthCheckout = 355;
  static const double separatedLineThickness = 1;
  static const double dashHeight = 4;
  static const double logoCcWidth = 128;
  static const double logoCcHeight = 44.93;
}
