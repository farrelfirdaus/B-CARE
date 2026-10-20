import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/auth_text_field.dart';
import '../widgets/back_circle_button.dart';
import '../widgets/pill_buttons.dart';
import '../widgets/pink_blob_background.dart';
import 'buat_kata_sandi_screen.dart';
import 'masuk_screen.dart';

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

  bool _agreeToTerms = false;

  static const Color _crimson = Color(0xFFD32F2F);
  static const Color _subtitleGrey = Color(0xFF757575);

  @override
  void initState() {
    super.initState();
    _namaDepanController = TextEditingController();
    _namaBelakangController = TextEditingController();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _namaDepanController.dispose();
    _namaBelakangController.dispose();
    _emailController.dispose();
    super.dispose();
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
    return Scaffold(
      backgroundColor: Colors.white,
      body: PinkBlobBackground(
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
                        errorBuilder: (ctx, err, stack) => const SizedBox(width: 90),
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

                // 6. Checkbox S&K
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
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _agreeToTerms = !_agreeToTerms;
                          });
                        },
                        child: RichText(
                          text: TextSpan(
                            text: 'Dengan mendaftar akun, saya menyetujui ',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF666666),
                              height: 1.45,
                            ),
                            children: const [
                              TextSpan(
                                text: 'Syarat & Ketentuan',
                                style: TextStyle(
                                  color: _crimson,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextSpan(
                                text: ' dan ',
                              ),
                              TextSpan(
                                text: 'Kebijakan Privasi',
                                style: TextStyle(
                                  color: _crimson,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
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
    );
  }
}
