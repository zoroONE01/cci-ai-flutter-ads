import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: button-chon-qua
/// Figma: Button Chọn Quà.json (Chọn Quà / Đã Chọn variants)
class ButtonChonQua extends StatelessWidget {
  final String variant; // 'Chọn Quà' or 'Đã Chọn'
  final bool isOn;
  final Color? color;
  final double? size;
  final VoidCallback? onTap;

  const ButtonChonQua({
    super.key,
    this.variant = 'Chọn Quà',
    this.isOn = true,
    this.color,
    this.size,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveSize = size ?? 45.0;
    final isSelected = variant == 'Đã Chọn';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: effectiveSize,
        height: effectiveSize * 0.888,
        decoration: BoxDecoration(
          color: isOn
              ? (isSelected ? AppColors.secondary : AppColors.white)
              : AppColors.grey100,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border.all(
            color: AppColors.secondary,
            width: 1,
          ),
        ),
        child: Center(
          child: Icon(
            isSelected ? Icons.check : Icons.card_giftcard,
            size: effectiveSize * 0.556,
            color: isOn
                ? (isSelected ? AppColors.white : AppColors.secondary)
                : AppColors.grey500,
          ),
        ),
      ),
    );
  }
}
