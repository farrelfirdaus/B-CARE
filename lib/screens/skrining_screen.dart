import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/dialog_lengkapi_identitas.dart';
import '../widgets/skrining_blob_background.dart';
import '../widgets/skrining_button_constants.dart';
import '../widgets/skrining_round_back_button.dart';
import 'skrining_persetujuan_screen.dart';

/// Halaman Pembuka Skrining Kanker Payudara B-Care (Layar 1 Figma)
class SkriningScreen extends StatelessWidget {
  final bool showBackButton;
  final VoidCallback? onBackToBeranda;
  final bool isTabActive;

  const SkriningScreen({
    super.key,
    this.showBackButton = true,
    this.onBackToBeranda,
    this.isTabActive = true,
  });

  static const Color _raspberryTitle = Color(0xFFBE4562);
  static const Color _raspberryBtn = SkriningButtonConstants.backButtonRaspberry;
  static const Color _darkGreyText = Color(0xFF4A4A4A);

  void _handleBack(BuildContext context) {
    if (onBackToBeranda != null) {
      onBackToBeranda!();
    } else if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Hanya cegah pop jika tab ini aktif; jika tab lain (Beranda/Profil) aktif,
      // PopScope tidak mengganggu alur sistem back HP.
      canPop: !isTabActive,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack(context);
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SkriningBlobBackground(
          variant: SkriningBlobVariant.opening,
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bodyHeight = constraints.maxHeight;
                final screenWidth = constraints.maxWidth;

                // Batas tinggi minimum agar tidak terjadi overflow jika layar sangat pendek
                final effectiveHeight = math.max(bodyHeight, 580.0);

                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: SizedBox(
                    height: effectiveHeight,
                    width: screenWidth,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // 1. Tombol Kembali di kiri atas (pusatnya ~10% tinggi body dari atas, margin kiri 14 dp)
                        if (showBackButton)
                          Positioned(
                            left: SkriningButtonConstants.backButtonLeftMargin,
                            top: effectiveHeight * 0.10 -
                                (SkriningButtonConstants.backButtonDiameter / 2),
                            child: SkriningRoundBackButton(
                              onTap: () => _handleBack(context),
                            ),
                          ),

                        // 2. Judul & Paragraf Deskripsi (bagian atas judul di ~23.5% tinggi body)
                        Positioned(
                          top: effectiveHeight * 0.235,
                          left: 24,
                          right: 24,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Judul "Skrining Kanker Payudara" (2 baris, bold ~32 sp, raspberry #BE4562)
                              Text(
                                'Skrining Kanker\nPayudara',
                                textAlign: TextAlign.left,
                                style: GoogleFonts.poppins(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: _raspberryTitle,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Paragraf deskripsi (Poppins semibold ~14 sp, abu #4A4A4A, 2 spasi di tengah)
                              Text(
                                'Yuk lakukan skrining sesuai kondisi yang sebenar-benarnya.  Lakukan skrining setiap bulan, setelah melakukan sadari.',
                                textAlign: TextAlign.left,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _darkGreyText,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 3. Ilustrasi wanita pita: selebar layar, dari ~45% sampai ~75% tinggi body
                        // Overlap dengan tombol maksimal 6 dp (<= 8 dp)
                        Positioned(
                          top: effectiveHeight * 0.45,
                          left: 0,
                          right: 0,
                          height: (effectiveHeight * 0.30) + 6.0,
                          child: Image.asset(
                            'assets/images/ilus_wanita_pita.png',
                            width: screenWidth,
                            fit: BoxFit.contain,
                            alignment: Alignment.bottomCenter,
                          ),
                        ),

                        // 4. Tombol "Lanjut" (tepi atas di ~75% tinggi body, lebar 62%, tinggi 48 dp, di tengah)
                        // Menyisakan ruang ~16-18% tinggi body di bawah tombol untuk gumpalan pink bawah
                        Positioned(
                          top: effectiveHeight * 0.75,
                          left: (screenWidth - (screenWidth * 0.62)) / 2,
                          width: screenWidth * 0.62,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () async {
                              final canProceed =
                                  await checkIdentitasLengkap(context);
                              if (canProceed && context.mounted) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const SkriningPersetujuanScreen(),
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _raspberryBtn,
                              foregroundColor: Colors.white,
                              elevation: 4,
                              shadowColor: _raspberryBtn.withValues(
                                alpha: 0.35,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            child: Text(
                              'Lanjut',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
