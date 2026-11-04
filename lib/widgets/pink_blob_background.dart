import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Helper untuk membungkus CustomPainter blob dengan ImageFiltered blur
Widget buildSoftBlobWidget({
  required double width,
  required double height,
  required CustomPainter painter,
}) {
  return IgnorePointer(
    child: SizedBox(
      width: width,
      height: height,
      child: ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: CustomPaint(
          size: Size(width, height),
          painter: painter,
        ),
      ),
    ),
  );
}

/// Blob Atas Beranda: Mengalir dari pojok kiri atas (0-20% tinggi layar),
/// sisi kiri lebih pekat (#FFD9E0) dan menutupi sampai bawah painter,
/// sisi kanan lebih terang (#FFF1F4) dan memudar ke putih (alpha 0).
/// Bawahnya berupa gelombang halus yang naik ke arah kanan.
/// Berlapis 2 gelombang dengan layer kedua ber-opacity 45%.
class BerandaTopBlobPainter extends CustomPainter {
  const BerandaTopBlobPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Layer 1 (Base Wave)
    final path1 = Path()
      ..moveTo(-15, -15)
      ..lineTo(-15, h * 0.95)
      ..cubicTo(
        w * 0.35, h * 1.05,
        w * 0.68, h * 0.55,
        w + 15, h * 0.32,
      )
      ..lineTo(w + 15, -15)
      ..close();

    final paint1 = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(w * 0.85, h),
        const [
          Color(0xFFFFD9E0),
          Color(0xFFFFF1F4),
          Color(0x00FFF1F4),
        ],
        const [0.0, 0.55, 1.0],
      );

    canvas.drawPath(path1, paint1);

    // Layer 2 (Gelombang bertumpuk lebih terang, opacity ~45%)
    final path2 = Path()
      ..moveTo(-15, -15)
      ..lineTo(-15, h * 0.80)
      ..cubicTo(
        w * 0.28, h * 0.92,
        w * 0.62, h * 0.40,
        w + 15, h * 0.22,
      )
      ..lineTo(w + 15, -15)
      ..close();

    final paint2 = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(w * 0.75, h * 0.85),
        [
          const Color(0xFFFFD9E0).withValues(alpha: 0.45),
          const Color(0xFFFFF1F4).withValues(alpha: 0.45),
          const Color(0x00FFF1F4),
        ],
        const [0.0, 0.50, 1.0],
      );

    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Blob Atas Selamat Datang & Masuk Akun:
/// Lengkung dari kiri-atas yang melebar ke kanan.
/// Berlapis 2 gelombang dengan layer kedua ber-opacity 45%.
class AuthTopBlobPainter extends CustomPainter {
  const AuthTopBlobPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Layer 1 (Base Wave)
    final path1 = Path()
      ..moveTo(-15, -15)
      ..lineTo(-15, h * 0.60)
      ..cubicTo(
        w * 0.35, h * 0.70,
        w * 0.65, h * 1.05,
        w + 15, h * 0.95,
      )
      ..lineTo(w + 15, -15)
      ..close();

    final paint1 = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(w, h),
        const [
          Color(0xFFFFD9E0),
          Color(0xFFFFF1F4),
          Color(0x00FFF1F4),
        ],
        const [0.0, 0.65, 1.0],
      );

    canvas.drawPath(path1, paint1);

    // Layer 2 (Gelombang bertumpuk, opacity ~45%)
    final path2 = Path()
      ..moveTo(-15, -15)
      ..lineTo(-15, h * 0.45)
      ..cubicTo(
        w * 0.30, h * 0.55,
        w * 0.70, h * 0.90,
        w + 15, h * 0.80,
      )
      ..lineTo(w + 15, -15)
      ..close();

    final paint2 = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(w, h * 0.85),
        [
          const Color(0xFFFFD9E0).withValues(alpha: 0.45),
          const Color(0xFFFFF1F4).withValues(alpha: 0.45),
          const Color(0x00FFF1F4),
        ],
        const [0.0, 0.50, 1.0],
      );

    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Blob Bawah Selamat Datang, Masuk Akun, & Daftar Akun:
/// Gradasi pink lembut melengkung halus dan menyebar di sudut kanan bawah.
/// Posisi diturunkan agar mengisi area bawah layar secara estetis dan tidak menutupi teks/form.
class AuthBottomBlobPainter extends CustomPainter {
  const AuthBottomBlobPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Layer 1 (Gelombang lembut dasar di sudut kanan bawah)
    final path1 = Path()
      ..moveTo(-15, h + 20)
      ..lineTo(-15, h * 0.82)
      ..cubicTo(
        w * 0.35, h * 0.78,
        w * 0.65, h * 0.52,
        w + 20, h * 0.36,
      )
      ..lineTo(w + 20, h + 20)
      ..close();

    final paint1 = Paint()
      ..shader = ui.Gradient.linear(
        Offset(w, h),
        Offset(w * 0.20, h * 0.20),
        const [
          Color(0xFFFFD9E0),
          Color(0xFFFFF1F4),
          Color(0x00FFF1F4),
        ],
        const [0.0, 0.55, 1.0],
      );

    canvas.drawPath(path1, paint1);

    // Layer 2 (Gelombang bertumpuk lebih lembut, opacity ~50%)
    final path2 = Path()
      ..moveTo(-15, h + 20)
      ..lineTo(-15, h * 0.88)
      ..cubicTo(
        w * 0.40, h * 0.84,
        w * 0.70, h * 0.62,
        w + 20, h * 0.46,
      )
      ..lineTo(w + 20, h + 20)
      ..close();

    final paint2 = Paint()
      ..shader = ui.Gradient.linear(
        Offset(w, h),
        Offset(w * 0.30, h * 0.30),
        [
          const Color(0xFFFFD9E0).withValues(alpha: 0.50),
          const Color(0xFFFFF1F4).withValues(alpha: 0.50),
          const Color(0x00FFF1F4),
        ],
        const [0.0, 0.50, 1.0],
      );

    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Latar belakang dekoratif blob pink lembut di bagian atas dan bawah layar auth.
class PinkBlobBackground extends StatelessWidget {
  final Widget child;
  final bool showTopBlob;
  final bool showBottomBlob;

  const PinkBlobBackground({
    super.key,
    required this.child,
    this.showTopBlob = true,
    this.showBottomBlob = true,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final screenWidth = size.width;
    final screenHeight = size.height;

    return Stack(
      children: [
        const Positioned.fill(
          child: ColoredBox(color: Colors.white),
        ),
        if (showTopBlob)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: buildSoftBlobWidget(
              width: screenWidth,
              height: screenHeight * 0.17,
              painter: const AuthTopBlobPainter(),
            ),
          ),
        if (showBottomBlob)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: buildSoftBlobWidget(
              width: screenWidth,
              height: screenHeight * 0.22,
              painter: const AuthBottomBlobPainter(),
            ),
          ),
        child,
      ],
    );
  }
}


