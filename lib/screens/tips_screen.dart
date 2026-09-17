import 'package:flutter/material.dart';
import '../widgets/edukasi_app_bar.dart';

/// Item data model untuk tips pencegahan kanker payudara
class TipItem {
  final String imageAsset;
  final String title;

  const TipItem({
    required this.imageAsset,
    required this.title,
  });
}

/// Halaman Tips Pencegahan Kanker Payudara
class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key});

  static const List<TipItem> _tipsList = [
    TipItem(
      imageAsset: 'assets/images/tip_berat_badan.png',
      title: 'Menjaga berat badan\ntetap ideal',
    ),
    TipItem(
      imageAsset: 'assets/images/tip_makanan_sehat.png',
      title: 'Mengonsumsi makanan\nsehat',
    ),
    TipItem(
      imageAsset: 'assets/images/tip_olahraga.png',
      title: 'Rajin berolahraga',
    ),
    TipItem(
      imageAsset: 'assets/images/tip_berhenti_merokok.png',
      title: 'Berhenti merokok',
    ),
    TipItem(
      imageAsset: 'assets/images/tip_batasi_alkohol.png',
      title: 'Membatasi minuman\nberalkohol',
    ),
    TipItem(
      imageAsset: 'assets/images/tip_menyusui.png',
      title: 'Menyusui bayi secara\nteratur',
    ),
    TipItem(
      imageAsset: 'assets/images/tip_terapi_hormon.png',
      title: 'Membatasi terapi\nhormon',
    ),
    TipItem(
      imageAsset: 'assets/images/tip_hindari_radiasi.png',
      title: 'Menghindari paparan\nradiasi',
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
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'Tips untuk mencegah terkena  kanker\npayudara',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF222222),
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 8 Item Tips
          ..._tipsList.map((tip) => _buildTipCard(tip)),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildTipCard(TipItem tip) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18.0),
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
                        const Icon(Icons.broken_image, size: 70, color: Colors.grey),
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
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F1F1F),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
