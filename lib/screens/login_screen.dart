import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/pink_blob_background.dart';
import 'daftar_screen.dart';
import 'masuk_screen.dart';

/// Halaman Selamat Datang / Welcome Screen B-Care sesuai desain Figma (Screen 1)
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  static const Color _primary = Color(0xFFBD4560);
  static const Color _subtitleGrey = Color(0xFF9D9EA3);

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final screenWidth = mediaQuery.size.width;

    // Basis desain 360 x 800 dp
    final hScale = (screenHeight / 800.0).clamp(0.9, 1.15);

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        child: Stack(
          children: [
            // 1. Blob Atas: 15% tinggi layar, CustomPainter + Path (cubicTo) dan gradasi halus
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: buildSoftBlobWidget(
                width: screenWidth,
                height: screenHeight * 0.15,
                painter: const AuthTopBlobPainter(),
              ),
            ),

            // 2. Blob Bawah: 18% tinggi layar, melengkung naik dari dasar layar sisi tinggi di kanan
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: buildSoftBlobWidget(
                width: screenWidth,
                height: screenHeight * 0.18,
                painter: const AuthBottomBlobPainter(),
              ),
            ),

            // 3. Konten Utama
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: SizedBox(
                height: screenHeight < 720 ? 720 : screenHeight,
                width: screenWidth,
                child: Stack(
                  children: [
                    // Judul "Selamat Datang\ndi B-Care": margin kiri 35 dp, pusat baris pertama ~178 dp (22% tinggi layar)
                    Positioned(
                      top: 178 * hScale - (32 * 1.2 / 2),
                      left: 35,
                      right: 20,
                      child: Text(
                        'Selamat Datang\ndi B-Care',
                        style: GoogleFonts.inter(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: _primary,
                          height: 1.2,
                        ),
                      ),
                    ),

                    // Subjudul 2 baris: margin kiri 37 dp, pusat baris pertama ~254 dp
                    Positioned(
                      top: 254 * hScale - (14 * 1.4 / 2),
                      left: 37,
                      right: 24,
                      child: Text(
                        'Deteksi dini dan informasi kesehatan\npayudara dalam satu aplikasi',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _subtitleGrey,
                          height: 1.4,
                        ),
                      ),
                    ),

                    // Ilustrasi: lebar penuh layar (fitWidth), top ~325 dp (40%), tinggi ~290 dp
                    Positioned(
                      top: 325 * hScale,
                      left: 0,
                      right: 0,
                      height: 290 * hScale,
                      child: Image.asset(
                        'assets/images/ilus_wanita_pita.png',
                        width: screenWidth,
                        fit: BoxFit.fitWidth,
                        alignment: Alignment.center,
                        errorBuilder: (ctx, err, stack) => Image.asset(
                          'assets/images/ilus_wanita_pita.png.png',
                          width: screenWidth,
                          fit: BoxFit.fitWidth,
                          alignment: Alignment.center,
                          errorBuilder: (c, e, s) => const SizedBox.shrink(),
                        ),
                      ),
                    ),

                    // Tombol Masuk: pill, tinggi 44 dp, margin kiri-kanan 18 dp, top ~617 dp
                    Positioned(
                      top: 617 * hScale,
                      left: 18,
                      right: 18,
                      height: 44,
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const MasukScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primary,
                            elevation: 0,
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            'Masuk',
                            style: GoogleFonts.inter(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Tombol Daftar: 13 dp di bawah tombol Masuk, tinggi 44 dp, fill putih, border 1 dp #BD4560
                    Positioned(
                      top: 617 * hScale + 44 + 13,
                      left: 18,
                      right: 18,
                      height: 44,
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const DaftarScreen(),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: _primary, width: 1),
                            elevation: 0,
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            'Daftar',
                            style: GoogleFonts.inter(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: _primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
