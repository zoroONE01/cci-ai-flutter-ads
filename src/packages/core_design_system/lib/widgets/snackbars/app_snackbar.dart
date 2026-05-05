import 'package:flutter/material.dart';
import '../../constants/constants.dart';

/// Snackbar type variants
enum SnackbarType {
  success,
  error,
  warning,
  info,
}

/// Show customizable snackbar
class AppSnackbar {
  const AppSnackbar._();

  /// Show snackbar with type
  static void show(
    BuildContext context, {
    required String message,
    SnackbarType type = SnackbarType.info,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    Color backgroundColor;
    Color textColor = AppColors.white;
    IconData icon;

    switch (type) {
      case SnackbarType.success:
        backgroundColor = AppColors.success;
        icon = Icons.check_circle_outline;
        break;
      case SnackbarType.error:
        backgroundColor = AppColors.error;
        icon = Icons.error_outline;
        break;
      case SnackbarType.warning:
        backgroundColor = AppColors.warning;
        icon = Icons.warning_amber_outlined;
        break;
      case SnackbarType.info:
        backgroundColor = AppColors.info;
        icon = Icons.info_outline;
        break;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: textColor, size: AppSpacing.iconSm),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: textColor),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        action: actionLabel != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: textColor,
                onPressed: onAction ?? () {},
              )
            : null,
      ),
    );
  }

  /// Show success snackbar
  static void success(BuildContext context, String message) {
    show(context, message: message, type: SnackbarType.success);
  }

  /// Show error snackbar
  static void error(BuildContext context, String message) {
    show(context, message: message, type: SnackbarType.error);
  }

  /// Show warning snackbar
  static void warning(BuildContext context, String message) {
    show(context, message: message, type: SnackbarType.warning);
  }

  /// Show info snackbar
  static void info(BuildContext context, String message) {
    show(context, message: message, type: SnackbarType.info);
  }
}
