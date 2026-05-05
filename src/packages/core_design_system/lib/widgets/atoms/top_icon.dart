import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: top-icon
/// Figma: Top Icon.json (rank 1-5 variants with gold/silver/bronze/purple colors)
class TopIcon extends StatelessWidget {
  final int rank; // 1-4 or 5 for Variant5
  final Color? color;
  final double? size;
  final VoidCallback? onTap;

  const TopIcon({
    super.key,
    this.rank = 1,
    this.color,
    this.size,
    this.onTap,
  });

  Color _getRankColor() {
    switch (rank) {
      case 1:
        return AppColors.goldMedal; // Gold
      case 2:
        return AppColors.silverMedal; // Silver
      case 3:
        return AppColors.bronzeMedal; // Bronze
      case 4:
      case 5:
      default:
        return AppColors.secondary;
    }
  }

  String _getRankEmoji() {
    switch (rank) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      case 4:
        return '4️⃣';
      case 5:
      default:
        return '5️⃣';
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveSize = size ?? AppSpacing.iconMd;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: effectiveSize,
        height: effectiveSize,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border.all(
            color: _getRankColor(),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            _getRankEmoji(),
            style: TextStyle(
              fontSize: effectiveSize * 0.628,
            ),
          ),
        ),
      ),
    );
  }
}
