import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

/// Filter chip variants
enum AppFilterChipVariant {
  /// Default chip with border
  outlined,
  
  /// Selected chip with primary color fill
  selected,
  
  /// Active chip with gradient background
  active,
  
  /// Disabled chip state
  disabled,
  
  /// Size selection variant (S, M, L, XL)
  size,
  
  /// Kỳ hạn selection variant
  kyHan,
}

/// AppFilterChip - Filter chip widget for filter selections
/// 
/// Supports multiple variants:
/// - Size selection (S, M, L, XL)
/// - Kỳ hạn selection (3 tháng, 6 tháng, 12 tháng)
/// - Active/selected states
/// - Gradient background for active state
/// 
/// Usage:
/// ```dart
/// AppFilterChip(
///   label: 'S',
///   isSelected: true,
///   onTap: () {},
/// )
/// ```
class AppFilterChip extends StatelessWidget {
  /// Chip label text
  final String label;
  
  /// Whether this chip is selected
  final bool isSelected;
  
  /// Whether this chip is enabled
  final bool isEnabled;
  
  /// Chip variant
  final AppFilterChipVariant variant;
  
  /// Callback when chip is tapped
  final VoidCallback? onTap;
  
  /// Custom background color (optional override)
  final Color? backgroundColor;
  
  /// Custom text color (optional override)
  final Color? textColor;
  
  /// Border radius
  final double? borderRadius;
  
  /// Padding
  final EdgeInsets? padding;

  const AppFilterChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.isEnabled = true,
    this.variant = AppFilterChipVariant.outlined,
    this.onTap,
    this.backgroundColor,
    this.textColor,
    this.borderRadius,
    this.padding,
  });

  /// Factory for size selection chips (S, M, L, XL)
  factory AppFilterChip.size({
    Key? key,
    required String label,
    bool isSelected = false,
    bool isEnabled = true,
    VoidCallback? onTap,
  }) {
    return AppFilterChip(
      key: key,
      label: label,
      isSelected: isSelected,
      isEnabled: isEnabled,
      variant: AppFilterChipVariant.size,
      onTap: onTap,
    );
  }

  /// Factory for kỳ hạn selection chips (3 tháng, 6 tháng, 12 tháng)
  factory AppFilterChip.kyHan({
    Key? key,
    required String label,
    bool isSelected = false,
    bool isEnabled = true,
    VoidCallback? onTap,
  }) {
    return AppFilterChip(
      key: key,
      label: label,
      isSelected: isSelected,
      isEnabled: isEnabled,
      variant: AppFilterChipVariant.kyHan,
      onTap: onTap,
    );
  }

  /// Factory for active chip with gradient
  factory AppFilterChip.active({
    Key? key,
    required String label,
    bool isEnabled = true,
    VoidCallback? onTap,
  }) {
    return AppFilterChip(
      key: key,
      label: label,
      isSelected: true,
      isEnabled: isEnabled,
      variant: AppFilterChipVariant.active,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool effectiveEnabled = isEnabled && onTap != null;
    
    return GestureDetector(
      onTap: effectiveEnabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: _getBackgroundColor(effectiveEnabled),
          borderRadius: BorderRadius.circular(borderRadius ?? _getBorderRadius()),
          border: _getBorder(),
          gradient: _getGradient(effectiveEnabled),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: _getTextColor(effectiveEnabled),
            fontSize: _getFontSize(),
            fontWeight: _getFontWeight(),
            fontFamily: 'Inter',
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Color _getBackgroundColor(bool enabled) {
    if (backgroundColor != null) return backgroundColor!;
    
    switch (variant) {
      case AppFilterChipVariant.selected:
        return enabled 
            ? AppColors.primary.withValues(alpha: 0.1) 
            : AppColors.grey200;
      case AppFilterChipVariant.active:
        return Colors.transparent;
      case AppFilterChipVariant.disabled:
        return AppColors.grey100;
      default:
        return enabled 
            ? AppColors.surface 
            : AppColors.grey100;
    }
  }

  Gradient? _getGradient(bool enabled) {
    if (variant == AppFilterChipVariant.active && enabled) {
      return const LinearGradient(
        colors: [AppColors.primary, AppColors.secondary],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    return null;
  }

  Border? _getBorder() {
    switch (variant) {
      case AppFilterChipVariant.outlined:
        return Border.all(
          color: isSelected 
              ? AppColors.primary
              : AppColors.grey300,
          width: isSelected ? 2 : 1,
        );
      case AppFilterChipVariant.size:
      case AppFilterChipVariant.kyHan:
        return Border.all(
          color: isSelected 
              ? AppColors.primary 
              : AppColors.grey200,
          width: isSelected ? 2 : 1,
        );
      case AppFilterChipVariant.selected:
      case AppFilterChipVariant.active:
      case AppFilterChipVariant.disabled:
        return null;
    }
  }

  Color _getTextColor(bool enabled) {
    if (textColor != null) return textColor!;
    
    if (!enabled) {
      return AppColors.grey400;
    }
    
    if (variant == AppFilterChipVariant.active && isSelected) {
      return Colors.white;
    }
    
    if (variant == AppFilterChipVariant.selected) {
      return AppColors.primary;
    }
    
    return AppColors.textPrimary;
  }

  double _getFontSize() {
    switch (variant) {
      case AppFilterChipVariant.size:
        return 14;
      case AppFilterChipVariant.kyHan:
        return 13;
      default:
        return 14;
    }
  }

  FontWeight _getFontWeight() {
    switch (variant) {
      case AppFilterChipVariant.selected:
      case AppFilterChipVariant.active:
        return FontWeight.w600;
      default:
        return FontWeight.w500;
    }
  }

  double _getBorderRadius() {
    switch (variant) {
      case AppFilterChipVariant.size:
        return 8;
      case AppFilterChipVariant.kyHan:
        return 20;
      default:
        return 8;
    }
  }
}

/// AppFilterChipGroup - Group of filter chips
/// 
/// Usage:
/// ```dart
/// AppFilterChipGroup(
///   chips: [
///     AppFilterChip.size(label: 'S', isSelected: true),
///     AppFilterChip.size(label: 'M'),
///     AppFilterChip.size(label: 'L'),
///   ],
///   onSelected: (index) {},
/// )
/// ```
class AppFilterChipGroup extends StatelessWidget {
  /// List of chips to display
  final List<AppFilterChip> chips;
  
  /// Whether to wrap chips to multiple lines
  final bool wrap;
  
  /// Spacing between chips
  final double spacing;
  
  /// Run spacing for wrapped chips
  final double runSpacing;

  const AppFilterChipGroup({
    super.key,
    required this.chips,
    this.wrap = true,
    this.spacing = 8,
    this.runSpacing = 8,
  });

  @override
  Widget build(BuildContext context) {
    if (wrap) {
      return Wrap(
        spacing: spacing,
        runSpacing: runSpacing,
        children: chips,
      );
    }
    
    return Row(
      children: chips.map((chip) {
        final index = chips.indexOf(chip);
        return Padding(
          padding: EdgeInsets.only(
            right: index < chips.length - 1 ? spacing : 0,
          ),
          child: chip,
        );
      }).toList(),
    );
  }
}
