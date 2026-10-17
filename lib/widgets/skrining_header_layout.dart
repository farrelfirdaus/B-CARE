import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'skrining_back_button.dart';

/// Widget layout bersama (header pink + lembar putih rounded) untuk semua halaman skrining
/// (pertanyaan skrining dan hasil skrining).
///
/// Memastikan:
/// 1. Warna pink header mengisi area status bar dan memanjang mulus di belakang
///    sudut melengkung lembar putih (tanpa celah putih atau potongan).
/// 2. Lembar putih memiliki borderRadius di sudut atas (radius 30) dan mengisi
///    sisa layar sampai bawah secara penuh (warna pink tidak terlihat di bawah).
/// 3. Warna pink konsisten sama persis (#E4A0A0) tanpa garis tepi atau bayangan pada sambungan.
class SkriningHeaderLayout extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final bool showBackButton;
  final Widget child;
  final Widget? bottomBar;
  final IconData? backIcon;

  const SkriningHeaderLayout({
    super.key,
    this.title = 'Skrining',
    this.onBack,
    this.showBackButton = true,
    required this.child,
    this.bottomBar,
    this.backIcon,
  });

  // Konstanta warna pink seragam sesuai spesifikasi Figma (#E4A0A0)
  static const Color headerPink = Color(0xFFE4A0A0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Warna pink sama persis mengisi seluruh latar termasuk area status bar
      backgroundColor: headerPink,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        // bottom: false memastikan lembar putih menutupi layar sampai paling bawah
        bottom: false,
        child: Column(
          children: [
            // 1. Area Header Pink (Judul "Skrining" dan Tombol Panah Kembali)
            _buildHeader(context),

            // 2. Lembar Konten Putih dengan Sudut Atas Membulat (Radius 30)
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(30)),
                  child: Column(
                    children: [
                      // Isi konten scrollable
                      Expanded(
                        child: SafeArea(
                          top: false,
                          bottom: bottomBar == null,
                          child: child,
                        ),
                      ),

                      // Area tombol bawah jika ada
                      if (bottomBar != null)
                        SafeArea(
                          top: false,
                          child: bottomBar!,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Tombol Kembali: sama persis dengan riwayat_skrining_screen.dart
          if (showBackButton)
            Positioned(
              left: 14.0,
              child: SkriningBackButton(
                onPressed: onBack ?? () => Navigator.maybePop(context),
              ),
            ),

          // Judul "Skrining" putih, bold di tengah
          Text(
            title,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
