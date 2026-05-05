import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Flash Sale Bar
/// Figma: Flash sale bar.json (on/off variants)
/// On: gradient bar with fire icon and "Bán chạy" text
class FlashSaleBar extends StatelessWidget {
  final bool isOn;
  final VoidCallback? onTap;

  const FlashSaleBar({
    super.key,
    this.isOn = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 102,
        height: 14,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 12,
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
            ),
            Container(
              width: isOn ? 74 : 55,
              height: 14,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                gradient: LinearGradient(
                  colors: [AppColors.accent, AppColors.error],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 21,
                    height: 21,
                    alignment: Alignment.center,
                    child: const Text(
                      '🔥',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                  Text(
                    'Bán chạy',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: AppTypography.fontSizeXs,
                      fontWeight: AppTypography.medium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}