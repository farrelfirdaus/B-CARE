import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Latar belakang dekoratif gelombang pink lembut untuk alur skrining B-Care.
/// Memiliki gelombang pink lembut di kiri atas dan bagian bawah (#FFD9E2, sebagian transparan,
/// sebagian keluar layar) di atas latar putih murni, dibuat menggunakan CustomPainter tanpa gambar eksternal.
class SkriningBlobBackground extends StatelessWidget {
  final Widget? child;

  const SkriningBlobBackground({
    super.key,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SkriningWavePainter(),
              ),
            ),
          ),
          ?child,
        ],
      ),
    );
  }
}

class _SkriningWavePainter extends CustomPainter {
  const _SkriningWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // --- GELOMBANG KIRI ATAS ---
    // Lapisan 1: Dasar gelombang pink lembut (#FFD9E2) dengan gradasi lembut
    final pathTop1 = Path()
      ..moveTo(-30, -30)
      ..lineTo(-30, h * 0.28)
      ..cubicTo(
        w * 0.25, h * 0.32,
        w * 0.60, h * 0.20,
        w * 0.85, -30,
      )
      ..close();

    final paintTop1 = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(-20, -20),
        Offset(w * 0.70, h * 0.25),
        const [
          Color(0xFFFFD9E2),
          Color(0xFFFFF0F4),
          Color(0x00FFF0F4),
        ],
        const [0.0, 0.65, 1.0],
      );

    canvas.drawPath(pathTop1, paintTop1);

    // Lapisan 2: Gelombang aksen tumpuk dengan transparansi lebih halus
    final pathTop2 = Path()
      ..moveTo(-30, -30)
      ..lineTo(-30, h * 0.20)
      ..cubicTo(
        w * 0.22, h * 0.23,
        w * 0.48, h * 0.10,
        w * 0.65, -30,
      )
      ..close();

    final paintTop2 = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(-20, -20),
        Offset(w * 0.50, h * 0.18),
        [
          const Color(0xFFFFD9E2).withValues(alpha: 0.55),
          const Color(0xFFFFF0F4).withValues(alpha: 0.35),
          const Color(0x00FFF0F4),
        ],
        const [0.0, 0.50, 1.0],
      );

    canvas.drawPath(pathTop2, paintTop2);

    // --- GELOMBANG BAGIAN BAWAH ---
    // Lapisan 1: Dasar gelombang bawah
    final pathBottom1 = Path()
      ..moveTo(-30, h + 30)
      ..lineTo(-30, h * 0.78)
      ..cubicTo(
        w * 0.28, h * 0.85,
        w * 0.65, h * 0.72,
        w + 30, h * 0.76,
      )
      ..lineTo(w + 30, h + 30)
      ..close();

    final paintBottom1 = Paint()
      ..shader = ui.Gradient.linear(
        Offset(w * 0.5, h + 30),
        Offset(w * 0.5, h * 0.72),
        const [
          Color(0xFFFFD9E2),
          Color(0xFFFFF2F5),
          Color(0x00FFF2F5),
        ],
        const [0.0, 0.70, 1.0],
      );

    canvas.drawPath(pathBottom1, paintBottom1);

    // Lapisan 2: Aksen gelombang bawah dengan variasi kurva dan transparansi
    final pathBottom2 = Path()
      ..moveTo(-30, h + 30)
      ..lineTo(-30, h * 0.84)
      ..cubicTo(
        w * 0.35, h * 0.76,
        w * 0.75, h * 0.88,
        w + 30, h * 0.82,
      )
      ..lineTo(w + 30, h + 30)
      ..close();

    final paintBottom2 = Paint()
      ..shader = ui.Gradient.linear(
        Offset(w * 0.5, h + 30),
        Offset(w * 0.5, h * 0.76),
        [
          const Color(0xFFFFD9E2).withValues(alpha: 0.60),
          const Color(0xFFFFF2F5).withValues(alpha: 0.30),
          const Color(0x00FFF2F5),
        ],
        const [0.0, 0.55, 1.0],
      );

    canvas.drawPath(pathBottom2, paintBottom2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
