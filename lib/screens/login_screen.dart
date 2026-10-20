import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/pill_buttons.dart';
import '../widgets/pink_blob_background.dart';
import 'daftar_screen.dart';
import 'masuk_screen.dart';

/// Halaman Selamat Datang / Welcome Screen B-Care sesuai desain Figma (Screen 1)
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  static const Color _crimson = Color(0xFFD32F2F);
  static const Color _subtitleGrey = Color(0xFF757575);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: PinkBlobBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 36),

                          // 1. Judul tebal Crimson 2 baris
                          Text(
                            'Selamat Datang di\nB-Care',
                            style: GoogleFonts.poppins(
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                              color: _crimson,
                              height: 1.25,
                              letterSpacing: -0.3,
                            ),
                          ),

                          const SizedBox(height: 12),

                          // 2. Subtitle abu-abu semi-bold
                          Text(
                            'Deteksi dini dan informasi kesehatan payudara dalam satu aplikasi',
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: _subtitleGrey,
                              height: 1.45,
                            ),
                          ),

                          const SizedBox(height: 20),

                          // 3. Ilustrasi wanita dengan pita pink besar berdarah keluar tepi kanan
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Transform.translate(
                                offset: Offset(screenWidth * 0.12, 0),
                                child: Image.asset(
                                  'assets/images/ilus_wanita_pita.png',
                                  width: screenWidth * 0.95,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Image.asset(
                                    'assets/images/ilus_wanita_pita.png.png',
                                    width: screenWidth * 0.95,
                                    fit: BoxFit.contain,
                                    errorBuilder: (ctx, err, stack) =>
                                        const SizedBox(height: 220),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // 4. Tombol Masuk (PrimaryPillButton solid crimson)
                          PrimaryPillButton(
                            text: 'Masuk',
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const MasukScreen(),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 14),

                          // 5. Tombol Daftar (OutlinedPillButton teks crimson)
                          OutlinedPillButton(
                            text: 'Daftar',
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const DaftarScreen(),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 32),
                        ],
                      ),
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
