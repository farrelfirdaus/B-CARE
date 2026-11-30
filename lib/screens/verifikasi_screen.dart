import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_session.dart';
import '../widgets/wave_header.dart';
import 'beranda_screen.dart';
import 'daftar_screen.dart';
import 'masuk_screen.dart';

/// Halaman Verifikasi Email Firebase B-Care
class VerifikasiScreen extends StatefulWidget {
  final String email;
  final bool sendOnInit;
  /// Jika non-null, berarti pengiriman email verifikasi saat registrasi gagal.
  /// Pesan ini ditampilkan ke pengguna agar mereka tahu harus menekan "Kirim ulang".
  final String? emailVerificationWarning;

  const VerifikasiScreen({
    super.key,
    required this.email,
    this.sendOnInit = false,
    this.emailVerificationWarning,
  });

  @override
  State<VerifikasiScreen> createState() => _VerifikasiScreenState();
}

class _VerifikasiScreenState extends State<VerifikasiScreen> {
  // Palet warna tema B-Care
  static const Color _primaryPink = Color(0xFFBD4560);
  static const Color _charcoalGrey = Color(0xFF656462);

  bool _isChecking = false;
  bool _isResending = false;
  bool _isVerified = false;
  int _resendCooldown = 60;
  Timer? _cooldownTimer;
  Timer? _verificationTimer;

  @override
  void initState() {
    super.initState();
    if (widget.sendOnInit) {
      _sendInitialVerification();
    } else if (widget.emailVerificationWarning != null) {
      // Tampilkan peringatan setelah frame pertama selesai dirender
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.emailVerificationWarning!),
            backgroundColor: _primaryPink,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 6),
          ),
        );
      });
    }
    _startCooldownTimer();
    _startVerificationPolling();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _verificationTimer?.cancel();
    super.dispose();
  }

  void _startVerificationPolling() {
    _verificationTimer?.cancel();
    _verificationTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _pollVerificationStatus();
    });
  }

  Future<void> _pollVerificationStatus() async {
    if (!mounted || _isChecking || _isVerified) return;
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      await user.reload();
      final refreshedUser = FirebaseAuth.instance.currentUser;
      if (!mounted || _isVerified) return;
      if (refreshedUser != null && refreshedUser.emailVerified) {
        _verificationTimer?.cancel();
        setState(() {
          _isVerified = true;
        });
        _showSuccessBottomSheet();
      }
    } catch (_) {
      // Abaikan error polling latar belakang agar tidak mengganggu pengguna
    }
  }

  void _startCooldownTimer() {
    _cooldownTimer?.cancel();
    setState(() {
      _resendCooldown = 60;
    });
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCooldown <= 1) {
        timer.cancel();
        setState(() {
          _resendCooldown = 0;
        });
      } else {
        setState(() {
          _resendCooldown--;
        });
      }
    });
  }

  Future<void> _sendInitialVerification() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      }
    } catch (_) {
      // Abaikan jika sudah terkirim pada saat registrasi atau jika ada cooldown
    }
  }

  /// Cek apakah tautan verifikasi di email sudah diklik oleh pengguna
  Future<void> _checkVerificationStatus() async {
    if (_isChecking) return;

    setState(() {
      _isChecking = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.reload();
        final refreshedUser = FirebaseAuth.instance.currentUser;

        if (!mounted) return;

        if (refreshedUser != null && refreshedUser.emailVerified) {
          _verificationTimer?.cancel();
          setState(() {
            _isChecking = false;
            _isVerified = true;
          });
          _showSuccessBottomSheet();
          return;
        }
      }

      if (!mounted) return;
      setState(() {
        _isChecking = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Email belum diverifikasi. Silakan buka kotak masuk email Anda dan klik tautan verifikasi yang telah dikirim.',
          ),
          backgroundColor: _primaryPink,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isChecking = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terjadi kesalahan saat memeriksa status verifikasi.'),
          backgroundColor: _primaryPink,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  /// Kirim ulang email verifikasi melalui Firebase Auth
  Future<void> _handleKirimUlang() async {
    if (_resendCooldown > 0 || _isResending) return;

    setState(() {
      _isResending = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.sendEmailVerification();
        if (!mounted) return;
        _startCooldownTimer();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Tautan verifikasi baru telah dikirim ke ${widget.email}',
            ),
            backgroundColor: const Color(0xFF2E7D32),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String message = 'Gagal mengirim ulang email verifikasi.';
      if (e.code == 'too-many-requests') {
        message = 'Terlalu banyak permintaan. Silakan tunggu beberapa saat lagi.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: _primaryPink,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terjadi kesalahan saat mengirim email verifikasi.'),
          backgroundColor: _primaryPink,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isResending = false;
        });
      }
    }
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

                // Ilustrasi keberhasilan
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

                // Tombol "Pergi ke Beranda"
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      final uid = FirebaseAuth.instance.currentUser?.uid ?? widget.email;
                      final sessId =
                          'sess_${DateTime.now().millisecondsSinceEpoch}_${widget.email.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')}';
                      // Tandai sesi aktif di in-memory sebelum masuk beranda
                      AuthSession.instance.login(
                        role: 'user',
                        userId: uid,
                        sessionId: sessId,
                      );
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

  @override
  Widget build(BuildContext context) {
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

          // Konten Layar Verifikasi
          SafeArea(
            top: false,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. WaveHeader dengan tombol kembali
                  WaveHeader(
                    height: 220,
                    showBackButton: true,
                    onBackPressed: () => Navigator.of(context).pop(),
                  ),

                  // 2. Area Konten Verifikasi
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),

                        // Judul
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
                                'Kami telah mengirimkan tautan verifikasi ke email:\n',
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

                        const SizedBox(height: 20),

                        // Kotak Informasi Petunjuk
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9F9FA),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFE5E5E8),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.mark_email_unread_outlined,
                                color: _primaryPink,
                                size: 28,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  'Silakan buka kotak masuk (inbox) atau folder spam pada email Anda, kemudian klik tautan verifikasi untuk mengaktifkan akun Anda.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.grey[700],
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Tombol "Saya Sudah Verifikasi"
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isChecking ? null : _checkVerificationStatus,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryPink,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: _isChecking
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : const Text(
                                    'Saya Sudah Verifikasi',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Baris Kirim Ulang Email
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Belum menerima email? ',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF757575),
                              ),
                            ),
                            GestureDetector(
                              onTap: (_resendCooldown > 0 || _isResending)
                                  ? null
                                  : _handleKirimUlang,
                              child: Text(
                                _resendCooldown > 0
                                    ? 'Kirim lagi ($_resendCooldown dtk)'
                                    : 'Kirim lagi',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: _resendCooldown > 0
                                      ? Colors.grey
                                      : _primaryPink,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Tombol Ganti Email
                        Center(
                          child: TextButton.icon(
                            onPressed: () async {
                              _verificationTimer?.cancel();
                              _cooldownTimer?.cancel();
                              await FirebaseAuth.instance.signOut();
                              if (!context.mounted) return;
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) => const DaftarScreen(),
                                ),
                                (route) => false,
                              );
                            },
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: _primaryPink,
                            ),
                            label: const Text(
                              'Ganti Email',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: _primaryPink,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Tombol Kembali ke Halaman Masuk
                        Center(
                          child: TextButton(
                            onPressed: () async {
                              _verificationTimer?.cancel();
                              _cooldownTimer?.cancel();
                              await FirebaseAuth.instance.signOut();
                              if (!context.mounted) return;
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) => const MasukScreen(),
                                ),
                                (route) => false,
                              );
                            },
                            child: const Text(
                              'Kembali ke Halaman Masuk',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: _charcoalGrey,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
