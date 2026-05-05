import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Logo CC (Con Cung brand logo)
/// 
/// Design specs from Figma JSON (Logo CC.json):
/// - Dimensions: 128x44.93
/// - White background vector base
/// - Pink (#ee3e7f) filled heart logo shape
/// - White "CC" text elements on top
/// 
/// The logo consists of:
/// - Background white vector
/// - Pink (#ee3e7f) heart-shaped logo mark
/// - White boolean operation shapes forming "CC" letters
/// 
/// Usage:
/// ```dart
/// LogoCc(size: 128)           // Full size logo
/// LogoCc(width: 64, height: 22) // Scaled logo
/// ```
class LogoCc extends StatelessWidget {
  /// Logo color override (default uses Figma pink #ee3e7f)
  final Color? color;

  /// Logo width (default: 128 from Figma)
  final double? width;

  /// Logo height (default: 44.93 from Figma)
  final double? height;

  /// Optional tap callback
  final VoidCallback? onTap;

  const LogoCc({
    super.key,
    this.color,
    this.width,
    this.height,
    this.onTap,
  });

  /// Primary brand pink from Figma
  static const Color _primaryPink = AppColors.ctaPink;

  @override
  Widget build(BuildContext context) {
    final effectiveWidth = width ?? AppSpacing.logoCcWidth;
    final effectiveHeight = height ?? AppSpacing.logoCcHeight;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: effectiveWidth,
        height: effectiveHeight,
        child: CustomPaint(
          painter: _LogoCcPainter(
            color: color ?? _primaryPink,
            width: effectiveWidth,
            height: effectiveHeight,
          ),
        ),
      ),
    );
  }
}

/// Custom painter for Con Cung logo
/// Based on Figma vector structure with boolean operations
class _LogoCcPainter extends CustomPainter {
  _LogoCcPainter({
    required this.color,
    required this.width,
    required this.height,
  });

  final Color color;
  final double width;
  final double height;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Background white rectangle
    final bgPaint = Paint()
      ..color = AppColors.white
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // Pink heart shape (main logo mark)
    // Figma shows a large pink vector behind the CC text
    final pinkPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Heart shape approximation - from Figma dimensions 124.75 x 41.98
    final heartPath = Path();
    final heartCenterX = w * 0.5;
    final heartCenterY = h * 0.5;
    final heartWidth = w * 0.97;
    final heartHeight = h * 0.93;

    // Left circle of heart
    heartPath.addOval(Rect.fromCenter(
      center: Offset(heartCenterX - heartWidth * 0.25, heartCenterY - heartHeight * 0.1),
      width: heartWidth * 0.4,
      height: heartHeight * 0.5,
    ));
    
    // Right circle of heart  
    heartPath.addOval(Rect.fromCenter(
      center: Offset(heartCenterX + heartWidth * 0.25, heartCenterY - heartHeight * 0.1),
      width: heartWidth * 0.4,
      height: heartHeight * 0.5,
    ));
    
    // Bottom triangle of heart
    heartPath.moveTo(heartCenterX - heartWidth * 0.4, heartCenterY);
    heartPath.lineTo(heartCenterX, h * 0.95);
    heartPath.lineTo(heartCenterX + heartWidth * 0.4, heartCenterY);
    heartPath.close();
    
    canvas.drawPath(heartPath, pinkPaint);

    // White CC text using boolean operation vectors
    // From Figma: Union with multiple vector children
    final whitePaint = Paint()
      ..color = AppColors.white
      ..style = PaintingStyle.fill;

    // C letter - left side arc
    // Simplified CC letters based on Figma vector breakdown
    // The "CC" is formed by boolean union of multiple shapes
    
    // C letter path - open arc
    final cPath1 = Path();
    cPath1.addArc(
      Rect.fromCenter(
        center: Offset(w * 0.35, h * 0.45),
        width: w * 0.35,
        height: h * 0.6,
      ),
      0.5,
      2.5,
    );
    canvas.drawPath(cPath1, whitePaint);

    // Second C letter path
    final cPath2 = Path();
    cPath2.addArc(
      Rect.fromCenter(
        center: Offset(w * 0.55, h * 0.45),
        width: w * 0.35,
        height: h * 0.6,
      ),
      0.5,
      2.5,
    );
    canvas.drawPath(cPath2, whitePaint);
  }

  @override
  bool shouldRepaint(covariant _LogoCcPainter oldDelegate) {
    return oldDelegate.color != color ||
           oldDelegate.width != width ||
           oldDelegate.height != height;
  }
}