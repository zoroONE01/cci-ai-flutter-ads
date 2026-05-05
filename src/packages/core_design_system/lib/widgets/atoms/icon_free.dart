import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Icon Free
/// Figma: Icon Free.json (on/off variants)
/// On: blue border with "Free" text, Off: gray border
class IconFree extends StatelessWidget {
  final bool isActive;
  final VoidCallback? onTap;

  const IconFree({
    super.key,
    this.isActive = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color borderColor = isActive ? AppColors.info : AppColors.grey400;
    final Color textColor = borderColor;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 47,
        height: 18,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border.all(color: borderColor, width: 1),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 12,
              height: 12,
              child: CustomPaint(
                painter: _GiftboxPainter(color: textColor),
              ),
            ),
            const SizedBox(width: 5),
            Text(
              'Free',
              style: TextStyle(
                color: textColor,
                fontSize: AppTypography.fontSizeXs,
                fontWeight: AppTypography.regular,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GiftboxPainter extends CustomPainter {
  final Color color;

  _GiftboxPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.5, size.width, size.height * 0.4),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.5, size.height * 0.5),
      Offset(size.width * 0.5, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.75),
      Offset(size.width, size.height * 0.75),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}