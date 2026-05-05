import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

/// List tile variant types
enum AppListTileVariant {
  /// Standard list item
  standard,
  
  /// Product list item with image
  product,
  
  /// Order list item
  order,
  
  /// Notification list item
  notification,
}

/// AppListTile - List item widget for various use cases
/// 
/// Supports multiple variants:
/// - Standard: Simple text list item
/// - Product: Product card in list with image, title, price
/// - Order: Order item with status
/// - Notification: Notification item with icon
/// 
/// Usage:
/// ```dart
/// AppListTile.product(
///   title: 'Tên sản phẩm',
///   subtitle: 'Mô tả ngắn',
///   imageUrl: 'https://...',
///   price: '250.000đ',
///   onTap: () {},
/// )
/// ```
class AppListTile extends StatelessWidget {
  /// List tile variant
  final AppListTileVariant variant;
  
  /// Primary text (title)
  final String? title;
  
  /// Secondary text (subtitle)
  final String? subtitle;
  
  /// Tertiary text (trailing info)
  final String? trailing;
  
  /// Leading widget or image URL
  final String? imageUrl;
  
  /// Leading icon
  final IconData? leadingIcon;
  
  /// Price text (for product variant)
  final String? price;
  
  /// Original price (for product with discount)
  final String? originalPrice;
  
  /// Badge/count (for notification variant)
  final int? badgeCount;
  
  /// Status text (for order variant)
  final String? status;
  
  /// Status color (for order variant)
  final Color? statusColor;
  
  /// On tap callback
  final VoidCallback? onTap;
  
  /// On trailing tap callback
  final VoidCallback? onTrailingTap;
  
  /// Whether to show divider
  final bool showDivider;
  
  /// Custom leading widget
  final Widget? leading;
  
  /// Custom trailing widget
  final Widget? trailingWidget;

  const AppListTile({
    super.key,
    this.variant = AppListTileVariant.standard,
    this.title,
    this.subtitle,
    this.trailing,
    this.imageUrl,
    this.leadingIcon,
    this.price,
    this.originalPrice,
    this.badgeCount,
    this.status,
    this.statusColor,
    this.onTap,
    this.onTrailingTap,
    this.showDivider = true,
    this.leading,
    this.trailingWidget,
  });

  /// Factory for product list item
  factory AppListTile.product({
    Key? key,
    required String title,
    String? subtitle,
    String? imageUrl,
    String? price,
    String? originalPrice,
    VoidCallback? onTap,
    VoidCallback? onTrailingTap,
    bool showDivider = true,
  }) {
    return AppListTile(
      key: key,
      variant: AppListTileVariant.product,
      title: title,
      subtitle: subtitle,
      imageUrl: imageUrl,
      price: price,
      originalPrice: originalPrice,
      onTap: onTap,
      onTrailingTap: onTrailingTap,
      showDivider: showDivider,
    );
  }

  /// Factory for order list item
  factory AppListTile.order({
    Key? key,
    required String title,
    String? subtitle,
    String? status,
    Color? statusColor,
    String? trailing,
    VoidCallback? onTap,
    bool showDivider = true,
  }) {
    return AppListTile(
      key: key,
      variant: AppListTileVariant.order,
      title: title,
      subtitle: subtitle,
      status: status,
      statusColor: statusColor,
      trailing: trailing,
      onTap: onTap,
      showDivider: showDivider,
    );
  }

  /// Factory for notification list item
  factory AppListTile.notification({
    Key? key,
    required String title,
    String? subtitle,
    IconData? leadingIcon,
    int? badgeCount,
    VoidCallback? onTap,
    bool showDivider = true,
  }) {
    return AppListTile(
      key: key,
      variant: AppListTileVariant.notification,
      title: title,
      subtitle: subtitle,
      leadingIcon: leadingIcon,
      badgeCount: badgeCount,
      onTap: onTap,
      showDivider: showDivider,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLeading(),
                const SizedBox(width: 12),
                Expanded(child: _buildContent()),
                _buildTrailing(),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: AppColors.grey200,
          ),
      ],
    );
  }

  Widget _buildLeading() {
    if (leading != null) return leading!;
    
    switch (variant) {
      case AppListTileVariant.product:
        return _buildProductImage();
      case AppListTileVariant.notification:
        return _buildNotificationIcon();
      default:
        return _buildStandardLeading();
    }
  }

  Widget _buildProductImage() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: AppColors.grey100,
      ),
      child: imageUrl != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.image_not_supported_outlined,
                  color: AppColors.grey400,
                ),
              ),
            )
          : const Icon(
              Icons.image_outlined,
              color: AppColors.grey400,
              size: 32,
            ),
    );
  }

  Widget _buildNotificationIcon() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        leadingIcon ?? Icons.notifications_outlined,
        color: AppColors.primary,
        size: 24,
      ),
    );
  }

  Widget _buildStandardLeading() {
    if (leadingIcon != null) {
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.grey100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          leadingIcon,
          color: AppColors.textSecondary,
          size: 20,
        ),
      );
    }
    return const SizedBox(width: 40);
  }

  Widget _buildContent() {
    switch (variant) {
      case AppListTileVariant.product:
        return _buildProductContent();
      case AppListTileVariant.order:
        return _buildOrderContent();
      case AppListTileVariant.notification:
        return _buildNotificationContent();
      default:
        return _buildStandardContent();
    }
  }

  Widget _buildProductContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title ?? '',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        if (price != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                price!,
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (originalPrice != null) ...[
                const SizedBox(width: 8),
                Text(
                  originalPrice!,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildOrderContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title ?? '',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
        if (status != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: (statusColor ?? AppColors.primary).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              status!,
              style: TextStyle(
                color: statusColor ?? AppColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNotificationContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title ?? '',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (badgeCount != null && badgeCount! > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badgeCount! > 99 ? '99+' : badgeCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }

  Widget _buildStandardContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Text(
            title!,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTrailing() {
    if (trailingWidget != null) return trailingWidget!;
    
    if (trailing != null) {
      return GestureDetector(
        onTap: onTrailingTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              trailing!,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right,
              color: AppColors.grey400,
              size: 20,
            ),
          ],
        ),
      );
    }
    
    if (variant == AppListTileVariant.product && onTrailingTap != null) {
      return GestureDetector(
        onTap: onTrailingTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Text(
            'Chọn',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }
    
    return const SizedBox.shrink();
  }
}
