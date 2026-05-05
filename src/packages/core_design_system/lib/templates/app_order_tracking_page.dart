// ─────────────────────────────────────────────────────────────────
// app_order_tracking_page.dart — Template Layer Widget
// Order tracking page with tabbed order list
// Design tokens: primary=#F21E78, surface=#F5F7FD
// ─────────────────────────────────────────────────────────────────

library app_order_tracking_page;

import 'package:flutter/material.dart';
import '../constants/constants.dart';

/// Order status enum
enum OrderStatus {
  all,
  pendingPayment,
  pendingConfirm,
  shipping,
  delivered,
  cancelled,
}

/// Extension for OrderStatus to get display properties
extension OrderStatusExtension on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.all:
        return 'Tất cả';
      case OrderStatus.pendingPayment:
        return 'Chờ thanh toán';
      case OrderStatus.pendingConfirm:
        return 'Chờ xác nhận';
      case OrderStatus.shipping:
        return 'Đang giao';
      case OrderStatus.delivered:
        return 'Đã giao';
      case OrderStatus.cancelled:
        return 'Đã hủy';
    }
  }

  Color get color {
    switch (this) {
      case OrderStatus.all:
        return AppColors.textPrimary;
      case OrderStatus.pendingPayment:
        return AppColors.warning;
      case OrderStatus.pendingConfirm:
        return AppColors.info;
      case OrderStatus.shipping:
        return AppColors.secondary;
      case OrderStatus.delivered:
        return AppColors.success;
      case OrderStatus.cancelled:
        return AppColors.error;
    }
  }

  String? get filterValue {
    switch (this) {
      case OrderStatus.all:
        return null;
      case OrderStatus.pendingPayment:
        return 'pending_payment';
      case OrderStatus.pendingConfirm:
        return 'pending_confirm';
      case OrderStatus.shipping:
        return 'shipping';
      case OrderStatus.delivered:
        return 'delivered';
      case OrderStatus.cancelled:
        return 'cancelled';
    }
  }
}

/// Tab data for order tracking tabs
class AppOrderTrackingTab {
  final OrderStatus status;
  final int count;

  const AppOrderTrackingTab({
    required this.status,
    this.count = 0,
  });
}

/// Order item data model
class AppOrderTrackingItem {
  final String orderId;
  final String shopName;
  final String shopLogo;
  final DateTime orderDate;
  final OrderStatus status;
  final int totalItems;
  final String totalPrice;
  final List<AppOrderTrackingProduct> items;
  final String? trackingNumber;
  final DateTime? estimatedDelivery;

  const AppOrderTrackingItem({
    required this.orderId,
    required this.shopName,
    required this.shopLogo,
    required this.orderDate,
    required this.status,
    required this.totalItems,
    required this.totalPrice,
    required this.items,
    this.trackingNumber,
    this.estimatedDelivery,
  });
}

/// Order product item
class AppOrderTrackingProduct {
  final String name;
  final String imageUrl;
  final int quantity;
  final String price;

  const AppOrderTrackingProduct({
    required this.name,
    required this.imageUrl,
    required this.quantity,
    required this.price,
  });
}

/// AppOrderTrackingPage - Template layer widget
/// States: loading, empty, hasData, error
/// 
/// Usage:
/// ```dart
/// AppOrderTrackingPage(
///   tabs: [...],
///   selectedTab: 0,
///   onTabSelected: (index) {},
///   orders: [...],
///   isLoading: false,
///   onRefresh: () {},
///   onOrderTap: (order) {},
/// )
/// ```
class AppOrderTrackingPage extends StatelessWidget {
  const AppOrderTrackingPage({
    super.key,
    required this.tabs,
    required this.selectedTab,
    required this.onTabSelected,
    required this.orders,
    this.isLoading = false,
    this.errorMessage,
    required this.onRefresh,
    required this.onOrderTap,
  });

  /// Tab items with status and count
  final List<AppOrderTrackingTab> tabs;

  /// Currently selected tab index
  final int selectedTab;

  /// Callback when tab is selected
  final ValueChanged<int> onTabSelected;

  /// List of orders to display
  final List<AppOrderTrackingItem> orders;

  /// Loading state
  final bool isLoading;

  /// Error message (if error state)
  final String? errorMessage;

  /// Pull-to-refresh callback
  final Future<void> Function() onRefresh;

  /// Callback when order is tapped
  final void Function(AppOrderTrackingItem order) onOrderTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Tab bar
        _buildTabBar(),
        // Content
        Expanded(
          child: _buildContent(),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: AppColors.surface,
      child: Row(
        children: tabs.asMap().entries.map((entry) {
          final index = entry.key;
          final tab = entry.value;
          final isSelected = selectedTab == index;

          return Expanded(
            child: GestureDetector(
              onTap: () => onTabSelected(index),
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
                    Text(
                      tab.status.label,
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
                    if (tab.count > 0) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary.withValues(alpha: 0.1)
                              : AppColors.grey100,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
                        ),
                        child: Text(
                          tab.count.toString(),
                          style: TextStyle(
                            fontSize: AppTypography.fontSize10,
                            fontWeight: AppTypography.medium,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildContent() {
    if (isLoading && orders.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      );
    }

    if (errorMessage != null && orders.isEmpty) {
      return _buildErrorState();
    }

    if (orders.isEmpty) {
      return _buildEmptyState();
    }

    return _buildOrderList();
  }

  Widget _buildOrderList() {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return _OrderCard(
            order: order,
            onTap: () => onOrderTap(order),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: AppSpacing.iconXl * 2,
              color: AppColors.grey300,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Không có đơn hàng',
              style: TextStyle(
                fontSize: AppTypography.fontSize16,
                fontWeight: AppTypography.semiBold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Danh sách đơn hàng của bạn đang trống',
              style: TextStyle(
                fontSize: AppTypography.fontSize14,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: AppSpacing.iconXl * 2,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Đã xảy ra lỗi',
              style: TextStyle(
                fontSize: AppTypography.fontSize16,
                fontWeight: AppTypography.semiBold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              errorMessage ?? 'Vui lòng thử lại sau',
              style: TextStyle(
                fontSize: AppTypography.fontSize14,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Order card widget
class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.onTap,
  });

  final AppOrderTrackingItem order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Shop header
            Row(
              children: [
                // Shop logo
                Container(
                  width: AppSpacing.avatarSm,
                  height: AppSpacing.avatarSm,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    color: AppColors.grey100,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    child: Image.network(
                      order.shopLogo,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.store_outlined,
                        color: AppColors.grey400,
                        size: AppSpacing.iconMd,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.shopName,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: AppTypography.fontSize14,
                          fontWeight: AppTypography.semiBold,
                        ),
                      ),
                      Text(
                        _formatDate(order.orderDate),
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppTypography.fontSize12,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status badge
                _StatusBadge(status: order.status),
              ],
            ),
            const Divider(height: AppSpacing.lg),
            // Products
            ...order.items.take(2).map((product) => _ProductRow(product: product)),
            if (order.items.length > 2) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                '+${order.items.length - 2} sản phẩm khác',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppTypography.fontSize12,
                ),
              ),
            ],
            const Divider(height: AppSpacing.lg),
            // Footer
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${order.totalItems} sản phẩm',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppTypography.fontSize12,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      order.totalPrice,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: AppTypography.fontSize16,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                  ],
                ),
                Icon(
                  Icons.chevron_right,
                  color: AppColors.grey400,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

/// Status badge widget
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final color = status.color;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontSize: AppTypography.fontSize11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Product row widget
class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.product});

  final AppOrderTrackingProduct product;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          // Product image
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
              color: AppColors.grey100,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
              child: Image.network(
                product.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.image_outlined,
                  color: AppColors.grey400,
                  size: 24,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          // Product info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppTypography.fontSize13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'x${product.quantity}',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppTypography.fontSize12,
                  ),
                ),
              ],
            ),
          ),
          // Price
          Text(
            product.price,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppTypography.fontSize13,
              fontWeight: AppTypography.medium,
            ),
          ),
        ],
      ),
    );
  }
}
