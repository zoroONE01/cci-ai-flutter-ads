import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Icon Loading
/// Figma: Icon Loading.json (24x24 loading spinner)
class IconLoading extends StatelessWidget {
  final double? size;
  final VoidCallback? onTap;

  const IconLoading({
    super.key,
    this.size,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveSize = size ?? AppSpacing.iconMd;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: effectiveSize,
        height: effectiveSize,
        child: CustomPaint(
          painter: _LoadingIconPainter(),
        ),
      ),
    );
  }
}

class _LoadingIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;

    final bgPaint = Paint()
      ..color = AppColors.grey300
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    canvas.drawCircle(center, radius, bgPaint);

    final arcPaint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    const startAngle = -90 * (3.14159 / 180);
    const sweepAngle = 120 * (3.14159 / 180);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
