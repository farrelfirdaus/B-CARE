import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/stadium_data.dart';
import '../widgets/skrining_blob_background.dart';
import 'stadium_detail_screen.dart';

/// Halaman Daftar Tingkatan Stadium Kanker Payudara
/// Desain selaras dengan B-CARE (Masuk, Skrining, Jadwal Kemo)
class StadiumScreen extends StatelessWidget {
  const StadiumScreen({super.key});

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
                  'Stadium Kanker',
                  style: GoogleFonts.poppins(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: _primary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tingkatan stadium pada kanker payudara dari tahap awal hingga lanjut.',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _textMuted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 24),

                // 3. Daftar Kartu Stadium (0, I, II, III, IV)
                ...stadiumList.map((stadium) => _buildStadiumCard(context, stadium)),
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

  /// Kartu Item Stadium dengan penanda nomor lingkaran gradien konsisten bernuansa pink
  Widget _buildStadiumCard(BuildContext context, StadiumModel stadium) {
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
                builder: (_) => StadiumDetailScreen(initialIndex: stadium.stageIndex),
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
                // Nomor Tingkat dalam Lingkaran Gradien Tint-ke-Primary
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        _tint,
                        _primarySoft,
                      ],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      stadium.romanNumeral,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Thumbnail Stadium
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 54,
                    height: 54,
                    child: Image.asset(
                      stadium.imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: _tint,
                        child: const Icon(
                          Icons.broken_image,
                          size: 24,
                          color: _primarySoft,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Judul & Subjudul & Ringkasan Deskripsi
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stadium.pillLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: _textTitle,
                        ),
                      ),
                      Text(
                        stadium.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        stadium.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: _textBody,
                          height: 1.35,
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
}
