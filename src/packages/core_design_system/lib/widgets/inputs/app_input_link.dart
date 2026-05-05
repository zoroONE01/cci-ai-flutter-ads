import 'package:flutter/material.dart';
import '../../constants/constants.dart';

/// Input Link / Collection Trigger Component
/// Maps Figma "Thu Thập" (Collect) component to Flutter
///
/// Supports length variants (short/long), category variants (red, green, useNow, conditional, useLater),
/// and state variants (on/off).
///
/// All colors use AppColors constants - no arbitrary color injection.
/// All spacing uses AppSpacing constants.

/// Length variants for input link
enum AppInputLinkLength {
  short,
  long,
}

/// Category variants for semantic meaning
enum AppInputLinkCategory {
  red, // Primary/Error status
  green, // Success status
  useNow, // Urgent (Dùng ngay) - critical immediate action
  conditional, // Warning (Điều kiện) - conditional state
  useLater, // Deferred (Dùng Sau) - low priority, can wait
}

/// State variants for interactive state
enum AppInputLinkState {
  on, // Active/enabled
  off, // Inactive/disabled
}

/// Customizable input link widget for collection/selection actions
///
/// Conforms to design system governance with enum-based variants.
/// Follows AppButton pattern for consistency.
class AppInputLink extends StatelessWidget {
  const AppInputLink({
    super.key,
    required this.onPressed,
    required this.label,
    this.length = AppInputLinkLength.short,
    this.category = AppInputLinkCategory.red,
    this.state = AppInputLinkState.on,
    this.isDisabled = false,
  });

  final VoidCallback? onPressed;
  final String label;
  final AppInputLinkLength length;
  final AppInputLinkCategory category;
  final AppInputLinkState state;
  final bool isDisabled;

  /// Map category variant to color token
  Color _getCategoryColor() {
    switch (category) {
      case AppInputLinkCategory.red:
        return AppColors.error; // #F44336 - Primary/Error
      case AppInputLinkCategory.green:
        return AppColors.success; // #4CAF50 - Success
      case AppInputLinkCategory.useNow:
        return AppColors.error; // #F44336 - Urgent/Critical (same as error)
      case AppInputLinkCategory.conditional:
        return AppColors.warning; // #FFC107 - Warning/Conditional
      case AppInputLinkCategory.useLater:
        return AppColors.grey600; // #757575 - Neutral/Deferred
    }
  }

  /// Get padding based on length variant
  EdgeInsetsGeometry get _padding {
    switch (length) {
      case AppInputLinkLength.short:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        );
      case AppInputLinkLength.long:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        );
    }
  }

  /// Determine if button should be interactive
  bool get _isEnabled {
    return !isDisabled && state == AppInputLinkState.on;
  }

  /// Determine opacity based on state
  double get _opacity {
    return state == AppInputLinkState.on ? 1.0 : 0.6;
  }

  @override
  Widget build(BuildContext context) {
    final width = length == AppInputLinkLength.long ? double.infinity : null;

    return Opacity(
      opacity: _opacity,
      child: SizedBox(
        width: width,
        child: ElevatedButton(
          onPressed: _isEnabled ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: _getCategoryColor(),
            foregroundColor: Colors.white,
            disabledBackgroundColor: _getCategoryColor().withAlpha(128),
            disabledForegroundColor: Colors.white70,
            padding: _padding,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.xs),
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ),
    );
  }
}
