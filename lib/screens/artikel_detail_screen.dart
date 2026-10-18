import 'dart:io';
import 'package:flutter/material.dart';
import '../models/artikel_model.dart';
import '../widgets/edukasi_app_bar.dart';

/// Halaman Detail Artikel Lengkap B-Care
class ArtikelDetailScreen extends StatelessWidget {
  final ArtikelModel artikel;

  const ArtikelDetailScreen({
    super.key,
    required this.artikel,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const EdukasiAppBar(title: 'Artikel'),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: ArtikelBodyContent(artikel: artikel),
      ),
    );
  }
}

/// Widget reusable yang menyajikan tampilan isi detail/pratinjau artikel lengkap
class ArtikelBodyContent extends StatelessWidget {
  final ArtikelModel artikel;

  const ArtikelBodyContent({
    super.key,
    required this.artikel,
  });

  static const Color _primaryPink = Color(0xFFE5A4A6);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textGrey = Color(0xFF757575);

  bool _isHeader(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;
    // Judul subbagian biasanya tidak diakhiri titik dan panjangnya relatif singkat
    if (!trimmed.endsWith('.') && trimmed.length < 65) {
      return true;
    }
    if (RegExp(r'^\d+\.\s+').hasMatch(trimmed) && trimmed.length < 65) {
      return true;
    }
    return false;
  }

  Widget _buildContent() {
    final blocks = artikel.isiKonten.split('\n\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: blocks.map((block) {
        final lines = block.split('\n');
        if (lines.length > 1 && _isHeader(lines[0])) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lines[0],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  lines.sublist(1).join('\n'),
                  textAlign: TextAlign.justify,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF444444),
                    height: 1.6,
                  ),
                ),
              ],
            ),
          );
        } else if (_isHeader(block)) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0, top: 4.0),
            child: Text(
              block,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _textDark,
                height: 1.4,
              ),
            ),
          );
        } else {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Text(
              block,
              textAlign: TextAlign.justify,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF444444),
                height: 1.6,
              ),
            ),
          );
        }
      }).toList(),
    );
  }

  Widget _buildImage() {
    if (artikel.gambarDariFile) {
      return Image.file(
        File(artikel.gambar),
        width: double.infinity,
        height: 200,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          height: 200,
          width: double.infinity,
          color: const Color(0xFFFBE4E8),
          child: const Icon(
            Icons.article_rounded,
            size: 56,
            color: _primaryPink,
          ),
        ),
      );
    }

    return Image.asset(
      artikel.gambar,
      width: double.infinity,
      height: 200,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        final fallback = artikel.gambar.replaceAll('.png', '.jpeg');
        return Image.asset(
          fallback,
          width: double.infinity,
          height: 200,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            height: 200,
            width: double.infinity,
            color: const Color(0xFFFBE4E8),
            child: const Icon(
              Icons.article_rounded,
              size: 56,
              color: _primaryPink,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 1. Kategori (Kecil, Abu-abu)
        Text(
          artikel.kategori,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: _textGrey,
            letterSpacing: 0.2,
          ),
        ),

        const SizedBox(height: 8),

        // 2. Judul Artikel (Besar, Bold, Center)
        Text(
          artikel.judul,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: _textDark,
            height: 1.35,
          ),
        ),

        const SizedBox(height: 12),

        // 3. Row Tanggal & Waktu Baca (Icon Kalender + Tanggal, Icon Jam + Waktu)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 14,
              color: _textGrey,
            ),
            const SizedBox(width: 5),
            Text(
              artikel.tanggal,
              style: const TextStyle(
                fontSize: 12,
                color: _textGrey,
              ),
            ),
            const SizedBox(width: 16),
            const Icon(
              Icons.access_time_rounded,
              size: 14,
              color: _textGrey,
            ),
            const SizedBox(width: 5),
            Text(
              artikel.waktuBaca,
              style: const TextStyle(
                fontSize: 12,
                color: _textGrey,
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        // 4. Gambar Artikel Full Width Rounded
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: _buildImage(),
        ),

        const SizedBox(height: 22),

        // 5. Isi Konten Artikel
        _buildContent(),

        const SizedBox(height: 8),

        // Divider Pemisah Tipis
        const Divider(
          color: Color(0xFFEEEEEE),
          thickness: 1,
          height: 24,
        ),

        // 6. Penulis & Ditinjau Oleh (Italic, Abu-abu)
        Align(
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Penulis: ${artikel.penulis}',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontStyle: FontStyle.italic,
                  color: _textGrey,
                  height: 1.4,
                ),
              ),
              if (artikel.ditinjauOleh != null &&
                  artikel.ditinjauOleh!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Ditinjau secara medis oleh: ${artikel.ditinjauOleh}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontStyle: FontStyle.italic,
                    color: _textGrey,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 28),
      ],
    );
  }
}
