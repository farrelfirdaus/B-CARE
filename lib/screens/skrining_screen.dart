import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/skrining_blob_background.dart';
import 'skrining_persetujuan_screen.dart';

/// Halaman Pembuka Skrining Kanker Payudara B-Care (Layar 1 Figma)
class SkriningScreen extends StatelessWidget {
  final bool showBackButton;

  const SkriningScreen({
    super.key,
    this.showBackButton = true,
  });

  static const Color _raspberryTitle = Color(0xFFBE4562);
  static const Color _raspberryBtn = Color(0xFFB8455F);
  static const Color _backCirclePink = Color(0xFFEE7C97);
  static const Color _darkGreyText = Color(0xFF4A4A4A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SkriningBlobBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = MediaQuery.sizeOf(context).width;

              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Bagian Atas: Tombol Kembali, Judul, & Paragraf
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 16),
                              // Tombol kembali khusus halaman ini (lingkaran 32 dp pink, chevron putih tipis)
                              if (showBackButton)
                                InkWell(
                                  onTap: () {
                                    if (Navigator.canPop(context)) {
                                      Navigator.pop(context);
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: const BoxDecoration(
                                      color: _backCirclePink,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.arrow_back_ios_new_rounded,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 24),

                              // Judul "Skrining Kanker Payudara" (2 baris, rata kiri, bold ~32 sp, raspberry)
                              Text(
                                'Skrining Kanker\nPayudara',
                                textAlign: TextAlign.left,
                                style: GoogleFonts.poppins(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: _raspberryTitle,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Paragraf deskripsi (Poppins semibold ~14 sp, abu gelap, rata kiri, 2 spasi di tengah)
                              Text(
                                'Yuk lakukan skrining sesuai kondisi yang sebenar-benarnya.  Lakukan skrining setiap bulan, setelah melakukan sadari.',
                                textAlign: TextAlign.left,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _darkGreyText,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(),

                        // Bagian Bawah: Ilustrasi selebar layar dengan Tombol "Lanjut" menumpuk di bagian bawah
                        Stack(
                          alignment: Alignment.bottomCenter,
                          clipBehavior: Clip.none,
                          children: [
                            // Ilustrasi wanita pita
                            Image.asset(
                              'assets/images/ilus_wanita_pita.png',
                              width: screenWidth,
                              fit: BoxFit.contain,
                            ),

                            // Tombol "Lanjut" (pil, lebar ~60% layar, tinggi 48 dp, raspberry, teks putih bold)
                            Positioned(
                              bottom: 18,
                              child: SizedBox(
                                width: screenWidth * 0.60,
                                height: 48,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const SkriningPersetujuanScreen(),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _raspberryBtn,
                                    foregroundColor: Colors.white,
                                    elevation: 4,
                                    shadowColor: _raspberryBtn.withValues(
                                      alpha: 0.35,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    padding: EdgeInsets.zero,
                                  ),
                                  child: Text(
                                    'Lanjut',
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
