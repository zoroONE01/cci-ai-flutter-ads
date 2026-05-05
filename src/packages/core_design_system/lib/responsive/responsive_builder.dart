import 'package:flutter/widgets.dart';
import 'responsive.dart';

/// Responsive builder widget that rebuilds on orientation changes
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    required this.builder,
    this.mobile,
    this.tablet,
    this.desktop,
    this.largeDesktop,
    super.key,
  });

  /// Builder function that receives screen type and builds widget
  final Widget Function(BuildContext context, ScreenType screenType) builder;

  /// Optional mobile-specific builder
  final Widget Function(BuildContext context)? mobile;

  /// Optional tablet-specific builder
  final Widget Function(BuildContext context)? tablet;

  /// Optional desktop-specific builder
  final Widget Function(BuildContext context)? desktop;

  /// Optional large desktop-specific builder
  final Widget Function(BuildContext context)? largeDesktop;

  @override
  Widget build(BuildContext context) {
    final screenType = Responsive.getScreenType(context);

    // Use specific builder if provided
    switch (screenType) {
      case ScreenType.mobile:
        if (mobile != null) return mobile!(context);
      case ScreenType.tablet:
        if (tablet != null) return tablet!(context);
      case ScreenType.desktop:
        if (desktop != null) return desktop!(context);
      case ScreenType.largeDesktop:
        if (largeDesktop != null) return largeDesktop!(context);
    }

    // Fallback to main builder
    return builder(context, screenType);
  }
}

/// Layout builder that provides different widgets for different screen sizes
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    required this.mobile,
    this.tablet,
    this.desktop,
    this.largeDesktop,
    super.key,
  });

  /// Widget for mobile screens
  final Widget mobile;

  /// Widget for tablet screens (falls back to mobile if null)
  final Widget? tablet;

  /// Widget for desktop screens (falls back to tablet/mobile if null)
  final Widget? desktop;

  /// Widget for large desktop screens (falls back to desktop/tablet/mobile)
  final Widget? largeDesktop;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, screenType) {
        switch (screenType) {
          case ScreenType.mobile:
            return mobile;
          case ScreenType.tablet:
            return tablet ?? mobile;
          case ScreenType.desktop:
            return desktop ?? tablet ?? mobile;
          case ScreenType.largeDesktop:
            return largeDesktop ?? desktop ?? tablet ?? mobile;
        }
      },
    );
  }
}

/// Widget that shows/hides content based on screen size
class ResponsiveVisibility extends StatelessWidget {
  const ResponsiveVisibility({
    required this.child,
    this.visibleOn = const [
      ScreenType.mobile,
      ScreenType.tablet,
      ScreenType.desktop,
      ScreenType.largeDesktop,
    ],
    this.hiddenOn = const [],
    this.replacement,
    super.key,
  });

  /// Child widget
  final Widget child;

  /// List of screen types where widget is visible
  final List<ScreenType> visibleOn;

  /// List of screen types where widget is hidden
  final List<ScreenType> hiddenOn;

  /// Replacement widget when hidden
  final Widget? replacement;

  @override
  Widget build(BuildContext context) {
    final screenType = Responsive.getScreenType(context);

    // Check if hidden
    if (hiddenOn.contains(screenType)) {
      return replacement ?? const SizedBox.shrink();
    }

    // Check if visible
    if (visibleOn.contains(screenType)) {
      return child;
    }

    return replacement ?? const SizedBox.shrink();
  }
}

/// Widget that centers content with max width constraint
class ResponsiveConstraints extends StatelessWidget {
  const ResponsiveConstraints({
    required this.child,
    this.maxWidth,
    this.padding,
    super.key,
  });

  /// Child widget
  final Widget child;

  /// Max width constraint (defaults to responsive max content width)
  final double? maxWidth;

  /// Horizontal padding
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final effectiveMaxWidth = maxWidth ?? Responsive.maxContentWidth(context);
    final effectivePadding = padding ??
        EdgeInsets.symmetric(
          horizontal: Responsive.horizontalPadding(context),
        );

    return Center(
      child: Container(
        constraints: BoxConstraints(maxWidth: effectiveMaxWidth),
        padding: effectivePadding,
        child: child,
      ),
    );
  }
}

/// Grid that adapts column count based on screen size
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    required this.children,
    this.mobileColumns = 1,
    this.tabletColumns = 2,
    this.desktopColumns = 3,
    this.largeDesktopColumns = 4,
    this.spacing = 16,
    this.runSpacing = 16,
    this.padding,
    super.key,
  });

  /// Grid children
  final List<Widget> children;

  /// Number of columns on mobile
  final int mobileColumns;

  /// Number of columns on tablet
  final int tabletColumns;

  /// Number of columns on desktop
  final int desktopColumns;

  /// Number of columns on large desktop
  final int largeDesktopColumns;

  /// Horizontal spacing between items
  final double spacing;

  /// Vertical spacing between rows
  final double runSpacing;

  /// Grid padding
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final columns = Responsive.columns(
      context,
      mobile: mobileColumns,
      tablet: tabletColumns,
      desktop: desktopColumns,
      largeDesktop: largeDesktopColumns,
    );

    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: Wrap(
        spacing: spacing,
        runSpacing: runSpacing,
        children: children.map((child) {
          return SizedBox(
            width:
                (Responsive.width(context) - spacing * (columns - 1)) / columns,
            child: child,
          );
        }).toList(),
      ),
    );
  }
}
