import 'package:flutter/material.dart';
import '../../constants/constants.dart';

/// Banner variant types
enum AppBannerVariant {
  /// Standard banner
  standard,
  
  /// Discount/promotion banner
  discount,
  
  /// Feature highlight banner
  featured,
  
  /// Brand banner
  brand,
}

/// App main banner widget - Hero banner for main content
class AppMainBanner extends StatelessWidget {
  const AppMainBanner({
    super.key,
    this.title,
    this.subtitle,
    this.imageUrl,
    this.backgroundColor,
    this.gradient,
    this.borderRadius,
    this.onTap,
    this.height = 180,
    this.child,
  });

  /// Banner title
  final String? title;

  /// Banner subtitle
  final String? subtitle;

  /// Banner image URL
  final String? imageUrl;

  /// Solid background color
  final Color? backgroundColor;

  /// Gradient background
  final Gradient? gradient;

  /// Border radius
  final double? borderRadius;

  /// Tap callback
  final VoidCallback? onTap;

  /// Banner height
  final double height;

  /// Custom content child
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: backgroundColor,
          gradient: gradient,
          borderRadius: BorderRadius.circular(borderRadius ?? AppSpacing.radiusMd),
          image: imageUrl != null
              ? DecorationImage(
                  image: NetworkImage(imageUrl!),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: child ?? _buildDefaultContent(),
      ),
    );
  }

  Widget _buildDefaultContent() {
    if (title == null && subtitle == null) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.black.withValues(alpha: 0.6),
            Colors.black.withValues(alpha: 0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(borderRadius ?? AppSpacing.radiusMd),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Text(
              title!,
              style: const TextStyle(
                color: Colors.white,
                fontSize: AppTypography.fontSize24,
                fontWeight: AppTypography.bold,
              ),
            ),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              subtitle!,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: AppTypography.fontSize14,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// App banner widget - General purpose banner
class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    this.title,
    this.subtitle,
    this.badge,
    this.imageUrl,
    this.backgroundColor,
    this.gradient,
    this.variant = AppBannerVariant.standard,
    this.onTap,
    this.height,
    this.actions,
  });

  /// Banner title
  final String? title;

  /// Banner subtitle
  final String? subtitle;

  /// Badge widget
  final Widget? badge;

  /// Banner image URL
  final String? imageUrl;

  /// Background color
  final Color? backgroundColor;

  /// Gradient background
  final Gradient? gradient;

  /// Banner variant
  final AppBannerVariant variant;

  /// Tap callback
  final VoidCallback? onTap;

  /// Custom height
  final double? height;

  /// Action widgets
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height ?? _getDefaultHeight(),
        width: double.infinity,
        decoration: BoxDecoration(
          color: backgroundColor ?? _getBackgroundColor(),
          gradient: gradient,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          image: imageUrl != null
              ? DecorationImage(
                  image: NetworkImage(imageUrl!),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: Stack(
          children: [
            // Content
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (badge != null) badge!,
                  const Spacer(),
                  if (title != null)
                    Text(
                      title!,
                      style: TextStyle(
                        color: _getTextColor(),
                        fontSize: AppTypography.fontSize18,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                  if (subtitle != null) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        color: _getTextColor().withValues(alpha: 0.8),
                        fontSize: AppTypography.fontSize14,
                      ),
                    ),
                  ],
                  if (actions != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: actions!
                          .map((action) => Padding(
                                padding: const EdgeInsets.only(right: AppSpacing.sm),
                                child: action,
                              ))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _getDefaultHeight() {
    switch (variant) {
      case AppBannerVariant.standard:
        return 120;
      case AppBannerVariant.discount:
        return 100;
      case AppBannerVariant.featured:
        return 160;
      case AppBannerVariant.brand:
        return 80;
    }
  }

  Color _getBackgroundColor() {
    switch (variant) {
      case AppBannerVariant.standard:
        return AppColors.grey100;
      case AppBannerVariant.discount:
        return AppColors.primary;
      case AppBannerVariant.featured:
        return AppColors.secondary;
      case AppBannerVariant.brand:
        return AppColors.surface;
    }
  }

  Color _getTextColor() {
    switch (variant) {
      case AppBannerVariant.standard:
      case AppBannerVariant.featured:
      case AppBannerVariant.brand:
        return AppColors.textPrimary;
      case AppBannerVariant.discount:
        return Colors.white;
    }
  }
}

/// Product banner with price display
class AppProductBanner extends StatelessWidget {
  const AppProductBanner({
    super.key,
    required this.title,
    this.subtitle,
    required this.price,
    this.originalPrice,
    this.imageUrl,
    this.badge,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final String price;
  final String? originalPrice;
  final String? imageUrl;
  final Widget? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background image
            if (imageUrl != null)
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  child: Image.network(
                    imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            
            // Gradient overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                    ],
                  ),
                ),
              ),
            ),
            
            // Badge
            if (badge != null)
              Positioned(
                top: AppSpacing.sm,
                left: AppSpacing.sm,
                child: badge!,
              ),
            
            // Content
            Positioned(
              bottom: AppSpacing.md,
              left: AppSpacing.md,
              right: AppSpacing.md,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: AppTypography.fontSize16,
                      fontWeight: AppTypography.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: AppTypography.fontSize12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Text(
                        price,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: AppTypography.fontSize18,
                          fontWeight: AppTypography.bold,
                        ),
                      ),
                      if (originalPrice != null) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          originalPrice!,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: AppTypography.fontSize12,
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
        ),
      ),
    );
  }
}

/// Promo code banner
class AppPromoBanner extends StatelessWidget {
  const AppPromoBanner({
    super.key,
    required this.code,
    this.description,
    this.expiryDate,
    this.onCopy,
  });

  final String code;
  final String? description;
  final String? expiryDate;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mã giảm giá',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: AppTypography.fontSize12,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  code,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: AppTypography.fontSize20,
                    fontWeight: AppTypography.bold,
                    letterSpacing: 2,
                  ),
                ),
                if (description != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    description!,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: AppTypography.fontSize12,
                    ),
                  ),
                ],
                if (expiryDate != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Hết hạn: $expiryDate',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: AppTypography.fontSize10,
                    ),
                  ),
                ],
              ],
            ),
          ),
          GestureDetector(
            onTap: onCopy,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: const Text(
                'Sao chép',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: AppTypography.fontSize14,
                  fontWeight: AppTypography.semiBold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}