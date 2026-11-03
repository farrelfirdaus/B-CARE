import 'package:flutter/material.dart';

/// Varian gumpalan gelombang latar alur skrining:
/// - [opening]: Latar untuk Halaman Pembuka (gumpalan atas menggantung ~17% tinggi di sisi kiri).
/// - [consent]: Latar untuk Halaman Persetujuan (gumpalan atas menggantung ~25% tinggi di sisi kiri).
enum SkriningBlobVariant {
  opening,
  consent,
}

/// Latar belakang dekoratif gumpalan pink bergelombang untuk alur skrining B-Care.
/// - Memenuhi seluruh area termasuk di bawah status bar.
/// - Menggunakan CustomPainter dengan Path dan cubicTo agar tepinya bergelombang organik.
/// - Warna solid/jelas sesuai spesifikasi Figma (tanpa gradasi/overlay yang menutupi layar).
/// - Area di luar gumpalan adalah putih bersih.
class SkriningBlobBackground extends StatelessWidget {
  final Widget? child;
  final SkriningBlobVariant variant;

  const SkriningBlobBackground({
    super.key,
    this.child,
    this.variant = SkriningBlobVariant.opening,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SkriningWavePainter(variant: variant),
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
  final SkriningBlobVariant variant;

  const _SkriningWavePainter({required this.variant});

  // Warna-warna gumpalan sesuai spesifikasi Figma
  static const Color _topBaseColor = Color(0xFFFFDDE6);
  static const Color _topOverlayColor = Color(0xFFFFC8D6); // opacity 0.45
  static const Color _bottomBaseColor = Color(0xFFFFE3EA);
  static const Color _bottomOverlayColor = Color(0xFFFFD0DC); // opacity 0.60

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // --- GUMPALAN ATAS (DUA LAPISAN) ---
    // Lapisan 1 (Dasar #FFDDE6): dari pojok kiri atas (x=0), menutup sampai ~80% lebar tepi atas,
    // menggantung ~17% (opening) atau ~25% (consent) di sisi kiri, bergelombang dengan cubicTo.
    final double topHang = variant == SkriningBlobVariant.consent
        ? h * 0.25
        : h * 0.17;

    final pathTop1 = Path()
      ..moveTo(0, 0)
      ..lineTo(0, topHang)
      ..cubicTo(
        w * 0.20,
        topHang * 1.15,
        w * 0.48,
        topHang * 0.85,
        w * 0.62,
        topHang * 0.45,
      )
      ..cubicTo(
        w * 0.70,
        topHang * 0.20,
        w * 0.75,
        0,
        w * 0.80,
        0,
      )
      ..close();

    final paintTop1 = Paint()
      ..color = _topBaseColor
      ..style = PaintingStyle.fill;

    canvas.drawPath(pathTop1, paintTop1);

    // Lapisan 2 (Aksen lebih muda/transparan #FFC8D6, alpha 0.45):
    // dari ~25% lebar sampai tepi kanan, menggantung ~9% tinggi di sisi kanan.
    final double topHang2 = h * 0.09;
    final pathTop2 = Path()
      ..moveTo(w * 0.25, 0)
      ..cubicTo(
        w * 0.42,
        topHang2 * 1.25,
        w * 0.72,
        topHang2 * 0.75,
        w,
        topHang2,
      )
      ..lineTo(w, 0)
      ..close();

    final paintTop2 = Paint()
      ..color = _topOverlayColor.withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;

    canvas.drawPath(pathTop2, paintTop2);

    // --- GUMPALAN BAWAH (DUA LAPISAN) ---
    // Lapisan 1 (Dasar #FFE3EA): naik dari tepi kiri sampai ~16% tinggi dari bawah dan melandai ke kanan.
    final double bottomHang1 = h * 0.16; // jarak dari bawah
    final pathBottom1 = Path()
      ..moveTo(0, h)
      ..lineTo(0, h - bottomHang1)
      ..cubicTo(
        w * 0.25,
        h - bottomHang1 * 1.10,
        w * 0.58,
        h - bottomHang1 * 0.45,
        w * 0.88,
        h,
      )
      ..close();

    final paintBottom1 = Paint()
      ..color = _bottomBaseColor
      ..style = PaintingStyle.fill;

    canvas.drawPath(pathBottom1, paintBottom1);

    // Lapisan 2 (Aksen #FFD0DC, alpha 0.60): naik dari tepi kanan ~12% tinggi dari bawah dan melandai ke kiri.
    final double bottomHang2 = h * 0.12; // jarak dari bawah
    final pathBottom2 = Path()
      ..moveTo(w * 0.32, h)
      ..cubicTo(
        w * 0.52,
        h - bottomHang2 * 0.40,
        w * 0.78,
        h - bottomHang2 * 1.15,
        w,
        h - bottomHang2,
      )
      ..lineTo(w, h)
      ..close();

    final paintBottom2 = Paint()
      ..color = _bottomOverlayColor.withValues(alpha: 0.60)
      ..style = PaintingStyle.fill;

    canvas.drawPath(pathBottom2, paintBottom2);
  }

  @override
  bool shouldRepaint(covariant _SkriningWavePainter oldDelegate) =>
      oldDelegate.variant != variant;
}
