import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Bag Icon with on/off states
/// Figma: Bag Icon 5.0.json (24x24, off=#67686c, on=#ff379b)
class BagIcon extends StatelessWidget {
  final bool isActive;
  final double? size;
  final VoidCallback? onTap;

  const BagIcon({
    super.key,
    this.isActive = false,
    this.size,
    this.onTap,
  });

  static const Color _colorOff = AppColors.grey500;
  static const Color _colorOn = AppColors.primaryLight;

  @override
  Widget build(BuildContext context) {
    final effectiveSize = size ?? AppSpacing.iconMd;
    final effectiveColor = isActive ? _colorOn : _colorOff;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: effectiveSize,
        height: effectiveSize,
        child: CustomPaint(
          painter: _BagIconPainter(
            color: effectiveColor,
            size: effectiveSize,
          ),
        ),
      ),
    );
  }
}

/// Custom painter for bag icon shape
/// Based on Figma vector structure: bag body with handles
class _BagIconPainter extends CustomPainter {
  _BagIconPainter({
    required this.color,
    required this.size,
  });

  final Color color;
  final double size;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size;
    final h = size;

    // Scale factors from Figma dimensions (24x24 viewBox)
    // Bag body: ~19.5w x 17.1h centered
    // Handles: ~8.1w x 4.1h positioned at top

    // Draw bag body (rectangle with rounded bottom)
    final bodyLeft = w * 0.05;
    final bodyRight = w * 0.95;
    final bodyTop = h * 0.22;
    final bodyBottom = h * 0.95;

    final bodyPath = Path()
      ..moveTo(bodyLeft, bodyTop)
      ..lineTo(bodyRight, bodyTop)
      ..lineTo(bodyRight, bodyBottom)
      ..quadraticBezierTo(bodyRight, bodyBottom, bodyRight - w * 0.05, bodyBottom)
      ..lineTo(bodyLeft + w * 0.05, bodyBottom)
      ..quadraticBezierTo(bodyLeft, bodyBottom, bodyLeft, bodyBottom - w * 0.05)
      ..lineTo(bodyLeft, bodyTop)
      ..close();

    canvas.drawPath(bodyPath, paint);

    // Draw left handle
    final handlePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final handleLeft = w * 0.3;
    final handleRight = w * 0.45;
    final handleTop = h * 0.05;
    final handleBottom = h * 0.22;

    final leftHandlePath = Path()
      ..moveTo(handleLeft, handleBottom)
      ..quadraticBezierTo(handleLeft, handleTop, (handleLeft + handleRight) / 2, handleTop)
      ..quadraticBezierTo(handleRight, handleTop, handleRight, handleBottom);

    canvas.drawPath(leftHandlePath, handlePaint);

    // Draw right handle
    final handleRight2 = w * 0.55;
    final handleRight3 = w * 0.7;

    final rightHandlePath = Path()
      ..moveTo(handleRight2, handleBottom)
      ..quadraticBezierTo(handleRight2, handleTop, (handleRight2 + handleRight3) / 2, handleTop)
      ..quadraticBezierTo(handleRight3, handleTop, handleRight3, handleBottom);

    canvas.drawPath(rightHandlePath, handlePaint);
  }

  @override
  bool shouldRepaint(covariant _BagIconPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.size != size;
  }
}
