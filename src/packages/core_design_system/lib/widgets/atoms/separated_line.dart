import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Separated Line
/// Figma: Separated Line.json (cart/checkOut variants, stroke=#f2f2f2)
enum SeparatedLineVariant { cart, checkOut }

class SeparatedLine extends StatelessWidget {
  final SeparatedLineVariant variant;
  final Color? color;
  final double? thickness;
  final VoidCallback? onTap;

  const SeparatedLine({
    super.key,
    this.variant = SeparatedLineVariant.cart,
    this.color,
    this.thickness,
    this.onTap,
  });

  double get _width {
    switch (variant) {
      case SeparatedLineVariant.cart: return AppSpacing.separatedLineWidthCart;
      case SeparatedLineVariant.checkOut: return AppSpacing.separatedLineWidthCheckout;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: _width,
        height: thickness ?? AppSpacing.separatedLineThickness,
        color: color ?? AppColors.grey100,
      ),
    );
  }
}
