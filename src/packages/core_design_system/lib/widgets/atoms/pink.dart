import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: PINK logo icon
/// Figma: PINK375.json (logo dimensions ~78.5x20)
class Pink extends StatelessWidget {
  final Color? color;
  final double? width;
  final double? height;
  final VoidCallback? onTap;

  const Pink({
    super.key,
    this.color,
    this.width,
    this.height,
    this.onTap,
  });

  static const Color _primaryPink = AppColors.primary;

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = height ?? 20;
    final effectiveWidth = width ?? (effectiveHeight * 3.92); // ~78.5/20 ratio

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: effectiveWidth,
        height: effectiveHeight,
        child: CustomPaint(
          painter: _PinkLogoPainter(
            color: color ?? _primaryPink,
            width: effectiveWidth,
            height: effectiveHeight,
          ),
        ),
      ),
    );
  }
}

/// Custom painter for PINK logo mark
/// Based on Figma vector structure with 4 main shapes
class _PinkLogoPainter extends CustomPainter {
  _PinkLogoPainter({
    required this.color,
    required this.width,
    required this.height,
  });

  final Color color;
  final double width;
  final double height;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // P letter - left vertical and top curve approximation
    final pPath = Path();
    pPath.moveTo(w * 0.02, h * 0.95);
    pPath.lineTo(w * 0.02, h * 0.05);
    pPath.lineTo(w * 0.12, h * 0.05);
    pPath.quadraticBezierTo(w * 0.19, h * 0.05, w * 0.19, h * 0.15);
    pPath.lineTo(w * 0.19, h * 0.35);
    pPath.quadraticBezierTo(w * 0.19, h * 0.45, w * 0.12, h * 0.45);
    pPath.lineTo(w * 0.02, h * 0.45);
    pPath.close();
    canvas.drawPath(pPath, paint);

    // I - simple vertical bar
    final iPath = Path();
    iPath.addRect(Rect.fromLTWH(w * 0.22, h * 0.05, w * 0.05, h * 0.9));
    canvas.drawPath(iPath, paint);

    // N - diagonal with verticals
    final nPath = Path();
    nPath.moveTo(w * 0.30, h * 0.05);
    nPath.lineTo(w * 0.30, h * 0.95);
    nPath.lineTo(w * 0.36, h * 0.95);
    nPath.lineTo(w * 0.36, h * 0.35);
    nPath.lineTo(w * 0.48, h * 0.95);
    nPath.lineTo(w * 0.54, h * 0.95);
    nPath.lineTo(w * 0.54, h * 0.05);
    nPath.lineTo(w * 0.48, h * 0.05);
    nPath.lineTo(w * 0.48, h * 0.65);
    nPath.lineTo(w * 0.36, h * 0.05);
    nPath.close();
    canvas.drawPath(nPath, paint);

    // K - vertical with two diagonals
    final kPath = Path();
    kPath.moveTo(w * 0.58, h * 0.05);
    kPath.lineTo(w * 0.58, h * 0.95);
    kPath.lineTo(w * 0.64, h * 0.95);
    kPath.lineTo(w * 0.64, h * 0.55);
    kPath.lineTo(w * 0.72, h * 0.95);
    kPath.lineTo(w * 0.80, h * 0.95);
    kPath.lineTo(w * 0.70, h * 0.50);
    kPath.lineTo(w * 0.80, h * 0.05);
    kPath.lineTo(w * 0.72, h * 0.05);
    kPath.lineTo(w * 0.64, h * 0.40);
    kPath.lineTo(w * 0.64, h * 0.05);
    kPath.close();
    canvas.drawPath(kPath, paint);
  }

  @override
  bool shouldRepaint(covariant _PinkLogoPainter oldDelegate) {
    return oldDelegate.color != color || 
           oldDelegate.width != width || 
           oldDelegate.height != height;
  }
}