import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/treatment_data.dart';
import '../widgets/skrining_blob_background.dart';
import 'treatment_detail_screen.dart';

/// Halaman Daftar Macam-Macam Pengobatan Kanker Payudara
/// Desain selaras dengan B-CARE (Masuk, Skrining, Jadwal Kemo)
class TreatmentScreen extends StatelessWidget {
  const TreatmentScreen({super.key});

  // Design tokens
  static const Color _primary = Color(0xFFB5405E);
  static const Color _primarySoft = Color(0xFFF0708F);
  static const Color _border = Color(0xFFF0D9DE);
  static const Color _tint = Color(0xFFFFE3EA);
  static const Color _textTitle = Color(0xFF3A3A3A);
  static const Color _textBody = Color(0xFF4A4A4A);
  static const Color _textMuted = Color(0xFF8A8A8A);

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
                  'Pengobatan Kanker',
                  style: GoogleFonts.poppins(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: _primary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Macam-macam metode pengobatan medis kanker payudara.',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _textMuted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 24),

                // 3. Bagian Penjelasan Tujuan Pengobatan
                _buildTujuanPengobatanSection(),
                const SizedBox(height: 18),

                // 4. Daftar Kartu Pengobatan (Saran Pengobatan)
                ...treatmentList.map((item) => _buildTreatmentCard(context, item)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Tombol back bulat solid #F0708F (40px, chevron putih 26px)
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

  /// Kartu Item Treatment
  Widget _buildTreatmentCard(BuildContext context, TreatmentModel item) {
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
              MaterialPageRoute(
                builder: (_) => TreatmentDetailScreen(treatment: item),
              ),
            );
          },
          borderRadius: BorderRadius.circular(20),
          splashColor: _primary.withValues(alpha: 0.15),
          highlightColor: _primarySoft.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                // Thumbnail Lingkaran / Rounded di Kiri (64x64)
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: _tint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Image.asset(
                        item.iconAsset,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.medical_services_rounded,
                          size: 32,
                          color: _primary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Judul & Deskripsi Singkat
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.fullTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: _textTitle,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.description,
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

  /// Card Bagian Tujuan Pengobatan
  Widget _buildTujuanPengobatanSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border, width: 1),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tujuan Pengobatan',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pengobatan kanker payudara secara umum punya dua tujuan utama:',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: _textBody,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),

          // Poin A
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7F8),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _border, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'A. Mengangkat area yang terkena kanker',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: _textTitle,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Mengambil/memotong bagian payudara yang terkena kanker, serta kelenjar getah bening di area ketiak jika sudah ikut terkena.',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: _textBody,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Poin B
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7F8),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _border, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'B. Membasmi sel kanker yang menyebar',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: _textTitle,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Membunuh sel-sel kanker yang mungkin sudah terlepas dari payudara dan menyebar ke bagian tubuh lain lewat aliran darah atau sistem getah bening.',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: _textBody,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
