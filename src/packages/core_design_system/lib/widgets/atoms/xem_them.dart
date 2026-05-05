import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Xem thêm (See more / Expand)
/// Figma: Xem thêm.json (on/off variants, pill badge)
class XemThem extends StatelessWidget {
  final bool isCollapsed;
  final VoidCallback? onTap;

  const XemThem({
    super.key,
    this.isCollapsed = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xemThemPaddingH,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: AppColors.grey100,
          borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isCollapsed ? 'Xem thêm' : 'Thu gọn',
              style: TextStyle(
                fontSize: AppTypography.fontSize13,
                fontWeight: AppTypography.regular,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              isCollapsed ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
              size: AppSpacing.iconXs,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
