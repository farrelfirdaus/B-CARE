import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/wave_header.dart';
import 'beranda_screen.dart';

/// Halaman Verifikasi Email (OTP) B-Care
class VerifikasiScreen extends StatefulWidget {
  final String email;

  const VerifikasiScreen({
    super.key,
    required this.email,
  });

  @override
  State<VerifikasiScreen> createState() => _VerifikasiScreenState();
}

class _VerifikasiScreenState extends State<VerifikasiScreen> {
  // Palet warna tema B-Care
  static const Color _primaryPink = Color(0xFFBD4560);
  static const Color _inputBorderColor = Color(0xFF757575);
  static const Color _otpBoxBg = Colors.white;
  static const Color _otpBoxBorder = Color(0xFFDCDCE0);

  // 6 TextEditingController & FocusNode untuk masing-masing kotak OTP
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  // Kode OTP simulasi & status animasi overlay notifikasi
  String _generatedOtp = '';
  bool _showNotification = false;
  Timer? _notificationHideTimer;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(6, (_) => TextEditingController());
    _focusNodes = List.generate(6, (_) => FocusNode());

    // Generate kode OTP pertama kali dan tampilkan simulasi notifikasi setelah delay 1 detik
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        _generateAndShowOtpNotification();
      }
    });
  }

  @override
  void dispose() {
    _notificationHideTimer?.cancel();
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  /// Generate 6 digit angka random dan tampilkan overlay notifikasi email
  void _generateAndShowOtpNotification() {
    final randomOtp = (100000 + Random().nextInt(900000)).toString();

    setState(() {
      _generatedOtp = randomOtp;
      _showNotification = true;
    });

    // Batalkan timer sebelumnya jika ada
    _notificationHideTimer?.cancel();

    // Notifikasi tampil selama ~4 detik lalu meluncur keluar
    _notificationHideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _showNotification = false;
        });
      }
    });
  }

  /// Autofill kode OTP saat kartu notifikasi diklik (fitur kenyamanan testing)
  void _autoFillOtp(String otp) {
    if (otp.length == 6) {
      for (int i = 0; i < 6; i++) {
        _controllers[i].text = otp[i];
      }
      _focusNodes[5].requestFocus();
      setState(() {
        _showNotification = false;
      });
    }
  }

  /// Validasi dan proses konfirmasi kode OTP
  void _handleKonfirmasi() {
    final enteredOtp = _controllers.map((c) => c.text.trim()).join();

    if (enteredOtp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan 6 digit kode OTP'),
          backgroundColor: _primaryPink,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (enteredOtp != _generatedOtp) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kode OTP salah, silakan coba lagi'),
          backgroundColor: _primaryPink,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Kode OTP cocok -> Munculkan Bottom Sheet Pendaftaran Akun Berhasil
    _showSuccessBottomSheet();
  }

  /// Menampilkan Bottom Sheet "Pendaftaran Akun Berhasil"
  void _showSuccessBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // a. Judul "Pendaftaran Akun Berhasil"
                const Text(
                  'Pendaftaran Akun Berhasil',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D2D2D),
                  ),
                ),
                const SizedBox(height: 28),

                // b. Ilustrasi "Pendaftaran Akun Berhasil"
                Image.asset(
                  'assets/images/ilustrasi_berhasil.jpeg',
                  width: 220,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Image.asset(
                    'assets/images/ilustrasi_berhasil.png',
                    width: 220,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFFD9536B),
                      size: 110,
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // c. Tombol "Pergi ke Beranda"
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) => const BerandaScreen(),
                        ),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD9536B),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Pergi ke Beranda',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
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

  /// Kirim ulang kode OTP
  void _handleKirimLagi() {
    // Bersihkan kotak input
    for (final controller in _controllers) {
      controller.clear();
    }
    _focusNodes[0].requestFocus();

    // Munculkan notifikasi dengan OTP baru
    _generateAndShowOtpNotification();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Kode OTP baru telah dikirim (contoh)'),
        backgroundColor: Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background dekoratif motif daun (Full Screen)
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg_leaf_pattern.png',
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Image.asset(
                'assets/images/bg_leaf_pattern.jpeg',
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          ),

          // ── Konten Formulir Verifikasi ────────────────────────────────────
          SafeArea(
            top: false,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. WaveHeader dengan tombol kembali (pop)
                  WaveHeader(
                    height: 220,
                    showBackButton: true,
                    onBackPressed: () => Navigator.of(context).pop(),
                  ),

                  // 2. Area Form Verifikasi
                  Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 20),

                              // Judul "Verifikasi Email"
                              const Text(
                                'Verifikasi Email',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: _primaryPink,
                                  letterSpacing: -0.3,
                                ),
                              ),

                              const SizedBox(height: 12),

                              // Deskripsi Email
                              RichText(
                                text: TextSpan(
                                  text:
                                      'Masukkan kode OTP yang telah dikirim ke email\n',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    color: Color(0xFF757575),
                                    height: 1.5,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: widget.email,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2D2D2D),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 36),

                              // 3. Input OTP 6 Digit
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: List.generate(6, (index) {
                                  return _buildOtpBox(index);
                                }),
                              ),

                              const SizedBox(height: 36),

                              // 4. Tombol "Konfirmasi"
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: OutlinedButton(
                                  onPressed: _handleKonfirmasi,
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: const Color(0xFF2D2D2D),
                                    side: const BorderSide(
                                      color: _inputBorderColor,
                                      width: 1.2,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: const Text(
                                    'Konfirmasi',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2D2D2D),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 24),

                              // 5. Teks "Tidak ada kode masuk? Kirim lagi"
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    'Tidak ada kode masuk? ',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF757575),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: _handleKirimLagi,
                                    child: const Text(
                                      'Kirim lagi',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: _primaryPink,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ),

          // ── 6. Simulasi Notifikasi Email OTP (Overlay Slide-In) ─────────────
          AnimatedPositioned(
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            top: _showNotification ? topPadding + 10 : -160,
            left: 16,
            right: 16,
            child: Material(
              color: Colors.transparent,
              child: GestureDetector(
                onTap: () => _autoFillOtp(_generatedOtp),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(40),
                        blurRadius: 18,
                        spreadRadius: 2,
                        offset: const Offset(0, 6),
                      ),
                    ],
                    border: Border.all(
                      color: Colors.black.withAlpha(15),
                      width: 0.8,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Baris 1: Icon Email & Nama App
                      Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEA4335).withAlpha(25),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.mail_rounded,
                              color: Color(0xFFEA4335),
                              size: 13,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Email',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF757575),
                            ),
                          ),
                          const Spacer(),
                          const Text(
                            'sekarang',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFFAAAAAA),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Baris 2: Judul Notifikasi "B-Care"
                      const Text(
                        'B-Care',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E1E1E),
                        ),
                      ),
                      const SizedBox(height: 3),

                      // Baris 3: Pesan OTP
                      Text(
                        'Kode OTP mu adalah $_generatedOtp',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF424242),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Kotak input tunggal untuk setiap digit OTP
  Widget _buildOtpBox(int index) {
    return Focus(
      onKeyEvent: (node, event) {
        // Mundur ke kotak sebelumnya jika backspace ditekan pada kotak kosong
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.backspace &&
            _controllers[index].text.isEmpty &&
            index > 0) {
          _controllers[index - 1].clear();
          _focusNodes[index - 1].requestFocus();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Container(
        width: 46,
        height: 56,
        decoration: BoxDecoration(
          color: _otpBoxBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _focusNodes[index].hasFocus ? _primaryPink : _otpBoxBorder,
            width: _focusNodes[index].hasFocus ? 1.6 : 1.0,
          ),
        ),
        alignment: Alignment.center,
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 1,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D2D2D),
          ),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          decoration: const InputDecoration(
            counterText: '',
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
          onChanged: (val) {
            if (val.isNotEmpty) {
              // Jika user mengisi/mengetik digit, otomatis pindah ke kotak berikutnya
              if (index < 5) {
                _focusNodes[index + 1].requestFocus();
              } else {
                _focusNodes[index].unfocus();
              }
            }
          },
        ),
      ),
    );
  }
}
