import 'package:flutter/material.dart';

/// Widget dekoratif gelombang gradasi pink di bagian atas layar autentikasi
class TopWaveHeader extends StatelessWidget {
  final double height;
  final bool showBackButton;
  final VoidCallback? onBackPressed;

  const TopWaveHeader({
    super.key,
    this.height = 170.0,
    this.showBackButton = false,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Stack(
        children: [
          // Lukisan gelombang berlapis dengan gradasi
          Positioned.fill(
            child: CustomPaint(
              painter: _TopWavePainter(),
            ),
          ),

          // Tombol kembali berbentuk lingkaran putih transparan
          if (showBackButton)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0, top: 10.0),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onBackPressed ?? () => Navigator.of(context).pop(),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(225),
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
        ],
      ),
    );
  }
}

/// CustomPainter untuk menggambar gelombang gradasi multi-layer
class _TopWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Layer Latar Belakang Atas (Gradasi Pink Lembut)
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFBE4E8),
          Color(0xFFF3BDC8),
          Color(0xFFE8909E),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final bgPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.70)
      ..cubicTo(
        w * 0.75,
        h * 0.55,
        w * 0.35,
        h * 0.85,
        0,
        h * 0.65,
      )
      ..close();

    canvas.drawPath(bgPath, bgPaint);

    // 2. Layer Tengah (Gelombang Pink Sedang)
    final midPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFE8909E),
          Color(0xFFDE7B8C),
          Color(0xFFD66D80),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final midPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.78)
      ..cubicTo(
        w * 0.82,
        h * 0.62,
        w * 0.52,
        h * 0.96,
        0,
        h * 0.72,
      )
      ..close();

    canvas.drawPath(midPath, midPaint);

    // 3. Garis Pita Putih Bergelombang Elegan
    final linePaint = Paint()
      ..color = Colors.white.withAlpha(210)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final linePath = Path()
      ..moveTo(0, h * 0.42)
      ..cubicTo(
        w * 0.28,
        h * 0.58,
        w * 0.65,
        h * 0.32,
        w,
        h * 0.52,
      );

    canvas.drawPath(linePath, linePaint);

    // 4. Layer Bawah (Gelombang Pink Tua / Deep Rose Solid Bergradasi)
    final darkPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFD9536B),
          Color(0xFFBD4560),
          Color(0xFF9E374D),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final darkPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.88)
      ..cubicTo(
        w * 0.78,
        h * 0.68,
        w * 0.45,
        h * 1.02,
        0,
        h * 0.78,
      )
      ..close();

    canvas.drawPath(darkPath, darkPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
