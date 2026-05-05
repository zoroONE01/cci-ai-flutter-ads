// ─────────────────────────────────────────────────────────────────
// app_chip.dart — Core Design System Atom
// Design tokens: primary=#F21E78, surface=#F5F7FD, textPrimary=#1A1A1A, textSecondary=#757575, border=#E0E0E0
// Font: Inter (Regular/Bold)
// ─────────────────────────────────────────────────────────────────

library app_chip;

import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// AppChip — Atom widget for compact UI elements
///
/// States: default, selected, disabled
///
/// Variants:
/// - [filled]: Solid background with optional border
/// - [outlined]: Border only, transparent background
///
/// Default colors from design tokens:
/// - Background: [AppColors.surface] (#F5F7FD)
/// - Border: [AppColors.grey200] (#E0E0E0)
/// - Text Primary: [AppColors.textPrimary] (#1A1A1A)
/// - Text Secondary: [AppColors.textSecondary] (#757575)
class AppChip extends StatelessWidget {
  final String label;
  final AppChipVariant variant;
  final AppChipState state;
  final VoidCallback? onTap;
  final Widget? leadingIcon;
  final Widget? trailingIcon;

  const AppChip({
    super.key,
    required this.label,
    this.variant = AppChipVariant.filled,
    this.state = AppChipState.defaultState,
    this.onTap,
    this.leadingIcon,
    this.trailingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final (backgroundColor, foregroundColor, borderColor) =
        _colorsForState(variant, state);

    return GestureDetector(
      onTap: state == AppChipState.disabled ? null : onTap,
      child: Container(
        height: AppSpacing.buttonHeightSm,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.spacing3,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppSpacing.borderRadiusMd),
          border: borderColor != null
              ? Border.all(color: borderColor, width: 1.0)
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingIcon != null) ...[
              leadingIcon!,
              const SizedBox(width: AppSpacing.spacing1),
            ],
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: AppTypography.fontSizeSm,
                fontWeight: AppTypography.regular,
                color: foregroundColor,
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: AppSpacing.spacing1),
              trailingIcon!,
            ],
          ],
        ),
      ),
    );
  }

  (Color?, Color, Color?) _colorsForState(
    AppChipVariant v,
    AppChipState s,
  ) {
    if (s == AppChipState.disabled) {
      return (
        AppColors.grey100,
        AppColors.textDisabled,
        AppColors.grey200,
      );
    }

    if (s == AppChipState.selected) {
      if (v == AppChipVariant.filled) {
        return (AppColors.primary, AppColors.white, null);
      }
      return (Colors.transparent, AppColors.primary, AppColors.primary);
    }

    // Default state
    if (v == AppChipVariant.filled) {
      return (AppColors.grey50, AppColors.textPrimary, AppColors.grey200);
    }
    return (Colors.transparent, AppColors.textPrimary, AppColors.grey200);
  }
}

/// AppChip visual variants
enum AppChipVariant {
  /// Solid background with optional border
  filled,

  /// Border only, transparent background
  outlined,
}

/// AppChip interactive states
enum AppChipState {
  /// Default unselected state
  defaultState,

  /// Selected/active state
  selected,

  /// Disabled state (non-interactive)
  disabled,
}
