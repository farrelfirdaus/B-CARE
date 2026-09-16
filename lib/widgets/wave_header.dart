import 'package:flutter/material.dart';

/// Widget dekoratif gelombang gradasi pink multi-layer di bagian atas layar autentikasi B-Care.
/// Dibuat sesuai desain referensi dengan 2 layer gelombang utama, garis ombak putih melengkung halus,
/// dan dukungan tombol kembali (back button).
class WaveHeader extends StatelessWidget {
  /// Tinggi total header gelombang. Default 280.0 untuk login landing screen,
  /// atau ~180.0 untuk formulir Masuk & Daftar.
  final double height;

  /// Menentukan apakah tombol kembali ditampilkan di kiri atas.
  final bool showBackButton;

  /// Aksi ketika tombol kembali ditekan. Default Navigator.of(context).pop().
  final VoidCallback? onBackPressed;

  /// Konten opsional tambahan di dalam header jika diperlukan.
  final Widget? child;

  const WaveHeader({
    super.key,
    this.height = 280.0,
    this.showBackButton = false,
    this.onBackPressed,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Stack(
        children: [
          // Lukisan gelombang dekoratif multi-layer
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _WaveHeaderPainter(),
              ),
            ),
          ),

          // Tombol kembali (lingkaran putih dengan bayangan lembut)
          if (showBackButton)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0, top: 10.0),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onBackPressed ?? () => Navigator.of(context).maybePop(),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(235),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(25),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        color: Color(0xFFBD4560),
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          ?child,
        ],
      ),
    );
  }
}

/// CustomPainter untuk melukis kurva ombak bergradasi halus (smooth bezier)
class _WaveHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // =========================================================================
    // 1. LAYER 1: BASE PINK GRADIENT (Latar Belakang Paling Belakang / Atas)
    // Gradasi diagonal dari pink muda (#F5C6CE / #FCE6EC) ke pink kemerahan (#D9536B)
    // =========================================================================
    final basePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFCE7EC),
          Color(0xFFF5C6CE),
          Color(0xFFE88D9E),
          Color(0xFFD9536B),
        ],
        stops: [0.0, 0.35, 0.70, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    // Path dasar menutupi seluruh bagian atas hingga garis bawah gelombang utama
    final basePath = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.65)
      // Kurva tepi bawah dari kanan ke kiri
      ..cubicTo(
        w * 0.85,
        h * 0.58,
        w * 0.65,
        h * 0.44,
        w * 0.50,
        h * 0.58,
      )
      ..cubicTo(
        w * 0.35,
        h * 0.74,
        w * 0.12,
        h * 0.80,
        0,
        h * 0.70,
      )
      ..close();

    canvas.drawPath(basePath, basePaint);

    // =========================================================================
    // 1b. LAYER TRANSISI ROSE (Menambah kedalaman visual antara ombak putih & maroon)
    // =========================================================================
    final midPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFEFA2B1),
          Color(0xFFE07387),
          Color(0xFFCD4E65),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final midPath = Path()
      ..moveTo(0, h * 0.42)
      ..cubicTo(
        w * 0.15,
        h * 0.52,
        w * 0.35,
        h * 0.56,
        w * 0.52,
        h * 0.42,
      )
      ..cubicTo(
        w * 0.68,
        h * 0.28,
        w * 0.88,
        h * 0.38,
        w,
        h * 0.45,
      )
      ..lineTo(w, h * 0.65)
      ..cubicTo(
        w * 0.85,
        h * 0.58,
        w * 0.65,
        h * 0.44,
        w * 0.50,
        h * 0.58,
      )
      ..cubicTo(
        w * 0.35,
        h * 0.74,
        w * 0.12,
        h * 0.80,
        0,
        h * 0.70,
      )
      ..close();

    canvas.drawPath(midPath, midPaint);

    // =========================================================================
    // 1c. GARIS PUTIH TIPIS MELENGKUNG (Wave Ribbon)
    // Membelah area tengah-atas secara horizontal dengan kurva ombak halus
    // =========================================================================
    final linePaint = Paint()
      ..color = Colors.white.withAlpha(235)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final linePath = Path()
      ..moveTo(0, h * 0.30)
      ..cubicTo(
        w * 0.20,
        h * 0.35,
        w * 0.45,
        h * 0.33,
        w * 0.65,
        h * 0.24,
      )
      ..cubicTo(
        w * 0.82,
        h * 0.16,
        w * 0.94,
        h * 0.17,
        w,
        h * 0.18,
      );

    canvas.drawPath(linePath, linePaint);

    // =========================================================================
    // 2. LAYER 2: DEEP MAROON WAVE (Bagian Depan / Bawah Wave)
    // Gradasi merah tua / maroon (#A83A4A ke #7A2E3A)
    // Menutupi ~40-50% bagian bawah wave dengan tepi atas melengkung bergelombang
    // =========================================================================
    final maroonPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFA83A4A),
          Color(0xFF933342),
          Color(0xFF7A2E3A),
        ],
        stops: [0.0, 0.55, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final maroonPath = Path()
      // Tepi atas Layer 2 (ombak naik-turun dinamis)
      ..moveTo(0, h * 0.54)
      ..cubicTo(
        w * 0.12,
        h * 0.65,
        w * 0.35,
        h * 0.63,
        w * 0.52,
        h * 0.46,
      )
      ..cubicTo(
        w * 0.66,
        h * 0.32,
        w * 0.85,
        h * 0.42,
        w,
        h * 0.48,
      )
      // Sisi kanan
      ..lineTo(w, h * 0.65)
      // Tepi bawah Layer 2 (berbatasan langsung dengan konten putih di bawahnya)
      ..cubicTo(
        w * 0.85,
        h * 0.58,
        w * 0.65,
        h * 0.44,
        w * 0.50,
        h * 0.58,
      )
      ..cubicTo(
        w * 0.35,
        h * 0.74,
        w * 0.12,
        h * 0.80,
        0,
        h * 0.70,
      )
      ..close();

    canvas.drawPath(maroonPath, maroonPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
