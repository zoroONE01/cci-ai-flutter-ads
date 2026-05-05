import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: chat-icon
/// Figma: Chat icon 5.0.json (24x24, off=#67686c, on=#ff379b)
class ChatIcon extends StatelessWidget {
  final bool isOn;
  final double? size;
  final VoidCallback? onTap;

  const ChatIcon({
    super.key,
    this.isOn = false,
    this.size,
    this.onTap,
  });

  static const Color _colorOff = AppColors.grey500;
  static const Color _colorOn = AppColors.primaryLight;

  Color get _activeColor => isOn ? _colorOn : _colorOff;

  @override
  Widget build(BuildContext context) {
    final effectiveSize = size ?? AppSpacing.iconMd;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: effectiveSize,
        height: effectiveSize,
        child: CustomPaint(
          painter: _ChatBubblePainter(color: _activeColor),
        ),
      ),
    );
  }
}

/// Custom painter for chat bubble with 3 dots
class _ChatBubblePainter extends CustomPainter {
  final Color color;

  _ChatBubblePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Calculate positions for 24x24 viewBox equivalent to Figma
    final w = size.width;
    final h = size.height;

    // Draw chat bubble outline
    final bubblePath = Path();
    
    // Chat bubble is roughly 22x20 centered in 24x24
    final bubbleLeft = w * 0.04;
    final bubbleTop = h * 0.1;
    final bubbleRight = w * 0.96;
    final bubbleBottom = h * 0.85;
    final cornerRadius = 4.0;

    bubblePath.moveTo(bubbleLeft + cornerRadius, bubbleTop);
    bubblePath.lineTo(bubbleRight - cornerRadius, bubbleTop);
    bubblePath.quadraticBezierTo(bubbleRight, bubbleTop, bubbleRight, bubbleTop + cornerRadius);
    bubblePath.lineTo(bubbleRight, bubbleBottom - cornerRadius);
    bubblePath.quadraticBezierTo(bubbleRight, bubbleBottom, bubbleRight - cornerRadius, bubbleBottom);
    bubblePath.lineTo(bubbleLeft + cornerRadius, bubbleBottom);
    bubblePath.quadraticBezierTo(bubbleLeft, bubbleBottom, bubbleLeft, bubbleBottom - cornerRadius);
    bubblePath.lineTo(bubbleLeft, bubbleTop + cornerRadius);
    bubblePath.quadraticBezierTo(bubbleLeft, bubbleTop, bubbleLeft + cornerRadius, bubbleTop);
    bubblePath.close();

    canvas.drawPath(bubblePath, paint);

    // Draw 3 dots
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final dotRadius = w * 0.046; // ~1.1px for 24px size
    final dotY = h * 0.45;

    // Left dot
    canvas.drawCircle(Offset(w * 0.35, dotY), dotRadius, dotPaint);
    // Center dot  
    canvas.drawCircle(Offset(w * 0.5, dotY), dotRadius, dotPaint);
    // Right dot
    canvas.drawCircle(Offset(w * 0.65, dotY), dotRadius, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _ChatBubblePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}