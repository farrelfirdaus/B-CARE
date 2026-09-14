import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Widget ikon Google 4-warna resmi menggunakan CustomPainter
class GoogleIcon extends StatelessWidget {
  final double size;

  const GoogleIcon({super.key, this.size = 20.0});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _GoogleIconPainter(),
    );
  }
}

class _GoogleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = size.width * 0.22;
    final rect = Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    final bluePaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final greenPaint = Paint()
      ..color = const Color(0xFF34A853)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final yellowPaint = Paint()
      ..color = const Color(0xFFFBBC05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final redPaint = Paint()
      ..color = const Color(0xFFEA4335)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    // 1. Red (Busur Atas)
    canvas.drawArc(rect, -math.pi * 0.75, math.pi * 0.55, false, redPaint);

    // 2. Yellow (Busur Kiri Atas - Kiri Bawah)
    canvas.drawArc(rect, math.pi * 0.75, math.pi * 0.50, false, yellowPaint);

    // 3. Green (Busur Bawah)
    canvas.drawArc(rect, math.pi * 0.22, math.pi * 0.53, false, greenPaint);

    // 4. Blue (Busur Kanan Bawah)
    canvas.drawArc(rect, -math.pi * 0.20, math.pi * 0.42, false, bluePaint);

    // Batang horizontal biru tengah
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;

    final barRect = Rect.fromLTWH(
      center.dx - strokeWidth * 0.2,
      center.dy - strokeWidth / 2,
      radius + strokeWidth * 0.2,
      strokeWidth,
    );
    canvas.drawRect(barRect, barPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
