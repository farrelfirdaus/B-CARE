import 'package:flutter/material.dart';
import '../data/treatment_data.dart';
import '../widgets/edukasi_app_bar.dart';
import 'treatment_detail_screen.dart';

/// Halaman Daftar Macam-Macam Pengobatan Kanker Payudara
class TreatmentScreen extends StatelessWidget {
  const TreatmentScreen({super.key});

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
              'Macam-macam pengobatan kanker\npayudara',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF222222),
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Grid/Wrap 5 item: Baris pertama 3 item, Baris kedua 2 item (center)
          _buildTreatmentGrid(context),

          const SizedBox(height: 36),

          // Bagian Penjelasan Tujuan Pengobatan
          _buildTujuanPengobatanSection(),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildTreatmentGrid(BuildContext context) {
    final firstRowItems = treatmentList.take(3).toList();
    final secondRowItems = treatmentList.skip(3).take(2).toList();

    return Column(
      children: [
        // Baris 1: Operasi, Terapi obat, Radiologi
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: firstRowItems
              .map((item) => _buildTreatmentItem(context, item))
              .toList(),
        ),
        const SizedBox(height: 24),

        // Baris 2: Kemoterapi, Terapi hormon (center)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildTreatmentItem(context, secondRowItems[0]),
            const SizedBox(width: 32),
            _buildTreatmentItem(context, secondRowItems[1]),
          ],
        ),
      ],
    );
  }

  Widget _buildTreatmentItem(BuildContext context, TreatmentModel item) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TreatmentDetailScreen(treatment: item),
          ),
        );
      },
      borderRadius: BorderRadius.circular(44),
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Container bulat (CircleAvatar) background pink pucat
            Container(
              width: 82,
              height: 82,
              decoration: const BoxDecoration(
                color: Color(0xFFF7BDC8),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: ClipOval(
                  child: Image.asset(
                    item.iconAsset,
                    width: 52,
                    height: 52,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.medical_services_rounded,
                            size: 32, color: Color(0xFFBD4560)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Label
            Text(
              item.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F1F1F),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTujuanPengobatanSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Tujuan Pengobatan :',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF222222),
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Pengobatan kanker payudara secara umum punya dua tujuan utama:',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF333333),
              height: 1.45,
            ),
          ),
          SizedBox(height: 14),
          Text(
            'A. Mengangkat area yang terkena kanker:',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF222222),
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Mengambil/memotong bagian payudara yang terkena kanker, serta kelenjar getah bening di area ketiak jika sudah ikut terkena.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF333333),
              height: 1.45,
            ),
          ),
          SizedBox(height: 14),
          Text(
            'B. Membasmi sel kanker yang menyebar:',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF222222),
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Membunuh sel-sel kanker yang mungkin sudah terlepas dari payudara dan menyebar ke bagian tubuh lain lewat aliran darah atau sistem getah bening.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF333333),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
