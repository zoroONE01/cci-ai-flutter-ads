import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: text-icon
/// Horizontal row with text and optional icon
class TextIcon extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color? textColor;
  final double? fontSize;
  final VoidCallback? onTap;

  const TextIcon({
    super.key,
    required this.text,
    this.icon,
    this.textColor,
    this.fontSize,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: TextStyle(
              color: textColor ?? AppColors.grey600,
              fontSize: fontSize ?? AppTypography.fontSize14,
              fontWeight: AppTypography.regular,
            ),
          ),
          if (icon != null) ...[
            const SizedBox(width: AppSpacing.spacing2),
            Icon(
              icon,
              size: AppSpacing.iconSm,
              color: textColor ?? AppColors.grey600,
            ),
          ],
        ],
      ),
    );
  }
}
