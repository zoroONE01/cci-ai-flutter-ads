import 'package:flutter/material.dart';
import '../../constants/constants.dart';

/// Badge style variants based on Figma design
/// Source: design-system/components/atoms/badges/danh-cho-vip.json
enum AppBadgeStyle {
  /// Solid fill with white text
  solid,

  /// Outlined with colored border
  outlined,

  /// Gradient background (e.g., orange gradient for "Chỉ Online")
  gradient,
}

/// Badge size variants
enum AppBadgeSize {
  small,
  medium,
  large,
}

/// VIP Badge variant options
/// Based on Figma componentProperty "Property 1"
enum AppBadgeVariant {
  /// "Quà VIP" - Purple badge with gift text
  quaVip,

  /// "Deal VIP" - Purple badge with deal text
  dealVip,

  /// "Ưu đãi VIP" - Purple badge with offer text
  uuDaiVip,

  /// "VIP" - Simple purple badge
  vip,

  /// "Chỉ Online" - Orange gradient badge
  chiOnline,

  /// Custom text badge
  custom,
}

/// Badge widget conforming to design system governance
///
/// Based on Figma design "Dành cho VIP" component:
/// - Corner radius: 30px (pill shape)
/// - Height: 16px (small), 20px (medium), 24px (large)
/// - Font: Helvetica Neue Medium 12px
/// - Variants: Quà VIP, Deal VIP, Ưu đãi VIP, VIP, Chỉ Online
///
/// All colors use AppColors constants - no arbitrary color injection.
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    this.label = '',
    this.variant = AppBadgeVariant.custom,
    this.style = AppBadgeStyle.solid,
    this.size = AppBadgeSize.medium,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.gradient,
    this.icon,
  });

  /// Badge label text
  final String label;

  /// Predefined variant (auto-selects colors based on Figma design)
  final AppBadgeVariant variant;

  /// Badge style
  final AppBadgeStyle style;

  /// Badge size
  final AppBadgeSize size;

  /// Custom background color (overrides variant default)
  final Color? backgroundColor;

  /// Custom text color (overrides variant default)
  final Color? textColor;

  /// Border color for outlined style
  final Color? borderColor;

  /// Custom gradient (for gradient style)
  final Gradient? gradient;

  /// Optional icon prefix
  final IconData? icon;

  // ============================================================
  // VARIANT-BASED COLORS (from Figma)
  // ============================================================

  Color get _defaultBackgroundColor {
    if (backgroundColor != null) return backgroundColor!;

    switch (variant) {
      case AppBadgeVariant.quaVip:
      case AppBadgeVariant.dealVip:
      case AppBadgeVariant.uuDaiVip:
      case AppBadgeVariant.vip:
        return AppColors.secondary; // #9747ff - Purple
      case AppBadgeVariant.chiOnline:
        return AppColors.warning; // Orange gradient
      case AppBadgeVariant.custom:
        return AppColors.grey900; // #202020
    }
  }

  Color get _defaultTextColor {
    if (textColor != null) return textColor!;

    switch (variant) {
      case AppBadgeVariant.quaVip:
      case AppBadgeVariant.dealVip:
      case AppBadgeVariant.uuDaiVip:
      case AppBadgeVariant.vip:
      case AppBadgeVariant.chiOnline:
        return AppColors.white;
      case AppBadgeVariant.custom:
        return AppColors.white;
    }
  }

  // ============================================================
  // SIZE-BASED STYLES (from Figma)
  // ============================================================

  double get _height {
    switch (size) {
      case AppBadgeSize.small:
        return 16.0;
      case AppBadgeSize.medium:
        return 20.0;
      case AppBadgeSize.large:
        return 24.0;
    }
  }

  double get _fontSize {
    switch (size) {
      case AppBadgeSize.small:
        return 10.0;
      case AppBadgeSize.medium:
        return 12.0;
      case AppBadgeSize.large:
        return 14.0;
    }
  }

  EdgeInsets get _padding {
    switch (size) {
      case AppBadgeSize.small:
        return const EdgeInsets.symmetric(horizontal: 6, vertical: 2);
      case AppBadgeSize.medium:
        return const EdgeInsets.symmetric(horizontal: 8, vertical: 2);
      case AppBadgeSize.large:
        return const EdgeInsets.symmetric(horizontal: 10, vertical: 3);
    }
  }

  double get _borderRadius {
    // Figma design uses 30px radius (pill shape) for VIP badges
    return 30.0;
  }

  // ============================================================
  // HELPER: Get auto-label from variant
  // ============================================================

  String get _variantLabel {
    switch (variant) {
      case AppBadgeVariant.quaVip:
        return 'QUÀ VIP';
      case AppBadgeVariant.dealVip:
        return 'DEAL VIP';
      case AppBadgeVariant.uuDaiVip:
        return 'ƯU ĐÃI VIP';
      case AppBadgeVariant.vip:
        return 'VIP';
      case AppBadgeVariant.chiOnline:
        return 'CHỈ ONLINE';
      case AppBadgeVariant.custom:
        return label;
    }
  }

  // ============================================================
  // BUILD METHODS
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final displayLabel = variant == AppBadgeVariant.custom ? label : _variantLabel;

    // Build decoration based on style
    BoxDecoration? decoration;

    switch (style) {
      case AppBadgeStyle.solid:
        decoration = BoxDecoration(
          color: _defaultBackgroundColor,
          borderRadius: BorderRadius.circular(_borderRadius),
        );
        break;

      case AppBadgeStyle.outlined:
        decoration = BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(_borderRadius),
          border: Border.all(
            color: borderColor ?? _defaultBackgroundColor,
            width: 1,
          ),
        );
        break;

      case AppBadgeStyle.gradient:
        // Default orange gradient for "Chỉ Online" variant
        decoration = BoxDecoration(
          gradient: gradient ?? _defaultGradient,
          borderRadius: BorderRadius.circular(_borderRadius),
        );
        break;
    }

    return Semantics(
      label: displayLabel,
      child: Container(
        height: _height,
        padding: _padding,
        decoration: decoration,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: _fontSize,
                color: _defaultTextColor,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              displayLabel,
              style: TextStyle(
                fontSize: _fontSize,
                fontWeight: FontWeight.w500,
                color: style == AppBadgeStyle.outlined
                    ? (textColor ?? _defaultBackgroundColor)
                    : _defaultTextColor,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Default orange gradient from Figma
  /// Position 0: #ff7a00 (100%)
  /// Position 0.505: #ff4d00 (100%)
  Gradient get _defaultGradient {
    return const LinearGradient(
      colors: [
        Color(0xFFff7a00),
        Color(0xFFff4d00),
      ],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    );
  }
}

// ============================================================
// CONVENIENCE CONSTRUCTORS FOR COMMON VARIANTS
// ============================================================

/// VIP Badge - Purple background
class AppVipBadge extends StatelessWidget {
  const AppVipBadge({
    super.key,
    this.size = AppBadgeSize.medium,
  });

  final AppBadgeSize size;

  @override
  Widget build(BuildContext context) {
    return AppBadge(
      variant: AppBadgeVariant.vip,
      size: size,
    );
  }
}

/// Quà VIP Badge - Purple with "QUÀ VIP" text
class AppQuaVipBadge extends StatelessWidget {
  const AppQuaVipBadge({
    super.key,
    this.size = AppBadgeSize.medium,
  });

  final AppBadgeSize size;

  @override
  Widget build(BuildContext context) {
    return AppBadge(
      variant: AppBadgeVariant.quaVip,
      size: size,
    );
  }
}

/// Deal VIP Badge - Purple with "DEAL VIP" text
class AppDealVipBadge extends StatelessWidget {
  const AppDealVipBadge({
    super.key,
    this.size = AppBadgeSize.medium,
  });

  final AppBadgeSize size;

  @override
  Widget build(BuildContext context) {
    return AppBadge(
      variant: AppBadgeVariant.dealVip,
      size: size,
    );
  }
}

/// Ưu đãi VIP Badge - Purple with "ƯU ĐÃI VIP" text
class AppUuDaiVipBadge extends StatelessWidget {
  const AppUuDaiVipBadge({
    super.key,
    this.size = AppBadgeSize.medium,
  });

  final AppBadgeSize size;

  @override
  Widget build(BuildContext context) {
    return AppBadge(
      variant: AppBadgeVariant.uuDaiVip,
      size: size,
    );
  }
}

/// Chỉ Online Badge - Orange gradient
class AppChiOnlineBadge extends StatelessWidget {
  const AppChiOnlineBadge({
    super.key,
    this.size = AppBadgeSize.medium,
  });

  final AppBadgeSize size;

  @override
  Widget build(BuildContext context) {
    return AppBadge(
      variant: AppBadgeVariant.chiOnline,
      size: size,
    );
  }
}

/// Primary Badge - Uses brand primary color
class AppPrimaryBadge extends StatelessWidget {
  const AppPrimaryBadge({
    super.key,
    required this.label,
    this.size = AppBadgeSize.medium,
  });

  final String label;
  final AppBadgeSize size;

  @override
  Widget build(BuildContext context) {
    return AppBadge(
      label: label,
      variant: AppBadgeVariant.custom,
      backgroundColor: AppColors.primary,
      textColor: AppColors.white,
      size: size,
    );
  }
}

/// Secondary Badge - Uses brand secondary color
class AppSecondaryBadge extends StatelessWidget {
  const AppSecondaryBadge({
    super.key,
    required this.label,
    this.size = AppBadgeSize.medium,
  });

  final String label;
  final AppBadgeSize size;

  @override
  Widget build(BuildContext context) {
    return AppBadge(
      label: label,
      variant: AppBadgeVariant.custom,
      backgroundColor: AppColors.secondary,
      textColor: AppColors.white,
      size: size,
    );
  }
}
