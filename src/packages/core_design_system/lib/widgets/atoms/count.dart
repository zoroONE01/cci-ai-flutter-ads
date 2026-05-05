import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Count
/// Figma: Count (off/on variants)
/// - off: 6x6 grey circle (AppColors.grey300)
/// - on: 12x6 pink rounded rect (AppColors.primary)
class Count extends StatelessWidget {
  final bool isOn;
  final VoidCallback? onTap;

  const Count({
    super.key,
    this.isOn = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: isOn
          ? Container(
              width: 12,
              height: 6,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
              ),
            )
          : Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.grey300,
                shape: BoxShape.circle,
              ),
            ),
    );
  }
}
