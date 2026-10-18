import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/artikel_model.dart';
import '../services/artikel_service.dart';
import '../widgets/edukasi_app_bar.dart';
import 'artikel_detail_screen.dart';

/// Halaman Daftar Artikel Edukasi B-Care
class ArtikelScreen extends StatelessWidget {
  const ArtikelScreen({super.key});

  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textGrey = Color(0xFF757575);

  @override
  Widget build(BuildContext context) {
    final artikelService = Provider.of<ArtikelService>(context);
    final list = artikelService.artikelDipublikasikan;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const EdukasiAppBar(title: 'Artikel'),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // 1. Gambar Header Besar (Rounded, Full Width)
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              width: double.infinity,
              height: 140,
              child: Image.asset(
                'assets/images/artikel_header.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: const Color(0xFFFBE4E8),
                  child: const Icon(
                    Icons.article_rounded,
                    size: 48,
                    color: _primaryPink,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          // 2. Daftar Card Artikel Dipublikasikan dari ArtikelService
          ...list.map((artikel) => _buildArticleCard(context, artikel)),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildArticleCard(BuildContext context, ArtikelModel artikel) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE5E5E5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ArtikelDetailScreen(artikel: artikel),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thumbnail Gambar Kiri (Rounded, ClipRRect)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 96,
                    height: 96,
                    child: artikel.gambarDariFile
                        ? Image.file(
                            File(artikel.gambar),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              color: const Color(0xFFFBE4E8),
                              child: const Icon(
                                Icons.broken_image,
                                size: 32,
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : Image.asset(
                            artikel.gambar,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              final fallback =
                                  artikel.gambar.replaceAll('.png', '.jpeg');
                              return Image.asset(
                                fallback,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                  color: const Color(0xFFFBE4E8),
                                  child: const Icon(
                                    Icons.broken_image,
                                    size: 32,
                                    color: Colors.grey,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ),

                const SizedBox(width: 12),

                // Konten Teks Kanan
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Label Kecil Kategori
                      Text(
                        artikel.kategori,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _primaryPink,
                        ),
                      ),

                      const SizedBox(height: 4),

                      // Judul Artikel (Bold, Maks 2 Baris Ellipsis)
                      Text(
                        artikel.judul,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                          height: 1.25,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Row Tanggal & Waktu Baca
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 12,
                            color: _textGrey,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              artikel.tanggal,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: _textGrey,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.access_time_rounded,
                            size: 12,
                            color: _textGrey,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              artikel.waktuBaca,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: _textGrey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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
