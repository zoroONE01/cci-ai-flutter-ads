import 'package:flutter/material.dart';
import '../../constants/constants.dart';

/// App icon variants based on design system atoms
enum AppIconVariant {
  /// Standard icon
  standard,
  
  /// Outlined icon
  outlined,
  
  /// Filled icon
  filled,
  
  /// Rounded icon
  rounded,
}

/// Customizable icon widget conforming to design system governance
///
/// All colors use AppColors constants - no arbitrary color injection.
/// All sizing uses AppSpacing constants.
class AppIcon extends StatelessWidget {
  const AppIcon({
    super.key,
    required this.icon,
    this.variant = AppIconVariant.standard,
    this.size = AppSpacing.iconMd,
    this.color,
    this.onTap,
  });

  /// Icon data (from Icons class)
  final IconData icon;

  /// Icon variant
  final AppIconVariant variant;

  /// Icon size (uses AppSpacing icon constants)
  final double size;

  /// Icon color
  final Color? color;

  /// Tap callback
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppColors.textPrimary;
    
    Widget iconWidget = Icon(
      icon,
      size: size,
      color: effectiveColor,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: iconWidget,
      );
    }

    return iconWidget;
  }
}

/// Brand icon with primary color
class AppBrandIcon extends StatelessWidget {
  const AppBrandIcon({
    super.key,
    this.size = AppSpacing.iconMd,
    this.color,
    this.onTap,
  });

  final double size;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppIcon(
      icon: Icons.store_outlined,
      size: size,
      color: color ?? AppColors.primary,
      onTap: onTap,
    );
  }
}

/// Bag icon (shopping cart)
class AppBagIcon extends StatelessWidget {
  const AppBagIcon({
    super.key,
    this.size = AppSpacing.iconMd,
    this.color,
    this.badgeCount,
    this.onTap,
  });

  final double size;
  final Color? color;
  final int? badgeCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AppIcon(
          icon: Icons.shopping_bag_outlined,
          size: size,
          color: color,
          onTap: onTap,
        ),
        if (badgeCount != null && badgeCount! > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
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
          ),
      ],
    );
  }
}

/// Home icon
class AppHomeIcon extends StatelessWidget {
  const AppHomeIcon({
    super.key,
    this.size = AppSpacing.iconMd,
    this.color,
    this.onTap,
  });

  final double size;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppIcon(
      icon: Icons.home_outlined,
      size: size,
      color: color,
      onTap: onTap,
    );
  }
}

/// Chat icon (messages)
class AppChatIcon extends StatelessWidget {
  const AppChatIcon({
    super.key,
    this.size = AppSpacing.iconMd,
    this.color,
    this.badgeCount,
    this.onTap,
  });

  final double size;
  final Color? color;
  final int? badgeCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AppIcon(
          icon: Icons.chat_bubble_outline,
          size: size,
          color: color,
          onTap: onTap,
        ),
        if (badgeCount != null && badgeCount! > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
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
          ),
      ],
    );
  }
}

/// Profile icon (user account)
class AppProfileIcon extends StatelessWidget {
  const AppProfileIcon({
    super.key,
    this.size = AppSpacing.iconMd,
    this.color,
    this.onTap,
  });

  final double size;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppIcon(
      icon: Icons.person_outline,
      size: size,
      color: color,
      onTap: onTap,
    );
  }
}

/// Loading spinner icon
class AppLoadingIcon extends StatelessWidget {
  const AppLoadingIcon({
    super.key,
    this.size = AppSpacing.iconMd,
    this.color,
  });

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: color ?? AppColors.primary,
      ),
    );
  }
}

/// Back navigation icon
class AppBackIcon extends StatelessWidget {
  const AppBackIcon({
    super.key,
    this.size = AppSpacing.iconMd,
    this.color,
    this.onTap,
  });

  final double size;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppIcon(
      icon: Icons.arrow_back,
      size: size,
      color: color,
      onTap: onTap,
    );
  }
}

/// Notification icon
class AppNotificationIcon extends StatelessWidget {
  const AppNotificationIcon({
    super.key,
    this.size = AppSpacing.iconMd,
    this.color,
    this.badgeCount,
    this.onTap,
  });

  final double size;
  final Color? color;
  final int? badgeCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AppIcon(
          icon: Icons.notifications_outlined,
          size: size,
          color: color,
          onTap: onTap,
        ),
        if (badgeCount != null && badgeCount! > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.error,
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
          ),
      ],
    );
  }
}

/// Search icon
class AppSearchIcon extends StatelessWidget {
  const AppSearchIcon({
    super.key,
    this.size = AppSpacing.iconMd,
    this.color,
    this.onTap,
  });

  final double size;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppIcon(
      icon: Icons.search,
      size: size,
      color: color,
      onTap: onTap,
    );
  }
}

/// Filter icon
class AppFilterIcon extends StatelessWidget {
  const AppFilterIcon({
    super.key,
    this.size = AppSpacing.iconMd,
    this.color,
    this.onTap,
  });

  final double size;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppIcon(
      icon: Icons.filter_list,
      size: size,
      color: color,
      onTap: onTap,
    );
  }
}

/// Delivery/shipping icon
class AppDeliveryIcon extends StatelessWidget {
  const AppDeliveryIcon({
    super.key,
    this.size = AppSpacing.iconMd,
    this.color,
    this.onTap,
  });

  final double size;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppIcon(
      icon: Icons.local_shipping_outlined,
      size: size,
      color: color,
      onTap: onTap,
    );
  }
}

/// Payment icon
class AppPaymentIcon extends StatelessWidget {
  const AppPaymentIcon({
    super.key,
    this.size = AppSpacing.iconMd,
    this.color,
    this.onTap,
  });

  final double size;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppIcon(
      icon: Icons.payment_outlined,
      size: size,
      color: color,
      onTap: onTap,
    );
  }
}

/// Favorite/heart icon
class AppFavoriteIcon extends StatelessWidget {
  const AppFavoriteIcon({
    super.key,
    this.size = AppSpacing.iconMd,
    this.color,
    this.isFavorite = false,
    this.onTap,
  });

  final double size;
  final Color? color;
  final bool isFavorite;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppIcon(
      icon: isFavorite ? Icons.favorite : Icons.favorite_border,
      size: size,
      color: color ?? (isFavorite ? AppColors.primary : AppColors.textSecondary),
      onTap: onTap,
    );
  }
}

/// Star rating icon
class AppStarIcon extends StatelessWidget {
  const AppStarIcon({
    super.key,
    this.size = AppSpacing.iconSm,
    this.color,
    this.filled = true,
    this.onTap,
  });

  final double size;
  final Color? color;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppIcon(
      icon: filled ? Icons.star : Icons.star_border,
      size: size,
      color: color ?? AppColors.warning,
      onTap: onTap,
    );
  }
}

/// VIP badge icon
class AppVipIcon extends StatelessWidget {
  const AppVipIcon({
    super.key,
    this.size = AppSpacing.iconMd,
    this.onTap,
  });

  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppIcon(
      icon: Icons.workspace_premium,
      size: size,
      color: AppColors.secondary,
      onTap: onTap,
    );
  }
}

/// Free shipping icon
class AppFreeShippingIcon extends StatelessWidget {
  const AppFreeShippingIcon({
    super.key,
    this.size = AppSpacing.iconMd,
    this.onTap,
  });

  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppIcon(
      icon: Icons.local_shipping_outlined,
      size: size,
      color: AppColors.success,
      onTap: onTap,
    );
  }
}

/// Featured/highlight icon
class AppFeaturedIcon extends StatelessWidget {
  const AppFeaturedIcon({
    super.key,
    this.size = AppSpacing.iconMd,
    this.onTap,
  });

  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppIcon(
      icon: Icons.star,
      size: size,
      color: AppColors.warning,
      onTap: onTap,
    );
  }
}

/// Cart icon with item count badge
class AppCartIcon extends StatelessWidget {
  const AppCartIcon({
    super.key,
    this.size = AppSpacing.iconMd,
    this.color,
    this.itemCount,
    this.onTap,
  });

  final double size;
  final Color? color;
  final int? itemCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AppIcon(
          icon: Icons.shopping_cart_outlined,
          size: size,
          color: color,
          onTap: onTap,
        ),
        if (itemCount != null && itemCount! > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                itemCount! > 99 ? '99+' : itemCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}