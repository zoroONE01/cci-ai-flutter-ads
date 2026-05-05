import 'package:flutter/material.dart';

/// App shadow definitions - Generated from Figma design tokens
/// Source: design-system/TOKENS.md
/// Primary brand color: #f21e78
/// Card radius: 12px
class AppShadows {
  const AppShadows._();

  // ============================================================
  // SHADOW TOKENS (Material Design elevation system)
  // ============================================================

  /// Subtle shadow - For cards on light backgrounds
  /// Material Design: Elevation 1 (cards at rest)
  /// Usage: Product cards, content cards
  /// Properties: blur 4, offset (0, 2), color rgba(0,0,0,0.03)
  static const List<BoxShadow> shadowSubtle = [
    BoxShadow(
      color: Color(0x08000000), // rgba(0,0,0,0.03) - 3% opacity
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  /// Light shadow - For elevated elements
  /// Material Design: Elevation 2 (cards slightly raised, tabs selected)
  /// Usage: Selected tabs, subtle hover states
  /// Properties: blur 2, offset (0, 1), color rgba(0,0,0,0.05)
  static const List<BoxShadow> shadowLight = [
    BoxShadow(
      color: Color(0x0D000000), // rgba(0,0,0,0.05) - 5% opacity
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];

  /// Medium shadow - For header/footer elements
  /// Material Design: Elevation 4 (navigation, menus)
  /// Usage: App header, bottom navigation, floating action buttons
  /// Properties: blur 10, offset (0, 4), color rgba(0,0,0,0.05)
  static const List<BoxShadow> shadowMedium = [
    BoxShadow(
      color: Color(0x0D000000), // rgba(0,0,0,0.05) - 5% opacity
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];

  /// Heavy shadow - For modals and dialogs
  /// Material Design: Elevation 8 (dialogs, modal sheets)
  /// Usage: Dialogs, modal bottom sheets, popovers
  /// Properties: blur 16, offset (0, 8), color rgba(0,0,0,0.10)
  static const List<BoxShadow> shadowHeavy = [
    BoxShadow(
      color: Color(0x1A000000), // rgba(0,0,0,0.10) - 10% opacity
      blurRadius: 16,
      offset: Offset(0, 8),
    ),
  ];

  /// Focus shadow - For focused interactive elements
  /// Material Design: Focus ring
  /// Usage: Text fields, buttons in focus state
  /// Properties: blur 4, offset (0, 0), color rgba(242,30,120,0.30)
  /// Note: Uses primary brand color #f21e78 at 30% opacity
  static const List<BoxShadow> shadowFocus = [
    BoxShadow(
      color: Color(0x4DF21E78), // rgba(242,30,120,0.30) - 30% opacity primary
      blurRadius: 4,
      offset: Offset(0, 0),
    ),
  ];

  /// Icon shadow - For icon highlights and badges
  /// Usage: Featured icons, notification badges
  /// Properties: blur 4, offset (0, 0), color rgba(primary, 0.30)
  static List<BoxShadow> shadowIcon(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.30),
          blurRadius: 4,
          offset: Offset.zero,
        ),
      ];

  /// Pressed shadow - For pressed button states
  /// Material Design: Elevation 0 when pressed
  /// Usage: Buttons in pressed state
  static const List<BoxShadow> shadowPressed = [];

  // ============================================================
  // CONVENIENCE ALIASES (for backwards compatibility)
  // ============================================================
  /// Alias for shadowSubtle - Main card shadow
  static const List<BoxShadow> card = shadowSubtle;

  /// Alias for shadowLight - Selected tab indicator
  static const List<BoxShadow> tabSelected = shadowLight;

  /// Alias for shadowMedium - Header/Footer shadow
  static const List<BoxShadow> header = shadowMedium;
  static const List<BoxShadow> footer = shadowMedium;
}
