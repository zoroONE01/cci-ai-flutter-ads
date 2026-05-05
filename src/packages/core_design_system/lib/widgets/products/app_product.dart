import 'package:flutter/material.dart';
import '../../constants/constants.dart';
import '../badges/app_badge.dart';

/// Product listing item widget
class AppProductListing extends StatelessWidget {
  const AppProductListing({
    super.key,
    required this.products,
    this.columnCount = 2,
    this.onProductTap,
    this.onAddToCart,
  });

  final List<AppProductItem> products;
  final int columnCount;
  final Function(AppProductItem)? onProductTap;
  final Function(AppProductItem)? onAddToCart;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columnCount,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
        childAspectRatio: 0.65,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        return AppProductCard(
          product: products[index],
          onTap: () => onProductTap?.call(products[index]),
          onAddToCart: () => onAddToCart?.call(products[index]),
        );
      },
    );
  }
}

/// Product item data model
class AppProductItem {
  final String id;
  final String name;
  final String? subtitle;
  final String imageUrl;
  final String price;
  final String? originalPrice;
  final bool isFavorite;
  final bool isVip;
  final bool isDiscount;
  final String? discountPercent;
  final bool isFreeShipping;

  const AppProductItem({
    required this.id,
    required this.name,
    this.subtitle,
    required this.imageUrl,
    required this.price,
    this.originalPrice,
    this.isFavorite = false,
    this.isVip = false,
    this.isDiscount = false,
    this.discountPercent,
    this.isFreeShipping = false,
  });
}

/// Product card widget
class AppProductCard extends StatelessWidget {
  const AppProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onAddToCart,
    this.showAddToCartButton = true,
  });

  final AppProductItem product;
  final VoidCallback? onTap;
  final VoidCallback? onAddToCart;
  final bool showAddToCartButton;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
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
            // Image section
            _buildImageSection(),
            // Info section
            _buildInfoSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Expanded(
      child: Stack(
        children: [
          // Product image
          Positioned.fill(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppSpacing.radiusSm),
                topRight: Radius.circular(AppSpacing.radiusSm),
              ),
              child: Image.network(
                product.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.grey100,
                  child: const Icon(
                    Icons.image_outlined,
                    color: AppColors.grey400,
                    size: 48,
                  ),
                ),
              ),
            ),
          ),
          // Badges
          Positioned(
            top: AppSpacing.xxs,
            left: AppSpacing.xxs,
            child: Column(
              children: [
                if (product.isVip) ...[
                  const AppVipBadge(size: AppBadgeSize.small),
                  const SizedBox(height: AppSpacing.xxs),
                ],
                if (product.isDiscount && product.discountPercent != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '-${product.discountPercent}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Free shipping badge
          if (product.isFreeShipping)
            Positioned(
              bottom: AppSpacing.xxs,
              left: AppSpacing.xxs,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'Freeship',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          // Favorite button
          Positioned(
            top: AppSpacing.xxs,
            right: AppSpacing.xxs,
            child: GestureDetector(
              onTap: () {
                // Toggle favorite
              },
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  product.isFavorite
                      ? Icons.favorite
                      : Icons.favorite_border,
                  size: AppSpacing.iconXs,
                  color: product.isFavorite
                      ? AppColors.primary
                      : AppColors.grey400,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product name
          Text(
            product.name,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppTypography.fontSize13,
              fontWeight: AppTypography.medium,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (product.subtitle != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              product.subtitle!,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppTypography.fontSize11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          // Price
          Row(
            children: [
              Text(
                product.price,
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: AppTypography.fontSize14,
                  fontWeight: AppTypography.bold,
                ),
              ),
              if (product.originalPrice != null) ...[
                const SizedBox(width: AppSpacing.xxs),
                Text(
                  product.originalPrice!,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppTypography.fontSize10,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ],
          ),
          if (showAddToCartButton) ...[
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              height: 28,
              child: ElevatedButton(
                onPressed: onAddToCart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                child: Text(
                  'Thêm vào giỏ',
                  style: TextStyle(
                    fontSize: AppTypography.fontSize11,
                    fontWeight: AppTypography.medium,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Horizontal product list (scrollable)
class AppProductListHorizontal extends StatelessWidget {
  const AppProductListHorizontal({
    super.key,
    required this.products,
    this.onProductTap,
    this.onSeeAll,
  });

  final List<AppProductItem> products;
  final Function(AppProductItem)? onProductTap;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return Container(
            width: 160,
            margin: EdgeInsets.only(
              right: AppSpacing.sm,
              left: index == 0 ? 0 : 0,
            ),
            child: AppProductCard(
              product: product,
              onTap: () => onProductTap?.call(product),
              showAddToCartButton: false,
            ),
          );
        },
      ),
    );
  }
}

/// Product detail information widget
class AppProductDetailInfo extends StatelessWidget {
  const AppProductDetailInfo({
    super.key,
    required this.product,
    this.showDivider = true,
  });

  final AppProductItem product;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (showDivider) Divider(height: 1, color: AppColors.grey200),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name
              Text(
                product.name,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppTypography.fontSize16,
                  fontWeight: AppTypography.medium,
                ),
              ),
              if (product.subtitle != null) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  product.subtitle!,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppTypography.fontSize13,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              // Price row
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    product.price,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: AppTypography.fontSize22,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                  if (product.originalPrice != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      product.originalPrice!,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppTypography.fontSize14,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}