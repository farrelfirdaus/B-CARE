import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/dummy_articles.dart';
import '../models/article.dart';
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
  bool _isLoading = false;
  late List<Article> _allArticles;

  @override
  void initState() {
    super.initState();
    // Urutkan artikel dari yang paling baru ke terlama
    _allArticles = List<Article>.from(dummyArticles)
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
  }

  /// Simulasi pull-to-refresh
  Future<void> _handleRefresh() async {
    setState(() {
      _isLoading = true;
    });
    await Future.delayed(const Duration(milliseconds: 650));
    if (mounted) {
      setState(() {
        _isLoading = false;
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
    // Filter artikel berdasarkan kategori terpilih
    final filtered = _selectedCategory == 'Semua'
        ? _allArticles
        : _allArticles
            .where((a) =>
                a.category.toLowerCase() == _selectedCategory.toLowerCase())
            .toList();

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
                  const SizedBox(height: 14),

                  // 1. Header: Tombol Back Bulat 40px #F0708F di kiri atas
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

                  const SizedBox(height: 20),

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
                    child: _isLoading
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
