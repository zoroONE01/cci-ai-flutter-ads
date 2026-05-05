// ─────────────────────────────────────────────────────────────────
// app_icon.dart — Core Design System Atom
// Design tokens: primary=#F21E78, surface=#F5F7FD, textPrimary=#1A1A1A
// Font: Inter (Regular/Bold)
// ─────────────────────────────────────────────────────────────────

library app_icon;

import 'package:flutter/material.dart' hide Icon;
import 'package:flutter/material.dart' as mat;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:core_design_system/constants/constants.dart';

/// AppIcon — Atom widget for icons
///
/// Supports:
/// - Material Icons (via [IconData])
/// - SVG assets (via [svgPath])
/// - Custom colors and sizes
///
/// Default size: [AppSpacing.iconMd] (24px)
class AppIcon extends StatelessWidget {
  final IconData? icon;
  final String? svgPath;
  final double? size;
  final Color? color;
  final VoidCallback? onTap;

  const AppIcon({
    super.key,
    this.icon,
    this.svgPath,
    this.size,
    this.color,
    this.onTap,
  }) : assert(
          icon != null || svgPath != null,
          'Either icon or svgPath must be provided',
        );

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
