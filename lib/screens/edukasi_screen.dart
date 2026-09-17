import 'package:flutter/material.dart';
import '../widgets/edukasi_app_bar.dart';
import 'artikel_screen.dart';
import 'gejala_screen.dart';
import 'stadium_screen.dart';
import 'tips_screen.dart';
import 'treatment_screen.dart';

/// Halaman Menu Utama Edukasi B-Care
class EdukasiScreen extends StatelessWidget {
  const EdukasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const EdukasiAppBar(title: 'Edukasi'),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          children: [
            const SizedBox(height: 12),

            // Baris 1: Tips & Gejala
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                EdukasiScaleMenuItem(
                  title: 'Tips',
                  imageAsset: 'assets/images/menu_tips.png',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TipsScreen()),
                    );
                  },
                ),
                EdukasiScaleMenuItem(
                  title: 'Gejala',
                  imageAsset: 'assets/images/menu_gejala.png',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const GejalaScreen()),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Baris 2: Treatment & Stadium
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                EdukasiScaleMenuItem(
                  title: 'Treatment',
                  imageAsset: 'assets/images/menu_treatment.png',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const TreatmentScreen()),
                    );
                  },
                ),
                EdukasiScaleMenuItem(
                  title: 'Stadium',
                  imageAsset: 'assets/images/menu_stadium.png',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const StadiumScreen()),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Baris 3: Artikel (Center)
            Center(
              child: EdukasiScaleMenuItem(
                title: 'Artikel',
                imageAsset: 'assets/images/menu_artikel.png',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ArtikelScreen()),
                  );
                },
              ),
            ),

            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }
}

/// Widget item menu edukasi dengan efek AnimatedScale saat ditekan
class EdukasiScaleMenuItem extends StatefulWidget {
  final String title;
  final String imageAsset;
  final VoidCallback onTap;

  const EdukasiScaleMenuItem({
    super.key,
    required this.title,
    required this.imageAsset,
    required this.onTap,
  });

  @override
  State<EdukasiScaleMenuItem> createState() => _EdukasiScaleMenuItemState();
}

class _EdukasiScaleMenuItemState extends State<EdukasiScaleMenuItem> {
  double _scale = 1.0;
  bool _isNavigating = false;

  void _onTapDown(TapDownDetails details) {
    if (_isNavigating) return;
    setState(() {
      _scale = 0.95;
    });
  }

  void _onTapUp(TapUpDetails details) {
    if (_isNavigating) return;
    setState(() {
      _scale = 1.0;
    });
    _isNavigating = true;
    // Beri jeda animasi kembali ke scale 1.0 sebelum melakukan navigasi
    Future.delayed(const Duration(milliseconds: 100), () {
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
    // Perbesar ukuran ilustrasi agar memenuhi sekitar 85-90% lebar kolom grid
    final double screenWidth = MediaQuery.of(context).size.width;
    // Estimasi lebar 1 kolom pada grid 2-kolom (padding horizontal 24 di kiri dan kanan, spacing ~16)
    final double columnWidth = (screenWidth - 48 - 16) / 2;
    // 88% dari lebar kolom grid, proporsional, center dan tidak terpotong (fit: BoxFit.contain)
    final double imageSize = (columnWidth * 0.88).clamp(150.0, 175.0);

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeInOut,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ilustrasi Gambar Menu
            SizedBox(
              width: imageSize,
              height: imageSize,
              child: Center(
                child: Image.asset(
                  widget.imageAsset,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: imageSize,
                    height: imageSize,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBE4E8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(Icons.menu_book_rounded,
                        size: imageSize * 0.35, color: const Color(0xFFBD4560)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Judul Menu
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F1F1F),
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
