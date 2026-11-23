import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/dialog_lengkapi_identitas.dart';
import '../widgets/skrining_blob_background.dart';
import 'skrining_screen.dart';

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
/// Desain selaras dengan B-CARE (Masuk, Skrining, Jadwal Kemo)
class GejalaScreen extends StatelessWidget {
  const GejalaScreen({super.key});

  // Design tokens
  static const Color _primary = Color(0xFFB5405E);
  static const Color _primarySoft = Color(0xFFF0708F);
  static const Color _border = Color(0xFFF0D9DE);
  static const Color _tint = Color(0xFFFFE3EA);
  static const Color _textTitle = Color(0xFF3A3A3A);
  static const Color _textBody = Color(0xFF4A4A4A);
  static const Color _textMuted = Color(0xFF8A8A8A);
  static const Color _disclaimerBg = Color(0xFFFFF1F4);

  static const List<GejalaItem> _gejalaList = [
    GejalaItem(
      imageAsset: 'assets/images/gejala_benjolan.png',
      description: 'Terdapat benjolan di area payudara sekitar ketiak.',
    ),
    GejalaItem(
      imageAsset: 'assets/images/gejala_perubahan_kulit.png',
      description:
          'Perubahan warna kulit pada area payudara (bentuk lesung, kerutan atau kerak).',
    ),
    GejalaItem(
      imageAsset: 'assets/images/gejala_keluar_cairan.png',
      description:
          'Keluar darah atau cairan tidak normal dari puting payudara.',
    ),
    GejalaItem(
      imageAsset: 'assets/images/gejala_perubahan_ukuran.png',
      description:
          'Terjadi perubahan ukuran atau bentuk yang signifikan pada payudara.',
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
                  'Gejala Kanker',
                  style: GoogleFonts.poppins(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: _primary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Kenali tanda-tanda dan perubahan pada payudara sejak dini.',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _textMuted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 24),

                // 3. Daftar Kartu Gejala
                ..._gejalaList.asMap().entries.map((entry) {
                  final index = entry.key;
                  final gejala = entry.value;
                  return _buildGejalaCard(gejala, index + 1);
                }),
                const SizedBox(height: 10),

                // 4. Kotak Disclaimer
                _buildDisclaimerBox(),
                const SizedBox(height: 20),

                // 5. Tombol Pill "Mulai Skrining Sekarang"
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

  /// Card Gejala: Card putih radius 20, border #F0D9DE, shadow rose lembut
  Widget _buildGejalaCard(GejalaItem gejala, int number) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar Gejala dalam radius 16 dengan badge urutan di pojok
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 10,
                    child: Image.asset(
                      gejala.imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: _tint,
                        child: const Center(
                          child: Icon(
                            Icons.broken_image,
                            size: 44,
                            color: _primarySoft,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Badge Tanda X di pojok kiri atas
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        'Gejala $number',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: _primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Deskripsi Gejala Rata Kiri
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: Text(
                gejala.description,
                textAlign: TextAlign.start,
                style: GoogleFonts.poppins(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: _textTitle,
                  height: 1.45,
                ),
              ),
            ),
          ],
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
