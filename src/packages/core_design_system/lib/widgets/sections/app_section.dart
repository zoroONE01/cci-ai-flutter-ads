import 'package:flutter/material.dart';
import '../../constants/constants.dart';

/// Section background style variants
/// Based on Figma design patterns
enum AppSectionBackground {
  /// No background
  none,

  /// Solid white background
  solid,

  /// Subtle grey background
  subtle,

  /// Pink gradient (Ban Chay Section style)
  pinkGradient,

  /// Purple gradient
  purpleGradient,

  /// Orange gradient
  orangeGradient,
}

/// Section padding size variants
enum AppSectionPadding {
  /// Compact padding (xs: 8px)
  compact,

  /// Default padding (md: 16px)
  defaultPadding,

  /// Relaxed padding (lg: 24px)
  relaxed,

  /// Spacious padding (xl: 32px)
  spacious,
}

/// Section widget - Base container for content sections
///
/// Based on Figma designs like "Ban Chay Section":
/// - Width: 375px (full width on mobile)
/// - Padding: 10px horizontal, 20px vertical
/// - Item spacing: 15px
/// - Corner radius: Based on background style
///
/// All spacing uses AppSpacing constants.
class AppSection extends StatelessWidget {
  const AppSection({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.background = AppSectionBackground.solid,
    this.padding = AppSectionPadding.defaultPadding,
    this.cornerRadius,
    this.actions,
    this.onSeeAllPressed,
  });

  /// Section title text
  final String? title;

  /// Section subtitle text
  final String? subtitle;

  /// Section content
  final Widget child;

  /// Background style
  final AppSectionBackground background;

  /// Padding size
  final AppSectionPadding padding;

  /// Custom corner radius (overrides default for background style)
  final double? cornerRadius;

  /// Action widgets (e.g., See All button)
  final List<Widget>? actions;

  /// Callback when "See All" is pressed
  final VoidCallback? onSeeAllPressed;

  // ============================================================
  // COMPUTED PROPERTIES
  // ============================================================

  EdgeInsets get _padding {
    switch (padding) {
      case AppSectionPadding.compact:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xs,
        );
      case AppSectionPadding.defaultPadding:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.lg,
        );
      case AppSectionPadding.relaxed:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xl,
        );
      case AppSectionPadding.spacious:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xxl,
        );
    }
  }

  double get _defaultCornerRadius {
    switch (background) {
      case AppSectionBackground.none:
        return 0;
      case AppSectionBackground.solid:
      case AppSectionBackground.subtle:
        return 0;
      case AppSectionBackground.pinkGradient:
      case AppSectionBackground.purpleGradient:
      case AppSectionBackground.orangeGradient:
        return AppSpacing.radiusMd;
    }
  }

  BoxDecoration? get _decoration {
    switch (background) {
      case AppSectionBackground.none:
        return null;
      case AppSectionBackground.solid:
        return const BoxDecoration(
          color: AppColors.surface,
        );
      case AppSectionBackground.subtle:
        return const BoxDecoration(
          color: AppColors.backgroundSubtle,
        );
      case AppSectionBackground.pinkGradient:
        return BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFFffedfb), // Light pink
              const Color(0xFFffdefe), // Lighter pink
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(_defaultCornerRadius),
        );
      case AppSectionBackground.purpleGradient:
        return BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFecb8ff), // Light purple
              Color(0xFF563d82), // Dark purple
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(_defaultCornerRadius),
        );
      case AppSectionBackground.orangeGradient:
        return BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFff7a00),
              Color(0xFFff4d00),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(_defaultCornerRadius),
        );
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final effectiveCornerRadius = cornerRadius ?? _defaultCornerRadius;

    Widget content = Container(
      width: double.infinity,
      padding: _padding,
      decoration: _decoration?.copyWith(
        borderRadius: effectiveCornerRadius > 0
            ? BorderRadius.circular(effectiveCornerRadius)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header row (title + actions)
          if (title != null || actions != null) ...[
            _buildHeader(context),
            const SizedBox(height: AppSpacing.sm),
          ],

          // Content
          child,
        ],
      ),
    );

    return content;
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        // Title and subtitle
        if (title != null) ...[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(
                    title!,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: AppTypography.semiBold,
                        ),
                  ),
                if (subtitle != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],

        // Actions
        if (actions != null) ...actions!,

        // See All button
        if (onSeeAllPressed != null) ...[
          TextButton(
            onPressed: onSeeAllPressed,
            child: const Text('Xem tất cả'),
          ),
        ],
      ],
    );
  }
}

/// Ban Chay Section - Special section for trending/popular products
///
/// Based on Figma design "Ban Chay Section":
/// - Pink gradient background
/// - Title "Xu Hướng"
/// - Item spacing: 15px
class AppTrendingSection extends StatelessWidget {
  const AppTrendingSection({
    super.key,
    required this.child,
    this.title = 'Xu Hướng',
    this.subtitle,
    this.onSeeAllPressed,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final VoidCallback? onSeeAllPressed;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      background: AppSectionBackground.pinkGradient,
      padding: AppSectionPadding.defaultPadding,
      title: title,
      subtitle: subtitle,
      onSeeAllPressed: onSeeAllPressed,
      child: child,
    );
  }
}

/// Section with icon header
class AppIconSection extends StatelessWidget {
  const AppIconSection({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.background = AppSectionBackground.none,
    this.padding = AppSectionPadding.defaultPadding,
    this.actions,
    required this.child,
  });

  /// Section icon
  final IconData icon;

  /// Section title
  final String title;

  /// Section subtitle
  final String? subtitle;

  /// Background style
  final AppSectionBackground background;

  /// Padding size
  final AppSectionPadding padding;

  /// Action widgets
  final List<Widget>? actions;

  /// Section content
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      background: background,
      padding: padding,
      actions: actions,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon + Title row
          Row(
            children: [
              Icon(
                icon,
                color: AppColors.primary,
                size: AppSpacing.iconMd,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: AppTypography.semiBold,
                          ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Content
          child,
        ],
      ),
    );
  }
}
