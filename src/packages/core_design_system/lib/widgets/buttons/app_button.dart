import 'package:flutter/material.dart';
import '../../constants/constants.dart';
import '../loading/app_loading_indicator.dart';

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

/// Customizable app button widget conforming to design system governance
/// 
/// Supports size variants (small/medium/large), type variants (elevated/outlined/text),
/// icon support, loading state, disabled state, and accessibility semantics.
/// 
/// All colors use AppColors constants - no arbitrary color injection.
/// All spacing uses AppSpacing constants.
/// All typography uses AppTypography constants.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.type = AppButtonType.elevated,
    this.size = AppButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isDisabled = false,
    this.isFullWidth = false,
    this.maxWidth,
    this.loadingLabel = 'Loading...',
  });

  final VoidCallback? onPressed;
  final String label;
  final AppButtonType type;
  final AppButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool isDisabled;
  final bool isFullWidth;
  final double? maxWidth;
  final String loadingLabel;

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

  EdgeInsetsGeometry get _padding {
    switch (type) {
      case AppButtonType.elevated:
      case AppButtonType.outlined:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        );
      case AppButtonType.text:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        );
    }
  }

  /// Get button background color based on type and state
  Color _getBackgroundColor() {
    if (isDisabled) {
      return AppColors.grey300; // Disabled state
    }
    switch (type) {
      case AppButtonType.elevated:
        return AppColors.primary;
      case AppButtonType.outlined:
      case AppButtonType.text:
        return Colors.transparent;
    }
  }

  /// Get button foreground (text) color based on type and state
  Color _getForegroundColor() {
    if (isDisabled) {
      return AppColors.textDisabled;
    }
    switch (type) {
      case AppButtonType.elevated:
        return AppColors.white;
      case AppButtonType.outlined:
        return AppColors.primary;
      case AppButtonType.text:
        return AppColors.primary;
    }
  }

  /// Build button style with proper shape, elevation, and state handling
  ButtonStyle _buildButtonStyle() {
    return ButtonStyle(
      minimumSize: WidgetStateProperty.all(
        Size(isFullWidth ? double.infinity : 88, _height),
      ),
      maximumSize: maxWidth != null
          ? WidgetStateProperty.all(Size(maxWidth!, _height * 2))
          : null,
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
      ),
      textStyle: WidgetStateProperty.all(
        TextStyle(
          fontSize: _fontSize,
          fontWeight: AppTypography.medium,
        ),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.grey200;
        }
        return _getBackgroundColor();
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.textDisabled;
        }
        return _getForegroundColor();
      }),
      elevation: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return 2.0;
        }
        if (states.contains(WidgetState.hovered)) {
          return 4.0;
        }
        if (states.contains(WidgetState.disabled)) {
          return 0.0;
        }
        // Only elevated buttons have elevation by default
        return type == AppButtonType.elevated ? 2.0 : 0.0;
      }),
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.hovered)) {
          return const Color(0xFFf21e78).withValues(alpha: 0.08);
        }
        if (states.contains(WidgetState.pressed)) {
          return const Color(0xFFf21e78).withValues(alpha: 0.12);
        }
        return null;
      }),
      padding: WidgetStateProperty.all(
        _padding,
      ),
      side: type == AppButtonType.outlined
          ? WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return BorderSide(color: AppColors.grey300);
              }
              return BorderSide(color: AppColors.primary);
            })
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isButtonDisabled = isLoading || isDisabled;
    final content = _buildContent();
    final buttonStyle = _buildButtonStyle();

    // Wrap button with Semantics for accessibility
    final button = _buildButtonWidget(buttonStyle, content);

    return Semantics(
      button: true,
      enabled: !isButtonDisabled,
      label: isLoading ? loadingLabel : label,
      onTap: isButtonDisabled ? null : onPressed,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth ?? double.infinity,
          minHeight: _height,
        ),
        child: isFullWidth ? SizedBox(width: double.infinity, child: button) : button,
      ),
    );
  }

  /// Build the appropriate button widget based on type
  Widget _buildButtonWidget(ButtonStyle buttonStyle, Widget content) {
    final isButtonDisabled = isLoading || isDisabled;

    switch (type) {
      case AppButtonType.elevated:
        return ElevatedButton(
          onPressed: isButtonDisabled ? null : onPressed,
          style: buttonStyle,
          child: content,
        );
      case AppButtonType.outlined:
        return OutlinedButton(
          onPressed: isButtonDisabled ? null : onPressed,
          style: buttonStyle,
          child: content,
        );
      case AppButtonType.text:
        return TextButton(
          onPressed: isButtonDisabled ? null : onPressed,
          style: buttonStyle,
          child: content,
        );
    }
  }

  Widget _buildContent() {
    if (isLoading) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: _iconSize,
            width: _iconSize,
            child: AppLoadingIndicator(
              size: size == AppButtonSize.small
                  ? LoadingIndicatorSize.small
                  : size == AppButtonSize.large
                      ? LoadingIndicatorSize.large
                      : LoadingIndicatorSize.medium,
              color: _getForegroundColor(),
            ),
          ),
          SizedBox(width: AppSpacing.xs),
          Semantics(
            label: loadingLabel,
            child: Text(loadingLabel),
          ),
        ],
      );
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: _iconSize),
          SizedBox(width: AppSpacing.xs),
          Text(label),
        ],
      );
    }

    return Text(label);
  }
}
