import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Quantity badge (e.g., cart count)
/// Figma: Quantity.json (5 variants: smallHug, badge24x16, mediumH, singleDigit, square)
/// Default: pill-shaped, AppColors.warning (#ff6400), white text
enum QuantityVariant {
  smallHug,   // 19x12 hug - smallest pill, font 11
  badge24x16, // 24x16 with border - medium pill, font 14
  mediumH,    // H 14 - medium height pill, font 12
  singleDigit,// 1 chữ số - single digit, square-ish, font 12
  square,     // 16x16 - square badge, font 13
}

/// Quantity badge widget displaying numeric values in pill/square shapes
class Quantity extends StatelessWidget {
  final int value;
  final QuantityVariant variant;
  final VoidCallback? onTap;

  const Quantity({
    super.key,
    required this.value,
    this.variant = QuantityVariant.smallHug,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final displayText = value > 99 ? '99+' : value.toString();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: _backgroundColor,
          borderRadius: BorderRadius.circular(_cornerRadius),
          border: variant == QuantityVariant.badge24x16
              ? Border.all(color: AppColors.white, width: 0.5)
              : null,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: _horizontalPadding,
          vertical: _verticalPadding,
        ),
        child: Center(
          child: Text(
            displayText,
            style: TextStyle(
              color: AppColors.white,
              fontSize: _fontSize,
              fontWeight: _fontWeight,
            ),
          ),
        ),
      ),
    );
  }

  Color get _backgroundColor {
    switch (variant) {
      case QuantityVariant.smallHug:
      case QuantityVariant.badge24x16:
        return AppColors.warning; // #ff6400
      case QuantityVariant.mediumH:
      case QuantityVariant.singleDigit:
      case QuantityVariant.square:
        return AppColors.warningDeep; // #ff8a00
    }
  }

  double get _cornerRadius {
    switch (variant) {
      case QuantityVariant.smallHug:
      case QuantityVariant.badge24x16:
      case QuantityVariant.mediumH:
        return AppSpacing.radiusRound; // pill shape
      case QuantityVariant.singleDigit:
      case QuantityVariant.square:
        return AppSpacing.radiusLg;
    }
  }

  double get _horizontalPadding {
    switch (variant) {
      case QuantityVariant.smallHug:
        return 3;
      case QuantityVariant.badge24x16:
        return 4;
      case QuantityVariant.mediumH:
        return 6;
      case QuantityVariant.singleDigit:
      case QuantityVariant.square:
        return 0;
    }
  }

  double get _verticalPadding {
    switch (variant) {
      case QuantityVariant.smallHug:
        return 0.5;
      case QuantityVariant.badge24x16:
        return 1;
      case QuantityVariant.mediumH:
      case QuantityVariant.singleDigit:
      case QuantityVariant.square:
        return 1;
    }
  }

  double get _fontSize {
    switch (variant) {
      case QuantityVariant.smallHug:
        return 11; // ~fontSizeXs(12) close
      case QuantityVariant.badge24x16:
        return AppTypography.fontSizeSm; // 14
      case QuantityVariant.mediumH:
      case QuantityVariant.singleDigit:
        return AppTypography.fontSizeXs; // 12
      case QuantityVariant.square:
        return AppTypography.fontSizeSm - 1; // 13
    }
  }

  FontWeight get _fontWeight {
    switch (variant) {
      case QuantityVariant.smallHug:
      case QuantityVariant.mediumH:
      case QuantityVariant.singleDigit:
      case QuantityVariant.square:
        return AppTypography.medium;
      case QuantityVariant.badge24x16:
        return AppTypography.regular;
    }
  }
}