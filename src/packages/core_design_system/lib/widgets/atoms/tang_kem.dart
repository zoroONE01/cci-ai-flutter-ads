import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Tặng Kèm (Free Gift / Bonus)
/// Figma: Tặng Kèm.json (Size 335/355 variants)
enum TangKemSize { size335, size355 }

class TangKem extends StatelessWidget {
  final TangKemSize size;
  final String? imageUrl;
  final String? productName;
  final VoidCallback? onTap;

  const TangKem({
    super.key,
    this.size = TangKemSize.size335,
    this.imageUrl,
    this.productName,
    this.onTap,
  });

  double get _width {
    switch (size) {
      case TangKemSize.size335: return AppSpacing.tangKemWidth335;
      case TangKemSize.size355: return AppSpacing.tangKemWidth355;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: _width,
        height: AppSpacing.tangKemHeight,
        padding: const EdgeInsets.all(AppSpacing.spacing2),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border.all(color: AppColors.grey100, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: AppSpacing.tangKemImageSize,
              height: AppSpacing.tangKemImageSize,
              decoration: BoxDecoration(
                color: AppColors.grey100,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: imageUrl != null
                  ? Image.network(imageUrl!, fit: BoxFit.cover)
                  : Icon(
                      Icons.image_outlined,
                      color: AppColors.grey300,
                      size: AppSpacing.iconMd,
                    ),
            ),
            const SizedBox(width: AppSpacing.spacing3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    productName ?? 'Tặng kèm',
                    style: TextStyle(
                      fontSize: AppTypography.fontSizeSm,
                      fontWeight: AppTypography.medium,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Miễn phí',
                    style: TextStyle(
                      fontSize: AppTypography.fontSizeXs,
                      fontWeight: AppTypography.regular,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.grey300),
          ],
        ),
      ),
    );
  }
}
