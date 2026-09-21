import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/wave_header.dart';
import 'imt_screen.dart';

/// Halaman Intro Skrining Kanker Payudara B-Care
class SkriningScreen extends StatelessWidget {
  final bool showBackButton;

  const SkriningScreen({
    super.key,
    this.showBackButton = false,
  });

  static const Color _primaryPink = Color(0xFFBD4560);
  static const Color _buttonPink = Color(0xFFD9536B);
  static const Color _agreeGreen = Color(0xFF2E7D32);
  static const Color _cancelRed = Color(0xFFC73E58);

  void _showPersetujuanDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Judul Dialog
                const Text(
                  'Persetujuan Skrining Kanker Payudara',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryMaroonDark,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 16),

                // Teks Isi Persetujuan
                const Text(
                  'Saya dengan sadar dan atas keinginan sendiri bersedia menerima pelayanan Skrining Kanker Payudara atas diri sendiri. Selanjutnya, saya bersedia data informasi diri dan data riwayat kesehatan diri saya dipergunakan oleh Fasilitas Kesehatan dalam rangka analisa kesehatan kanker payudara.\n\n'
                  'Data yang saya isi merupakan data yang sebenarnya.\n\n'
                  'Pelayanan skrining kanker payudara dapat diperoleh secara berkala setiap sebulan sekali.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF555555),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),

                // 2 Tombol Sejajar: "Tidak" dan "Setuju"
                Row(
                  children: [
                    // Tombol Tidak
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _cancelRed,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: const Text(
                            'Tidak',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Tombol Setuju
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ImtScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _agreeGreen,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: const Text(
                            'Setuju',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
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
    final canPop = showBackButton || Navigator.canPop(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Background dekoratif motif daun halus
          Positioned.fill(
            child: Opacity(
              opacity: 0.6,
              child: Image.asset(
                'assets/images/bg_leaf_pattern.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  'assets/images/bg_leaf_pattern.jpeg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),

          // 2. Wave Header di bagian atas layar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: WaveHeader(
              height: 230,
              showBackButton: canPop,
              onBackPressed: () => Navigator.maybePop(context),
            ),
          ),

          // 3. Elemen dekoratif lingkaran/blob pink pucat di pojok kiri & kanan bawah
          Positioned(
            bottom: -35,
            left: -35,
            child: IgnorePointer(
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.lightPinkCard.withValues(alpha: 0.65),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            right: -45,
            child: IgnorePointer(
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.paleAvatarBg.withValues(alpha: 0.45),
                ),
              ),
            ),
          ),

          // 4. Konten Utama (Logo, Judul, Deskripsi & Tombol Lanjut)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28.0),
              child: Column(
                children: [
                  const Spacer(flex: 3),

                  // Logo Aplikasi
                  Center(
                    child: Image.asset(
                      'assets/images/logo_b_care_lengkap.png',
                      width: 180,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Image.asset(
                        'assets/images/logo_bcare_lengkap.png',
                        width: 180,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Image.asset(
                          'assets/logo_bcare_lengkap.png',
                          width: 180,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.health_and_safety_rounded,
                            size: 100,
                            color: _primaryPink,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Judul "Skrining Kanker Payudara"
                  const Text(
                    'Skrining Kanker Payudara',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: _primaryPink,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Teks Deskripsi
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      'Yuk lakukan skrining sesuai kondisi yang sebenar-benarnya. Lakukan skrining setiap bulan, setelah melakukan sadari.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF757575),
                        height: 1.5,
                      ),
                    ),
                  ),

                  const Spacer(flex: 4),

                  // Tombol "Lanjut" (pill solid pink, full width dengan horizontal margin)
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => _showPersetujuanDialog(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _buttonPink,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: _buttonPink.withValues(alpha: 0.35),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Lanjut',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
