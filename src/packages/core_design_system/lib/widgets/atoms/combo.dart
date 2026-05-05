import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Combo
/// Figma: Combo.json (375x52, cornerRadius=5, background=#f2f2f2)
/// Contains: tick checkbox + "Combo" badge (#009bff) + product name
class Combo extends StatelessWidget {
  final bool isChecked;
  final String productName;
  final VoidCallback? onTap;

  const Combo({
    super.key,
    this.isChecked = false,
    this.productName = '',
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppSpacing.comboWidth,
        height: AppSpacing.comboHeight,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.spacing4,
          vertical: AppSpacing.spacing2,
        ),
        decoration: BoxDecoration(
          color: AppColors.grey100,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
        ),
        child: Row(
          children: [
            Container(
              width: AppSpacing.comboCheckboxSize,
              height: AppSpacing.comboCheckboxSize,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
                border: Border.all(
                  color: AppColors.ctaBlue,
                  width: AppSpacing.comboBorderWidth,
                ),
              ),
              child: isChecked
                  ? Icon(
                      Icons.check,
                      size: AppSpacing.iconXs,
                      color: AppColors.ctaBlue,
                    )
                  : null,
            ),
            const SizedBox(width: AppSpacing.spacing3),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.comboBadgePaddingH,
                vertical: 0,
              ),
              decoration: BoxDecoration(
                color: AppColors.ctaBlue,
                borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
              ),
              child: Text(
                'Combo',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: AppTypography.fontSizeXs,
                  fontWeight: AppTypography.medium,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.spacing3),
            Expanded(
              child: Text(
                productName,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppTypography.fontSize13,
                  fontWeight: AppTypography.regular,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
