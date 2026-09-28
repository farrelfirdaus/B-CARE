import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Widget pembungkus bersama (layout template) untuk SEMUA 12 halaman pertanyaan skrining
/// Mengimplementasikan desain Figma: Header Rose persegi panjang, lembar putih overlap,
/// progress bar maroon, kartu IMT, kartu pertanyaan border rose, dan tombol navigasi adaptif.
class SkriningScaffold extends StatelessWidget {
  final int currentQuestionIndex;
  final int totalQuestions;
  final VoidCallback onBack;
  final VoidCallback? onLanjut;
  final bool isAnswered;
  final String questionText;
  final Widget questionBody;
  final Widget? imtCard;

  const SkriningScaffold({
    super.key,
    required this.currentQuestionIndex,
    this.totalQuestions = 12,
    required this.onBack,
    required this.onLanjut,
    required this.isAnswered,
    required this.questionText,
    required this.questionBody,
    this.imtCard,
  });

  // Warna-warna sesuai spesifikasi Figma
  static const Color headerRose = Color(0xFFE48F94);
  static const Color maroonProgress = Color(0xFF5C1F14);
  static const Color darkText = Color(0xFF222222);
  static const Color questionTextDark = Color(0xFF2B2B2B);
  static const Color cardBorderRose = Color(0xFFF3CBD4);
  static const Color activeBlue = Color(0xFF4A5FCC);
  static const Color finishGreen = Color(0xFF47A030);
  static const Color disabledBorderGrey = Color(0xFFD0D0D5);
  static const Color disabledTextGrey = Color(0xFFAAAAAA);

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final double progress = (currentQuestionIndex / totalQuestions).clamp(0.0, 1.0);
    final bool isLastQuestion = currentQuestionIndex == totalQuestions;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          // 1. LATAR & HEADER (Rose/Salmon pink persegi panjang sampai status bar)
          Container(
            width: double.infinity,
            color: headerRose,
            padding: EdgeInsets.only(
              top: statusBarHeight + 8,
              bottom: 30, // Ruang untuk overlap lembar putih di bawah
              left: 16,
              right: 16,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Tombol Kembali: Lingkaran putih di kiri dengan ikon panah rose
                Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    onTap: onBack,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: headerRose,
                        size: 22,
                      ),
                    ),
                  ),
                ),

                // Judul "Skrining" putih, bold di tengah
                Text(
                  'Skrining',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),

          // 2. LEMBAR KONTEN PUTIH (Sudut atas membulat radius 30 menimpa header)
          Expanded(
            child: Transform.translate(
              offset: const Offset(0, -20),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                  child: Column(
                    children: [
                      // Konten Scrollable (mencegah overflow saat keyboard muncul)
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // a. Baris pertama: "n/12" (bold, gelap) + Progress bar maroon
                              _buildProgressBarSection(progress),
                              const SizedBox(height: 16),

                              // b. Khusus Pertanyaan No. 1: Judul "Informasi IMT" di luar kartu + Kartu IMT
                              if (currentQuestionIndex == 1 && imtCard != null) ...[
                                Text(
                                  'Informasi IMT',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: darkText,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                imtCard!,
                                const SizedBox(height: 18),
                              ],

                              // c. Judul "Skrining Kanker Payudara" (di tengah, bold, warna gelap)
                              Text(
                                'Skrining Kanker Payudara',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: darkText,
                                ),
                              ),
                              const SizedBox(height: 14),

                              // d. Kartu Pertanyaan
                              _buildQuestionCard(),
                            ],
                          ),
                        ),
                      ),

                      // 3. TOMBOL BAWAH (Menempel di bawah layar, selebar penuh)
                      SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                          child: _buildBottomButton(isLastQuestion),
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

  /// Bagian Indikator Progress Bar
  Widget _buildProgressBarSection(double progress) {
    return Row(
      children: [
        // Nomor "n/12" bold gelap
        Text(
          '$currentQuestionIndex/$totalQuestions',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: darkText,
          ),
        ),
        const SizedBox(width: 14),
        // Progress bar memanjang: terisi maroon tua (#5C1F14), sisa abu-abu muda
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFFE5E5EA),
              valueColor: const AlwaysStoppedAnimation<Color>(maroonProgress),
            ),
          ),
        ),
      ],
    );
  }

  /// Kartu Pertanyaan: Latar putih, border tipis rose, sudut membulat
  Widget _buildQuestionCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: cardBorderRose,
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0DE48F94),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Teks pertanyaan bernomor, rata kiri-kanan (justify)
          Text(
            questionText,
            textAlign: TextAlign.justify,
            style: GoogleFonts.poppins(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              color: questionTextDark,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),

          // Pilihan jawaban atau kolom input
          questionBody,
        ],
      ),
    );
  }

  /// Tombol Navigasi Bawah
  Widget _buildBottomButton(bool isLastQuestion) {
    final String buttonText = (isLastQuestion && isAnswered) ? 'Simpan' : 'Lanjut';

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: isAnswered
          ? ElevatedButton(
              onPressed: onLanjut,
              style: ElevatedButton.styleFrom(
                backgroundColor: isLastQuestion ? finishGreen : activeBlue,
                foregroundColor: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: Text(
                buttonText,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
              ),
            )
          : OutlinedButton(
              onPressed: null,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: disabledBorderGrey, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: Text(
                buttonText,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: disabledTextGrey,
                ),
              ),
            ),
    );
  }
}
