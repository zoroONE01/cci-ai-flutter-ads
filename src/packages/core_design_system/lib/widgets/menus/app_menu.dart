import 'package:flutter/material.dart';
import '../../constants/constants.dart';
import '../icons/app_icon.dart';

/// Menu item data model
class AppMenuItem {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool isSelected;
  final String? badge;

  const AppMenuItem({
    required this.label,
    this.icon,
    this.onTap,
    this.isSelected = false,
    this.badge,
  });
}

/// App text menu widget - Menu with text items
class AppTextMenu extends StatelessWidget {
  const AppTextMenu({
    super.key,
    required this.items,
    this.selectedIndex,
    this.onItemSelected,
    this.variant = AppTextMenuVariant.horizontal,
  });

  /// Menu items
  final List<AppMenuItem> items;

  /// Currently selected index
  final int? selectedIndex;

  /// Callback when item is selected
  final ValueChanged<int>? onItemSelected;

  /// Menu variant
  final AppTextMenuVariant variant;

  @override
  Widget build(BuildContext context) {
    switch (variant) {
      case AppTextMenuVariant.horizontal:
        return _buildHorizontalMenu();
      case AppTextMenuVariant.vertical:
        return _buildVerticalMenu();
      case AppTextMenuVariant.expanded:
        return _buildExpandedMenu();
    }
  }

  Widget _buildHorizontalMenu() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return _buildMenuItem(item, index);
        }).toList(),
      ),
    );
  }

  Widget _buildVerticalMenu() {
    return Column(
      children: items.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        return _buildMenuItem(item, index);
      }).toList(),
    );
  }

  Widget _buildExpandedMenu() {
    return ExpansionTile(
      title: Text(
        items.first.label,
        style: const TextStyle(
          fontSize: AppTypography.fontSize14,
          fontWeight: AppTypography.medium,
          color: AppColors.textPrimary,
        ),
      ),
      children: items.skip(1).toList().asMap().entries.map((entry) {
        final index = entry.key + 1;
        final item = entry.value;
        return _buildMenuItem(item, index);
      }).toList(),
    );
  }

  Widget _buildMenuItem(AppMenuItem item, int index) {
    final isSelected = selectedIndex == index || item.isSelected;
    
    return GestureDetector(
      onTap: () {
        onItemSelected?.call(index);
        item.onTap?.call();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : null,
          border: isSelected 
              ? Border(bottom: BorderSide(color: AppColors.primary, width: 2))
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.icon != null) ...[
              Icon(
                item.icon,
                size: AppSpacing.iconSm,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Text(
              item.label,
              style: TextStyle(
                fontSize: AppTypography.fontSize14,
                fontWeight: isSelected ? AppTypography.semiBold : AppTypography.regular,
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
            if (item.badge != null) ...[
              const SizedBox(width: AppSpacing.xxs),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  item.badge!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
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

/// Menu variant types
enum AppTextMenuVariant {
  horizontal,
  vertical,
  expanded,
}

/// App menu widget - General purpose menu
class AppMenu extends StatelessWidget {
  const AppMenu({
    super.key,
    required this.items,
    this.onItemSelected,
    this.selectedIndex,
  });

  final List<AppMenuItem> items;
  final ValueChanged<int>? onItemSelected;
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        final isSelected = selectedIndex == index || item.isSelected;

        return ListTile(
          leading: item.icon != null
              ? Icon(
                  item.icon,
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                )
              : null,
          title: Text(
            item.label,
            style: TextStyle(
              color: isSelected ? AppColors.primary : AppColors.textPrimary,
              fontWeight: isSelected ? AppTypography.semiBold : AppTypography.regular,
            ),
          ),
          trailing: item.badge != null
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.badge!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              : const Icon(Icons.chevron_right, color: AppColors.grey400),
          selected: isSelected,
          selectedTileColor: AppColors.primary.withValues(alpha: 0.1),
          onTap: () {
            onItemSelected?.call(index);
            item.onTap?.call();
          },
        );
      }).toList(),
    );
  }
}

/// Right side menu (drawer or action menu)
class AppRightMenu extends StatelessWidget {
  const AppRightMenu({
    super.key,
    required this.items,
    this.title,
    this.onClose,
  });

  final List<AppMenuItem> items;
  final String? title;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            if (title != null)
              AppMenuHeader(
                title: title!,
                showBackButton: false,
                actions: onClose != null
                    ? [
                        IconButton(
                          onPressed: onClose,
                          icon: const Icon(Icons.close),
                        ),
                      ]
                    : null,
              ),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ListTile(
                    leading: item.icon != null ? Icon(item.icon) : null,
                    title: Text(item.label),
                    trailing: item.badge != null
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              item.badge!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          )
                        : null,
                    onTap: item.onTap,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Brand menu with icons
class AppBrandMenuIcon extends StatelessWidget {
  const AppBrandMenuIcon({
    super.key,
    required this.brands,
    this.onBrandSelected,
    this.selectedBrandIndex,
  });

  final List<String> brands;
  final ValueChanged<int>? onBrandSelected;
  final int? selectedBrandIndex;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: brands.asMap().entries.map((entry) {
          final index = entry.key;
          final brand = entry.value;
          final isSelected = selectedBrandIndex == index;

          return GestureDetector(
            onTap: () => onBrandSelected?.call(index),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              margin: const EdgeInsets.only(right: AppSpacing.sm),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.grey200,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppBrandIcon(
                    size: AppSpacing.iconSm,
                    color: isSelected ? Colors.white : null,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    brand,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontSize: AppTypography.fontSize14,
                      fontWeight: AppTypography.medium,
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

/// Header widget for menu/drawer
class AppMenuHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppMenuHeader({
    super.key,
    required this.title,
    this.showBackButton = false,
    this.onBack,
    this.actions,
  });

  final String title;
  final bool showBackButton;
  final VoidCallback? onBack;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      leading: showBackButton
          ? IconButton(
              onPressed: onBack ?? () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
            )
          : null,
      title: Text(title),
      centerTitle: true,
      actions: actions,
    );
  }
}