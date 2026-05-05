import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Tang (Gift/Present)
/// Figma: Tang (on/off variants)
/// A pink badge displaying "Tặng" text - used to mark gift/bonus items
/// - on: Pink active state with AppColors.primary
/// - off: Gray inactive state with AppColors.grey400
class Tang extends StatelessWidget {
  final bool isOn;
  final VoidCallback? onTap;

  const Tang({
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
          color: isOn ? AppColors.primary : AppColors.grey400,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        child: Text(
          'Tặng',
          style: TextStyle(
            fontSize: AppTypography.fontSizeXs,
            fontWeight: AppTypography.medium,
            color: isOn ? AppColors.white : AppColors.grey900,
          ),
        ),
      ),
    );
  }
}
