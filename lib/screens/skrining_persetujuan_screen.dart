import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/skrining_blob_background.dart';
import 'imt_screen.dart';

/// Halaman Persetujuan Skrining Kanker Payudara B-Care
class SkriningPersetujuanScreen extends StatelessWidget {
  const SkriningPersetujuanScreen({super.key});

  static const Color _raspberryText = Color(0xFFBE4562);
  static const Color _raspberryBtn = Color(0xFFB8455F);
  static const Color _btnTidak = Color(0xFFC5391F);
  static const Color _btnSetuju = Color(0xFF2EA832);
  static const Color _paragraphColor = Color(0xFF555555);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final imageWidth = screenWidth * 0.70;
    // Aspek rasio gambar romantic_pink_ribbon_heart_portrait.png (348 x 197)
    final imageHeight = imageWidth * (197 / 348);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SkriningBlobBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Baris Atas: Tombol Kembali & Judul "Skrining" di Tengah
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      // Tombol kembali lingkaran 28 dp raspberry
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: _raspberryBtn,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      // Judul "Skrining" di tengah
                      Expanded(
                        child: Center(
                          child: Text(
                            'Skrining',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: _raspberryBtn,
                            ),
                          ),
                        ),
                      ),
                      // Penyeimbang layout 28 dp agar judul tepat di tengah
                      const SizedBox(width: 28),
                    ],
                  ),
                ),

                // 2. Ilustrasi & Kartu Persetujuan (Bagian Bawah Ilustrasi Tertutup Kartu ~30 dp)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Ilustrasi di tengah atas
                    Align(
                      alignment: Alignment.topCenter,
                      child: Image.asset(
                        'assets/images/romantic_pink_ribbon_heart_portrait.png',
                        width: imageWidth,
                        fit: BoxFit.contain,
                      ),
                    ),

                    // Kartu putih menumpuk bagian bawah gambar sebesar 30 dp
                    Padding(
                      padding: EdgeInsets.only(
                        top: imageHeight > 30 ? (imageHeight - 30) : 0,
                      ),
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
                                        // Keluar dari alur skrining ke halaman asal pemanggil (popUntil / pop dua kali)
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
                                      onPressed: () {
                                        // Menuju halaman yang sebelumnya dituju skrining_screen.dart (ImtScreen)
                                        // memakai pushReplacement agar tombol kembali tidak membuka persetujuan lagi.
                                        Navigator.of(context).pushReplacement(
                                          MaterialPageRoute(
                                            builder: (_) => const ImtScreen(),
                                          ),
                                        );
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
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
