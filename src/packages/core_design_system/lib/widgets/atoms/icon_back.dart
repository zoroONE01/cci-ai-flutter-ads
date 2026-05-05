import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Icon Back
/// Figma: Icon Back (Back/Filter variants)
/// - Back: 50x50, white background with chevron left icon
/// - Filter: 50x50, white background with filter icon
class IconBack extends StatelessWidget {
  final IconType type;
  final VoidCallback? onTap;

  const IconBack({
    super.key,
    this.type = IconType.back,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppSpacing.buttonHeightMd,
        height: AppSpacing.buttonHeightMd,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Icon(
          type == IconType.back ? Icons.chevron_left : Icons.filter_list,
          size: AppSpacing.iconSm,
          color: AppColors.grey600,
        ),
      ),
    );
  }
}

enum IconType {
  back,
  filter,
}