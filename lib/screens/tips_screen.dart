import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/edukasi_app_bar.dart';
import 'tips_detail_screen.dart';

/// Item data model untuk tips pencegahan kanker payudara
class TipItem {
  final String imageAsset;
  final String title;
  final String detailTitle;
  final String description;
  final String sectionTitle;
  final List<String> points;

  const TipItem({
    required this.imageAsset,
    required this.title,
    required this.detailTitle,
    required this.description,
    this.sectionTitle = 'Tips sederhana',
    required this.points,
  });
}

/// Halaman Tips Pencegahan Kanker Payudara
class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key});

  static const List<TipItem> _tipsList = [
    TipItem(
      imageAsset: 'assets/images/tip_berat_badan.png',
      title: 'Menjaga berat badan\ntetap ideal',
      detailTitle: 'Menjaga Berat Badan Tetap Ideal',
      description: 'Menjaga berat badan tetap ideal merupakan salah satu langkah untuk menjaga kesehatan tubuh. Berat badan yang berlebih dapat berkaitan dengan peningkatan risiko beberapa penyakit, termasuk kanker payudara, terutama setelah menopause. Usahakan menjaga berat badan melalui pola makan seimbang dan aktivitas fisik secara teratur.',
      sectionTitle: 'Tips sederhana',
      points: [
        'Perhatikan pola makan sehari-hari.',
        'Perbanyak konsumsi sayur dan buah.',
        'Batasi makanan tinggi gula dan lemak.',
        'Lakukan aktivitas fisik secara rutin.',
      ],
    ),
    TipItem(
      imageAsset: 'assets/images/tip_makanan_sehat.png',
      title: 'Mengonsumsi makanan\nsehat',
      detailTitle: 'Mengonsumsi Makanan Sehat',
      description: 'Pola makan yang sehat membantu memenuhi kebutuhan nutrisi tubuh dan mendukung kesehatan secara keseluruhan. Pilih makanan yang beragam dengan memperbanyak sayur, buah, sumber protein, dan makanan tinggi serat.',
      sectionTitle: 'Tips sederhana',
      points: [
        'Perbanyak sayur dan buah.',
        'Pilih sumber protein yang sehat.',
        'Batasi makanan ultra-proses.',
        'Kurangi makanan tinggi gula, garam, dan lemak.',
      ],
    ),
    TipItem(
      imageAsset: 'assets/images/tip_olahraga.png',
      title: 'Rajin berolahraga',
      detailTitle: 'Rajin Berolahraga',
      description: 'Aktivitas fisik secara teratur membantu menjaga berat badan dan kesehatan tubuh. Aktivitas fisik juga merupakan bagian dari gaya hidup sehat yang dapat membantu menurunkan risiko berbagai penyakit.',
      sectionTitle: 'Tips sederhana',
      points: [
        'Lakukan aktivitas fisik secara rutin.',
        'Pilih olahraga yang sesuai dan dapat dilakukan secara konsisten.',
        'Mulai dari aktivitas ringan jika belum terbiasa.',
        'Kurangi terlalu lama duduk tanpa bergerak.',
      ],
    ),
    TipItem(
      imageAsset: 'assets/images/tip_berhenti_merokok.png',
      title: 'Berhenti merokok',
      detailTitle: 'Berhenti Merokok',
      description: 'Berhenti merokok merupakan salah satu langkah penting untuk menjaga kesehatan. Rokok mengandung berbagai zat berbahaya dan kebiasaan merokok berkaitan dengan peningkatan risiko berbagai jenis kanker.',
      sectionTitle: 'Tips sederhana',
      points: [
        'Tentukan alasan untuk berhenti merokok.',
        'Hindari situasi yang memicu keinginan merokok.',
        'Minta dukungan dari keluarga atau orang terdekat.',
        'Konsultasikan dengan tenaga kesehatan jika membutuhkan bantuan.',
      ],
    ),
    TipItem(
      imageAsset: 'assets/images/tip_batasi_alkohol.png',
      title: 'Membatasi minuman\nberalkohol',
      detailTitle: 'Membatasi Minuman Beralkohol',
      description: 'Konsumsi alkohol berkaitan dengan peningkatan risiko beberapa jenis kanker, termasuk kanker payudara. Membatasi atau menghindari konsumsi alkohol dapat menjadi bagian dari upaya menjaga kesehatan.',
      sectionTitle: 'Tips sederhana',
      points: [
        'Batasi konsumsi alkohol.',
        'Pilih minuman non-alkohol sebagai alternatif.',
        'Hindari menjadikan alkohol sebagai kebiasaan sehari-hari.',
      ],
    ),
    TipItem(
      imageAsset: 'assets/images/tip_menyusui.png',
      title: 'Menyusui bayi secara\nteratur',
      detailTitle: 'Menyusui Bayi Secara Teratur',
      description: 'Menyusui memberikan berbagai manfaat bagi ibu dan bayi. Menyusui juga dikaitkan dengan penurunan risiko kanker payudara pada ibu. Jika kondisi memungkinkan, pemberian ASI dapat dilakukan sesuai kebutuhan bayi dan anjuran tenaga kesehatan.',
      sectionTitle: 'Tips sederhana',
      points: [
        'Berikan ASI sesuai kebutuhan bayi.',
        'Perhatikan posisi dan pelekatan saat menyusui.',
        'Konsultasikan dengan tenaga kesehatan jika mengalami kesulitan menyusui.',
      ],
    ),
    TipItem(
      imageAsset: 'assets/images/tip_terapi_hormon.png',
      title: 'Membatasi terapi\nhormon',
      detailTitle: 'Membatasi Terapi Hormon',
      description: 'Beberapa terapi hormon, terutama terapi hormon setelah menopause, dapat berkaitan dengan perubahan risiko kanker payudara. Penggunaan terapi hormon perlu mempertimbangkan manfaat dan risikonya secara individual.',
      sectionTitle: 'Perhatikan',
      points: [
        'Jangan menggunakan terapi hormon tanpa konsultasi.',
        'Diskusikan manfaat dan risikonya dengan dokter.',
        'Gunakan sesuai indikasi dan anjuran tenaga kesehatan.',
        'Sampaikan riwayat kesehatan kepada dokter sebelum menggunakan terapi hormon.',
      ],
    ),
    TipItem(
      imageAsset: 'assets/images/tip_hindari_radiasi.png',
      title: 'Menghindari paparan\nradiasi',
      detailTitle: 'Menghindari Paparan Radiasi yang Tidak Diperlukan',
      description: 'Paparan radiasi ionisasi tertentu dapat meningkatkan risiko kanker. Pemeriksaan medis yang menggunakan radiasi memiliki manfaat ketika memang diperlukan, sehingga penggunaannya perlu dilakukan berdasarkan indikasi medis.',
      sectionTitle: 'Tips sederhana',
      points: [
        'Hindari pemeriksaan radiasi yang tidak diperlukan.',
        'Beri tahu tenaga kesehatan mengenai pemeriksaan sebelumnya jika relevan.',
        'Ikuti anjuran dokter mengenai pemeriksaan yang diperlukan.',
        'Jangan takut melakukan pemeriksaan medis yang memang dibutuhkan karena manfaat pemeriksaan tetap perlu dipertimbangkan.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const EdukasiAppBar(title: 'Edukasi'),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        children: [
          // Sub-header
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'Tips untuk mencegah terkena  kanker\npayudara',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF222222),
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 8 Item Tips yang bisa diklik
          ..._tipsList.map((tip) => _buildTipCard(context, tip)),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  /// Item Kartu Tips yang Responsif dan Clickable
  Widget _buildTipCard(BuildContext context, TipItem tip) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => TipsDetailScreen(tip: tip)),
            );
          },
          borderRadius: BorderRadius.circular(18),
          splashColor: const Color(0xFFD9536B).withValues(alpha: 0.1),
          highlightColor: const Color(0xFFD9536B).withValues(alpha: 0.05),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 10.0,
              horizontal: 8.0,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Gambar Ilustrasi
                SizedBox(
                  height: 185,
                  width: double.infinity,
                  child: Center(
                    child: Image.asset(
                      tip.imageAsset,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        // Fallback jika ekstensi berbeda (.jpeg / .png)
                        final fallback = tip.imageAsset.endsWith('.png')
                            ? tip.imageAsset.replaceAll('.png', '.jpeg')
                            : tip.imageAsset.replaceAll('.jpeg', '.png');
                        return Image.asset(
                          fallback,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.broken_image,
                                size: 70,
                                color: Colors.grey,
                              ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Judul Tips
                Text(
                  tip.title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1F1F1F),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
