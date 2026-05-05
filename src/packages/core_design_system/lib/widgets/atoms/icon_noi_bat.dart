import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Icon Nổi Bật (Featured Icon)
/// Figma: Icon Nổi Bật.json (Bán chạy, Xu hướng, Review tốt, Mua lại, Thêm vào giỏ)
enum NoiBatLabel {
  banChay('Bán chạy', AppColors.badgeHotPink, AppColors.badgeHotPinkDeep),
  xuHuong('Xu hướng', AppColors.badgeOrange, AppColors.badgeYellow),
  reviewTot('Review tốt', AppColors.badgeGold, AppColors.badgeBlue),
  muaLai('Mua lại', AppColors.badgeTeal, AppColors.badgeLightGreen),
  themVaoGio('Thêm vào giỏ', AppColors.badgePurple, AppColors.badgeLightPurple);

  const NoiBatLabel(this.label, this.colorPrimary, this.colorSecondary);

  final String label;
  final Color colorPrimary;
  final Color colorSecondary;
}

/// Atom widget: Icon Nổi Bật (Featured/Badge icon)
class IconNoiBat extends StatelessWidget {
  final NoiBatLabel label;
  final bool isOn;
  final double? width;
  final double? height;
  final VoidCallback? onTap;

  const IconNoiBat({
    super.key,
    required this.label,
    this.isOn = true,
    this.width,
    this.height,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveWidth = width ?? 72;
    final effectiveHeight = height ?? 54;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: effectiveWidth,
        height: effectiveHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          gradient: isOn
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [label.colorPrimary, label.colorSecondary],
                )
              : null,
          color: isOn ? null : label.colorSecondary.withValues(alpha: 0.5),
          boxShadow: isOn
              ? [
                  BoxShadow(
                    color: label.colorPrimary.withValues(alpha: 0.3),
                    blurRadius: 4,
                    offset: const Offset(1, 1),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label.label,
            style: TextStyle(
              color: isOn ? AppColors.white : label.colorPrimary,
              fontSize: AppTypography.fontSizeXs,
              fontWeight: AppTypography.semiBold,
            ),
          ),
        ),
      ),
    );
  }
}
