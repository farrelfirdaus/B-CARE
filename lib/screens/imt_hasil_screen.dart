import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/imt_helper.dart';
import '../widgets/imt_app_bar.dart';
import 'skrining_pertanyaan_screen.dart';

/// Halaman Hasil Perhitungan IMT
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

  static const Color _primaryPink = Color(0xFFBD4560);
  static const Color _maroonDark = Color(0xFF6E2A3A);

  @override
  Widget build(BuildContext context) {
    final imtInfo = ImtInfo.fromValue(imt);

    final beratFormatted = beratBadan % 1 == 0
        ? beratBadan.toInt().toString()
        : beratBadan.toStringAsFixed(1).replaceAll('.', ',');

    final tinggiFormatted = tinggiBadan % 1 == 0
        ? tinggiBadan.toInt().toString()
        : tinggiBadan.toStringAsFixed(1).replaceAll('.', ',');

    final imtFormatted = imt.toStringAsFixed(1).replaceAll('.', ',');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const ImtAppBar(title: 'Kalkulator IMT'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. ROW 2 CARD KECIL SEJAJAR (Berat Badan & Tinggi Badan)
              Row(
                children: [
                  Expanded(
                    child: _buildSmallInfoCard(
                      label: 'Berat Badan',
                      value: '$beratFormatted kg',
                      icon: Icons.person_outline_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSmallInfoCard(
                      label: 'Tinggi Badan',
                      value: '$tinggiFormatted cm',
                      icon: Icons.person_outline_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 2. CARD BESAR PINK PUCAT (IMT Kamu, Nilai, Badge, Segmented Progress Bar)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.lightPinkCard.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: const Color(0xFFF3CBD4),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _primaryPink.withValues(alpha: 0.06),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Judul "IMT Kamu"
                    const Text(
                      'IMT Kamu',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _maroonDark,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Angka Besar Hasil IMT (Contoh: "22,0")
                    Text(
                      imtFormatted,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w900,
                        color: _maroonDark,
                        letterSpacing: -1,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Badge Pill Kategori (Contoh: "Normal")
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: imtInfo.color,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: imtInfo.color.withValues(alpha: 0.3),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        imtInfo.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),

                    // Segmented Progress Bar 5 Warna dengan Indikator Segitiga
                    _buildSegmentedProgressBar(imt),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // 3. CARD NOTIFIKASI KATEGORI & REKOMENDASI KESEHATAN
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: imtInfo.color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: imtInfo.color.withValues(alpha: 0.35),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      imtInfo.category == ImtCategory.normal
                          ? Icons.check_circle_rounded
                          : Icons.info_rounded,
                      color: imtInfo.color,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            imtInfo.titleMessage,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: imtInfo.color,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            imtInfo.descMessage,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF4A4A4A),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 4. CARD PINK PUCAT KECIL "Tentang IMT"
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDF2F4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFF7D9DF),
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
                        color: _primaryPink,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tentang IMT',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: _primaryPink,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Indeks massa tubuh (IMT) digunakan untuk menentukan berat badan ideal berdasarkan perbandingan berat badan dan tinggi badan.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6E6E6E),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // 5. TOMBOL OUTLINE "Lanjut Skrining" (Tahap selanjutnya)
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SkriningPertanyaanScreen(
                          beratBadan: beratBadan,
                          tinggiBadan: tinggiBadan,
                          nilaiIMT: imt,
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: _primaryPink,
                      width: 1.5,
                    ),
                    foregroundColor: _primaryPink,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Lanjut Skrining',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  /// Card kecil ringkas untuk menampilkan berat / tinggi badan
  Widget _buildSmallInfoCard({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFF3CBD4),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.lightPinkCard.withValues(alpha: 0.7),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: _maroonDark,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF757575),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF222222),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Segmented Progress Bar 5 Warna dengan Indikator Segitiga Penunjuk Posisi
  Widget _buildSegmentedProgressBar(double userImt) {
    // 5 Segmen Warna:
    // 1. Kurus (<18,5, kuning)
    // 2. Normal (18,5-24,9, hijau)
    // 3. Berlebih (25,0-29,9, oranye)
    // 4. Obesitas (30,0-39,9, pink tua)
    // 5. Obesitas Morbid (>40,0, merah tua)
    const segmentColors = [
      Color(0xFFF9A825), // Kurus
      Color(0xFF2E7D32), // Normal
      Color(0xFFEF6C00), // Berlebih
      Color(0xFFBD4560), // Obesitas
      Color(0xFF6E2A3A), // Obesitas Morbid
    ];

    const segmentLabels = [
      {'title': 'Kurus', 'range': '<18,5'},
      {'title': 'Normal', 'range': '18,5-24,9'},
      {'title': 'Berlebih', 'range': '25,0-29,9'},
      {'title': 'Obesitas', 'range': '30,0-39,9'},
      {'title': 'Morbid', 'range': '>40,0'},
    ];

    // Menghitung posisi proporsional pointer (0.0 .. 1.0) di sepanjang 5 segmen
    double fraction;
    if (userImt < 18.5) {
      final t = (userImt - 13.0) / (18.5 - 13.0);
      fraction = (0.0 + (t.clamp(0.0, 1.0) * 0.2)).clamp(0.02, 0.18);
    } else if (userImt < 25.0) {
      final t = (userImt - 18.5) / (25.0 - 18.5);
      fraction = (0.2 + (t.clamp(0.0, 1.0) * 0.2)).clamp(0.22, 0.38);
    } else if (userImt < 30.0) {
      final t = (userImt - 25.0) / (30.0 - 25.0);
      fraction = (0.4 + (t.clamp(0.0, 1.0) * 0.2)).clamp(0.42, 0.58);
    } else if (userImt < 40.0) {
      final t = (userImt - 30.0) / (40.0 - 30.0);
      fraction = (0.6 + (t.clamp(0.0, 1.0) * 0.2)).clamp(0.62, 0.78);
    } else {
      final t = (userImt - 40.0) / (48.0 - 40.0);
      fraction = (0.8 + (t.clamp(0.0, 1.0) * 0.2)).clamp(0.82, 0.98);
    }

    final activeColor = ImtInfo.fromValue(userImt).color;

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        const triangleWidth = 14.0;
        final pointerLeft =
            (totalWidth * fraction - (triangleWidth / 2)).clamp(
          0.0,
          totalWidth - triangleWidth,
        );

        return Column(
          children: [
            // 1. Indikator Segitiga Penunjuk Nilai IMT
            SizedBox(
              height: 12,
              width: totalWidth,
              child: Stack(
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
              ),
            ),
            const SizedBox(height: 4),

            // 2. Bar Horizontal 5 Segmen Warna
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 12,
                child: Row(
                  children: List.generate(segmentColors.length, (index) {
                    return Expanded(
                      child: Container(
                        margin: EdgeInsets.only(
                          right: index < segmentColors.length - 1 ? 2 : 0,
                        ),
                        color: segmentColors[index],
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // 3. Label Kategori dan Rentang Angka di Bawah Segmen
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(segmentLabels.length, (index) {
                final item = segmentLabels[index];
                return Expanded(
                  child: Column(
                    children: [
                      Text(
                        item['title']!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        item['range']!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 9,
                          color: Color(0xFF757575),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        );
      },
    );
  }
}

/// CustomPainter untuk segitiga penunjuk (pointer) menghadap ke bawah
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
