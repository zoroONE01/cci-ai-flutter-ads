import 'package:flutter/material.dart';
import '../../constants/constants.dart';
import '../buttons/app_button.dart';

/// Show customizable dialog
class AppDialog {
  AppDialog._();

  /// Show alert dialog
  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'OK',
    String? cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          if (cancelText != null)
            AppButton(
              onPressed: () {
                Navigator.of(context).pop(false);
                onCancel?.call();
              },
              label: cancelText,
              type: AppButtonType.text,
            ),
          AppButton(
            onPressed: () {
              Navigator.of(context).pop(true);
              onConfirm?.call();
            },
            label: confirmText,
            type: AppButtonType.text,
          ),
        ],
      ),
    );
  }

  /// Show confirmation dialog
  static Future<bool?> confirm(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
  }) {
    return show(
      context,
      title: title,
      message: message,
      confirmText: confirmText,
      cancelText: cancelText,
    );
  }

  /// Show error dialog
  static Future<bool?> error(
    BuildContext context, {
    String title = 'Error',
    required String message,
    String confirmText = 'OK',
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.error_outline, color: AppColors.error, size: 48),
        title: Text(title),
        content: Text(message),
        actions: [
          AppButton(
            onPressed: () => Navigator.of(context).pop(true),
            label: confirmText,
            type: AppButtonType.text,
          ),
        ],
      ),
    );
  }

  /// Show success dialog
  static Future<bool?> success(
    BuildContext context, {
    String title = 'Success',
    required String message,
    String confirmText = 'OK',
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle_outline,
            color: AppColors.success, size: 48),
        title: Text(title),
        content: Text(message),
        actions: [
          AppButton(
            onPressed: () => Navigator.of(context).pop(true),
            label: confirmText,
            type: AppButtonType.text,
          ),
        ],
      ),
    );
  }
}
