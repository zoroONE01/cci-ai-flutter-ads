import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Profile Icon
/// Figma: Profile Icon.json (App 118x72 / Web 179x28 variants)
enum ProfilePlatform { app, web }

class ProfileIcon extends StatelessWidget {
  final ProfilePlatform platform;
  final String? label;
  final int? count;
  final double? iconSize;
  final Color? color;
  final VoidCallback? onTap;

  const ProfileIcon({
    super.key,
    this.platform = ProfilePlatform.app,
    this.label,
    this.count,
    this.iconSize,
    this.color,
    this.onTap,
  });

  static const Color _defaultColor = AppColors.primaryLight;

  @override
  Widget build(BuildContext context) {
    final effectiveIconSize = iconSize ?? (platform == ProfilePlatform.app ? 36.0 : AppSpacing.iconMd);
    final effectiveColor = color ?? _defaultColor;

    return GestureDetector(
      onTap: onTap,
      child: platform == ProfilePlatform.app
          ? _buildAppLayout(effectiveIconSize, effectiveColor)
          : _buildWebLayout(effectiveIconSize, effectiveColor),
    );
  }

  Widget _buildAppLayout(double iconSize, Color iconColor) {
    return SizedBox(
      width: 118,
      height: 72,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildPersonIcon(iconSize, iconColor),
          const SizedBox(height: AppSpacing.spacing2 + 2),
          _buildLabel(AppTypography.fontSizeXs, AppTypography.regular),
        ],
      ),
    );
  }

  Widget _buildWebLayout(double iconSize, Color iconColor) {
    return SizedBox(
      width: 179,
      height: 28,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildPersonIcon(iconSize, iconColor),
          const SizedBox(width: AppSpacing.spacing3 + 3),
          _buildLabel(AppTypography.fontSizeSm, AppTypography.regular),
        ],
      ),
    );
  }

  Widget _buildPersonIcon(double size, Color iconColor) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ProfileIconPainter(color: iconColor),
      ),
    );
  }

  Widget _buildLabel(double fontSize, FontWeight fontWeight) {
    final text = label ?? 'Ví\nVoucher';
    final displayText = count != null ? '$text ($count)' : text;

    return Text(
      displayText,
      textAlign: platform == ProfilePlatform.app ? TextAlign.center : TextAlign.left,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: AppColors.textPrimary,
        height: 1.3,
      ),
    );
  }
}

class _ProfileIconPainter extends CustomPainter {
  final Color color;

  _ProfileIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    final headRadius = w * 0.22;
    final headCenter = Offset(w * 0.5, h * 0.28);

    canvas.drawCircle(headCenter, headRadius, paint);

    final bodyPath = Path();
    bodyPath.moveTo(w * 0.15, h * 0.95);
    bodyPath.quadraticBezierTo(w * 0.15, h * 0.55, w * 0.35, h * 0.52);
    bodyPath.quadraticBezierTo(w * 0.5, h * 0.50, w * 0.5, h * 0.52);
    bodyPath.quadraticBezierTo(w * 0.65, h * 0.50, w * 0.85, h * 0.52);
    bodyPath.quadraticBezierTo(w * 0.85, h * 0.55, w * 0.85, h * 0.95);
    bodyPath.close();

    canvas.drawPath(bodyPath, paint);
  }

  @override
  bool shouldRepaint(covariant _ProfileIconPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}