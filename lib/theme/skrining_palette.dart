import 'package:flutter/material.dart';

/// Palet warna terpusat untuk alur Skrining Kanker Payudara.
///
/// Menyediakan preset [legacy] (nilai bawaan untuk menjaga halaman Hasil & Riwayat
/// tidak berubah) dan [pertanyaan] (palet pink-magenta untuk 12 halaman pertanyaan).
class SkriningPalette {
  final Color headerColor;
  final Color? headerGradientEnd;
  final Color backButtonBg;
  final Color backButtonIcon;
  final Color sheetBg;
  final Color progressFill;
  final Color progressTrack;
  final Color sectionTitle;
  final Color cardBorder;
  final Color inputBorder;
  final Color inputFocusBorder;
  final Color optionBorder;
  final Color optionSelectedBg;
  final Color optionSelectedBorder;
  final Color optionText;
  final Color optionSelectedText;

  const SkriningPalette({
    required this.headerColor,
    this.headerGradientEnd,
    required this.backButtonBg,
    required this.backButtonIcon,
    required this.sheetBg,
    required this.progressFill,
    required this.progressTrack,
    required this.sectionTitle,
    required this.cardBorder,
    required this.inputBorder,
    required this.inputFocusBorder,
    required this.optionBorder,
    required this.optionSelectedBg,
    required this.optionSelectedBorder,
    required this.optionText,
    required this.optionSelectedText,
  });

  /// Palet bawaan (warna lama) — dipakai sebagai default oleh widget bersama
  /// agar halaman Hasil Skrining dan Riwayat Skrining tidak berubah.
  static const SkriningPalette legacy = SkriningPalette(
    headerColor: Color(0xFFE4A0A0),
    headerGradientEnd: null,
    backButtonBg: Colors.white,
    backButtonIcon: Color(0xFFBD4560),
    sheetBg: Colors.white,
    progressFill: Color(0xFF5C1F14),
    progressTrack: Color(0xFFE5E5EA),
    sectionTitle: Color(0xFF222222),
    cardBorder: Color(0xFFF3CBD4),
    inputBorder: Color(0xFFDCDCE0),
    inputFocusBorder: Color(0xFFE48F94),
    optionBorder: Color(0xFFF3CBD4),
    optionSelectedBg: Color(0xFFD98B8F),
    optionSelectedBorder: Color(0xFFD98B8F),
    optionText: Color(0xFF757575),
    optionSelectedText: Colors.white,
  );

  static const Color _pinkHeader = Color(0xFFD9536B);
  static const Color _pinkHeaderEnd = Color(0xFFC73E58);
  static const Color _magentaAccent = Color(0xFFBE4561);

  /// Palet baru (crimson-rose B-Care) — hanya dipakai oleh 12 halaman pertanyaan.
  static const SkriningPalette pertanyaan = SkriningPalette(
    headerColor: _pinkHeader,
    headerGradientEnd: _pinkHeaderEnd,
    backButtonBg: Color(0xFFFFF0F3),
    backButtonIcon: _magentaAccent,
    sheetBg: Color(0xFFFEF6F7),
    progressFill: _magentaAccent,
    progressTrack: Color(0xFFF4C6D0),
    sectionTitle: _magentaAccent,
    cardBorder: Color(0xFFF3CBD4),
    inputBorder: _pinkHeader,
    inputFocusBorder: _magentaAccent,
    optionBorder: Color(0xFFF3CBD4),
    optionSelectedBg: _magentaAccent,
    optionSelectedBorder: _magentaAccent,
    optionText: Color(0xFF757575),
    optionSelectedText: Colors.white,
  );

  /// Palet header untuk halaman Hasil Skrining: warna header & ikon chevron
  /// identik dengan [pertanyaan], namun lingkaran tombol kembali & lembar konten tetap putih.
  static const SkriningPalette hasil = SkriningPalette(
    headerColor: _pinkHeader,
    headerGradientEnd: _pinkHeaderEnd,
    backButtonBg: Colors.white,
    backButtonIcon: _magentaAccent,
    sheetBg: Colors.white,
    progressFill: Color(0xFF5C1F14),
    progressTrack: Color(0xFFE5E5EA),
    sectionTitle: Color(0xFF222222),
    cardBorder: Color(0xFFF3CBD4),
    inputBorder: Color(0xFFDCDCE0),
    inputFocusBorder: Color(0xFFE48F94),
    optionBorder: Color(0xFFF3CBD4),
    optionSelectedBg: Color(0xFFD98B8F),
    optionSelectedBorder: Color(0xFFD98B8F),
    optionText: Color(0xFF757575),
    optionSelectedText: Colors.white,
  );
}
