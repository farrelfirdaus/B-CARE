import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/skrining_palette.dart';
import 'skrining_button_constants.dart';
import 'skrining_header_layout.dart';

/// Widget pembungkus bersama (layout template) untuk SEMUA 12 halaman pertanyaan skrining.
/// Menggunakan [SkriningHeaderLayout] sebagai fondasi layout header pink & lembar putih rounded.
class SkriningScaffold extends StatelessWidget {
  final int currentQuestionIndex;
  final int totalQuestions;
  final VoidCallback onBack;
  final VoidCallback? onLanjut;
  final bool isAnswered;
  final String questionText;
  final Widget questionBody;
  final Widget? imtCard;
  final SkriningPalette palette;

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
    this.palette = SkriningPalette.legacy,
  });

  // Warna-warna sesuai spesifikasi Figma (#E4A0A0)
  static const Color headerPink = SkriningHeaderLayout.headerPink;
  static const Color headerRose = headerPink;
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
    final double progress =
        (currentQuestionIndex / totalQuestions).clamp(0.0, 1.0);
    final bool isLastQuestion = currentQuestionIndex == totalQuestions;

    return SkriningHeaderLayout(
      title: 'Skrining',
      onBack: onBack,
      palette: palette,
      bottomBar: _buildBottomButton(isLastQuestion),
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

            // c. Judul "Skrining Kanker Payudara" (di tengah, bold)
            Text(
              'Skrining Kanker Payudara',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: palette.sectionTitle,
              ),
            ),
            const SizedBox(height: 14),

            // d. Kartu Pertanyaan
            _buildQuestionCard(),
          ],
        ),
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
        // Progress bar memanjang
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: palette.progressTrack,
              valueColor: AlwaysStoppedAnimation<Color>(palette.progressFill),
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
          color: palette.cardBorder,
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

    return Padding(
      padding: const EdgeInsets.only(
        left: SkriningButtonConstants.horizontalPadding,
        right: SkriningButtonConstants.horizontalPadding,
        bottom: SkriningButtonConstants.bottomPadding,
      ),
      child: SizedBox(
        width: double.infinity,
        height: SkriningButtonConstants.height,
        child: isAnswered
            ? ElevatedButton(
                onPressed: onLanjut,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isLastQuestion ? finishGreen : activeBlue,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shadowColor: (isLastQuestion ? finishGreen : activeBlue)
                      .withValues(alpha: 0.35),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      SkriningButtonConstants.radius,
                    ),
                  ),
                ),
                child: Text(
                  buttonText,
                  style: GoogleFonts.poppins(
                    fontSize: SkriningButtonConstants.fontSize,
                    fontWeight: SkriningButtonConstants.fontWeight,
                    letterSpacing: SkriningButtonConstants.letterSpacing,
                  ),
                ),
              )
            : OutlinedButton(
                onPressed: null,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: disabledBorderGrey, width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      SkriningButtonConstants.radius,
                    ),
                  ),
                ),
                child: Text(
                  buttonText,
                  style: GoogleFonts.poppins(
                    fontSize: SkriningButtonConstants.fontSize,
                    fontWeight: SkriningButtonConstants.fontWeight,
                    color: disabledTextGrey,
                    letterSpacing: SkriningButtonConstants.letterSpacing,
                  ),
                ),
              ),
      ),
    );
  }
}
