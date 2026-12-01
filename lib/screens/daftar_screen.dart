import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../utils/phone_helper.dart';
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
  late final TextEditingController _noHpController;

  late final FocusNode _namaDepanFocus;
  late final FocusNode _namaBelakangFocus;
  late final FocusNode _emailFocus;
  late final FocusNode _noHpFocus;

  final GlobalKey _namaDepanKey = GlobalKey();
  final GlobalKey _namaBelakangKey = GlobalKey();
  final GlobalKey _emailKey = GlobalKey();
  final GlobalKey _noHpKey = GlobalKey();

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  bool _agreeToTerms = false;

  @override
  void initState() {
    super.initState();
    _namaDepanController = TextEditingController();
    _namaBelakangController = TextEditingController();
    _emailController = TextEditingController();
    _noHpController = TextEditingController();

    _namaDepanFocus = FocusNode();
    _namaBelakangFocus = FocusNode();
    _emailFocus = FocusNode();
    _noHpFocus = FocusNode();

    _namaDepanFocus.addListener(() => _handleFocusChanged(_namaDepanFocus, _namaDepanKey));
    _namaBelakangFocus.addListener(() => _handleFocusChanged(_namaBelakangFocus, _namaBelakangKey));
    _emailFocus.addListener(() => _handleFocusChanged(_emailFocus, _emailKey));
    _noHpFocus.addListener(() => _handleFocusChanged(_noHpFocus, _noHpKey));

    _termsRecognizer = TapGestureRecognizer()..onTap = _openSyaratKetentuan;
    _privacyRecognizer = TapGestureRecognizer()..onTap = _openKebijakanPrivasi;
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
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    _namaDepanController.dispose();
    _namaBelakangController.dispose();
    _emailController.dispose();
    _noHpController.dispose();
    _namaDepanFocus.dispose();
    _namaBelakangFocus.dispose();
    _emailFocus.dispose();
    _noHpFocus.dispose();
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
    final noHp = _noHpController.text.trim();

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

    final phoneError = PhoneHelper.validateIndonesianPhone(noHp);
    if (phoneError != null) {
      _showWarningSnackBar(phoneError);
      return;
    }

    final normalizedPhone = PhoneHelper.normalize(noHp);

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
          noHp: normalizedPhone,
          agreeToTerms: _agreeToTerms,
        ),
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
      text: 'Lanjut',
      onPressed: _handleLanjut,
    );

    return AuthScaffold(
      showBackButton: false,
      pinnedBottomBar: submitButton,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header Judul & Subjudul (posisi dan style persis seperti Masuk Akun)
          AuthHeader(
            title: 'Daftar Akun',
            subtitle: 'Daftar untuk mulai memantau kesehatanmu',
            isKeyboardOpen: isKeyboardOpen,
          ),
          SizedBox(height: 28 * hScale),

          // 2. Field 1: Nama Depan*
          AuthTextField(
            key: _namaDepanKey,
            label: 'Nama Depan',
            isRequired: true,
            hintText: 'Isi Nama Depan',
            controller: _namaDepanController,
            focusNode: _namaDepanFocus,
            textInputAction: TextInputAction.next,
            scrollPadding: dynamicScrollPadding,
            onFieldSubmitted: (_) {
              FocusScope.of(context).requestFocus(_namaBelakangFocus);
            },
            prefixIcon: const Icon(Icons.person_outline_rounded),
          ),
          SizedBox(height: 14 * hScale),

          // 3. Field 2: Nama Belakang*
          AuthTextField(
            key: _namaBelakangKey,
            label: 'Nama Belakang',
            isRequired: true,
            hintText: 'Isi Nama Belakang',
            controller: _namaBelakangController,
            focusNode: _namaBelakangFocus,
            textInputAction: TextInputAction.next,
            scrollPadding: dynamicScrollPadding,
            onFieldSubmitted: (_) {
              FocusScope.of(context).requestFocus(_emailFocus);
            },
            prefixIcon: const Icon(Icons.person_outline_rounded),
          ),
          SizedBox(height: 14 * hScale),

          // 4. Field 3: Email*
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
              FocusScope.of(context).requestFocus(_noHpFocus);
            },
            prefixIcon: const Icon(Icons.mail_outline_rounded),
          ),
          SizedBox(height: 14 * hScale),

          // 5. Field 4: Nomor Handphone*
          AuthTextField(
            key: _noHpKey,
            label: 'Nomor Handphone',
            isRequired: true,
            hintText: 'Contoh: 081234567890',
            controller: _noHpController,
            focusNode: _noHpFocus,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            scrollPadding: dynamicScrollPadding,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s-]')),
            ],
            onFieldSubmitted: (_) => _handleLanjut(),
            prefixIcon: const Icon(Icons.phone_outlined),
          ),
          SizedBox(height: 18 * hScale),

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

          // 6. Tombol Lanjut (normal, saat keyboard tutup)
          if (!isKeyboardOpen) submitButton,
          if (!isKeyboardOpen) SizedBox(height: 22 * hScale),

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
