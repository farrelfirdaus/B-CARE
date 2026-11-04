import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../admin/admin_beranda_screen.dart';
import '../admin/role_service.dart';
import '../services/auth_session.dart';
import '../services/preference_service.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_styles.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/pill_buttons.dart';
import 'beranda_screen.dart';
import 'daftar_screen.dart';

/// Halaman Masuk Aku / Login Form B-Care sesuai desain Figma (Screen 2)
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

  void _handleMasukClick() {
    if (_isLoading) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email dan kata sandi wajib diisi'),
          backgroundColor: AuthColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    _handleMasuk();
  }

  Future<void> _handleMasuk() async {
    if (_isLoading) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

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
            backgroundColor: AuthColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      // Berhasil autentikasi -> Catat sesi in-memory
      final assignedRole = (result.role.toLowerCase() == 'admin' ||
              result.role.toLowerCase() == 'petugas')
          ? 'petugas'
          : 'user';
      final resolvedName = (result.user?.displayName != null &&
              result.user!.displayName!.trim().isNotEmpty &&
              result.user!.displayName!.trim().toLowerCase() != 'carmenita lestari')
          ? result.user!.displayName!.trim()
          : (PreferenceService.instance.currentUser.fullName.isNotEmpty &&
                  PreferenceService.instance.currentUser.fullName.toLowerCase() != 'carmenita lestari' &&
                  PreferenceService.instance.currentUser.fullName.toLowerCase() != 'user'
              ? PreferenceService.instance.currentUser.fullName
              : null);
      AuthSession.instance.login(
        role: assignedRole,
        nama: resolvedName,
      );

      // Arahkan sesuai role
      if (assignedRole == 'petugas') {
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
          backgroundColor: AuthColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handleGoogleLogin() {
    final currentUser = RoleService.instance.currentUser;
    final String existingEmail = (currentUser?.email != null && currentUser!.email!.isNotEmpty)
        ? currentUser.email!
        : '';
    final String existingName = (currentUser?.displayName != null &&
            currentUser!.displayName!.isNotEmpty &&
            currentUser!.displayName!.toLowerCase() != 'carmenita lestari')
        ? currentUser!.displayName!
        : (PreferenceService.instance.currentUser.fullName.isNotEmpty &&
                PreferenceService.instance.currentUser.fullName.toLowerCase() != 'carmenita lestari' &&
                PreferenceService.instance.currentUser.fullName.toLowerCase() != 'user'
            ? PreferenceService.instance.currentUser.fullName
            : (existingEmail.isNotEmpty ? existingEmail.split('@').first : 'Pengguna'));
    final String initialLetter = existingName.trim().isNotEmpty
        ? existingName.trim()[0].toUpperCase()
        : 'P';

    showDialog(
      context: context,
      barrierColor: Colors.black.withAlpha(140),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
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
                    color: AuthColors.primary,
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
                    color: AuthColors.subtitleGrey,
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
                      final authResult = await RoleService.instance.authenticateGoogle(
                        email: existingEmail,
                      );
                      if (!mounted) return;
                      setState(() {
                        _isLoading = false;
                      });
                      if (authResult.isSuccess) {
                        final assignedRole = (authResult.role.toLowerCase() == 'admin' || authResult.role.toLowerCase() == 'petugas')
                            ? 'petugas'
                            : 'user';
                        final resolvedGoogleName = (authResult.user?.displayName != null &&
                                authResult.user!.displayName!.trim().isNotEmpty &&
                                authResult.user!.displayName!.trim().toLowerCase() != 'carmenita lestari')
                            ? authResult.user!.displayName!.trim()
                            : (existingName != 'Carmenita Lestari' ? existingName : null);
                        AuthSession.instance.login(
                          role: assignedRole,
                          nama: resolvedGoogleName,
                        );
                        if (assignedRole == 'petugas') {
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
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(authResult.errorMessage ?? 'Gagal masuk dengan Google.'),
                            backgroundColor: AuthColors.primary,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20.0,
                        vertical: 12.0,
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: const Color(0xFFDCDCDC),
                            child: Text(
                              initialLetter,
                              style: const TextStyle(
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
                                  existingName,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF2D2D2D),
                                  ),
                                ),
                                Text(
                                  existingEmail,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AuthColors.subtitleGrey,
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
                const Divider(color: Color(0xFFE5E5E8), height: 1),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
                      Navigator.of(dialogContext).pop();
                      setState(() {
                        _isLoading = true;
                      });
                      final authResult = await RoleService.instance.signInWithGoogle();
                      if (!mounted) return;
                      setState(() {
                        _isLoading = false;
                      });
                      if (authResult.isSuccess) {
                        final assignedRole = (authResult.role.toLowerCase() == 'admin' ||
                                authResult.role.toLowerCase() == 'petugas')
                            ? 'petugas'
                            : 'user';
                        final resolvedOAuthName = (authResult.user?.displayName != null &&
                                authResult.user!.displayName!.trim().isNotEmpty &&
                                authResult.user!.displayName!.trim().toLowerCase() != 'carmenita lestari')
                            ? authResult.user!.displayName!.trim()
                            : (PreferenceService.instance.currentUser.fullName.isNotEmpty &&
                                    PreferenceService.instance.currentUser.fullName.toLowerCase() != 'carmenita lestari' &&
                                    PreferenceService.instance.currentUser.fullName.toLowerCase() != 'user'
                                ? PreferenceService.instance.currentUser.fullName
                                : null);
                        AuthSession.instance.login(
                          role: assignedRole,
                          nama: resolvedOAuthName,
                        );
                        if (assignedRole == 'petugas') {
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
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              authResult.errorMessage ??
                                  'Gagal masuk menggunakan akun Google lain.',
                            ),
                            backgroundColor: AuthColors.primary,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.0,
                        vertical: 14.0,
                      ),
                      child: Row(
                        children: [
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
                const Divider(color: Color(0xFFE5E5E8), height: 1),
                const SizedBox(height: 16),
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
          content:
              Text('Silakan isi email terlebih dahulu untuk reset kata sandi'),
          backgroundColor: AuthColors.primary,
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
            child:
                Text('Batal', style: GoogleFonts.poppins(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await FirebaseAuth.instance
                    .sendPasswordResetEmail(email: email);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                          'Tautan reset kata sandi telah dikirim ke email Anda'),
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
                      backgroundColor: AuthColors.primary,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AuthColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
            ),
            child: Text(
              'Kirim',
              style: GoogleFonts.poppins(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final hScale = (screenHeight / 800.0).clamp(0.9, 1.15);

    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header Judul & Subjudul
          const AuthHeader(
            title: 'Masuk Akun',
            subtitle: 'Masuk untuk melanjutkan ke B-Care',
          ),
          SizedBox(height: 28 * hScale),

          // 2. Field Email
          AuthTextField(
            label: 'Email',
            isRequired: true,
            hintText: 'Isi Email',
            controller: _emailController,
            focusNode: _emailFocus,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: const Icon(Icons.mail_outline_rounded),
          ),
          SizedBox(height: 14 * hScale),

          // 3. Field Kata Sandi
          AuthTextField(
            label: 'Kata Sandi',
            isRequired: true,
            hintText: 'Isi Kata Sandi',
            controller: _passwordController,
            focusNode: _passwordFocus,
            isPassword: true,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _handleMasukClick(),
            prefixIcon: const Icon(Icons.lock_outline_rounded),
          ),
          SizedBox(height: 12 * hScale),

          // 4. "Lupa kata sandi?"
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: _handleLupaKataSandi,
              child: Text(
                'Lupa kata sandi?',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AuthColors.accentLink,
                ),
              ),
            ),
          ),
          SizedBox(height: 38 * hScale),

          // 5. Tombol "Masuk"
          PrimaryPillButton(
            text: 'Masuk',
            isLoading: _isLoading,
            onPressed: _handleMasukClick,
          ),
          SizedBox(height: 16 * hScale),

          // 6. "atau masuk dengan"
          Center(
            child: Text(
              'atau masuk dengan',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AuthColors.labelGrey,
              ),
            ),
          ),
          SizedBox(height: 16 * hScale),

          // 7. Tombol Google
          SizedBox(
            height: 41,
            child: OutlinedButton(
              onPressed: _isLoading ? null : _handleGoogleLogin,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFF7F7F7F), width: 1),
                elevation: 0,
                shape: const StadiumBorder(),
                padding: EdgeInsets.zero,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/google_logo.png',
                    width: 26,
                    height: 26,
                    errorBuilder: (ctx, err, stack) => const Icon(
                      Icons.g_mobiledata,
                      size: 26,
                      color: Color(0xFF4285F4),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Google',
                    style: GoogleFonts.inter(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF442B20),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20 * hScale),

          // 8. "Belum punya akun? Daftar"
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Belum punya akun? ',
                  style: AuthStyles.promptTextStyle,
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
                    style: AuthStyles.linkTextStyle,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24 * hScale),
        ],
      ),
    );
  }
}
