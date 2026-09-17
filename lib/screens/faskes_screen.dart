import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/faskes_data.dart';
import '../models/faskes_model.dart';
import '../widgets/edukasi_app_bar.dart';

/// Halaman Info Lokasi Fasilitas Kesehatan (Faskes) B-Care
class FaskesScreen extends StatelessWidget {
  const FaskesScreen({super.key});

  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _darkPink = Color(0xFFC73E58);
  static const Color _textGrey = Color(0xFF757575);

  Future<void> _hubungiFaskes(BuildContext context, String phoneNumber) async {
    final cleanedNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: cleanedNumber,
    );

    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Tidak dapat membuka panggilan ke $phoneNumber'),
              backgroundColor: _primaryPink,
            ),
          );
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghubungi $phoneNumber'),
            backgroundColor: _primaryPink,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const EdukasiAppBar(title: 'Info Lokasi Faskes'),
      body: ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        itemCount: faskesList.length,
        itemBuilder: (context, index) {
          final faskes = faskesList[index];
          return _buildFaskesCard(context, faskes);
        },
      ),
    );
  }

  Widget _buildFaskesCard(BuildContext context, FaskesModel faskes) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFF3CBD4),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Header Card dengan Gradient Pink Horizontal
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFFE58C9E),
                  _darkPink,
                ],
              ),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(19),
              ),
            ),
            child: Text(
              faskes.nama,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.2,
              ),
            ),
          ),

          // 2. Isi Card (Badge, Alamat, Telepon, Tombol Hubungi)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row 3 Badge Sejajar (Rating, Tipe Layanan, Jarak)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Badge a: Rating + Icon Bintang
                    _buildBadge(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFFFD233),
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            faskes.rating.toString().replaceAll('.', ','),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Badge b: Tipe Layanan
                    _buildBadge(
                      child: Text(
                        faskes.tipeLayanan,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    // Badge c: Jarak + Icon Lokasi
                    _buildBadge(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            faskes.jarak,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Info Alamat
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1.0),
                      child: Icon(
                        Icons.home_outlined,
                        size: 18,
                        color: _darkPink,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Alamat',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: _darkPink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            faskes.alamat,
                            style: const TextStyle(
                              fontSize: 13,
                              color: _textGrey,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Info Telepon
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1.0),
                      child: Icon(
                        Icons.phone_outlined,
                        size: 18,
                        color: _darkPink,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Telepon',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: _darkPink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            faskes.telepon,
                            style: const TextStyle(
                              fontSize: 13,
                              color: _textGrey,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // Tombol Full Width "Hubungi"
                Container(
                  width: double.infinity,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xFFE58C9E),
                        _darkPink,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: _darkPink.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => _hubungiFaskes(context, faskes.telepon),
                      child: const Center(
                        child: Text(
                          'Hubungi',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _primaryPink,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}
