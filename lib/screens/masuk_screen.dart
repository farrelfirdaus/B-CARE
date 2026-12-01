import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/skrining_api_service.dart';
import '../admin/admin_beranda_screen.dart';
import '../admin/role_service.dart';
import '../services/auth_service.dart';
import '../services/auth_session.dart';
import '../services/jadwal_kemo_service.dart';
import '../services/preference_service.dart';
import '../services/user_service.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_styles.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/pill_buttons.dart';
import 'beranda_screen.dart';
import 'daftar_screen.dart';
import 'verifikasi_screen.dart';

/// Halaman Masuk Aku / Login Form B-Care sesuai desain Figma (Screen 2)
class MasukScreen extends StatefulWidget {
  const MasukScreen({super.key});

  @override
  State<MasukScreen> createState() => _MasukScreenState();
}

class _MasukScreenState extends State<MasukScreen> {
  static const Set<String> _unverifiedBypassEmails = {
    'admin12345@gmail.com',
    'carmenayu@gmail.com',
  };

  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final GlobalKey _emailKey = GlobalKey();
  final GlobalKey _passwordKey = GlobalKey();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();

    _emailFocus.addListener(() => _handleFocusChanged(_emailFocus, _emailKey));
    _passwordFocus.addListener(() => _handleFocusChanged(_passwordFocus, _passwordKey));
  }

  void _handleFocusChanged(FocusNode node, GlobalKey key) {
    if (node.hasFocus) {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (!mounted) return;
        final ctx = key.currentContext;
        if (ctx != null && ctx.mounted) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 250),
            alignment: 0.1,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }


Future<void> _syncSatusehat() async {
  try {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      debugPrint('[SATUSEHAT] Pengguna belum login Firebase.');
      return;
    }

    final idToken = await user.getIdToken();

    if (idToken == null || idToken.isEmpty) {
      debugPrint('[SATUSEHAT] Firebase ID Token tidak tersedia.');
      return;
    }

    final response = await http.post(
      Uri.parse('$kBaseUrl/satusehat/sync-me'),
      headers: {
        'Authorization': 'Bearer $idToken',
        'Content-Type': 'application/json',
      },
    ).timeout(const Duration(seconds: 45));

    debugPrint(
      '[SATUSEHAT] HTTP Status: ${response.statusCode}',
    );

    debugPrint(
      '[SATUSEHAT] Response Body: ${response.body}',
    );

  } catch (e) {
    debugPrint('[SATUSEHAT] Sinkronisasi gagal: ${e.runtimeType}');
  }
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

      // Periksa apakah akun dinonaktifkan sebelum memulai sesi login
      final account = UserService.instance.cariByEmail(email);
      if (account != null && !account.aktif) {
        await AuthService.logout();
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Akun Anda dinonaktifkan. Silakan hubungi petugas.'),
            backgroundColor: AuthColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      // Pastikan email sudah terverifikasi sebelum mengizinkan masuk beranda
      // (kecuali dua email pengecualian di _unverifiedBypassEmails)
      var fbUser = result.user ?? FirebaseAuth.instance.currentUser;
      final normalizedEmail = (fbUser?.email ?? email).trim().toLowerCase();
      if (fbUser != null && !_unverifiedBypassEmails.contains(normalizedEmail)) {
        try {
          await fbUser.reload();
          fbUser = FirebaseAuth.instance.currentUser ?? fbUser;
        } catch (_) {}

        if (fbUser != null && !fbUser.emailVerified) {
          if (!mounted) return;
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Email Anda belum diverifikasi. Silakan verifikasi email terlebih dahulu.',
              ),
              backgroundColor: AuthColors.primary,
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => VerifikasiScreen(
                email: fbUser?.email ?? email,
                sendOnInit: true,
              ),
            ),
          );
          return;
        }
      }

      // Sinkronisasi pasien ke SATUSEHAT hanya untuk akun pengguna
      final role = result.role.toLowerCase();

      if (role != 'admin' && role != 'petugas') {
        await _syncSatusehat();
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
      final currentUid = result.user?.uid ?? email;
      final newSessionId =
          'sess_${DateTime.now().millisecondsSinceEpoch}_${email.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')}';

      AuthSession.instance.login(
        role: assignedRole,
        nama: resolvedName,
        userId: currentUid,
        sessionId: newSessionId,
      );

      // Simpan session info ke SharedPreferences
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('bcare_user_id', currentUid);
        await prefs.setString('bcare_session_id', newSessionId);
      } catch (_) {}

      // Muat ulang jadwal kemo dan jadwalkan alarm khusus user ini
      try {
        JadwalKemoService.activeInstance?.reloadUserData();
      } catch (_) {}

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

Future<void> _handleGoogleLogin() async {
  if (_isLoading) return;

  setState(() {
    _isLoading = true;
  });

  try {
    // Langsung tampilkan pemilih akun Google native Android
    final authResult =
        await RoleService.instance.signInWithGoogle();

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (!authResult.isSuccess) {
      if (authResult.belumTerdaftar) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              authResult.errorMessage ??
                  'Akun belum terdaftar. Silakan daftar terlebih dahulu.',
            ),
            backgroundColor: AuthColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const DaftarScreen()),
        );
        return;
      }

      final errorMessage = authResult.errorMessage ?? '';

      // Jangan tampilkan pesan jika pengguna membatalkan pemilihan akun
      if (errorMessage.toLowerCase().contains('batal') ||
          errorMessage.toLowerCase().contains('cancel')) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errorMessage.isNotEmpty
                ? errorMessage
                : 'Gagal masuk menggunakan Google.',
          ),
          backgroundColor: AuthColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Periksa apakah akun dinonaktifkan sebelum memulai sesi login
    final googleEmail = authResult.email ?? authResult.user?.email ?? '';
    final account = UserService.instance.cariByEmail(googleEmail);
    if (account != null && !account.aktif) {
      await AuthService.logout();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Akun Anda dinonaktifkan. Silakan hubungi petugas.'),
          backgroundColor: AuthColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Tentukan hak akses pengguna
    final assignedRole =
    (authResult.role.toLowerCase() == 'admin' ||
    authResult.role.toLowerCase() == 'petugas')
    ? 'petugas'
    : 'user';

    // Sinkronisasi pasien ke SATUSEHAT
    if (assignedRole == 'user') {
      await _syncSatusehat();
      }

    final googleName = authResult.user?.displayName?.trim();

    final resolvedName =
        (googleName != null &&
                googleName.isNotEmpty &&
                googleName.toLowerCase() != 'carmenita lestari')
            ? googleName
            : null;

    final currentUid = authResult.user?.uid ?? googleEmail;
    final newSessionId =
        'sess_${DateTime.now().millisecondsSinceEpoch}_${googleEmail.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')}';

    // Simpan sesi login
    AuthSession.instance.login(
      role: assignedRole,
      nama: resolvedName,
      userId: currentUid,
      sessionId: newSessionId,
    );

    // Simpan session info ke SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('bcare_user_id', currentUid);
      await prefs.setString('bcare_session_id', newSessionId);
    } catch (_) {}

    // Muat ulang jadwal kemo dan jadwalkan alarm khusus user ini
    try {
      JadwalKemoService.activeInstance?.reloadUserData();
    } catch (_) {}

    // Arahkan pengguna sesuai hak akses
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
  } catch (e) {
    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Gagal masuk menggunakan Google: $e'),
        backgroundColor: AuthColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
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
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final hScale = (screenHeight / 800.0).clamp(0.9, 1.15);
    final viewInsetsBottom = mediaQuery.viewInsets.bottom;
    final isKeyboardOpen = viewInsetsBottom > 0;
    final dynamicScrollPadding = EdgeInsets.only(bottom: viewInsetsBottom + 120);

    Widget submitButton = PrimaryPillButton(
      text: 'Masuk',
      isLoading: _isLoading,
      onPressed: _handleMasukClick,
    );

    return AuthScaffold(
      showBackButton: false,
      pinnedBottomBar: submitButton,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header Judul & Subjudul
          AuthHeader(
            title: 'Masuk Akun',
            subtitle: 'Masuk untuk melanjutkan ke B-Care',
            isKeyboardOpen: isKeyboardOpen,
          ),
          SizedBox(height: 28 * hScale),

          // 2. Field Email
          AuthTextField(
            key: _emailKey,
            label: 'Email',
            isRequired: true,
            hintText: 'Isi Email',
            controller: _emailController,
            focusNode: _emailFocus,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            scrollPadding: dynamicScrollPadding,
            onFieldSubmitted: (_) {
              FocusScope.of(context).requestFocus(_passwordFocus);
            },
            prefixIcon: const Icon(Icons.mail_outline_rounded),
          ),
          SizedBox(height: 14 * hScale),

          // 3. Field Kata Sandi
          AuthTextField(
            key: _passwordKey,
            label: 'Kata Sandi',
            isRequired: true,
            hintText: 'Isi Kata Sandi',
            controller: _passwordController,
            focusNode: _passwordFocus,
            isPassword: true,
            textInputAction: TextInputAction.done,
            scrollPadding: dynamicScrollPadding,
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

          // 5. Tombol "Masuk" (normal, saat keyboard tutup)
          if (!isKeyboardOpen) submitButton,
          if (!isKeyboardOpen) SizedBox(height: 16 * hScale),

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
