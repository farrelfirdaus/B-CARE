import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/skrining_blob_background.dart';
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

/// Halaman Daftar Tips Pencegahan Kanker Payudara
/// Desain selaras dengan B-CARE (Masuk, Skrining, Jadwal Kemo)
class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key});

  // Design tokens
  static const Color _primary = Color(0xFFB5405E);
  static const Color _primarySoft = Color(0xFFF0708F);
  static const Color _border = Color(0xFFF0D9DE);
  static const Color _tint = Color(0xFFFFE3EA);
  static const Color _textTitle = Color(0xFF3A3A3A);
  static const Color _textBody = Color(0xFF4A4A4A);
  static const Color _textMuted = Color(0xFF8A8A8A);

  static const List<TipItem> _tipsList = [
    TipItem(
      imageAsset: 'assets/images/tip_berat_badan.png',
      title: 'Menjaga berat badan tetap ideal',
      detailTitle: 'Menjaga Berat Badan Tetap Ideal',
      description:
          'Menjaga berat badan tetap ideal merupakan salah satu langkah untuk menjaga kesehatan tubuh. Berat badan yang berlebih dapat berkaitan dengan peningkatan risiko beberapa penyakit, termasuk kanker payudara, terutama setelah menopause. Usahakan menjaga berat badan melalui pola makan seimbang dan aktivitas fisik secara teratur.',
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
      title: 'Mengonsumsi makanan sehat',
      detailTitle: 'Mengonsumsi Makanan Sehat',
      description:
          'Pola makan yang sehat membantu memenuhi kebutuhan nutrisi tubuh dan mendukung kesehatan secara keseluruhan. Pilih makanan yang beragam dengan memperbanyak sayur, buah, sumber protein, dan makanan tinggi serat.',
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
      description:
          'Aktivitas fisik secara teratur membantu menjaga berat badan dan kesehatan tubuh. Aktivitas fisik juga merupakan bagian dari gaya hidup sehat yang dapat membantu menurunkan risiko berbagai penyakit.',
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
      description:
          'Berhenti merokok merupakan salah satu langkah penting untuk menjaga kesehatan. Rokok mengandung berbagai zat berbahaya dan kebiasaan merokok berkaitan dengan peningkatan risiko berbagai jenis kanker.',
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
      title: 'Membatasi minuman beralkohol',
      detailTitle: 'Membatasi Minuman Beralkohol',
      description:
          'Konsumsi alkohol berkaitan dengan peningkatan risiko beberapa jenis kanker, termasuk kanker payudara. Membatasi atau menghindari konsumsi alkohol dapat menjadi bagian dari upaya menjaga kesehatan.',
      sectionTitle: 'Tips sederhana',
      points: [
        'Batasi konsumsi alkohol.',
        'Pilih minuman non-alkohol sebagai alternatif.',
        'Hindari menjadikan alkohol sebagai kebiasaan sehari-hari.',
      ],
    ),
    TipItem(
      imageAsset: 'assets/images/tip_menyusui.png',
      title: 'Menyusui bayi secara teratur',
      detailTitle: 'Menyusui Bayi Secara Teratur',
      description:
          'Menyusui memberikan berbagai manfaat bagi ibu dan bayi. Menyusui juga dikaitkan dengan penurunan risiko kanker payudara pada ibu. Jika kondisi memungkinkan, pemberian ASI dapat dilakukan sesuai kebutuhan bayi dan anjuran tenaga kesehatan.',
      sectionTitle: 'Tips sederhana',
      points: [
        'Berikan ASI sesuai kebutuhan bayi.',
        'Perhatikan posisi dan pelekatan saat menyusui.',
        'Konsultasikan dengan tenaga kesehatan jika mengalami kesulitan menyusui.',
      ],
    ),
    TipItem(
      imageAsset: 'assets/images/tip_terapi_hormon.png',
      title: 'Membatasi terapi hormon',
      detailTitle: 'Membatasi Terapi Hormon',
      description:
          'Beberapa terapi hormon, terutama terapi hormon setelah menopause, dapat berkaitan dengan perubahan risiko kanker payudara. Penggunaan terapi hormon perlu mempertimbangkan manfaat dan risikonya secara individual.',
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
      title: 'Menghindari paparan radiasi',
      detailTitle: 'Menghindari Paparan Radiasi yang Tidak Diperlukan',
      description:
          'Paparan radiasi ionisasi tertentu dapat meningkatkan risiko kanker. Pemeriksaan medis yang menggunakan radiasi memiliki manfaat ketika memang diperlukan, sehingga penggunaannya perlu dilakukan berdasarkan indikasi medis.',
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
      body: SkriningBlobBackground(
        variant: SkriningBlobVariant.opening,
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Tombol Back Bulat Solid #F0708F (40px)
                _buildBackButton(context),
                const SizedBox(height: 16),

                // 2. Judul Besar Rata Kiri & Subjudul
                Text(
                  'Tips Pencegahan',
                  style: GoogleFonts.poppins(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: _primary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tips untuk mencegah terkena kanker payudara dengan pola hidup sehat.',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _textMuted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 24),

                // 3. Daftar Kartu Tips
                if (_tipsList.isEmpty)
                  _buildEmptyState()
                else
                  ..._tipsList.map((tip) => _buildTipCard(context, tip)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Tombol back bulat solid #F0708F (chevron putih, 40px)
  Widget _buildBackButton(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.maybePop(context),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: _primarySoft,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: _primary.withValues(alpha: 0.20),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Center(
          child: Icon(
            Icons.chevron_left_rounded,
            size: 26,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  /// Card item tips: Card putih radius 20, border #F0D9DE, shadow rose lembut
  Widget _buildTipCard(BuildContext context, TipItem tip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border, width: 1),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.10),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => TipsDetailScreen(tip: tip)),
            );
          },
          borderRadius: BorderRadius.circular(20),
          splashColor: _primary.withValues(alpha: 0.15),
          highlightColor: _primarySoft.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                // Thumbnail / Ilustrasi di Kiri dalam radius 16
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: _tint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: Image.asset(
                        tip.imageAsset,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          final fallback = tip.imageAsset.endsWith('.png')
                              ? tip.imageAsset.replaceAll('.png', '.jpeg')
                              : tip.imageAsset.replaceAll('.jpeg', '.png');
                          return Image.asset(
                            fallback,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                              Icons.spa_rounded,
                              size: 32,
                              color: _primary,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Judul & Deskripsi Singkat di Tengah
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tip.detailTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: _textTitle,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tip.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: _textBody,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Chevron di Kanan
                Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: _tint,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: _primary,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Empty state jika belum ada data
  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          const Icon(Icons.info_outline_rounded, color: _primary, size: 48),
          const SizedBox(height: 12),
          Text(
            'Belum ada konten',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: _textTitle,
            ),
          ),
        ],
      ),
    );
  }
}
