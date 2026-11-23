import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../utils/imt_helper.dart';
import '../widgets/artikel_common.dart';
import '../widgets/dialog_lengkapi_identitas.dart';
import 'imt_screen.dart';
import 'skrining_pertanyaan_screen.dart';

/// Halaman Hasil Perhitungan IMT B-CARE — Redesign Selaras dengan Skrining, Artikel, dan Komunitas
class ImtHasilScreen extends StatelessWidget {
  final double beratBadan;
  final double tinggiBadan;
  final double imt;

  const ImtHasilScreen({
    super.key,
    required this.beratBadan,
    required this.tinggiBadan,
    required this.imt,
  });

  @override
  Widget build(BuildContext context) {
    final imtInfo = ImtInfo.fromValue(imt);
    final categoryColor = ImtCategoryColors.get(imtInfo.category);

    final beratFormatted = beratBadan % 1 == 0
        ? beratBadan.toInt().toString()
        : beratBadan.toStringAsFixed(1).replaceAll('.', ',');

    final tinggiFormatted = tinggiBadan % 1 == 0
        ? tinggiBadan.toInt().toString()
        : tinggiBadan.toStringAsFixed(1).replaceAll('.', ',');

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. Lingkaran Gradien Pink Lembut di pojok kiri atas
          const Positioned(
            top: -80,
            left: -80,
            child: ArtikelTopBlobDecoration(),
          ),

          // 2. Konten Utama
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Top Bar: Tombol Kembali 40px Solid #F0708F ──
                Padding(
                  padding: const EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: 12,
                    bottom: 4,
                  ),
                  child: ArtikelBackButton(
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ),

                // ── Judul Besar Rata Kiri "Kalkulator IMT" ──
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6,
                  ),
                  child: Text(
                    'Kalkulator IMT',
                    style: GoogleFonts.poppins(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: ArtikelColors.primary,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),

                // ── Area Scrollable Konten Hasil ──
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 1. Dua Kartu Ringkasan Sejajar (Berat & Tinggi Badan)
                        Row(
                          children: [
                            Expanded(
                              child: _buildSummaryCard(
                                label: 'Berat Badan',
                                value: '$beratFormatted kg',
                                icon: Icons.monitor_weight_outlined,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildSummaryCard(
                                label: 'Tinggi Badan',
                                value: '$tinggiFormatted cm',
                                icon: Icons.straighten,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // 2. Kartu Hasil Utama (Gradien #FFF1F4 ke Putih, Radius 20)
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFFFF1F4),
                                Colors.white,
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: ArtikelColors.border,
                              width: 1.2,
                            ),
                            boxShadow: ArtikelColors.subtleCardShadow,
                          ),
                          child: Column(
                            children: [
                              Text(
                                'IMT Kamu',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: ArtikelColors.textTitle,
                                ),
                              ),
                              const SizedBox(height: 6),

                              // Angka IMT Besar dengan Animasi Count-Up 500ms
                              TweenAnimationBuilder<double>(
                                tween: Tween<double>(begin: 0.0, end: imt),
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.easeOutCubic,
                                builder: (context, animatedVal, _) {
                                  final displayVal = animatedVal
                                      .toStringAsFixed(1)
                                      .replaceAll('.', ',');
                                  return Text(
                                    displayVal,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      fontSize: 56,
                                      fontWeight: FontWeight.bold,
                                      color: ArtikelColors.primary,
                                      letterSpacing: -1,
                                      height: 1.1,
                                    ),
                                  );
                                },
                              ),

                              const SizedBox(height: 12),

                              // Badge Kategori Pill
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: categoryColor,
                                  borderRadius: BorderRadius.circular(999),
                                  boxShadow: [
                                    BoxShadow(
                                      color: categoryColor.withValues(alpha: 0.35),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  imtInfo.label,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 26),

                              // Bar Kategori 5 Segmen dengan Indikator Segitiga
                              _buildSegmentedProgressBar(imt, categoryColor),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // 3. Kartu Penjelasan Kategori
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: categoryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: categoryColor.withValues(alpha: 0.3),
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: categoryColor.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.info_rounded,
                                  color: categoryColor,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'IMT kamu berada dalam kategori ${imtInfo.label.toLowerCase()}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: categoryColor,
                                        height: 1.3,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      imtInfo.descMessage,
                                      style: GoogleFonts.poppins(
                                        fontSize: 13.5,
                                        color: ArtikelColors.textBody,
                                        height: 1.55,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // 4. Kartu "Tentang IMT"
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: ArtikelColors.disclaimerBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: ArtikelColors.border,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.info_outline_rounded,
                                  color: ArtikelColors.primary,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Tentang IMT',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: ArtikelColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Indeks massa tubuh (IMT) digunakan untuk menentukan berat badan ideal berdasarkan perbandingan berat badan dan tinggi badan.',
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: ArtikelColors.textBody,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        // 5. Tombol Solid Pill "Lanjut Skrining" (Tinggi 54, Shadow Rose)
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: () async {
                              final canProceed =
                                  await checkIdentitasLengkap(context);
                              if (canProceed && context.mounted) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => SkriningPertanyaanScreen(
                                      beratBadan: beratBadan,
                                      tinggiBadan: tinggiBadan,
                                      nilaiIMT: imt,
                                    ),
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ArtikelColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 4,
                              shadowColor:
                                  ArtikelColors.primary.withValues(alpha: 0.35),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            child: Text(
                              'Lanjut Skrining',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.2,
                              ),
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
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ArtikelColors.border,
          width: 1.2,
        ),
        boxShadow: ArtikelColors.subtleCardShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: ArtikelColors.tint,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: ArtikelColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: ArtikelColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: ArtikelColors.textTitle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedProgressBar(double userImt, Color activeColor) {
    const segmentColors = [
      ImtCategoryColors.kurus,
      ImtCategoryColors.normal,
      ImtCategoryColors.berlebih,
      ImtCategoryColors.obesitas,
      ImtCategoryColors.morbid,
    ];

    double targetFraction;
    if (userImt < 18.5) {
      final t = ((userImt - 13.0) / (18.5 - 13.0)).clamp(0.0, 1.0);
      targetFraction = (0.0 + (t * 0.2)).clamp(0.02, 0.18);
    } else if (userImt < 25.0) {
      final t = ((userImt - 18.5) / (25.0 - 18.5)).clamp(0.0, 1.0);
      targetFraction = (0.2 + (t * 0.2)).clamp(0.22, 0.38);
    } else if (userImt < 30.0) {
      final t = ((userImt - 25.0) / (30.0 - 25.0)).clamp(0.0, 1.0);
      targetFraction = (0.4 + (t * 0.2)).clamp(0.42, 0.58);
    } else if (userImt < 40.0) {
      final t = ((userImt - 30.0) / (40.0 - 30.0)).clamp(0.0, 1.0);
      targetFraction = (0.6 + (t * 0.2)).clamp(0.62, 0.78);
    } else {
      final t = ((userImt - 40.0) / (48.0 - 40.0)).clamp(0.0, 1.0);
      targetFraction = (0.8 + (t * 0.2)).clamp(0.82, 0.98);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        const triangleWidth = 14.0;

        return Column(
          children: [
            SizedBox(
              height: 12,
              width: totalWidth,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: targetFraction),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (context, animFraction, _) {
                  final pointerLeft =
                      (totalWidth * animFraction - (triangleWidth / 2)).clamp(
                    0.0,
                    totalWidth - triangleWidth,
                  );
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: pointerLeft,
                        top: 0,
                        child: CustomPaint(
                          size: const Size(triangleWidth, 10),
                          painter: _TrianglePointerPainter(color: activeColor),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 12,
                child: Row(
                  children: List.generate(segmentColors.length, (index) {
                    return Expanded(
                      child: Container(
                        margin: EdgeInsets.only(
                          right: index < segmentColors.length - 1 ? 2.5 : 0,
                        ),
                        color: segmentColors[index],
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSegmentLabel('Kurus', '<18,5'),
                _buildSegmentLabel('Normal', '18,5-24,9'),
                _buildSegmentLabel('Berlebih', '25,0-29,9'),
                _buildSegmentLabel('Obesitas', '30,0-39,9'),
                _buildSegmentLabel('Morbid', '>40,0'),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildSegmentLabel(String title, String range) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1.0),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: ArtikelColors.textTitle,
                ),
              ),
            ),
            const SizedBox(height: 1),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                range,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: ArtikelColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrianglePointerPainter extends CustomPainter {
  final Color color;

  const _TrianglePointerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TrianglePointerPainter oldDelegate) =>
      oldDelegate.color != color;
}
