import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/skrining_blob_background.dart';
import 'video_sadari_screen.dart';

/// Halaman Beranda SADARI (Pemeriksaan Payudara Sendiri)
/// Didesain selaras dengan gaya layar "Masuk Akun", "Skrining", dan "Jadwal Kemoterapi" B-CARE.
class SadariScreen extends StatelessWidget {
  const SadariScreen({super.key});

  // Design tokens warna selaras dengan B-CARE
  static const Color _primary = Color(0xFFB5405E);
  static const Color _primarySoft = Color(0xFFF0708F);
  static const Color _textBody = Color(0xFF4A4A4A);
  static const Color _textMuted = Color(0xFF8A8A8A);
  static const Color _border = Color(0xFFF0D9DE);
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
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header Baris Atas: Tombol Back di kiri, Ilustrasi Pita di kanan
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tombol back bulat solid #F0708F (40px, chevron putih 26px)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: _buildBackButton(context),
                    ),

                    // Ilustrasi pita B-CARE di kanan atas sejajar tombol back
                    Image.asset(
                      'assets/images/sadari.png',
                      height: 125,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox(height: 125, width: 125),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // 2. Judul Besar Rata Kiri
                Text(
                  'Sayangi Dirimu dengan SADARI !',
                  textAlign: TextAlign.start,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: _primary,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 8),

                // 3. Subjudul Rata Kiri
                Text(
                  'Pelajari cara melakukan pemeriksaan payudara sendiri dengan benar lewat video panduan',
                  textAlign: TextAlign.start,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _textMuted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),

                // 4. Daftar Kartu Video (jarak antar kartu 16)
                _VideoCard(
                  videoId: 'E1_9W6h5CkM',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const VideoSadariScreen(
                          videoId: 'E1_9W6h5CkM',
                          title: 'Video Panduan SADARI',
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _VideoCard(
                  videoId: 'QVXzCcF6uCs',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const VideoSadariScreen(
                          videoId: 'QVXzCcF6uCs',
                          title: 'Video Panduan SADARI',
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // 5. Kartu Info Penting di Bawah Daftar Video
                _buildInfoCard(),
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

  /// Kartu Info berlatar #FFF1F4, border #F0D9DE, radius 20
  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _disclaimerBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _border,
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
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
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Lakukan SADARI setiap bulan, sekitar 7-10 hari setelah hari pertama menstruasi. Jika menemukan benjolan atau perubahan pada payudara, segera konsultasikan ke dokter.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: _textBody,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget Kartu Video dengan frame putih radius 20, border #F0D9DE 1px, shadow rose lembut,
/// dan thumbnail 16:9 YouTube dengan tombol play putih 56px di tengah.
class _VideoCard extends StatelessWidget {
  final String videoId;
  final VoidCallback onTap;

  const _VideoCard({
    required this.videoId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFFB5405E);
    const primarySoft = Color(0xFFF0708F);
    const border = Color(0xFFF0D9DE);
    const tint = Color(0xFFFFE3EA);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 1),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          splashColor: primary.withValues(alpha: 0.15),
          highlightColor: primarySoft.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Gambar Thumbnail YouTube dengan placeholder & error handling aman
                    Image.network(
                      'https://img.youtube.com/vi/$videoId/hqdefault.jpg',
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: tint,
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(primary),
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: tint,
                          child: const Center(
                            child: Icon(
                              Icons.play_circle_outline_rounded,
                              color: Color(0xFFE9A3AE),
                              size: 44,
                            ),
                          ),
                        );
                      },
                    ),

                    // Gradien gelap tipis di bawah thumbnail
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.35),
                            ],
                            stops: const [0.6, 1.0],
                          ),
                        ),
                      ),
                    ),

                    // Tombol play bulat putih 56px (ikon segitiga #B5405E) di tengah
                    Center(
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: primary.withValues(alpha: 0.25),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.play_arrow_rounded,
                            color: primary,
                            size: 34,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
