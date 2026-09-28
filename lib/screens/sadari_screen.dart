import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../widgets/edukasi_app_bar.dart';
import 'video_sadari_screen.dart';

/// Halaman Beranda SADARI (Pemeriksaan Payudara Sendiri)
/// Menggunakan EdukasiAppBar yang konsisten dengan menu Faskes dan seluruh modul lainnya di B-CARE.
class SadariScreen extends StatelessWidget {
  const SadariScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // Header konsisten dengan menu Faskes (EdukasiAppBar: rounded bottom 28dp, chevron putih, title bold 22)
      appBar: const EdukasiAppBar(title: 'SADARI'),
      // Isi halaman scrollable langsung di bawah header dengan background putih
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1. Ilustrasi assets/images/sadari.png (tinggi ~150, center, margin atas ~16)
            const SizedBox(height: 16),
            Center(
              child: Image.asset(
                'assets/images/sadari.png',
                height: 150,
                fit: BoxFit.contain,
              ),
            ),

            // 2. Headline: "Sayangi Dirimu dengan SADARI !" (bold, maroon gelap, ~17, margin atas ~16, bawah ~12)
            const SizedBox(height: 16),
            Text(
              'Sayangi Dirimu dengan SADARI !',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryMaroonDark,
              ),
            ),
            const SizedBox(height: 12),

            // 3. Deskripsi (~12, center, maksimal 2 baris, padding h ~24, margin bawah ~20)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                'Pelajari cara melakukan pemeriksaan payudara sendiri dengan benar lewat video panduan berikut',
                textAlign: TextAlign.center,
                maxLines: 2,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFF6E6E6E),
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 4. DUA Kartu Video tersusun vertikal (jarak antar kartu ~16)
            _VideoCard(
              videoId: 'E1_9W6h5CkM',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const VideoSadariScreen(videoId: 'E1_9W6h5CkM'),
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
                    builder: (_) => const VideoSadariScreen(videoId: 'QVXzCcF6uCs'),
                  ),
                );
              },
            ),

            // 5. Padding bawah ~24
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

/// Widget Kartu Video dengan frame pink tebal dan thumbnail 16:9 YouTube
class _VideoCard extends StatelessWidget {
  final String videoId;
  final VoidCallback onTap;

  const _VideoCard({
    required this.videoId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.accentPink,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Gambar Thumbnail YouTube
                  Image.network(
                    'https://img.youtube.com/vi/$videoId/hqdefault.jpg',
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: const Color(0xFFEEEEEE),
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primaryMaroonDark,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFFE0E0E0),
                        child: const Center(
                          child: Icon(
                            Icons.broken_image,
                            color: Color(0xFF9E9E9E),
                            size: 32,
                          ),
                        ),
                      );
                    },
                  ),

                  // Overlay tombol play di tengah: lingkaran hitam transparan (alpha ~0.55, diameter ~40)
                  Center(
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
