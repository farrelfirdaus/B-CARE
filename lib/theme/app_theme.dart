
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design System untuk B-Care Community
/// Menyediakan palet warna, tipografi, dan tema Material 3
class AppTheme {
  // Palet Warna Utama
  static const Color primaryPink = Color(0xFFE8919C); // Pink rose utama
  static const Color primaryPinkDark = Color(0xFFD36F7C); // Pink lebih tegas untuk aksen/hover
  static const Color headerPink = Color(0xFFF3B8C4); // Pink muda untuk header / gradient
  static const Color headerPinkDark = Color(0xFFE68997); // Bagian bawah gradient header
  static const Color backgroundLight = Color(0xFFFAF7F8); // Background layar yang hangat & bersih
  static const Color cardWhite = Color(0xFFFFFFFF); // Card putih bersih
  
  // Teks & Netral
  static const Color textDark = Color(0xFF2B2B2B); // Teks isi & judul tebal
  static const Color textSecondary = Color(0xFF8A8A8A); // Teks abu-abu / timestamp
  static const Color dividerColor = Color(0xFFF0E4E6); // Garis pembatas lembut
  static const Color softPinkBg = Color(0xFFFFF0F3); // Background badge / bubble ringan
  static const Color likeActiveColor = Color(0xFFE54360); // Warna merah hati/pink aktif saat disukai

  /// ThemeData kustom Material 3 untuk B-Care Community
  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.poppinsTextTheme();

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: backgroundLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryPink,
        primary: primaryPink,
        secondary: headerPink,
        surface: cardWhite,
        onSurface: textDark,
        onPrimary: Colors.white,
      ),
      textTheme: baseTextTheme.copyWith(
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          color: textDark,
          fontWeight: FontWeight.bold,
          fontSize: 19,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          color: textDark,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(
          color: textDark,
          fontSize: 15,
          height: 1.45,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          color: textDark,
          fontSize: 13.5,
          height: 1.4,
        ),
        bodySmall: baseTextTheme.bodySmall?.copyWith(
          color: textSecondary,
          fontSize: 12,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryPink,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(24),
          ),
        ),
        titleTextStyle: TextStyle(
          fontFamily: 'Poppins',
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.2,
        ),
        iconTheme: IconThemeData(
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardWhite,
        elevation: 1.5,
        shadowColor: Colors.black.withValues(alpha: 0.06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: EdgeInsets.zero,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryPink,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: CircleBorder(),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryPink,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
