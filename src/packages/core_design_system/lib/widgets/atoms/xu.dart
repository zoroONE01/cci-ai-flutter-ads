import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Xu (Coin/Currency)
/// Figma: Xu.json (22x22, on/off, purple=#9747ff)
class Xu extends StatelessWidget {
  final double? size;
  final String? svgPath;
  final Color? color;
  final VoidCallback? onTap;

  const Xu({
    super.key,
    this.size,
    this.svgPath,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveSize = size ?? AppSpacing.iconSm;

    Widget coinWidget;
    if (svgPath != null) {
      coinWidget = SvgPicture.asset(
        svgPath!,
        width: effectiveSize,
        height: effectiveSize,
        colorFilter: ColorFilter.mode(
          color ?? AppColors.secondary,
          BlendMode.srcIn,
        ),
      );
    } else {
      coinWidget = Icon(
        Icons.monetization_on_outlined,
        size: effectiveSize,
        color: color ?? AppColors.secondary,
      );
    }

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: coinWidget);
    }
    return coinWidget;
  }
}
