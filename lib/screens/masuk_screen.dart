import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../admin/admin_beranda_screen.dart';
import '../admin/role_service.dart';
import '../services/auth_session.dart';
import '../services/preference_service.dart';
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
  bool _obscurePassword = true;

  static const Color _primary = Color(0xFFBD4560);
  static const Color _accentLink = Color(0xFFAE2758);
  static const Color _subtitleGrey = Color(0xFF9D9EA3);
  static const Color _labelGrey = Color(0xFF636363);
  static const Color _hintGrey = Color(0xFFB6B6B6);
  static const Color _inputBorder = Color(0xFFF0C6D1);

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
          backgroundColor: _primary,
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
            backgroundColor: _primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      // Berhasil autentikasi -> Catat sesi in-memory
      final assignedRole = (result.role.toLowerCase() == 'admin' || result.role.toLowerCase() == 'petugas')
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
          backgroundColor: _primary,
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
                    color: _primary,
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
                            backgroundColor: _primary,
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
                            backgroundColor: _primary,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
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
          content: Text('Silakan isi email terlebih dahulu untuk reset kata sandi'),
          backgroundColor: _primary,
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
                      backgroundColor: _primary,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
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
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final screenWidth = mediaQuery.size.width;

    // Basis desain 360 x 800 dp
    final hScale = (screenHeight / 800.0).clamp(0.9, 1.15);

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        child: Stack(
          children: [
            // 1. Blob Atas: 17% tinggi layar, CustomPainter + Path (cubicTo) dan gradasi halus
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

            // 3. Dekorasi hati dan garis: top 90 dp, right 0, lebar 160 dp
            Positioned(
              top: 90 * hScale,
              right: 0,
              width: 160,
              child: IgnorePointer(
                child: Image.asset(
                  'assets/images/dekor_hati_garis.png',
                  width: 160,
                  fit: BoxFit.contain,
                  alignment: Alignment.centerRight,
                  errorBuilder: (context, error, stackTrace) => Image.asset(
                    'assets/images/dekor_hati_garis.png.png',
                    width: 160,
                    fit: BoxFit.contain,
                    alignment: Alignment.centerRight,
                    errorBuilder: (ctx, err, stack) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),

            // 4. Konten Form Scrollable
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: SizedBox(
                height: screenHeight < 720 ? 720 : screenHeight,
                width: screenWidth,
                child: Stack(
                  children: [
                    // Tombol Kembali: diameter 30 dp, fill #F387AB, chevron putih 16 dp, pusat (33 dp kiri, 92 dp atas), area sentuh 48 dp
                    Positioned(
                      left: 33 - 24,
                      top: 92 * hScale - 24,
                      width: 48,
                      height: 48,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          borderRadius: BorderRadius.circular(24),
                          child: Center(
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF387AB),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Padding(
                                  padding: EdgeInsets.only(left: 4),
                                  child: Icon(
                                    Icons.arrow_back_ios,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Judul "Masuk Akun": margin kiri 28 dp, pusat 213 dp, Inter w800 32sp, lebar ~54%
                    Positioned(
                      top: 213 * hScale - (32 * 1.2 / 2),
                      left: 28,
                      width: screenWidth * 0.54,
                      child: Text(
                        'Masuk Akun',
                        style: GoogleFonts.inter(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: _primary,
                          height: 1.2,
                        ),
                      ),
                    ),

                    // Subjudul "Masuk untuk melanjutkan ke B-Care": pusat 246 dp, Inter w600 14sp, #9D9EA3
                    Positioned(
                      top: 246 * hScale - (14 * 1.3 / 2),
                      left: 28,
                      right: 28,
                      child: Text(
                        'Masuk untuk melanjutkan ke B-Care',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _subtitleGrey,
                        ),
                      ),
                    ),

                    // Label "Email*": pusat 294 dp, Poppins w600 14sp, #636363
                    Positioned(
                      top: 294 * hScale - (14 * 1.3 / 2),
                      left: 28,
                      right: 28,
                      child: Text(
                        'Email*',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _labelGrey,
                        ),
                      ),
                    ),

                    // Field Email: margin kiri-kanan 28 dp, tinggi 43 dp, pusat 331 dp, bentuk pill, fill putih, border 1 dp #F0C6D1
                    Positioned(
                      top: 331 * hScale - 21.5,
                      left: 28,
                      right: 28,
                      height: 43,
                      child: SizedBox(
                        height: 43,
                        child: TextField(
                          controller: _emailController,
                          focusNode: _emailFocus,
                          keyboardType: TextInputType.emailAddress,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: const Color(0xFF222222),
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                            hintText: 'Isi Email',
                            hintStyle: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: _hintGrey,
                            ),
                            prefixIcon: const Padding(
                              padding: EdgeInsets.only(left: 14, right: 10),
                              child: Icon(
                                Icons.mail_outline_rounded,
                                color: Color(0xFFDAA9AB),
                                size: 22,
                              ),
                            ),
                            prefixIconConstraints: const BoxConstraints(minWidth: 46, minHeight: 43),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(color: _inputBorder, width: 1),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(color: _primary, width: 1),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(color: _inputBorder, width: 1),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Label "Kata Sandi*": pusat 372 dp, Poppins w600 14sp, #636363
                    Positioned(
                      top: 372 * hScale - (14 * 1.3 / 2),
                      left: 28,
                      right: 28,
                      child: Text(
                        'Kata Sandi*',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _labelGrey,
                        ),
                      ),
                    ),

                    // Field Kata Sandi: pusat 409 dp, tinggi 43 dp, margin kiri-kanan 28 dp
                    Positioned(
                      top: 409 * hScale - 21.5,
                      left: 28,
                      right: 28,
                      height: 43,
                      child: SizedBox(
                        height: 43,
                        child: TextField(
                          controller: _passwordController,
                          focusNode: _passwordFocus,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _handleMasukClick(),
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: const Color(0xFF222222),
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                            hintText: 'Isi Kata Sandi',
                            hintStyle: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: _hintGrey,
                            ),
                            prefixIcon: const Padding(
                              padding: EdgeInsets.only(left: 14, right: 10),
                              child: Icon(
                                Icons.lock_outline_rounded,
                                color: Color(0xFFDAA9AB),
                                size: 22,
                              ),
                            ),
                            prefixIconConstraints: const BoxConstraints(minWidth: 46, minHeight: 43),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: _hintGrey,
                                size: 20,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(color: _inputBorder, width: 1),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(color: _primary, width: 1),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(color: _inputBorder, width: 1),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // "Lupa kata sandi?": rata kanan, margin kanan 30 dp, pusat 454 dp, Poppins w600 13sp #AE2758
                    Positioned(
                      top: 454 * hScale - (13 * 1.3 / 2),
                      right: 30,
                      child: InkWell(
                        onTap: _handleLupaKataSandi,
                        child: Text(
                          'Lupa kata sandi?',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _accentLink,
                          ),
                        ),
                      ),
                    ),

                    // Tombol "Masuk": margin kiri-kanan 28 dp, tinggi 44 dp, pusat 522 dp, pill, fill #BD4560, teks putih Inter w700 17sp
                    Positioned(
                      top: 522 * hScale - 22,
                      left: 28,
                      right: 28,
                      height: 44,
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          onPressed: _handleMasukClick,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primary,
                            elevation: 0,
                            shape: const StadiumBorder(),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : Text(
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

                    // "atau masuk dengan": center, pusat 560 dp, Poppins 13sp, #636363
                    Positioned(
                      top: 560 * hScale - (13 * 1.3 / 2),
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Text(
                          'atau masuk dengan',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: _labelGrey,
                          ),
                        ),
                      ),
                    ),

                    // Tombol Google: margin kiri-kanan 28 dp, tinggi 41 dp, pusat 604 dp, pill, fill putih, border 1 dp #7F7F7F
                    Positioned(
                      top: 604 * hScale - 20.5,
                      left: 28,
                      right: 28,
                      height: 41,
                      child: SizedBox(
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
                    ),

                    // "Belum punya akun? Daftar": center, pusat 648 dp, Poppins 13.5sp #636363, kata "Daftar" bold #AE2758
                    Positioned(
                      top: 648 * hScale - (13.5 * 1.3 / 2),
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Belum punya akun? ',
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                color: _labelGrey,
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
                                  color: _accentLink,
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
            ),
          ],
        ),
      ),
    );
  }
}
