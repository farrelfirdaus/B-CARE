import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet warna autentikasi B-Care persis sesuai halaman Masuk Akun
class AuthColors {
  /// Warna utama rose/crimson gelap (#BD4560) untuk judul, tombol utama, dan border fokus
  static const Color primary = Color(0xFFBD4560);

  /// Warna link aksen berry (#AE2758) untuk link ("Lupa kata sandi?", "Daftar", "Masuk", S&K)
  static const Color accentLink = Color(0xFFAE2758);

  /// Abu-abu subjudul (#9D9EA3)
  static const Color subtitleGrey = Color(0xFF9D9EA3);

  /// Abu-abu label dan teks pendukung (#636363)
  static const Color labelGrey = Color(0xFF636363);

  /// Abu-abu hint/placeholder field (#B6B6B6)
  static const Color hintGrey = Color(0xFFB6B6B6);

  /// Pink lembut untuk border text field kondisi unfocused (#F0C6D1)
  static const Color inputBorder = Color(0xFFF0C6D1);

  /// Muted soft pink untuk icon prefix di dalam text field (#DAA9AB)
  static const Color iconMuted = Color(0xFFDAA9AB);

  /// Soft pink lingkaran tombol kembali (#F387AB)
  static const Color backButtonBg = Color(0xFFF387AB);

  /// Teks gelap isi input (#222222)
  static const Color textDark = Color(0xFF222222);
}

/// Tipografi dan gaya teks autentikasi B-Care persis sesuai halaman Masuk Akun
class AuthStyles {
  /// Judul layar auth: Inter w800 32sp #BD4560, height 1.2
  static TextStyle titleStyle = GoogleFonts.inter(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: AuthColors.primary,
    height: 1.2,
  );

  /// Subjudul layar auth: Inter w600 14sp #9D9EA3
  static TextStyle subtitleStyle = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AuthColors.subtitleGrey,
  );

  /// Label field: Poppins w600 14sp #636363 (dan tanda * berwarna sama)
  static TextStyle labelStyle = GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AuthColors.labelGrey,
  );

  /// Hint field: Poppins w500 14sp #B6B6B6
  static TextStyle hintStyle = GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AuthColors.hintGrey,
  );

  /// Isi text field: Poppins 14sp #222222
  static TextStyle inputStyle = GoogleFonts.poppins(
    fontSize: 14,
    color: AuthColors.textDark,
  );

  /// Teks tombol utama: Inter w700 17sp Putih
  static TextStyle primaryButtonTextStyle = GoogleFonts.inter(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  /// Teks link: Poppins bold 13.5sp #AE2758
  static TextStyle linkTextStyle = GoogleFonts.poppins(
    fontSize: 13.5,
    fontWeight: FontWeight.bold,
    color: AuthColors.accentLink,
  );

  /// Teks pendukung footer: Poppins 13.5sp #636363
  static TextStyle promptTextStyle = GoogleFonts.poppins(
    fontSize: 13.5,
    color: AuthColors.labelGrey,
  );
}

