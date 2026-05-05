import 'package:flutter/material.dart';
import '../../constants/constants.dart';

/// Tab item data model
class AppTabItem {
  final String label;
  final Widget? icon;
  final VoidCallback? onTap;
  final bool isSelected;

  const AppTabItem({
    required this.label,
    this.icon,
    this.onTap,
    this.isSelected = false,
  });
}

/// App tab section widget - Tab container for content sections
class AppTabSection extends StatelessWidget {
  const AppTabSection({
    super.key,
    required this.tabs,
    this.selectedIndex = 0,
    this.onTabSelected,
    this.variant = AppTabSectionVariant.standard,
  });

  /// Tab items
  final List<AppTabItem> tabs;

  /// Currently selected tab index
  final int selectedIndex;

  /// Callback when tab is selected
  final ValueChanged<int>? onTabSelected;

  /// Tab section variant
  final AppTabSectionVariant variant;

  @override
  Widget build(BuildContext context) {
    switch (variant) {
      case AppTabSectionVariant.standard:
        return _buildStandardTabs();
      case AppTabSectionVariant.pill:
        return _buildPillTabs();
      case AppTabSectionVariant.underline:
        return _buildUnderlineTabs();
    }
  }

  Widget _buildStandardTabs() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.grey200),
        ),
      ),
      child: Row(
        children: tabs.asMap().entries.map((entry) {
          final index = entry.key;
          final tab = entry.value;
          final isSelected = selectedIndex == index || tab.isSelected;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                onTabSelected?.call(index);
                tab.onTap?.call();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected ? AppColors.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (tab.icon != null) ...[
                      tab.icon!,
                      const SizedBox(height: AppSpacing.xxs),
                    ],
                    Text(
                      tab.label,
                      style: TextStyle(
                        fontSize: AppTypography.fontSize14,
                        fontWeight: isSelected 
                            ? AppTypography.semiBold 
                            : AppTypography.regular,
                        color: isSelected 
                            ? AppColors.primary 
                            : AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPillTabs() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: tabs.asMap().entries.map((entry) {
          final index = entry.key;
          final tab = entry.value;
          final isSelected = selectedIndex == index || tab.isSelected;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                onTabSelected?.call(index);
                tab.onTap?.call();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.surface : null,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (tab.icon != null) ...[
                      Icon(
                        tab.icon as IconData?,
                        size: AppSpacing.iconSm,
                        color: isSelected 
                            ? AppColors.primary 
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                    ],
                    Flexible(
                      child: Text(
                        tab.label,
                        style: TextStyle(
                          fontSize: AppTypography.fontSize13,
                          fontWeight: isSelected 
                              ? AppTypography.semiBold 
                              : AppTypography.regular,
                          color: isSelected 
                              ? AppColors.primary 
                              : AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildUnderlineTabs() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.grey200),
        ),
      ),
      child: Row(
        children: tabs.asMap().entries.map((entry) {
          final index = entry.key;
          final tab = entry.value;
          final isSelected = selectedIndex == index || tab.isSelected;

          return GestureDetector(
            onTap: () {
              onTabSelected?.call(index);
              tab.onTap?.call();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isSelected ? AppColors.primary : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (tab.icon != null) ...[
                    Icon(
                      tab.icon as IconData?,
                      size: AppSpacing.iconSm,
                      color: isSelected 
                          ? AppColors.primary 
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                  ],
                  Text(
                    tab.label,
                    style: TextStyle(
                      fontSize: AppTypography.fontSize14,
                      fontWeight: isSelected 
                          ? AppTypography.semiBold 
                          : AppTypography.regular,
                      color: isSelected 
                          ? AppColors.primary 
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Tab section variant types
enum AppTabSectionVariant {
  /// Standard fixed tabs
  standard,
  
  /// Pill style tabs
  pill,
  
  /// Underline tabs
  underline,
}

/// Tab bar with icons
class AppIconTabBar extends StatelessWidget {
  const AppIconTabBar({
    super.key,
    required this.tabs,
    this.selectedIndex = 0,
    this.onTabSelected,
  });

  final List<AppTabItem> tabs;
  final int selectedIndex;
  final ValueChanged<int>? onTabSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: tabs.asMap().entries.map((entry) {
        final index = entry.key;
        final tab = entry.value;
        final isSelected = selectedIndex == index || tab.isSelected;

        return GestureDetector(
          onTap: () {
            onTabSelected?.call(index);
            tab.onTap?.call();
          },
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: isSelected 
                  ? AppColors.primary.withValues(alpha: 0.1) 
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (tab.icon != null)
                  tab.icon!
                else
                  Icon(
                    Icons.circle,
                    size: AppSpacing.iconXs,
                    color: isSelected 
                        ? AppColors.primary 
                        : AppColors.grey400,
                  ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  tab.label,
                  style: TextStyle(
                    fontSize: AppTypography.fontSize10,
                    fontWeight: isSelected 
                        ? AppTypography.semiBold 
                        : AppTypography.regular,
                    color: isSelected 
                        ? AppColors.primary 
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}