import 'package:flutter/material.dart';
import '../../constants/constants.dart';

/// Order listing item widget
class AppOrderListing extends StatelessWidget {
  const AppOrderListing({
    super.key,
    required this.orders,
    this.onOrderTap,
    this.onCancelOrder,
  });

  final List<AppOrderItem> orders;
  final Function(AppOrderItem)? onOrderTap;
  final Function(AppOrderItem)? onCancelOrder;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: orders.map((order) {
        return AppOrderCard(
          order: order,
          onTap: () => onOrderTap?.call(order),
          onCancel: () => onCancelOrder?.call(order),
        );
      }).toList(),
    );
  }
}

/// Order item data model
class AppOrderItem {
  final String id;
  final String orderNumber;
  final DateTime orderDate;
  final List<AppOrderProduct> products;
  final double totalAmount;
  final String status;
  final Color? statusColor;

  const AppOrderItem({
    required this.id,
    required this.orderNumber,
    required this.orderDate,
    required this.products,
    required this.totalAmount,
    required this.status,
    this.statusColor,
  });
}

/// Order product item
class AppOrderProduct {
  final String name;
  final String imageUrl;
  final int quantity;
  final String price;

  const AppOrderProduct({
    required this.name,
    required this.imageUrl,
    required this.quantity,
    required this.price,
  });
}

/// Order card widget
class AppOrderCard extends StatelessWidget {
  const AppOrderCard({
    super.key,
    required this.order,
    this.onTap,
    this.onCancel,
  });

  final AppOrderItem order;
  final VoidCallback? onTap;
  final VoidCallback? onCancel;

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
            // Order header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Đơn hàng #${order.orderNumber}',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppTypography.fontSize14,
                    fontWeight: AppTypography.semiBold,
                  ),
                ),
                _buildStatusBadge(),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            // Order date
            Text(
              _formatDate(order.orderDate),
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppTypography.fontSize12,
              ),
            ),
            const Divider(height: AppSpacing.lg),
            // Products
            ...order.products.map((product) => _buildProductRow(product)),
            const Divider(height: AppSpacing.lg),
            // Total and actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tổng cộng',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppTypography.fontSize12,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      _formatPrice(order.totalAmount),
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: AppTypography.fontSize16,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                  ],
                ),
                if (order.status == 'pending' && onCancel != null)
                  TextButton(
                    onPressed: onCancel,
                    child: Text(
                      'Hủy đơn',
                      style: TextStyle(
                        color: AppColors.error,
                        fontSize: AppTypography.fontSize13,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: (order.statusColor ?? AppColors.primary).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Text(
        order.status,
        style: TextStyle(
          color: order.statusColor ?? AppColors.primary,
          fontSize: AppTypography.fontSize11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildProductRow(AppOrderProduct product) {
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
                errorBuilder: (_, __, ___) => const Icon(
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatPrice(double price) {
    return '${price.toStringAsFixed(0)}đ';
  }
}

/// Oder listing (typo from Figma, but keeping for compatibility)
class AppOderListing extends AppOrderListing {
  const AppOderListing({
    super.key,
    required super.orders,
    super.onOrderTap,
    super.onCancelOrder,
  });
}

/// Order listing variant with same name
class AppOrderlisting extends AppOrderListing {
  const AppOrderlisting({
    super.key,
    required super.orders,
    super.onOrderTap,
    super.onCancelOrder,
  });
}
