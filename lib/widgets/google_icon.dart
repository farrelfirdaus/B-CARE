import 'package:flutter/material.dart';

/// Widget ikon Google resmi 4-warna menggunakan file aset PNG resolusi tinggi.
class GoogleIcon extends StatelessWidget {
  final double size;

  const GoogleIcon({super.key, this.size = 24.0});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/google_logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.g_mobiledata_rounded,
          size: size,
          color: const Color(0xFF4285F4),
        );
      },
    );
  }
}
