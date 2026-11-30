import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../data/dummy_articles.dart';
import '../models/article.dart';
import '../models/artikel_model.dart';
import '../services/artikel_service.dart';
import '../widgets/artikel_common.dart';
import 'artikel_detail_screen.dart';

/// Layar Daftar Artikel Kesehatan B-CARE (Desain baru selaras dengan Skrining)
class ArtikelScreen extends StatefulWidget {
  final Widget? bottomNavigationBar;

  const ArtikelScreen({
    super.key,
    this.bottomNavigationBar,
  });

  @override
  State<ArtikelScreen> createState() => _ArtikelScreenState();
}

class _ArtikelScreenState extends State<ArtikelScreen> {
  String _selectedCategory = 'Semua';
  bool _isRefreshing = false;

  /// Konversi dari ArtikelModel (Firestore) ke Article (model view)
  static Article _convertFromModel(ArtikelModel m) {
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

    DateTime published = DateTime.now();
    try {
      published = DateFormat('dd MMMM yyyy', 'id_ID').parse(m.tanggal);
    } catch (_) {
      try {
        if (m.createdAt != null) {
          published = m.createdAt is DateTime
              ? m.createdAt as DateTime
              : DateTime.parse(m.createdAt.toString());
        }
      } catch (_) {}
    }

    int readMins = 4;
    try {
      final match = RegExp(r'\d+').firstMatch(m.waktuBaca);
      if (match != null) {
        readMins = int.tryParse(match.group(0) ?? '') ?? 4;
      }
    } catch (_) {}

    return Article(
      id: m.id,
      title: m.judul,
      category: m.kategori.replaceAll('Artikel ', '').trim(),
      imageUrl: m.gambar,
      publishedAt: published,
      readMinutes: readMins,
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

  /// Pull-to-refresh: memanggil refresh() pada ArtikelService
  Future<void> _handleRefresh() async {
    setState(() {
      _isRefreshing = true;
    });
    try {
      await Provider.of<ArtikelService>(context, listen: false).refresh();
    } catch (_) {}
    if (mounted) {
      setState(() {
        _isRefreshing = false;
      });
    }
  }

  void _onCategorySelected(String category) {
    if (_selectedCategory == category) return;
    setState(() {
      _selectedCategory = category;
    });
  }

  void _openDetail(Article article, String heroTag) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ArtikelDetailScreen(
          article: article,
          heroTag: heroTag,
          bottomNavigationBar: widget.bottomNavigationBar,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final artikelService = Provider.of<ArtikelService>(context);
    final bool isLoading = (artikelService.isLoading && artikelService.daftarArtikel.isEmpty) || _isRefreshing;

    // Ambil hanya artikel yang berstatus 'Dipublikasikan' dari Firestore
    final List<Article> publishedArticles = artikelService.artikelDipublikasikan
        .map((m) => _convertFromModel(m))
        .toList();

    // Filter artikel berdasarkan kategori terpilih (case-insensitive & substring match)
    final filtered = _selectedCategory == 'Semua'
        ? publishedArticles
        : publishedArticles.where((a) {
            final catA = a.category.toLowerCase().replaceAll('artikel', '').trim();
            final catFilter = _selectedCategory.toLowerCase().trim();
            return catA.contains(catFilter) || catFilter.contains(catA);
          }).toList();

    // Di kategori "Semua", artikel paling baru dijadikan Featured Card
    final Article? featuredArticle =
        (_selectedCategory == 'Semua' && filtered.isNotEmpty)
            ? filtered.first
            : null;

    // Sisa artikel yang ditampilkan pada list (agar tidak ganda dengan featured)
    final List<Article> listArticles =
        (_selectedCategory == 'Semua' && filtered.isNotEmpty)
            ? filtered.sublist(1)
            : filtered;

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: widget.bottomNavigationBar ??
          const ArtikelBottomNavigationBar(activeIndex: 0),
      body: Stack(
        children: [
          // Latar dekoratif: lingkaran gradien pink lembut di pojok kiri atas
          const ArtikelTopBlobDecoration(),

          // Konten utama yang aman terhadap status bar & navigasi
          SafeArea(
            child: RefreshIndicator(
              onRefresh: _handleRefresh,
              color: ArtikelColors.primary,
              backgroundColor: Colors.white,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  const SizedBox(height: 28),

                  // Judul besar rata kiri "Artikel Kesehatan" (Poppins Bold ~32, #B5405E)
                  Text(
                    'Artikel Kesehatan',
                    textAlign: TextAlign.left,
                    style: GoogleFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: ArtikelColors.primary,
                      height: 1.15,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Subjudul rata kiri (Poppins SemiBold ~15, #4A4A4A)
                  Text(
                    'Baca informasi terpercaya seputar kesehatan payudara dan deteksi dini.',
                    textAlign: TextAlign.left,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: ArtikelColors.textBody,
                      height: 1.45,
                    ),
                  ),

                  const SizedBox(height: 22),

                  // 2. Chip Kategori yang bisa digeser horizontal
                  _buildCategoryChips(),

                  const SizedBox(height: 20),

                  // Konten: State loading / Kosong / Daftar Artikel
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: isLoading
                        ? const ArtikelSkeletonLoading()
                        : _buildArticlesContent(
                            featuredArticle: featuredArticle,
                            listArticles: listArticles,
                          ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Chip kategori horizontal (Semua, Ilmiah Populer, Pencegahan, SADARI, Mitos & Fakta, Gaya Hidup, Nutrisi)
  Widget _buildCategoryChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: articleCategories.map((cat) {
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _onCategorySelected(cat),
                borderRadius: BorderRadius.circular(24),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? ArtikelColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isSelected
                          ? ArtikelColors.primary
                          : ArtikelColors.border,
                      width: 1.2,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: ArtikelColors.primary.withValues(
                                alpha: 0.25,
                              ),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    cat,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                      color:
                          isSelected ? Colors.white : ArtikelColors.textTitle,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// Konten artikel (Unggulan + List atau State Kosong)
  Widget _buildArticlesContent({
    required Article? featuredArticle,
    required List<Article> listArticles,
  }) {
    if (featuredArticle == null && listArticles.isEmpty) {
      return Container(
        key: const ValueKey('empty_state'),
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: ArtikelColors.tint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.article_outlined,
                  size: 36,
                  color: ArtikelColors.primarySoft,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Belum ada artikel pada kategori ini',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: ArtikelColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      key: ValueKey('articles_${_selectedCategory}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 3. Kartu "Artikel Unggulan" (Hanya tampil di kategori "Semua")
        if (featuredArticle != null) ...[
          ArtikelFeaturedCard(
            article: featuredArticle,
            heroTag: 'hero_featured_${featuredArticle.id}',
            onTap: () => _openDetail(
              featuredArticle,
              'hero_featured_${featuredArticle.id}',
            ),
          ),
          if (listArticles.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Artikel Terbaru',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: ArtikelColors.textTitle,
                ),
              ),
            ),
          ],
        ],

        // 4. Daftar Kartu Artikel
        ...listArticles.map((article) {
          final tag = 'hero_list_${article.id}';
          return ArtikelCardWidget(
            article: article,
            heroTag: tag,
            onTap: () => _openDetail(article, tag),
          );
        }),
      ],
    );
  }
}
