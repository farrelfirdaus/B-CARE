import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/dialog_lengkapi_identitas.dart';
import '../widgets/skrining_blob_background.dart';
import 'skrining_screen.dart';
import 'tips_screen.dart';

/// Halaman Detail Edukasi Tips Pencegahan Kanker Payudara
/// Desain selaras dengan B-CARE (Masuk, Skrining, Jadwal Kemo)
class TipsDetailScreen extends StatelessWidget {
  final TipItem? tip;
  final String? title;
  final String? imageAsset;
  final String? description;
  final String? sectionTitle;
  final List<String>? points;

  const TipsDetailScreen({
    super.key,
    this.tip,
    this.title,
    this.imageAsset,
    this.description,
    this.sectionTitle,
    this.points,
  });

  String get effectiveTitle =>
      title ?? tip?.detailTitle ?? tip?.title.replaceAll('\n', ' ') ?? '';
  String get effectiveImageAsset => imageAsset ?? tip?.imageAsset ?? '';
  String get effectiveDescription => description ?? tip?.description ?? '';
  String get effectiveSectionTitle =>
      sectionTitle ?? tip?.sectionTitle ?? 'Tips sederhana';
  List<String> get effectivePoints => points ?? tip?.points ?? const [];

  // Design tokens
  static const Color _primary = Color(0xFFB5405E);
  static const Color _primarySoft = Color(0xFFF0708F);
  static const Color _border = Color(0xFFF0D9DE);
  static const Color _tint = Color(0xFFFFE3EA);
  static const Color _textTitle = Color(0xFF3A3A3A);
  static const Color _textBody = Color(0xFF4A4A4A);
  static const Color _disclaimerBg = Color(0xFFFFF1F4);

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
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Tombol Back Bulat Solid #F0708F (40px)
                _buildBackButton(context),
                const SizedBox(height: 16),

                // 2. Badge Kategori Pill Tint
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: _tint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Tips Pencegahan',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _primary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // 3. Judul Besar Rata Kiri
                Text(
                  effectiveTitle,
                  textAlign: TextAlign.start,
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _textTitle,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 18),

                // 4. Ilustrasi Utama di Card Radius 20 dengan Shadow Rose Lembut
                Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _border, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: _primary.withValues(alpha: 0.12),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(19),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Center(
                        child: Image.asset(
                          effectiveImageAsset,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            final fallback = effectiveImageAsset.endsWith('.png')
                                ? effectiveImageAsset.replaceAll('.png', '.jpeg')
                                : effectiveImageAsset.replaceAll('.jpeg', '.png');
                            return Image.asset(
                              fallback,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                Icons.broken_image,
                                size: 60,
                                color: Colors.grey,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 5. Paragraf Deskripsi Penjelasan Rata Kiri
                Text(
                  effectiveDescription,
                  textAlign: TextAlign.start,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.normal,
                    color: _textBody,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 24),

                // 6. Subjudul Bagian Poin
                Text(
                  effectiveSectionTitle,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _primary,
                  ),
                ),
                const SizedBox(height: 12),

                // 7. Card List Poin Tips
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7F8),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _border, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: _primary.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: effectivePoints.map((point) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 7),
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: _primarySoft,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                point,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.normal,
                                  color: _textBody,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),

                // 8. Kotak Disclaimer
                _buildDisclaimerBox(),
                const SizedBox(height: 20),

                // 9. Tombol Pill "Mulai Skrining Sekarang"
                _buildCtaButton(context),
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

  /// Kotak Disclaimer #FFF1F4
  Widget _buildDisclaimerBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _disclaimerBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _primary.withValues(alpha: 0.12),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Center(
              child: Icon(
                Icons.info_outline_rounded,
                color: _primary,
                size: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Informasi ini bersifat edukatif dan tidak menggantikan pemeriksaan atau saran dokter.',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: _textBody,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Tombol Pill CTA Skrining
  Widget _buildCtaButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: () async {
          final canProceed = await checkIdentitasLengkap(context);
          if (canProceed && context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SkriningScreen(showBackButton: true),
              ),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          elevation: 3,
          shadowColor: _primary.withValues(alpha: 0.35),
          shape: const StadiumBorder(),
        ),
        child: Text(
          'Mulai Skrining Sekarang',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}
