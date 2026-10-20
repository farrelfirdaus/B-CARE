import 'package:flutter/material.dart';

/// Palet warna persis sesuai desain Figma B-Care Menu Profil
class AppColors {
  static const primaryMaroonDark = Color(0xFF6E2A3A);  // Bagian atas gradient header, status bar
  static const primaryMaroonLight = Color(0xFFB25C67); // Bagian bawah gradient header
  static const accentPink = Color(0xFFD98A93);          // Tombol solid (Update, Iya, Simpan)
  static const lightPinkCard = Color(0xFFF8DDE1);       // Background card statistik & form
  static const paleAvatarBg = Color(0xFFF3C7CE);        // Background lingkaran avatar
  static const textMaroon = Color(0xFF8C3A4A);          // Teks angka statistik, judul menu
  static const dangerRed = Color(0xFFC94F4F);           // Teks tombol "Keluar", "Hapus Akun"
  static const dividerGrey = Color(0xFFEDEDED);
  static const bodyWhite = Color(0xFFFFFFFF);

  // Redesign Rose-Crimson Palette (#BE4561)
  /// Primary Crimson-Rose (#BE4561) untuk button fill, judul, link, dan label
  static const primaryRose = Color(0xFFBE4561);

  /// Soft Pink (#F48FB1) untuk lingkaran tombol kembali
  static const softPinkCircle = Color(0xFFF48FB1);

  /// Light Pink (#F4C6D0) untuk border field unfocused
  static const fieldBorderUnfocused = Color(0xFFF4C6D0);

  /// Shadow pink pada card (~20% alpha)
  static final pinkCardShadow = const Color(0xFFBE4561).withAlpha(51);
}
