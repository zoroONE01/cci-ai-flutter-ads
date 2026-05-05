import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: tittle (Title badge)
class Tittle extends StatelessWidget {
  final Color? color;
  final double? size;
  final VoidCallback? onTap;

  const Tittle({
    super.key,
    this.color,
    this.size,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size ?? AppSpacing.iconMd,
        height: size ?? AppSpacing.iconMd,
        decoration: BoxDecoration(
          color: color ?? AppColors.primary,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
        ),
        child: Icon(Icons.circle, size: AppSpacing.iconSm - 4, color: AppColors.white),
      ),
    );
  }
}
