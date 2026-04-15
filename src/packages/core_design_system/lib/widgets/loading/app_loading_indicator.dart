import 'package:flutter/material.dart';
import '../../constants/constants.dart';

/// Loading indicator size variants
enum LoadingIndicatorSize {
  small,
  medium,
  large,
}

/// Customizable loading indicator
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({
    super.key,
    this.size = LoadingIndicatorSize.medium,
    this.color,
    this.strokeWidth,
  });

  final LoadingIndicatorSize size;
  final Color? color;
  final double? strokeWidth;

  double get _size {
    switch (size) {
      case LoadingIndicatorSize.small:
        return AppSpacing.iconSm;
      case LoadingIndicatorSize.medium:
        return AppSpacing.iconMd;
      case LoadingIndicatorSize.large:
        return AppSpacing.iconLg;
    }
  }

  double get _defaultStrokeWidth {
    switch (size) {
      case LoadingIndicatorSize.small:
        return 2.0;
      case LoadingIndicatorSize.medium:
        return 3.0;
      case LoadingIndicatorSize.large:
        return 4.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _size,
      width: _size,
      child: CircularProgressIndicator(
        color: color ?? Theme.of(context).colorScheme.primary,
        strokeWidth: strokeWidth ?? _defaultStrokeWidth,
      ),
    );
  }
}

/// Full screen loading overlay
class AppLoadingOverlay extends StatelessWidget {
  const AppLoadingOverlay({
    super.key,
    this.message,
  });

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLoadingIndicator(size: LoadingIndicatorSize.large),
                if (message != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    message!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
