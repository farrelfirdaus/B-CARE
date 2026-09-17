import 'package:flutter/material.dart';
import '../data/stadium_data.dart';
import '../widgets/edukasi_app_bar.dart';

/// Halaman Detail Stadium Kanker Payudara dengan navigasi bolak-balik panah ← dan →
class StadiumDetailScreen extends StatefulWidget {
  final int initialIndex;

  const StadiumDetailScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<StadiumDetailScreen> createState() => _StadiumDetailScreenState();
}

class _StadiumDetailScreenState extends State<StadiumDetailScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, stadiumList.length - 1);
  }

  void _goToPrevious() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    }
  }

  void _goToNext() {
    if (_currentIndex < stadiumList.length - 1) {
      setState(() {
        _currentIndex++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final stadium = stadiumList[_currentIndex];
    final bool canGoPrevious = _currentIndex > 0;
    final bool canGoNext = _currentIndex < stadiumList.length - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const EdukasiAppBar(title: 'Edukasi'),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
          // Baris Navigasi: Panah Kiri, Judul Header "Kanker payudara stadium X", Panah Kanan
          Row(
            children: [
              // Tombol Panah Kiri (←)
              SizedBox(
                width: 44,
                child: canGoPrevious
                    ? IconButton(
                        icon: const Icon(Icons.arrow_back,
                            color: Colors.black87, size: 22),
                        onPressed: _goToPrevious,
                        tooltip: 'Stadium Sebelumnya',
                      )
                    : const SizedBox(width: 44),
              ),

              // Judul Header
              Expanded(
                child: Text(
                  stadium.headerTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F1F1F),
                  ),
                ),
              ),

              // Tombol Panah Kanan (→)
              SizedBox(
                width: 44,
                child: canGoNext
                    ? IconButton(
                        icon: const Icon(Icons.arrow_forward,
                            color: Colors.black87, size: 22),
                        onPressed: _goToNext,
                        tooltip: 'Stadium Berikutnya',
                      )
                    : const SizedBox(width: 44),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Foto Stadium (Rounded)
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                width: 160,
                height: 160,
                child: Image.asset(
                  stadium.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 160,
                    height: 160,
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.broken_image,
                        size: 50, color: Colors.grey),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Nama Stadium + Subjudul
          Text(
            '${stadium.nameTitle} ${stadium.subtitle}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F1F1F),
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 24),

          // Deskripsi Lengkap
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Text(
              stadium.description,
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
    ),
    );
  }
}
