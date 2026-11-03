import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/auth_text_field.dart';
import '../widgets/back_circle_button.dart';
import '../widgets/pill_buttons.dart';
import '../widgets/pink_blob_background.dart';
import 'buat_kata_sandi_screen.dart';
import 'kebijakan_privasi_screen.dart';
import 'masuk_screen.dart';
import 'syarat_ketentuan_screen.dart';

/// Halaman Daftar Akun / Register Form B-Care (Langkah 1)
class DaftarScreen extends StatefulWidget {
  const DaftarScreen({super.key});

  @override
  State<DaftarScreen> createState() => _DaftarScreenState();
}

class _DaftarScreenState extends State<DaftarScreen> {
  late final TextEditingController _namaDepanController;
  late final TextEditingController _namaBelakangController;
  late final TextEditingController _emailController;

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  bool _agreeToTerms = false;

  static const Color _crimson = Color(0xFFD32F2F);
  static const Color _subtitleGrey = Color(0xFF757575);

  @override
  void initState() {
    super.initState();
    _namaDepanController = TextEditingController();
    _namaBelakangController = TextEditingController();
    _emailController = TextEditingController();

    _termsRecognizer = TapGestureRecognizer()..onTap = _openSyaratKetentuan;
    _privacyRecognizer = TapGestureRecognizer()..onTap = _openKebijakanPrivasi;
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    _namaDepanController.dispose();
    _namaBelakangController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _openSyaratKetentuan() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SyaratKetentuanScreen(),
      ),
    );
  }

  void _openKebijakanPrivasi() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const KebijakanPrivasiScreen(),
      ),
    );
  }

  void _showWarningSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 13.5),
        ),
        backgroundColor: _crimson,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleLanjut() {
    final namaDepan = _namaDepanController.text.trim();
    final namaBelakang = _namaBelakangController.text.trim();
    final email = _emailController.text.trim();

    if (namaDepan.isEmpty) {
      _showWarningSnackBar('Silakan isi Nama Depan');
      return;
    }

    if (namaBelakang.isEmpty) {
      _showWarningSnackBar('Silakan isi Nama Belakang');
      return;
    }

    if (email.isEmpty) {
      _showWarningSnackBar('Silakan isi Email');
      return;
    }

    if (!_agreeToTerms) {
      _showWarningSnackBar(
        'Harap setujui Syarat & Ketentuan dan Kebijakan Privasi',
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BuatKataSandiScreen(
          namaDepan: namaDepan,
          namaBelakang: namaBelakang,
          email: email,
          agreeToTerms: _agreeToTerms,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;
    final keyboardHeight = mediaQuery.viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ─── 1. LAYER BACKGROUND STATIS (TETAP DI POSISI FISIK LAYAR) ───
          const Positioned.fill(
            child: ColoredBox(color: Colors.white),
          ),

          // 1. Blob Atas: Pink lembut di bagian atas layar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: buildSoftBlobWidget(
              width: screenWidth,
              height: screenHeight * 0.17,
              painter: const AuthTopBlobPainter(),
            ),
          ),

          // 2. Gradasi Bawah: RadialGradient menyebar lembut dari sudut kanan bawah
          // Diposisikan benar-benar di dasar layar (bottom: 0) mendekati navigasi Android,
          // bagian tengah halaman tetap bersih dan dominan putih.
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: screenHeight * 0.30,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.85, 1.15),
                    radius: 1.15,
                    colors: [
                      const Color(0xFFFFD9E0).withValues(alpha: 0.75),
                      const Color(0xFFFFF1F4).withValues(alpha: 0.35),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // ─── 2. LAYER FORMULIR SCROLLABLE & RESPONSIF KEYBOARD ───
          AnimatedPadding(
            padding: EdgeInsets.only(bottom: keyboardHeight),
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            child: SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const SizedBox(height: 16),

                // 1. Header: Tombol Back (kiri) & Dekorasi Hati (kanan)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const BackCircleButton(),
                    Image.asset(
                      'assets/images/dekor_hati_garis.png',
                      width: 90,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          Image.asset(
                        'assets/images/dekor_hati_garis.png.png',
                        width: 90,
                        fit: BoxFit.contain,
                        errorBuilder: (ctx, err, stack) =>
                            const SizedBox(width: 90),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // 2. Judul tebal Crimson & Subtitle
                Text(
                  'Daftar Akun',
                  style: GoogleFonts.poppins(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: _crimson,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Daftar untuk mulai memantau kesehatanmu',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    color: _subtitleGrey,
                  ),
                ),

                const SizedBox(height: 28),

                // 3. Field 1: Nama Depan*
                AuthTextField(
                  label: 'Nama Depan',
                  isRequired: true,
                  hintText: 'Isi Nama Depan',
                  controller: _namaDepanController,
                  prefixIcon: const Icon(
                    Icons.person_outline_rounded,
                    color: _crimson,
                    size: 20,
                  ),
                ),

                const SizedBox(height: 18),

                // 4. Field 2: Nama Belakang*
                AuthTextField(
                  label: 'Nama Belakang',
                  isRequired: true,
                  hintText: 'Isi Nama Belakang',
                  controller: _namaBelakangController,
                  prefixIcon: const Icon(
                    Icons.person_outline_rounded,
                    color: _crimson,
                    size: 20,
                  ),
                ),

                const SizedBox(height: 18),

                // 5. Field 3: Email*
                AuthTextField(
                  label: 'Email',
                  isRequired: true,
                  hintText: 'Isi Email',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: const Icon(
                    Icons.mail_outline_rounded,
                    color: _crimson,
                    size: 20,
                  ),
                ),

                const SizedBox(height: 20),

                // 6. Checkbox S&K & Kebijakan Privasi
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: _agreeToTerms,
                        onChanged: (val) {
                          setState(() {
                            _agreeToTerms = val ?? false;
                          });
                        },
                        activeColor: _crimson,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        side: const BorderSide(
                          color: Color(0xFFC0C0C0),
                          width: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          text: 'Dengan mendaftar akun, saya menyetujui ',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF666666),
                            height: 1.45,
                          ),
                          children: [
                            TextSpan(
                              text: 'Syarat & Ketentuan',
                              recognizer: _termsRecognizer,
                              style: const TextStyle(
                                color: _crimson,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const TextSpan(
                              text: ' dan ',
                            ),
                            TextSpan(
                              text: 'Kebijakan Privasi',
                              recognizer: _privacyRecognizer,
                              style: const TextStyle(
                                color: _crimson,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // 7. Tombol Lanjut (PrimaryPillButton)
                PrimaryPillButton(
                  text: 'Lanjut',
                  onPressed: _handleLanjut,
                ),

                const SizedBox(height: 24),

                // 8. Sudah punya akun? Masuk
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Sudah punya akun? ',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: _subtitleGrey,
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) => const MasukScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'Masuk',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: _crimson,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    ],
  ),
);
  }
}
