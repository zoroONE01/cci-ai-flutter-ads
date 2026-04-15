import 'package:flutter/material.dart';
import 'package:core_design_system/core_design_system.dart';
import 'package:core_localization/core_localization.dart';

/// Error widget to display error messages with retry option
class ErrorDisplayWidget extends StatelessWidget {
  const ErrorDisplayWidget({
    super.key,
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(
              Icons.error_outline,
              size: AppSpacing.iconXl,
              color: Colors.red,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              AppLocalizations.of(context).error,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(AppLocalizations.of(context).retry),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(
                    120,
                    AppSpacing.buttonHeightMd,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
