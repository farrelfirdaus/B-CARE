import 'package:flutter/material.dart';
import '../data/stadium_data.dart';
import '../widgets/edukasi_app_bar.dart';
import 'stadium_detail_screen.dart';

/// Halaman Tingkatan Stadium Kanker Payudara
class StadiumScreen extends StatelessWidget {
  const StadiumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const EdukasiAppBar(title: 'Edukasi'),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        children: [
          // Sub-header
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'Tingkatan stadium pada kanker\npayudara',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF222222),
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Grid Stadium 0, I, II, III (2 baris x 2 kolom)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStadiumItem(context, stadiumList[0]),
              _buildStadiumItem(context, stadiumList[1]),
            ],
          ),
          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStadiumItem(context, stadiumList[2]),
              _buildStadiumItem(context, stadiumList[3]),
            ],
          ),
          const SizedBox(height: 24),

          // Stadium IV di bawah sendiri (center)
          Center(
            child: _buildStadiumItem(context, stadiumList[4]),
          ),

          const SizedBox(height: 36),
        ],
      ),
    );
  }

  Widget _buildStadiumItem(BuildContext context, StadiumModel stadium) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => StadiumDetailScreen(initialIndex: stadium.stageIndex),
          ),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Foto rounded
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                width: 120,
                height: 135,
                child: Image.asset(
                  stadium.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 120,
                    height: 135,
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.broken_image,
                        size: 40, color: Colors.grey),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Label pill outline pink
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFF39FA9),
                  width: 1.5,
                ),
              ),
              child: Text(
                stadium.pillLabel,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
