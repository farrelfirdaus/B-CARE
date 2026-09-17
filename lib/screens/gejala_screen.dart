import 'package:flutter/material.dart';
import '../widgets/edukasi_app_bar.dart';

/// Item data model untuk gejala kanker payudara
class GejalaItem {
  final String imageAsset;
  final String description;

  const GejalaItem({
    required this.imageAsset,
    required this.description,
  });
}

/// Halaman Gejala Kanker Payudara
class GejalaScreen extends StatelessWidget {
  const GejalaScreen({super.key});

  static const List<GejalaItem> _gejalaList = [
    GejalaItem(
      imageAsset: 'assets/images/gejala_benjolan.png',
      description: 'Terdapat benjolan di area\npayudara sekitar ketiak.',
    ),
    GejalaItem(
      imageAsset: 'assets/images/gejala_perubahan_kulit.png',
      description:
          'Perubahan warna kulit pada\narea payudara (bentuk\nlesung, kerutan atau kerak.)',
    ),
    GejalaItem(
      imageAsset: 'assets/images/gejala_keluar_cairan.png',
      description:
          'Keluar darah atau cairan\ntidak normal dari puting\npayudara.',
    ),
    GejalaItem(
      imageAsset: 'assets/images/gejala_perubahan_ukuran.png',
      description:
          'Terjadi perubahan ukuran\natau bentuk yang signifikan\npada payudara.',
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
              'Gejala kanker payudara',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF222222),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 4 Item Gejala
          ..._gejalaList.map((gejala) => _buildGejalaCard(gejala)),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildGejalaCard(GejalaItem gejala) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Foto rounded corner
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                width: 240,
                height: 165,
                child: Image.asset(
                  gejala.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 240,
                    height: 165,
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.broken_image,
                        size: 50, color: Colors.grey),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Teks Deskripsi
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              gejala.description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F1F1F),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
