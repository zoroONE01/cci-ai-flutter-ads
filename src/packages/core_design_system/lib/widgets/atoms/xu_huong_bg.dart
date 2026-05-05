import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: xu-huong-bg
/// Figma: xu-huong-bg (icon badge with label background)
class XuHuongBg extends StatelessWidget {
  final Color? color;
  final double? size;
  final VoidCallback? onTap;

  const XuHuongBg({
    super.key,
    this.color,
    this.size,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size ?? AppSpacing.iconMd,
        height: size ?? AppSpacing.iconMd,
        decoration: BoxDecoration(
          color: color ?? AppColors.primary,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: const Icon(Icons.circle, size: 16),
      ),
    );
  }
}
