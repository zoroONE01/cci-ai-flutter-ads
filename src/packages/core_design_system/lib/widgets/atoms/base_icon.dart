import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: base-icon
/// Figma: base-icon (72x59 pill shape with gradient)
/// - Gradient: #ff43d6 → #ff1ab2 (linear)
/// - Triangle accent: AppColors.primary at top
/// - Corner radius: 50 (pill shape)
/// - Drop shadow: offset(0,1), blur 2, color #edb6e1b2 at 70%
class BaseIcon extends StatelessWidget {
  final Color? color;
  final double? width;
  final double? height;
  final VoidCallback? onTap;

  const BaseIcon({
    super.key,
    this.color,
    this.width,
    this.height,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width ?? 72,
        height: height ?? 59,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primaryLight,
              AppColors.primary,
            ],
          ),
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 1),
              blurRadius: 2,
              spreadRadius: 0,
              color: AppColors.primaryLight.withValues(alpha: 0.7),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 8,
              child: Transform.rotate(
                angle: 3.14159,
                child: Container(
                  width: 24,
                  height: 15,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm * 0.2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}