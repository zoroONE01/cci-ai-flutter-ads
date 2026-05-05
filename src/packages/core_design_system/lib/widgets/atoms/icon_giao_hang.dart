import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: icon-giao-hang
/// Figma: Icon Giao Hàng.json (ST 1h, Nhanh, 4h, Tieu Chuan, Pick Up variants)
class IconGiaoHang extends StatelessWidget {
  final String variant; // 'ST 1h', 'Nhanh', '4h', 'Tieu Chuan', 'Pick Up'
  final Color? color;
  final double? size;
  final VoidCallback? onTap;

  const IconGiaoHang({
    super.key,
    this.variant = 'ST 1h',
    this.color,
    this.size,
    this.onTap,
  });

  IconData _getDeliveryIcon() {
    switch (variant) {
      case 'Nhanh':
        return Icons.flash_on;
      case '4h':
        return Icons.access_time;
      case 'Tieu Chuan':
        return Icons.local_shipping_outlined;
      case 'Pick Up':
        return Icons.shopping_bag_outlined;
      case 'ST 1h':
      default:
        return Icons.delivery_dining;
    }
  }

  Color _getDeliveryColor() {
    switch (variant) {
      case 'Nhanh':
        return AppColors.warning; // Orange
      case '4h':
        return AppColors.success; // Green
      case 'Tieu Chuan':
        return AppColors.info; // Blue
      case 'Pick Up':
        return AppColors.secondary; // Purple
      case 'ST 1h':
      default:
        return AppColors.goldMedal; // Yellow/Orange
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveSize = size ?? AppSpacing.iconXl;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: effectiveSize,
        height: effectiveSize,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border.all(
            color: AppColors.secondary,
            width: 1,
          ),
        ),
        child: Center(
          child: Icon(
            _getDeliveryIcon(),
            size: effectiveSize * 0.775,
            color: _getDeliveryColor(),
          ),
        ),
      ),
    );
  }
}
