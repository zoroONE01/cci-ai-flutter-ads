import 'package:flutter/material.dart';
import '../../constants/constants.dart';

/// App footer widget - Standard app footer
class AppFooter extends StatelessWidget {
  const AppFooter({
    super.key,
    this.copyright,
    this.links,
    this.showDivider = true,
    this.padding,
  });

  /// Copyright text
  final String? copyright;

  /// Footer links
  final List<AppFooterLink>? links;

  /// Whether to show top divider
  final bool showDivider;

  /// Padding
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (showDivider) Divider(height: 1, color: AppColors.grey200),
        Container(
          width: double.infinity,
          padding: padding ?? const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              if (links != null && links!.isNotEmpty) ...[
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.sm,
                  children: links!
                      .map((link) => GestureDetector(
                            onTap: link.onTap,
                            child: Text(
                              link.label,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: AppTypography.fontSize12,
                                decoration: link.isUnderlined
                                    ? TextDecoration.underline
                                    : null,
                              ),
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (copyright != null)
                Text(
                  copyright!,
                  style: TextStyle(
                    color: AppColors.grey400,
                    fontSize: AppTypography.fontSize12,
                  ),
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Footer link data model
class AppFooterLink {
  final String label;
  final VoidCallback? onTap;
  final bool isUnderlined;

  const AppFooterLink({
    required this.label,
    this.onTap,
    this.isUnderlined = false,
  });
}

/// App social footer with social media icons
class AppSocialFooter extends StatelessWidget {
  const AppSocialFooter({
    super.key,
    this.socialLinks,
    this.copyright,
  });

  final List<AppSocialLink>? socialLinks;
  final String? copyright;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          // Social icons
          if (socialLinks != null && socialLinks!.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: socialLinks!
                  .map((link) => Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        child: GestureDetector(
                          onTap: link.onTap,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: link.backgroundColor ?? AppColors.grey100,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              link.icon,
                              size: AppSpacing.iconSm,
                              color: link.iconColor ?? AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ))
                  .toList(),
            ),
          if (socialLinks != null && socialLinks!.isNotEmpty)
            const SizedBox(height: AppSpacing.md),
          // Copyright
          if (copyright != null)
            Text(
              copyright!,
              style: TextStyle(
                color: AppColors.grey400,
                fontSize: AppTypography.fontSize12,
              ),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}

/// Social link data model
class AppSocialLink {
  final IconData icon;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? iconColor;

  const AppSocialLink({
    required this.icon,
    this.onTap,
    this.backgroundColor,
    this.iconColor,
  });
}

/// App footer navigation bar (bottom nav)
class AppFooterNavBar extends StatelessWidget {
  const AppFooterNavBar({
    super.key,
    required this.items,
    this.selectedIndex = 0,
    this.onItemSelected,
    this.showSafeArea = true,
  });

  final List<AppFooterNavItem> items;
  final int selectedIndex;
  final ValueChanged<int>? onItemSelected;
  final bool showSafeArea;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isSelected = selectedIndex == index;

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  onItemSelected?.call(index);
                  item.onTap?.call();
                },
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            isSelected ? item.activeIcon : item.icon,
                            size: AppSpacing.iconMd,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                          if (item.badgeCount != null &&
                              item.badgeCount! > 0)
                            Positioned(
                              right: -6,
                              top: -4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.error,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  item.badgeCount! > 99
                                      ? '99+'
                                      : item.badgeCount.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        item.label,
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
              ),
            );
          }).toList(),
        ),
      ),
    );

    return showSafeArea ? SafeArea(bottom: false, child: content) : content;
  }
}

/// Footer navigation item data model
class AppFooterNavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final VoidCallback? onTap;
  final int? badgeCount;

  const AppFooterNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.onTap,
    this.badgeCount,
  });
}