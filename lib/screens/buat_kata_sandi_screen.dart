import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../admin/role_service.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/back_circle_button.dart';
import '../widgets/pill_buttons.dart';
import '../widgets/pink_blob_background.dart';
import 'verifikasi_screen.dart';

/// Halaman Buat Kata Sandi sesuai desain Figma (Screen 3)
/// Langkah ke-2 pada alur pendaftaran akun baru
class BuatKataSandiScreen extends StatefulWidget {
  final String namaDepan;
  final String namaBelakang;
  final String email;
  final String noHp;
  final bool agreeToTerms;

  const BuatKataSandiScreen({
    super.key,
    required this.namaDepan,
    required this.namaBelakang,
    required this.email,
    this.noHp = '',
    this.agreeToTerms = true,
  });

  @override
  State<BuatKataSandiScreen> createState() => _BuatKataSandiScreenState();
}

class _BuatKataSandiScreenState extends State<BuatKataSandiScreen> {
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;

  bool _isLoading = false;

  static const Color _crimson = Color(0xFFD32F2F);
  static const Color _subtitleGrey = Color(0xFF757575);

  @override
  void initState() {
    super.initState();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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

  Future<void> _handleKonfirmasi() async {
    if (_isLoading) return;

    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (password.isEmpty) {
      _showWarningSnackBar('Silakan isi Kata Sandi');
      return;
    }

    if (password.length < 6) {
      _showWarningSnackBar('Kata sandi minimal 6 karakter');
      return;
    }

    if (password != confirmPassword) {
      _showWarningSnackBar('Konfirmasi kata sandi tidak cocok');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await RoleService.instance.register(
        firstName: widget.namaDepan,
        lastName: widget.namaBelakang,
        email: widget.email,
        password: password,
        noHp: widget.noHp,
      );

      if (!mounted) return;

      if (!result.isSuccess) {
        setState(() {
          _isLoading = false;
        });
        _showWarningSnackBar(
          result.errorMessage ?? 'Pendaftaran gagal. Silakan coba lagi.',
        );
        return;
      }

      setState(() {
        _isLoading = false;
      });

      // Pendaftaran berhasil — SELALU arahkan ke VerifikasiScreen, hapus stack navigasi
      // agar pengguna tidak bisa menekan Back dan melewati verifikasi.
      // Jika email verifikasi gagal terkirim, tampilkan peringatan di VerifikasiScreen.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => VerifikasiScreen(
            email: widget.email,
            // sendOnInit: false karena RoleService.register() sudah mencoba sendEmailVerification.
            // Jika gagal, result.emailVerificationWarning non-null → tampilkan di VerifikasiScreen.
            sendOnInit: false,
            emailVerificationWarning: result.emailVerificationWarning,
          ),
        ),
        // Hapus seluruh stack sehingga tombol Back tidak membawa kembali ke form pendaftaran
        (route) => false,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      _showWarningSnackBar('Terjadi kesalahan. Silakan coba lagi nanti.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      body: PinkBlobBackground(
        child: AnimatedPadding(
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

                // 1. Header: Tombol Back (kiri) & Dekorasi Hati Garis (kanan)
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
                  'Buat Kata Sandi',
                  style: GoogleFonts.poppins(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: _crimson,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Buat kata sandi untuk mengamankan akun Anda',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    color: _subtitleGrey,
                  ),
                ),

                const SizedBox(height: 28),

                // 3. Field Kata Sandi (Obscured dengan show/hide toggle)
                AuthTextField(
                  label: 'Kata Sandi',
                  hintText: 'Isi Kata Sandi',
                  controller: _passwordController,
                  isPassword: true,
                  textInputAction: TextInputAction.next,
                  prefixIcon: const Icon(
                    Icons.lock_outline_rounded,
                    color: _crimson,
                    size: 20,
                  ),
                ),

                const SizedBox(height: 18),

                // 4. Field Konfirmasi Kata Sandi (Obscured dengan show/hide toggle)
                AuthTextField(
                  label: 'Konfirmasi Kata Sandi',
                  hintText: 'Ulangi Kata Sandi',
                  controller: _confirmPasswordController,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _handleKonfirmasi(),
                  prefixIcon: const Icon(
                    Icons.lock_outline_rounded,
                    color: _crimson,
                    size: 20,
                  ),
                ),

                const SizedBox(height: 36),

                // 5. Tombol Konfirmasi (PrimaryPillButton)
                PrimaryPillButton(
                  text: 'Konfirmasi',
                  isLoading: _isLoading,
                  onPressed: _handleKonfirmasi,
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  }
}
