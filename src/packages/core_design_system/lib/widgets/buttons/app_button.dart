import 'package:flutter/material.dart';
import '../../constants/constants.dart';

/// Button size variants
enum AppButtonSize {
  small,
  medium,
  large,
}

/// Button type variants
enum AppButtonType {
  elevated,
  outlined,
  text,
}

/// Customizable app button widget
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.type = AppButtonType.elevated,
    this.size = AppButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.backgroundColor,
    this.foregroundColor,
  });

  final VoidCallback? onPressed;
  final String label;
  final AppButtonType type;
  final AppButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;
  final Color? backgroundColor;
  final Color? foregroundColor;

  double get _height {
    switch (size) {
      case AppButtonSize.small:
        return AppSpacing.buttonHeightSm;
      case AppButtonSize.medium:
        return AppSpacing.buttonHeightMd;
      case AppButtonSize.large:
        return AppSpacing.buttonHeightLg;
    }
  }

  double get _fontSize {
    switch (size) {
      case AppButtonSize.small:
        return AppTypography.fontSize12;
      case AppButtonSize.medium:
        return AppTypography.fontSize14;
      case AppButtonSize.large:
        return AppTypography.fontSize16;
    }
  }

  double get _iconSize {
    switch (size) {
      case AppButtonSize.small:
        return AppSpacing.iconXs;
      case AppButtonSize.medium:
        return AppSpacing.iconSm;
      case AppButtonSize.large:
        return AppSpacing.iconMd;
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = _buildContent();

    final buttonStyle = ButtonStyle(
      minimumSize: WidgetStateProperty.all(
        Size(isFullWidth ? double.infinity : 88, _height),
      ),
      textStyle: WidgetStateProperty.all(
        TextStyle(
          fontSize: _fontSize,
          fontWeight: AppTypography.medium,
        ),
      ),
      backgroundColor: backgroundColor != null
          ? WidgetStateProperty.all(backgroundColor)
          : null,
      foregroundColor: foregroundColor != null
          ? WidgetStateProperty.all(foregroundColor)
          : null,
    );

    switch (type) {
      case AppButtonType.elevated:
        return ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: buttonStyle,
          child: content,
        );
      case AppButtonType.outlined:
        return OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: buttonStyle,
          child: content,
        );
      case AppButtonType.text:
        return TextButton(
          onPressed: isLoading ? null : onPressed,
          style: buttonStyle,
          child: content,
        );
    }
  }

  Widget _buildContent() {
    if (isLoading) {
      return SizedBox(
        height: _iconSize,
        width: _iconSize,
        child: const CircularProgressIndicator(strokeWidth: 2),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: _iconSize),
          const SizedBox(width: AppSpacing.xs),
          Text(label),
        ],
      );
    }

    return Text(label);
  }
}
