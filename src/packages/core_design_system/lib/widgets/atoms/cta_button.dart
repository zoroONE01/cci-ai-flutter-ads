import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: CTA Button
/// Figma: CTA Button (168x148, cornerRadius=30, variants: On/Off)
/// States: On (primary=#f21e78), Off (grey=#b7b7b7)
/// Uses design tokens: AppColors.primary, AppSpacing.radiusXl(24)=~30
class CtaButton extends StatelessWidget {
  final bool isOn;
  final VoidCallback? onTap;

  const CtaButton({
    super.key,
    this.isOn = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppSpacing.buttonWidthLg,
        height: AppSpacing.buttonHeightMd,
        decoration: BoxDecoration(
          color: isOn ? AppColors.primary : AppColors.grey300,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        alignment: Alignment.center,
        child: Text(
          'Mua hàng',
          style: TextStyle(
            color: AppColors.white,
            fontSize: AppTypography.fontSize16,
            fontWeight: AppTypography.bold,
          ),
        ),
      ),
    );
  }
}
