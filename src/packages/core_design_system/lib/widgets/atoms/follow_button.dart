import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Follow Button
/// Figma: Follow Button.json (on/off variants)
/// On: gradient pink-to-orange with "+" icon and "Theo Dõi" text
/// Off: gray background with tick icon and "đã theo" text
class FollowButton extends StatelessWidget {
  final bool isFollowed;
  final VoidCallback? onTap;

  const FollowButton({
    super.key,
    this.isFollowed = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 93,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          gradient: isFollowed
              ? null
              : const LinearGradient(
                  colors: [AppColors.primaryLight, AppColors.ctaOrange],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          color: isFollowed ? AppColors.grey800.withValues(alpha: 0.3) : null,
          border: Border.all(
            color: isFollowed ? AppColors.grey200 : AppColors.primaryLight,
            width: 1,
          ),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.spacing2 + 3,
          vertical: AppSpacing.spacing2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isFollowed)
              Icon(
                Icons.check,
                size: AppSpacing.iconXs - 3,
                color: AppColors.grey100,
              )
            else
              Icon(
                Icons.add,
                size: AppSpacing.iconXs - 4,
                color: AppColors.white,
              ),
            const SizedBox(width: AppSpacing.xs - 2),
            Text(
              isFollowed ? 'đã theo' : 'Theo Dõi',
              style: TextStyle(
                color: isFollowed ? AppColors.grey100 : AppColors.white,
                fontSize: AppTypography.fontSizeSm,
                fontWeight: AppTypography.medium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}