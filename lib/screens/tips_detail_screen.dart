import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'tips_screen.dart';

/// Halaman Detail Edukasi Tips Pencegahan Kanker Payudara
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Ilustrasi Tips
            SizedBox(
              height: 200,
              width: double.infinity,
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
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.broken_image,
                        size: 70,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Judul Tips
            Text(
              effectiveTitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF222222),
                height: 1.35,
              ),
            ),
            const SizedBox(height: 16),

            // Deskripsi Penjelasan
            Text(
              effectiveDescription,
              textAlign: TextAlign.justify,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.normal,
                color: const Color(0xFF4A4A4A),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),

            // Subjudul ("Tips sederhana" / "Perhatikan")
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                effectiveSectionTitle,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFD9536B),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Card / List Tips
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7F8),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFF3CBD4), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFD9536B).withValues(alpha: 0.05),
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
                          margin: const EdgeInsets.only(top: 6),
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: Color(0xFFD9536B),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            point,
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.normal,
                              color: const Color(0xFF333333),
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  /// Header pink dengan tombol back dan judul "Detail Edukasi"
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFE5A4A6),
      elevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: false,
      leadingWidth: 64,
      leading: Center(
        child: Padding(
          padding: const EdgeInsets.only(left: 14.0),
          child: InkWell(
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.chevron_left_rounded,
                color: Color(0xFFE5A4A6),
                size: 28,
              ),
            ),
          ),
        ),
      ),
      title: Text(
        'Detail Edukasi',
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.3,
        ),
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
    );
  }
}
