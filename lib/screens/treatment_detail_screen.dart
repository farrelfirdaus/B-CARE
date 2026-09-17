import 'package:flutter/material.dart';
import '../data/treatment_data.dart';
import '../widgets/edukasi_app_bar.dart';

/// Halaman Detail Pengobatan Kanker Payudara
class TreatmentDetailScreen extends StatelessWidget {
  final TreatmentModel treatment;

  const TreatmentDetailScreen({
    super.key,
    required this.treatment,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const EdukasiAppBar(title: 'Edukasi'),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        children: [
          // Judul Atas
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

          // Icon Bulat Besar dengan background pink pucat
          Center(
            child: Container(
              width: 160,
              height: 160,
              decoration: const BoxDecoration(
                color: Color(0xFFF7BDC8),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: ClipOval(
                  child: Image.asset(
                    treatment.iconAsset,
                    width: 100,
                    height: 100,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.medical_services_rounded,
                            size: 60, color: Color(0xFFBD4560)),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Nama Treatment (Bold, Center)
          Text(
            treatment.fullTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F1F1F),
            ),
          ),
          const SizedBox(height: 24),

          // Paragraf Deskripsi Lengkap
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Text(
              treatment.description,
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 14.5,
                color: Color(0xFF2E2E2E),
                height: 1.55,
                letterSpacing: 0.1,
              ),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
