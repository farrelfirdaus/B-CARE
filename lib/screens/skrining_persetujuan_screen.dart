import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/dialog_lengkapi_identitas.dart';
import '../widgets/skrining_blob_background.dart';
import '../widgets/skrining_button_constants.dart';
import '../widgets/skrining_round_back_button.dart';
import 'imt_screen.dart';

/// Halaman Persetujuan Skrining Kanker Payudara B-Care (Layar 2 Figma)
class SkriningPersetujuanScreen extends StatelessWidget {
  const SkriningPersetujuanScreen({super.key});

  static const Color _raspberryText = Color(0xFFBE4562);
  static const Color _btnTidak = Color(0xFFC5391F);
  static const Color _btnSetuju = Color(0xFF2EA832);
  static const Color _paragraphColor = Color(0xFF555555);

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.sizeOf(context);
    final screenWidth = mediaQuery.width;
    final screenHeight = mediaQuery.height;

    // Posisi baris atas sekitar 10% tinggi layar dari atas
    final topBarOffset = math.max(12.0, screenHeight * 0.04);

    // Ilustrasi lebarnya sekitar 77% lebar layar
    final imageWidth = screenWidth * 0.77;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SkriningBlobBackground(
        variant: SkriningBlobVariant.consent,
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Baris Atas: Tombol Kembali di kiri (14 dp), Judul "Skrining" di Tengah
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    SkriningButtonConstants.backButtonLeftMargin,
                    topBarOffset,
                    SkriningButtonConstants.backButtonLeftMargin,
                    12,
                  ),
                  child: SizedBox(
                    height: SkriningButtonConstants.backButtonDiameter,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Tombol kembali di sisi kiri
                        Align(
                          alignment: Alignment.centerLeft,
                          child: SkriningRoundBackButton(
                            onTap: () => Navigator.pop(context),
                          ),
                        ),

                        // Judul "Skrining" tepat di tengah horizontal
                        Center(
                          child: Text(
                            'Skrining',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: SkriningButtonConstants.backButtonRaspberry,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // 2. Ilustrasi di tengah (lebar ~77% layar, kira-kira 15% - 35% tinggi layar, tampil utuh)
                Align(
                  alignment: Alignment.center,
                  child: Image.asset(
                    'assets/images/romantic_pink_ribbon_heart_portrait.png',
                    width: imageWidth,
                    fit: BoxFit.contain,
                  ),
                ),

                // 3. Kartu Persetujuan dimulai tepat di bawah ilustrasi (Column, tumpang tindih <= 8 dp)
                // Menggunakan Transform.translate -6 dp agar hanya ujung daun paling bawah yang sedikit tertimpa
                Transform.translate(
                  offset: const Offset(0, -6),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: _raspberryText.withValues(alpha: 0.12),
                          blurRadius: 18,
                          spreadRadius: 1,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // a. Judul dua baris, tengah, bold ~22 sp, raspberry
                        Text(
                          'Persetujuan Skrining\nKanker Payudara',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: _raspberryText,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // b. Tiga paragraf rata kiri-kanan (justify), Poppins regular ~13 sp, abu #555555
                        Text(
                          'Saya dengan sadar dan atas keinginan sendiri bersedia menerima pelayanan Skrining Kanker Payudara atas diri sendiri. Selanjutnya, saya bersedia data informasi diri dan data riwayat kesehatan diri saya dipergunakan oleh Fasilitas Kesehatan dalam rangka analisa kesehatan kanker payudara.',
                          textAlign: TextAlign.justify,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.normal,
                            color: _paragraphColor,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Data yang saya isi merupakan data yang sebenarnya.',
                          textAlign: TextAlign.justify,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.normal,
                            color: _paragraphColor,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Pelayanan skrining kanker payudara dapat diperoleh secara berkala setiap sebulan sekali.',
                          textAlign: TextAlign.justify,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.normal,
                            color: _paragraphColor,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // c. Dua tombol pil berdampingan lebar sama, tinggi 44 dp, jarak 16 dp
                        Row(
                          children: [
                            // Tombol "Tidak"
                            Expanded(
                              child: SizedBox(
                                height: 44,
                                child: ElevatedButton(
                                  onPressed: () {
                                    // Keluar dari alur skrining ke halaman asal pemanggil
                                    var count = 0;
                                    Navigator.of(context).popUntil((route) {
                                      return count++ >= 2 || route.isFirst;
                                    });
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _btnTidak,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    padding: EdgeInsets.zero,
                                  ),
                                  child: Text(
                                    'Tidak',
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),

                            // Tombol "Setuju"
                            Expanded(
                              child: SizedBox(
                                height: 44,
                                child: ElevatedButton(
                                  onPressed: () async {
                                    final canProceed =
                                        await checkIdentitasLengkap(context);
                                    if (canProceed && context.mounted) {
                                      Navigator.of(context).pushReplacement(
                                        MaterialPageRoute(
                                          builder: (_) => const ImtScreen(),
                                        ),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _btnSetuju,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    padding: EdgeInsets.zero,
                                  ),
                                  child: Text(
                                    'Setuju',
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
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
                ),

                // 4. Ruang di bawah kartu agar gumpalan pink bawah terlihat jelas
                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
