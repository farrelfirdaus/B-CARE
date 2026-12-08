import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/skrining_palette.dart';
import 'skrining_back_button.dart';

/// Widget layout bersama (header pink + lembar putih rounded) untuk semua halaman skrining
/// (pertanyaan skrining dan hasil skrining).
///
/// Memastikan:
/// 1. Warna pink header mengisi area status bar dan memanjang mulus di belakang
///    sudut melengkung lembar putih (tanpa celah putih atau potongan).
/// 2. Lembar putih memiliki borderRadius di sudut atas (radius 30) dan mengisi
///    sisa layar sampai bawah secara penuh (warna pink tidak terlihat di bawah).
/// 3. Warna pink konsisten sama persis (#E4A0A0 secara bawaan) tanpa garis tepi atau bayangan pada sambungan.
class SkriningHeaderLayout extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final bool showBackButton;
  final Widget child;
  final Widget? bottomBar;
  final IconData? backIcon;
  final SkriningPalette palette;

  const SkriningHeaderLayout({
    super.key,
    this.title = 'Skrining',
    this.onBack,
    this.showBackButton = true,
    required this.child,
    this.bottomBar,
    this.backIcon,
    this.palette = SkriningPalette.legacy,
  });

  // Konstanta warna pink seragam sesuai spesifikasi Figma (#E4A0A0)
  static const Color headerPink = Color(0xFFE4A0A0);

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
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
              decoration: BoxDecoration(
                color: palette.sheetBg,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(30)),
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
    );

    return Scaffold(
      // Warna pink sama persis mengisi seluruh latar termasuk area status bar
      backgroundColor: palette.headerColor,
      resizeToAvoidBottomInset: true,
      body: palette.headerGradientEnd != null
          ? Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [palette.headerColor, palette.headerGradientEnd!],
                  stops: const [0.0, 0.22],
                ),
              ),
              child: content,
            )
          : content,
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
                backgroundColor: palette.backButtonBg,
                iconColor: palette.backButtonIcon,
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
