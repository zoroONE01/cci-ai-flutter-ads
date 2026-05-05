import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: CTA
/// Figma: CTA.json (116x44, cornerRadius=10)
/// Variants: Màu Sắc (Pink/Orange) × Trạng Thái (On/Off)
/// Pink On: #f21e78, Orange On: #ff810a, Off: #b7b7b7
enum CtaColor { pink, orange }
enum CtaState { on, off }

class Cta extends StatelessWidget {
  final CtaColor color;
  final CtaState state;
  final VoidCallback? onTap;

  const Cta({
    super.key,
    this.color = CtaColor.pink,
    this.state = CtaState.on,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = state == CtaState.on;
    final Color backgroundColor;
    final String text;

    switch (color) {
      case CtaColor.pink:
        backgroundColor = isEnabled ? AppColors.primary : AppColors.grey300;
        text = 'Mua ngay';
      case CtaColor.orange:
        backgroundColor = isEnabled ? AppColors.ctaOrange : AppColors.grey300;
        text = 'Thêm vào giỏ';
    }

    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Container(
        width: AppSpacing.buttonWidthMd,
        height: AppSpacing.buttonHeightMd,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            color: AppColors.white,
            fontSize: AppTypography.fontSize16,
            fontWeight: AppTypography.medium,
          ),
        ),
      ),
    );
  }
}
