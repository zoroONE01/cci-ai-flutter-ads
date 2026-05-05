import 'package:flutter/material.dart' hide Icon;
import 'package:flutter/material.dart' as mat;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Icon
/// Figma: Icon 5.0.json (24x24 base size)
/// Supports Material icons and SVG assets
class Icon extends StatelessWidget {
  final IconData? icon;
  final String? svgPath;
  final double? size;
  final Color? color;
  final VoidCallback? onTap;

  const Icon({
    super.key,
    this.icon,
    this.svgPath,
    this.size,
    this.color,
    this.onTap,
  }) : assert(icon != null || svgPath != null,
            'Either icon or svgPath must be provided');

  @override
  Widget build(BuildContext context) {
    final effectiveSize = size ?? AppSpacing.iconMd;
    final effectiveColor = color ?? AppColors.textPrimary;

    Widget iconWidget;
    if (svgPath != null) {
      iconWidget = SvgPicture.asset(
        svgPath!,
        width: effectiveSize,
        height: effectiveSize,
        colorFilter: ColorFilter.mode(effectiveColor, BlendMode.srcIn),
      );
    } else {
      iconWidget = mat.Icon(
        icon,
        size: effectiveSize,
        color: effectiveColor,
      );
    }

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: iconWidget,
      );
    }

    return iconWidget;
  }
}
