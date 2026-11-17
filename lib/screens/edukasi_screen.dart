import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/skrining_blob_background.dart';
import 'artikel_screen.dart';
import 'gejala_screen.dart';
import 'stadium_screen.dart';
import 'tips_screen.dart';
import 'treatment_screen.dart';

/// Halaman Hub Menu Utama Edukasi B-Care
/// Desain selaras dengan Masuk Akun, Skrining, dan Jadwal Kemoterapi B-CARE
class EdukasiScreen extends StatelessWidget {
  const EdukasiScreen({super.key});

  // Design tokens
  static const Color _primary = Color(0xFFB5405E);
  static const Color _primarySoft = Color(0xFFF0708F);
  static const Color _border = Color(0xFFF0D9DE);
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
                // 1. Header Bar: Tombol Back Bulat Solid #F0708F (40px)
                _buildBackButton(context),
                const SizedBox(height: 16),

                // 2. Judul Besar Rata Kiri & Subjudul
                Text(
                  'Edukasi',
                  style: GoogleFonts.poppins(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: _primary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Pelajari hal-hal penting seputar kesehatan payudara.',
                  style: GoogleFonts.poppins(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: _textBody,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 24),

                // 3. Grid 2 Kolom untuk Tips, Gejala, Treatment, dan Stadium
                Row(
                  children: [
                    Expanded(
                      child: _EdukasiGridCard(
                        title: 'Tips',
                        subtitle: 'Kebiasaan sehat sehari-hari',
                        imageAsset: 'assets/images/menu_tips.png',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TipsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _EdukasiGridCard(
                        title: 'Gejala',
                        subtitle: 'Kenali tanda perubahan',
                        imageAsset: 'assets/images/menu_gejala.png',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const GejalaScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _EdukasiGridCard(
                        title: 'Treatment',
                        subtitle: 'Mengenal penanganan',
                        imageAsset: 'assets/images/menu_treatment.png',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TreatmentScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _EdukasiGridCard(
                        title: 'Stadium',
                        subtitle: 'Memahami tingkat stadium',
                        imageAsset: 'assets/images/menu_stadium.png',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const StadiumScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 4. Kartu "Artikel" Lebar Penuh di Bawah Grid
                _buildArtikelCard(context),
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

  /// Kartu "Artikel" lebar penuh di bawah grid
  Widget _buildArtikelCard(BuildContext context) {
    return Container(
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
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ArtikelScreen()),
            );
          },
          borderRadius: BorderRadius.circular(20),
          splashColor: _primary.withValues(alpha: 0.15),
          highlightColor: _primarySoft.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
            child: Row(
              children: [
                // Ilustrasi Artikel di Kiri (tinggi ~96)
                SizedBox(
                  width: 90,
                  height: 90,
                  child: Center(
                    child: Image.asset(
                      'assets/images/menu_artikel.png',
                      height: 90,
                      width: 90,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE3EA),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.article_rounded,
                          color: _primary,
                          size: 38,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Teks "Artikel" & Keterangan
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Artikel',
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: _textTitle,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bacaan ilmiah populer dan informasi terpercaya seputar kesehatan payudara.',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          color: _textMuted,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Ikon Chevron Kanan
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFE3EA),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: _primary,
                      size: 22,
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

/// Widget Card Grid Edukasi dengan efek animasi scale halus saat disentuh
class _EdukasiGridCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String imageAsset;
  final VoidCallback onTap;

  const _EdukasiGridCard({
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.onTap,
  });

  @override
  State<_EdukasiGridCard> createState() => _EdukasiGridCardState();
}

class _EdukasiGridCardState extends State<_EdukasiGridCard> {
  double _scale = 1.0;
  bool _isNavigating = false;

  static const Color _primary = Color(0xFFB5405E);
  static const Color _primarySoft = Color(0xFFF0708F);
  static const Color _border = Color(0xFFF0D9DE);
  static const Color _textTitle = Color(0xFF3A3A3A);
  static const Color _textMuted = Color(0xFF8A8A8A);

  void _onTapDown(TapDownDetails details) {
    if (_isNavigating) return;
    setState(() {
      _scale = 0.97;
    });
  }

  void _onTapUp(TapUpDetails details) {
    if (_isNavigating) return;
    setState(() {
      _scale = 1.0;
    });
    _isNavigating = true;
    Future.delayed(const Duration(milliseconds: 90), () {
      if (mounted) {
        widget.onTap();
        _isNavigating = false;
      }
    });
  }

  void _onTapCancel() {
    if (_isNavigating) return;
    setState(() {
      _scale = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeInOut,
        child: Container(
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
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Ilustrasi Menu (Rasio ~1:1, BoxFit.contain)
              AspectRatio(
                aspectRatio: 1.15,
                child: Center(
                  child: Image.asset(
                    widget.imageAsset,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE3EA),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.menu_book_rounded,
                          size: 38,
                          color: _primarySoft,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Label Judul Menu
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _textTitle,
                ),
              ),
              const SizedBox(height: 2),

              // Keterangan Kecil Satu Baris
              Text(
                widget.subtitle,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  color: _textMuted,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
