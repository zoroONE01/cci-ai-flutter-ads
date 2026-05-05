import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Icon X (Close Icon)
/// Figma: Xu.json (22x22, on/off variants)
/// Active: #000000, Inactive: #B7B7B7
class IconX extends StatelessWidget {
  final bool isOn;
  final double? size;
  final VoidCallback? onTap;

  const IconX({
    super.key,
    this.isOn = true,
    this.size,
    this.onTap,
  });

  Color get _activeColor => isOn ? AppColors.black : AppColors.grey400;

  @override
  Widget build(BuildContext context) {
    final effectiveSize = size ?? AppSpacing.iconSm;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: effectiveSize,
        height: effectiveSize,
        child: CustomPaint(
          painter: _XIconPainter(color: _activeColor),
        ),
      ),
    );
  }
}

class _XIconPainter extends CustomPainter {
  final Color color;

  _XIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    canvas.drawLine(Offset(w * 0.22, h * 0.22), Offset(w * 0.78, h * 0.78), paint);
    canvas.drawLine(Offset(w * 0.78, h * 0.22), Offset(w * 0.22, h * 0.78), paint);
  }

  @override
  bool shouldRepaint(covariant _XIconPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
