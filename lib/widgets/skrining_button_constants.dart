import 'package:flutter/material.dart';

/// Konstanta ukuran dan jarak tombol bawah bersama untuk halaman Skrining (Pertanyaan & Hasil)
/// Diambil langsung dari nilai tombol "Lihat Riwayat" di skrining_hasil_screen.dart.
class SkriningButtonConstants {
  /// Padding horizontal (kiri-kanan) tombol dari tepi layar
  static const double horizontalPadding = 20.0;

  /// Jarak dari tepi bawah layar (di atas SafeArea)
  static const double bottomPadding = 16.0;

  /// Tinggi tombol
  static const double height = 50.0;

  /// Radius sudut tombol (rounded)
  static const double radius = 28.0;

  /// Ukuran font teks tombol
  static const double fontSize = 15.0;

  /// Bobot font teks tombol
  static const FontWeight fontWeight = FontWeight.bold;

  /// Letter spacing teks tombol
  static const double letterSpacing = 0.2;

  // --- Konstanta Tombol Kembali Bundar (Round Back Button) ---
  /// Diameter lingkaran tombol kembali bundar (38 dp)
  static const double backButtonDiameter = 38.0;

  /// Ukuran ikon chevron kembali (26 dp)
  static const double backButtonIconSize = 26.0;

  /// Warna latar lingkaran tombol kembali (Raspberry #B8455F)
  static const Color backButtonRaspberry = Color(0xFFB8455F);

  /// Margin kiri tombol kembali dari tepi layar (14 dp)
  static const double backButtonLeftMargin = 14.0;
}
