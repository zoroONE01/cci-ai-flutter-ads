// ─────────────────────────────────────────────────────────────────
// app_divider.dart — Core Design System Atom
// Design tokens: border=#E0E0E0
// Font: Inter (Regular/Bold)
// ─────────────────────────────────────────────────────────────────

library app_divider;

import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// AppDivider — Atom widget for thin separator lines
///
/// Variants:
/// - [horizontal]: Full-width horizontal line (default)
/// - [vertical]: Vertical line with specified height
///
/// Default thickness: 1px using [AppColors.grey200] (border token)
class AppDivider extends StatelessWidget {
  final AppDividerVariant variant;
  final double thickness;
  final double? length;
  final Color? color;

  const AppDivider({
    super.key,
    this.variant = AppDividerVariant.horizontal,
    this.thickness = 1.0,
    this.length,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppColors.grey200;

    if (variant == AppDividerVariant.vertical) {
      return SizedBox(
        width: thickness,
        height: length ?? AppSpacing.iconMd,
        child: Container(color: effectiveColor),
      );
    }

    return SizedBox(
      height: thickness,
      width: length ?? double.infinity,
      child: Container(color: effectiveColor),
    );
  }
}

/// AppDivider variants
enum AppDividerVariant {
  /// Horizontal separator
  horizontal,

  /// Vertical separator
  vertical,
}
