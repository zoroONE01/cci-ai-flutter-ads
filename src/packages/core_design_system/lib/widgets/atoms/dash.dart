import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Dash (pink bar)
/// Figma: Dash.json (40/60/72 x 4, cornerRadius=5, color=#f21e78)
enum DashSize { size40, size60, size72 }

class Dash extends StatelessWidget {
  final DashSize size;
  final VoidCallback? onTap;

  const Dash({
    super.key,
    this.size = DashSize.size40,
    this.onTap,
  });

  double get _width {
    switch (size) {
      case DashSize.size40: return AppSpacing.iconLg;    // 40
      case DashSize.size60: return AppSpacing.iconXl + 12; // 60
      case DashSize.size72: return AppSpacing.iconXl + 24; // 72
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: _width,
        height: AppSpacing.dashHeight,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
        ),
      ),
    );
  }
}
