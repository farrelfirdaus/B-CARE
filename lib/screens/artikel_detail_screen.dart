import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../data/dummy_articles.dart';
import '../models/article.dart';
import '../models/artikel_model.dart';
import '../widgets/artikel_common.dart';
import '../widgets/dialog_lengkapi_identitas.dart';
import 'skrining_screen.dart';

/// Layar Detail Artikel Kesehatan B-CARE (Desain baru selaras dengan Skrining)
class ArtikelDetailScreen extends StatelessWidget {
  final Article? article;
  final ArtikelModel? artikel;
  final String? heroTag;
  final Widget? bottomNavigationBar;

  const ArtikelDetailScreen({
    super.key,
    this.article,
    this.artikel,
    this.heroTag,
    this.bottomNavigationBar,
  }) : assert(
          article != null || artikel != null,
          'Harus menyertakan article atau artikel',
        );

  /// Resolusi data artikel baik dari model baru (Article) maupun model lama (ArtikelModel)
  Article get _resolvedArticle {
    if (article != null) return article!;
    return _convertFromModel(artikel!);
  }

  static Article _convertFromModel(ArtikelModel m) {
    // Memecah teks isi menjadi heading dan paragraf
    final blocks = m.isiKonten.split('\n\n');
    final List<ArticleSection> sections = [];
    String? currentHeading;
    List<String> currentParagraphs = [];

    for (final block in blocks) {
      final lines = block.split('\n');
      if (lines.length > 1 &&
          !lines[0].trim().endsWith('.') &&
          lines[0].trim().length < 65) {
        if (currentParagraphs.isNotEmpty || currentHeading != null) {
          sections.add(
            ArticleSection(
              heading: currentHeading,
              paragraphs: List<String>.from(currentParagraphs),
            ),
          );
          currentParagraphs.clear();
        }
        currentHeading = lines[0].trim();
        currentParagraphs
            .addAll(lines.sublist(1).where((l) => l.trim().isNotEmpty));
      } else {
        if (block.trim().isNotEmpty) {
          currentParagraphs.add(block.trim());
        }
      }
    }

    if (currentParagraphs.isNotEmpty || currentHeading != null) {
      sections.add(
        ArticleSection(
          heading: currentHeading,
          paragraphs: List<String>.from(currentParagraphs),
        ),
      );
    }

    DateTime published = DateTime(2026, 8, 14, 8, 2);
    try {
      published = DateFormat('dd MMMM yyyy', 'id_ID').parse(m.tanggal);
    } catch (_) {}

    return Article(
      id: m.id,
      title: m.judul,
      category: m.kategori.replaceAll('Artikel ', '').trim(),
      imageUrl: m.gambar,
      publishedAt: published,
      readMinutes: 4,
      summary: m.isiKonten.length > 120
          ? '${m.isiKonten.substring(0, 120)}...'
          : m.isiKonten,
      sections: sections.isNotEmpty
          ? sections
          : [
              ArticleSection(heading: null, paragraphs: [m.isiKonten]),
            ],
    );
  }

  /// Mengambil 3 artikel terkait (prioritas kategori sama, disusul artikel lainnya)
  List<Article> _getRelatedArticles(Article current) {
    final others = dummyArticles.where((a) => a.id != current.id).toList();

    final sameCategory =
        others.where((a) => a.category == current.category).toList();
    final differentCategory =
        others.where((a) => a.category != current.category).toList();

    final combined = [...sameCategory, ...differentCategory];
    return combined.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    final articleData = _resolvedArticle;
    final effectiveHeroTag = heroTag ?? 'hero_detail_${articleData.id}';
    final related = _getRelatedArticles(articleData);

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: bottomNavigationBar ??
          const ArtikelBottomNavigationBar(activeIndex: 0),
      body: Stack(
        children: [
          // Latar dekoratif: lingkaran gradien pink lembut di pojok kiri atas
          const ArtikelTopBlobDecoration(),

          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 14),

                  // 1. Tombol back bulat 40px di kiri atas
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ArtikelBackButton(
                      onPressed: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 18),

                  // 2. Badge Kategori (pill pink muda)
                  ArtikelCategoryBadge(category: articleData.category),

                  const SizedBox(height: 12),

                  // Judul besar rata kiri (Poppins Bold ~24)
                  Text(
                    articleData.title,
                    textAlign: TextAlign.left,
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: ArtikelColors.textTitle,
                      height: 1.25,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Baris meta: tanggal panjang ("14 Agustus 2026"), jam, dan estimasi waktu baca
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ArtikelMetaItem(
                        icon: Icons.calendar_today_rounded,
                        text: ArtikelDateFormatter.formatLongDate(
                          articleData.publishedAt,
                        ),
                      ),
                      ArtikelMetaItem(
                        icon: Icons.access_time_rounded,
                        text: ArtikelDateFormatter.formatTime(
                          articleData.publishedAt,
                        ),
                      ),
                      ArtikelMetaItem(
                        icon: Icons.timer_outlined,
                        text: ArtikelDateFormatter.formatReadMinutes(
                          articleData.readMinutes,
                        ),
                        color: ArtikelColors.primary,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 3. Gambar utama 16:9 radius 20 dengan shadow lembut (Hero)
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: ArtikelColors.softRoseShadow,
                    ),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Hero(
                        tag: effectiveHeroTag,
                        child: ArtikelImageWidget(
                          imageUrl: articleData.imageUrl,
                          fit: BoxFit.cover,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 4. Isi artikel RATA KIRI, ukuran 15, line-height 1.7
                  ...articleData.sections.map((section) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (section.heading != null &&
                              section.heading!.trim().isNotEmpty) ...[
                            Text(
                              section.heading!,
                              textAlign: TextAlign.left,
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: ArtikelColors.primary,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                          ...section.paragraphs.map(
                            (paragraph) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(
                                paragraph,
                                textAlign: TextAlign.left,
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  color: ArtikelColors.textBody,
                                  height: 1.7,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 8),

                  // 5. Kotak disclaimer pink muda
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: ArtikelColors.disclaimerBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: ArtikelColors.border,
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: ArtikelColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Informasi ini bersifat edukatif dan tidak menggantikan pemeriksaan atau saran dokter.',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: ArtikelColors.textBody,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 6. Tombol pill "Mulai Skrining Sekarang"
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: ArtikelColors.softRoseShadow,
                      ),
                      child: ElevatedButton(
                        onPressed: () async {
                          final canProceed =
                              await checkIdentitasLengkap(context);
                          if (canProceed && context.mounted) {
                            // Menuju layar Skrining sungguhan proyek ini
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const SkriningScreen(showBackButton: true),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ArtikelColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: Text(
                          'Mulai Skrining Sekarang',
                          style: GoogleFonts.poppins(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 36),

                  // 7. Bagian "Artikel Lainnya" (3 artikel terkait)
                  if (related.isNotEmpty) ...[
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 20,
                          decoration: BoxDecoration(
                            color: ArtikelColors.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Artikel Lainnya',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: ArtikelColors.textTitle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...related.map((item) {
                      final relHeroTag = 'hero_related_${item.id}';
                      return ArtikelCardWidget(
                        article: item,
                        heroTag: relHeroTag,
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ArtikelDetailScreen(
                                article: item,
                                heroTag: relHeroTag,
                                bottomNavigationBar: bottomNavigationBar,
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ],

                  const SizedBox(height: 36),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget kompatibilitas untuk layar admin/petugas (`ArtikelPratinjauScreen`)
class ArtikelBodyContent extends StatelessWidget {
  final ArtikelModel artikel;

  const ArtikelBodyContent({
    super.key,
    required this.artikel,
  });

  List<ArticleSection> _parseSections(String content) {
    final blocks = content.split('\n\n');
    final List<ArticleSection> sections = [];
    String? currentHeading;
    List<String> currentParagraphs = [];

    for (final block in blocks) {
      final lines = block.split('\n');
      if (lines.length > 1 &&
          !lines[0].trim().endsWith('.') &&
          lines[0].trim().length < 65) {
        if (currentParagraphs.isNotEmpty || currentHeading != null) {
          sections.add(
            ArticleSection(
              heading: currentHeading,
              paragraphs: List<String>.from(currentParagraphs),
            ),
          );
          currentParagraphs.clear();
        }
        currentHeading = lines[0].trim();
        currentParagraphs
            .addAll(lines.sublist(1).where((l) => l.trim().isNotEmpty));
      } else {
        if (block.trim().isNotEmpty) {
          currentParagraphs.add(block.trim());
        }
      }
    }

    if (currentParagraphs.isNotEmpty || currentHeading != null) {
      sections.add(
        ArticleSection(
          heading: currentHeading,
          paragraphs: List<String>.from(currentParagraphs),
        ),
      );
    }

    return sections.isNotEmpty
        ? sections
        : [ArticleSection(heading: null, paragraphs: [content])];
  }

  @override
  Widget build(BuildContext context) {
    final sections = _parseSections(artikel.isiKonten);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Kategori
        ArtikelCategoryBadge(category: artikel.kategori),
        const SizedBox(height: 10),

        // 2. Judul
        Text(
          artikel.judul,
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: ArtikelColors.textTitle,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 8),

        // 3. Tanggal & Waktu Baca langsung dari data ArtikelModel yang dipilih
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ArtikelMetaItem(
              icon: Icons.calendar_today_rounded,
              text: artikel.tanggal,
            ),
            ArtikelMetaItem(
              icon: Icons.access_time_rounded,
              text: artikel.waktuBaca,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 4. Gambar (Asset atau File dari galeri)
        AspectRatio(
          aspectRatio: 16 / 9,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: artikel.gambarDariFile
                ? Image.file(
                    File(artikel.gambar),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _buildPlaceholderImage(),
                  )
                : Image.asset(
                    artikel.gambar,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) {
                      final fallback =
                          artikel.gambar.replaceAll('.png', '.jpeg');
                      return Image.asset(
                        fallback,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _buildPlaceholderImage(),
                      );
                    },
                  ),
          ),
        ),
        const SizedBox(height: 20),

        // 5. Isi Artikel (Heading & Paragraf)
        ...sections.map((section) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (section.heading != null &&
                    section.heading!.trim().isNotEmpty) ...[
                  Text(
                    section.heading!,
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: ArtikelColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                ...section.paragraphs.map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      p,
                      style: GoogleFonts.poppins(
                        fontSize: 14.5,
                        color: ArtikelColors.textBody,
                        height: 1.65,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),

        // 6. Penulis dan Ditinjau Oleh
        const SizedBox(height: 12),
        const Divider(color: Color(0xFFF0E4E6), thickness: 1),
        const SizedBox(height: 12),
        Text(
          'Penulis: ${artikel.penulis}',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF555555),
          ),
        ),
        if (artikel.ditinjauOleh != null &&
            artikel.ditinjauOleh!.trim().isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            'Ditinjau oleh: ${artikel.ditinjauOleh!}',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF555555),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: ArtikelColors.tint,
      child: const Center(
        child: Icon(
          Icons.article_rounded,
          color: ArtikelColors.primarySoft,
          size: 40,
        ),
      ),
    );
  }
}
