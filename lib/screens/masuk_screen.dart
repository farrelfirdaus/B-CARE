import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../admin/admin_beranda_screen.dart';
import '../admin/role_service.dart';
import '../theme/app_colors.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/back_circle_button.dart';
import '../widgets/google_icon.dart';
import '../widgets/pill_buttons.dart';
import '../widgets/pink_blob_background.dart';
import 'beranda_screen.dart';
import 'daftar_screen.dart';

/// Halaman Masuk Akun / Login Form B-Care sesuai desain Figma (Screen 2)
class MasukScreen extends StatefulWidget {
  const MasukScreen({super.key});

  @override
  State<MasukScreen> createState() => _MasukScreenState();
}

class _MasukScreenState extends State<MasukScreen> {
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  bool _isLoading = false;

  bool get _isFormValid =>
      _emailController.text.trim().isNotEmpty &&
      _passwordController.text.trim().isNotEmpty;

  static const Color _primaryRose = AppColors.primaryRose;
  static const Color _subtitleGrey = Color(0xFF757575);
  static const Color _borderGrey = Color(0xFFE5E5E8);

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _handleMasuk() async {
    if (_isLoading) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email dan kata sandi harus diisi'),
          backgroundColor: _primaryRose,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await RoleService.instance.authenticate(
        email: email,
        password: password,
      );

      if (!mounted) return;

      if (!result.isSuccess) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.errorMessage ??
                  'Email atau kata sandi yang Anda masukkan salah. Silakan coba lagi.',
            ),
            backgroundColor: _primaryRose,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      // Berhasil autentikasi -> Arahkan sesuai role
      if (result.role == 'admin') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const AdminBerandaScreen(),
          ),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const BerandaScreen(),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terjadi kesalahan. Silakan coba lagi nanti.'),
          backgroundColor: _primaryRose,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handleGoogleLogin() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withAlpha(140),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/logo_bcare.png',
                  height: 48,
                  fit: BoxFit.contain,
                  errorBuilder: (ctx, err, stack) => const Icon(
                    Icons.favorite,
                    color: _primaryRose,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Pilih akun',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D2D2D),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'untuk melanjutkan ke B-Care',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: _subtitleGrey,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(color: Color(0xFFE5E5E8), height: 1),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
                      Navigator.of(dialogContext).pop();
                      setState(() {
                        _isLoading = true;
                      });
                      await RoleService.instance.authenticateGoogle(
                        email: 'hachuuu@gmail.com',
                      );
                      if (!mounted) return;
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const BerandaScreen(),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20.0,
                        vertical: 12.0,
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 18,
                            backgroundColor: Color(0xFFDCDCDC),
                            child: Text(
                              'C',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF333333),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Carmenita Lestari',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF2D2D2D),
                                  ),
                                ),
                                Text(
                                  'hachuuu@gmail.com',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: _subtitleGrey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // f. Divider tipis
                const Divider(color: Color(0xFFE5E5E8), height: 1),

                // g. Item "Tambahkan akun lain"
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      debugPrint('Tambahkan akun lain ditekan');
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20.0,
                        vertical: 14.0,
                      ),
                      child: Row(
                        children: const [
                          Icon(
                            Icons.person_add_alt,
                            color: Color(0xFF333333),
                            size: 22,
                          ),
                          SizedBox(width: 14),
                          Text(
                            'Tambahkan akun lain',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2D2D2D),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // h. Divider tipis
                const Divider(color: Color(0xFFE5E5E8), height: 1),
                const SizedBox(height: 16),

                // i. Teks kecil di bawah
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    'Untuk melanjutkan, Google akan membagikan nama, alamat email, dan foto profil Anda ke B-Care',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF757575),
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleLupaKataSandi() {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan isi email terlebih dahulu untuk reset kata sandi'),
          backgroundColor: AppColors.primaryRose,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Reset Kata Sandi',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: Text(
          'Kirim tautan reset kata sandi ke $email?',
          style: GoogleFonts.poppins(fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: GoogleFonts.poppins(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tautan reset kata sandi telah dikirim ke email Anda'),
                      backgroundColor: Color(0xFF2E7D32),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal mengirim tautan: $e'),
                      backgroundColor: AppColors.primaryRose,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryRose,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: Text(
              'Kirim',
              style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: PinkBlobBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final availableHeight = constraints.maxHeight;

              // Proportional spacing calculated from available height:
              // Title positioned at ~25% screen height
              // Primary "Masuk" button at ~60-65% screen height
              // Google button follows
              // "Belum punya akun? Daftar" near 80% screen height
              final spaceBeforeTitle = (availableHeight * 0.08).clamp(16.0, 72.0);
              final spaceAfterSubtitle = (availableHeight * 0.035).clamp(14.0, 32.0);
              final spaceBeforeMasuk = (availableHeight * 0.055).clamp(16.0, 48.0);
              final spaceBeforeFooter = (availableHeight * 0.045).clamp(16.0, 42.0);

              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: availableHeight),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),

                        // 1. Baris Atas: Tombol Back (kiri) & Dekorasi Hati (kanan)
                        // Heart decoration ~2x larger (38% screen width), anchored top-right at full opacity
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const BackCircleButton(),
                            Image.asset(
                              'assets/images/dekor_hati_garis.png',
                              width: screenWidth * 0.38,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  Image.asset(
                                'assets/images/dekor_hati_garis.png.png',
                                width: screenWidth * 0.38,
                                fit: BoxFit.contain,
                                errorBuilder: (ctx, err, stack) =>
                                    SizedBox(width: screenWidth * 0.38),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: spaceBeforeTitle),

                        // 2. Judul tebal Rose-Crimson (#BE4561) & Subtitle
                        // Headline: 34sp, FontWeight.w800
                        // Subtitle: 16sp, FontWeight.w600, grey #757575
                        Text(
                          'Masuk Akun',
                          style: GoogleFonts.poppins(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryRose,
                            letterSpacing: -0.5,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Masuk untuk melanjutkan ke B-Care',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: _subtitleGrey,
                          ),
                        ),

                        SizedBox(height: spaceAfterSubtitle),

                        // 3. Field Email*
                        AuthTextField(
                          label: 'Email',
                          isRequired: true,
                          hintText: 'Isi Email',
                          controller: _emailController,
                          focusNode: _emailFocus,
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (_) => setState(() {}),
                          prefixIcon: const Icon(
                            Icons.mail_outline_rounded,
                            color: AppColors.primaryRose,
                            size: 20,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // 4. Field Kata Sandi*
                        AuthTextField(
                          label: 'Kata Sandi',
                          isRequired: true,
                          hintText: 'Isi Kata Sandi',
                          controller: _passwordController,
                          focusNode: _passwordFocus,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          onChanged: (_) => setState(() {}),
                          onFieldSubmitted: (_) => _handleMasuk(),
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            color: AppColors.primaryRose,
                            size: 20,
                          ),
                        ),

                        const SizedBox(height: 10),

                        // 5. Tautan Lupa Kata Sandi (kanan)
                        Align(
                          alignment: Alignment.centerRight,
                          child: InkWell(
                            onTap: _handleLupaKataSandi,
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 4,
                              ),
                              child: Text(
                                'Lupa kata sandi?',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryRose,
                                ),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: spaceBeforeMasuk),

                        // 6. Tombol Masuk (~60-65% screen height)
                        PrimaryPillButton(
                          text: 'Masuk',
                          isLoading: _isLoading,
                          onPressed: (_isFormValid && !_isLoading) ? _handleMasuk : null,
                        ),

                        const SizedBox(height: 16),

                        // 7. Divider teks "atau masuk dengan"
                        Center(
                          child: Text(
                            'atau masuk dengan',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: _subtitleGrey,
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // 8. Tombol Google (Outlined Pill Button)
                        OutlinedPillButton(
                          text: 'Google',
                          borderColor: _borderGrey,
                          textColor: const Color(0xFF2D2D2D),
                          leading: const GoogleIcon(size: 22),
                          onPressed: _isLoading ? null : _handleGoogleLogin,
                        ),

                        SizedBox(height: spaceBeforeFooter),

                        // 9. Belum punya akun? Daftar (~80% screen height)
                        Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Belum punya akun? ',
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  color: _subtitleGrey,
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (context) => const DaftarScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Daftar',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryRose,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),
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
