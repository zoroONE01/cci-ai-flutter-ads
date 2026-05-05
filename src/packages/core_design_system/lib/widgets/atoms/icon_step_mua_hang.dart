import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Icon Step Mua Hàng (Shopping Step Icon)
/// Figma: Icon Step Mua Hàng.json (5 variants: Thanh Toán, Đang giao, Tất Cả, Chờ giao, Đánh giá)
enum StepMuaHang {
  thanhToan('Thanh Toán', Icons.payment_outlined),
  dangGiao('Đang giao', Icons.local_shipping_outlined),
  tatCa('Tất Cả', Icons.list_alt_outlined),
  choGiao('Chờ giao', Icons.schedule_outlined),
  danhGia('Đánh giá', Icons.star_outline);

  const StepMuaHang(this.label, this.icon);
  final String label;
  final IconData icon;
}

class IconStepMuaHang extends StatelessWidget {
  final StepMuaHang step;
  final bool isActive;
  final double? size;
  final VoidCallback? onTap;

  const IconStepMuaHang({
    super.key,
    required this.step,
    this.isActive = true,
    this.size,
    this.onTap,
  });

  Color get _activeColor => AppColors.primary;
  Color get _inactiveColor => AppColors.grey400;

  @override
  Widget build(BuildContext context) {
    final effectiveSize = size ?? AppSpacing.iconMd + 4;
    final effectiveColor = isActive ? _activeColor : _inactiveColor;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: effectiveSize,
        height: effectiveSize,
        child: CustomPaint(
          painter: _StepIconPainter(color: effectiveColor, step: step),
        ),
      ),
    );
  }
}

class _StepIconPainter extends CustomPainter {
  final Color color;
  final StepMuaHang step;

  _StepIconPainter({required this.color, required this.step});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    switch (step) {
      case StepMuaHang.thanhToan:
        _drawPaymentIcon(canvas, size, paint, center, w, h);
      case StepMuaHang.dangGiao:
        _drawDeliveryIcon(canvas, size, paint, center, w, h);
      case StepMuaHang.tatCa:
        _drawListIcon(canvas, size, paint, center, w, h);
      case StepMuaHang.choGiao:
        _drawClockIcon(canvas, size, paint, center, w, h);
      case StepMuaHang.danhGia:
        _drawStarIcon(canvas, size, paint, center, w, h);
    }
  }

  void _drawPaymentIcon(Canvas canvas, Size size, Paint paint, Offset center, double w, double h) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: w * 0.8, height: h * 0.6),
      const Radius.circular(2),
    );
    canvas.drawRRect(rect, paint);
    canvas.drawLine(Offset(w * 0.2, h * 0.45), Offset(w * 0.7, h * 0.45), paint);
  }

  void _drawDeliveryIcon(Canvas canvas, Size size, Paint paint, Offset center, double w, double h) {
    final path = Path()
      ..moveTo(w * 0.2, h * 0.3)
      ..lineTo(w * 0.5, h * 0.15)
      ..lineTo(w * 0.8, h * 0.3)
      ..lineTo(w * 0.8, h * 0.7)
      ..lineTo(w * 0.2, h * 0.7)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawLine(Offset(w * 0.2, h * 0.5), Offset(w * 0.8, h * 0.5), paint);
  }

  void _drawListIcon(Canvas canvas, Size size, Paint paint, Offset center, double w, double h) {
    for (int i = 0; i < 3; i++) {
      final y = h * (0.25 + i * 0.25);
      canvas.drawLine(Offset(w * 0.25, y), Offset(w * 0.45, y), paint);
      canvas.drawLine(Offset(w * 0.55, y), Offset(w * 0.75, y), paint);
    }
  }

  void _drawClockIcon(Canvas canvas, Size size, Paint paint, Offset center, double w, double h) {
    canvas.drawCircle(center, w * 0.4, paint);
    canvas.drawLine(center, Offset(center.dx, center.dy - w * 0.25), paint);
    canvas.drawLine(center, Offset(center.dx + w * 0.18, center.dy), paint);
  }

  void _drawStarIcon(Canvas canvas, Size size, Paint paint, Offset center, double w, double h) {
    final path = Path();
    final outerRadius = w * 0.4;
    final innerRadius = w * 0.2;

    for (int i = 0; i < 5; i++) {
      final outerAngle = (i * 72 - 90) * math.pi / 180;
      final innerAngle = ((i * 72) + 36 - 90) * math.pi / 180;

      final outerPoint = Offset(
        center.dx + outerRadius * math.cos(outerAngle),
        center.dy + outerRadius * math.sin(outerAngle),
      );
      final innerPoint = Offset(
        center.dx + innerRadius * math.cos(innerAngle),
        center.dy + innerRadius * math.sin(innerAngle),
      );

      if (i == 0) {
        path.moveTo(outerPoint.dx, outerPoint.dy);
      } else {
        path.lineTo(outerPoint.dx, outerPoint.dy);
      }
      path.lineTo(innerPoint.dx, innerPoint.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _StepIconPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.step != step;
  }
}
