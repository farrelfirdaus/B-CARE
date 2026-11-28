import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/auth_scaffold.dart';
import '../widgets/auth_styles.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/pill_buttons.dart';
import 'buat_kata_sandi_screen.dart';
import 'kebijakan_privasi_screen.dart';
import 'masuk_screen.dart';
import 'syarat_ketentuan_screen.dart';

/// Halaman Daftar Akun / Register Form B-Care (Langkah 1)
/// Desain disamakan persis dengan halaman Masuk Akun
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
        backgroundColor: AuthColors.primary,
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
    final screenHeight = MediaQuery.of(context).size.height;
    final hScale = (screenHeight / 800.0).clamp(0.9, 1.15);

    return AuthScaffold(
      showBackButton: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header Judul & Subjudul (posisi dan style persis seperti Masuk Akun)
          const AuthHeader(
            title: 'Daftar Akun',
            subtitle: 'Daftar untuk mulai memantau kesehatanmu',
          ),
          SizedBox(height: 28 * hScale),

          // 2. Field 1: Nama Depan*
          AuthTextField(
            label: 'Nama Depan',
            isRequired: true,
            hintText: 'Isi Nama Depan',
            controller: _namaDepanController,
            prefixIcon: const Icon(Icons.person_outline_rounded),
          ),
          SizedBox(height: 14 * hScale),

          // 3. Field 2: Nama Belakang*
          AuthTextField(
            label: 'Nama Belakang',
            isRequired: true,
            hintText: 'Isi Nama Belakang',
            controller: _namaBelakangController,
            prefixIcon: const Icon(Icons.person_outline_rounded),
          ),
          SizedBox(height: 14 * hScale),

          // 4. Field 3: Email*
          AuthTextField(
            label: 'Email',
            isRequired: true,
            hintText: 'Isi Email',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: const Icon(Icons.mail_outline_rounded),
          ),
          SizedBox(height: 18 * hScale),

          // 5. Checkbox S&K & Kebijakan Privasi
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
                  activeColor: AuthColors.primary,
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
                      color: AuthColors.labelGrey,
                      height: 1.45,
                    ),
                    children: [
                      TextSpan(
                        text: 'Syarat & Ketentuan',
                        recognizer: _termsRecognizer,
                        style: const TextStyle(
                          color: AuthColors.accentLink,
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
                          color: AuthColors.accentLink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 28 * hScale),

          // 6. Tombol Lanjut
          PrimaryPillButton(
            text: 'Lanjut',
            onPressed: _handleLanjut,
          ),
          SizedBox(height: 22 * hScale),

          // 7. Sudah punya akun? Masuk
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Sudah punya akun? ',
                  style: AuthStyles.promptTextStyle,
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
                    style: AuthStyles.linkTextStyle,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 32 * hScale),
        ],
      ),
    );
  }
}
