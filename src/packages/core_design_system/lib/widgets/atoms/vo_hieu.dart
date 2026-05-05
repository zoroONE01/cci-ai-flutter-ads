import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Vô Hiệu (Disabled)
/// Figma: Vô Hiệu (on/off variants)
/// A badge indicating disabled/void state
/// - on: Light red background (AppColors.errorLight) with "Vô hiệu" text
/// - off: Gray background (AppColors.grey400) with "Đã vô hiệu" text
class VoHieu extends StatelessWidget {
  final bool isOn;
  final VoidCallback? onTap;

  const VoHieu({
    super.key,
    this.isOn = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.spacing2,
          vertical: AppSpacing.xxs,
        ),
        decoration: BoxDecoration(
          color: isOn ? AppColors.error.withValues(alpha: 0.1) : AppColors.grey400,
          borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.close,
              size: AppSpacing.iconXs,
              color: isOn ? AppColors.error : AppColors.grey700,
            ),
            const SizedBox(width: AppSpacing.xxs),
            Text(
              isOn ? 'Vô hiệu' : 'Đã vô hiệu',
              style: TextStyle(
                fontSize: AppTypography.fontSizeXs,
                fontWeight: AppTypography.regular,
                color: isOn ? AppColors.error : AppColors.grey700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
