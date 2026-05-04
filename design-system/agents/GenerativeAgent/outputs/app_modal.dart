import 'package:flutter/material.dart';
import 'package:core_design_system/constants/app_colors.dart';
import 'package:core_design_system/constants/app_spacing.dart';

class AppModal extends StatelessWidget {
  final String? title;
  final Widget content;
  final String? primaryAction;
  final VoidCallback? onPrimary;
  final String? secondaryAction;
  final VoidCallback? onSecondary;
  final bool isDismissible;

  const AppModal({
    super.key,
    this.title,
    required this.content,
    this.primaryAction,
    this.onPrimary,
    this.secondaryAction,
    this.onSecondary,
    this.isDismissible = true,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    String? title,
    required Widget content,
    String? primaryAction,
    VoidCallback? onPrimary,
    String? secondaryAction,
    VoidCallback? onSecondary,
    bool isDismissible = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: isDismissible,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppSpacing.radiusXl),
          topRight: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (context) => AppModal(
        title: title,
        content: content,
        primaryAction: primaryAction,
        onPrimary: onPrimary,
        secondaryAction: secondaryAction,
        onSecondary: onSecondary,
        isDismissible: isDismissible,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          content,
          if (primaryAction != null || secondaryAction != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                if (secondaryAction != null) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        onSecondary?.call();
                        Navigator.of(context).pop();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.black,
                        side: const BorderSide(color: AppColors.grey500),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                      ),
                      child: Text(secondaryAction!),
                    ),
                  ),
                  if (primaryAction != null)
                    const SizedBox(width: AppSpacing.md),
                ],
                if (primaryAction != null)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        onPrimary?.call();
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                      ),
                      child: Text(primaryAction!),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
