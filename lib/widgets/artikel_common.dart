import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/article.dart';
import '../screens/beranda_screen.dart';
import '../screens/profil_screen.dart';
import '../screens/skrining_screen.dart';

/// Design tokens warna selaras dengan layar "Skrining Kanker Payudara" B-CARE
class ArtikelColors {
  static const Color primary = Color(0xFFB5405E);
  static const Color primarySoft = Color(0xFFF0708F);
  static const Color accent = Color(0xFFE9A3AE);
  static const Color tint = Color(0xFFFFE3EA);

  static const Color textTitle = Color(0xFF3A3A3A);
  static const Color textBody = Color(0xFF4A4A4A);
  static const Color textMuted = Color(0xFF8A8A8A);

  static const Color border = Color(0xFFF0D9DE);
  static const Color disclaimerBg = Color(0xFFFFF1F4);
  static const Color inputBg = Color(0xFFFFF8FA);
  static const Color cardBg = Colors.white;

  /// Shadow lembut bernuansa rose (opacity 0.15, blur 16, offset 0, 6)
  static List<BoxShadow> get softRoseShadow => [
        BoxShadow(
          color: primary.withValues(alpha: 0.15),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  /// Shadow halus untuk kartu list kecil
  static List<BoxShadow> get subtleCardShadow => [
        BoxShadow(
          color: primary.withValues(alpha: 0.08),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ];
}

/// Helper format tanggal dan jam lokal bahasa Indonesia
class ArtikelDateFormatter {
  static const List<String> _bulanSingkat = [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _bulanPanjang = [
    '',
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  /// Format singkat: "14 Agu 2026" (bebas overflow pada layar sempit)
  static String formatShortDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = (date.month >= 1 && date.month <= 12)
        ? _bulanSingkat[date.month]
        : '';
    return '$day $month ${date.year}';
  }

  /// Format panjang: "14 Agustus 2026"
  static String formatLongDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = (date.month >= 1 && date.month <= 12)
        ? _bulanPanjang[date.month]
        : '';
    return '$day $month ${date.year}';
  }

  /// Format jam: "08.02 WIB"
  static String formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour.$minute WIB';
  }

  /// Format estimasi baca: "4 menit baca"
  static String formatReadMinutes(int minutes) {
    return '$minutes menit baca';
  }
}

/// Latar dekoratif: lingkaran gradien pink lembut di pojok kiri atas
class ArtikelTopBlobDecoration extends StatelessWidget {
  const ArtikelTopBlobDecoration({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: -60,
      left: -60,
      child: IgnorePointer(
        child: Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                ArtikelColors.tint.withValues(alpha: 0.85),
                ArtikelColors.tint.withValues(alpha: 0.35),
                Colors.white.withValues(alpha: 0.0),
              ],
              stops: const [0.2, 0.65, 1.0],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol back bulat solid #F0708F, ikon chevron putih, 40px
class ArtikelBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const ArtikelBackButton({
    super.key,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed ??
            () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
            },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: ArtikelColors.primarySoft,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: ArtikelColors.primarySoft.withValues(alpha: 0.35),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.chevron_left_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
        ),
      ),
    );
  }
}

/// Widget gambar universal (Aset lokal & Jaringan) dengan placeholder & errorBuilder
class ArtikelImageWidget extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius borderRadius;

  const ArtikelImageWidget({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  });

  @override
  Widget build(BuildContext context) {
    final trimmedUrl = imageUrl.trim();
    Widget content;
    if (trimmedUrl.isEmpty) {
      content = _buildPlaceholder();
    } else if (trimmedUrl.startsWith('http://') ||
        trimmedUrl.startsWith('https://')) {
      content = _buildNetworkImage(trimmedUrl);
    } else if (trimmedUrl.startsWith('assets/')) {
      content = _buildAssetImage(trimmedUrl);
    } else {
      content = _buildPlaceholder();
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: width,
        height: height,
        child: content,
      ),
    );
  }

  Widget _buildAssetImage(String path) {
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        final altPath = path.replaceAll('.png', '.jpeg');
        if (altPath != path) {
          return Image.asset(
            altPath,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (c, e, s) => _buildPlaceholder(),
          );
        }
        return _buildPlaceholder();
      },
    );
  }

  Widget _buildNetworkImage(String url) {
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _buildShimmerPlaceholder();
      },
      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: ArtikelColors.tint,
      child: const Center(
        child: Icon(
          Icons.auto_stories_rounded,
          color: ArtikelColors.primarySoft,
          size: 32,
        ),
      ),
    );
  }

  Widget _buildShimmerPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: ArtikelColors.tint.withValues(alpha: 0.6),
      child: const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            valueColor: AlwaysStoppedAnimation<Color>(ArtikelColors.primarySoft),
          ),
        ),
      ),
    );
  }
}

/// Badge kategori berbentuk pill pink muda
class ArtikelCategoryBadge extends StatelessWidget {
  final String category;
  final Color? backgroundColor;
  final Color? textColor;

  const ArtikelCategoryBadge({
    super.key,
    required this.category,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor ?? ArtikelColors.tint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        category,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor ?? ArtikelColors.primary,
        ),
      ),
    );
  }
}

/// Item metadata kecil (ikon + teks)
class ArtikelMetaItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;

  const ArtikelMetaItem({
    super.key,
    required this.icon,
    required this.text,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? ArtikelColors.textMuted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 13,
          color: effectiveColor,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: effectiveColor,
          ),
        ),
      ],
    );
  }
}

/// Kartu artikel pada daftar artikel
class ArtikelCardWidget extends StatelessWidget {
  final Article article;
  final VoidCallback onTap;
  final String heroTag;

  const ArtikelCardWidget({
    super.key,
    required this.article,
    required this.onTap,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: ArtikelColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ArtikelColors.border, width: 1),
        boxShadow: ArtikelColors.subtleCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          splashColor: ArtikelColors.tint.withValues(alpha: 0.5),
          highlightColor: ArtikelColors.tint.withValues(alpha: 0.25),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thumbnail 96x96 radius 16 di kiri dengan Hero animation
                Hero(
                  tag: heroTag,
                  child: ArtikelImageWidget(
                    imageUrl: article.imageUrl,
                    width: 96,
                    height: 96,
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                const SizedBox(width: 12),

                // Informasi di sisi kanan
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Kategori (Poppins SemiBold 12, #B5405E)
                      Text(
                        article.category,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: ArtikelColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),

                      // Judul (Poppins Bold ~14.5, maks 3 baris, ellipsis)
                      Text(
                        article.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: ArtikelColors.textTitle,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Baris meta: format tanggal singkat "14 Agu 2026" & jam dalam Wrap
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ArtikelMetaItem(
                            icon: Icons.calendar_today_rounded,
                            text: ArtikelDateFormatter.formatShortDate(
                              article.publishedAt,
                            ),
                          ),
                          ArtikelMetaItem(
                            icon: Icons.timer_outlined,
                            text: ArtikelDateFormatter.formatReadMinutes(
                              article.readMinutes,
                            ),
                            color: ArtikelColors.primary,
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

/// Kartu Artikel Unggulan (Hanya tampil di kategori "Semua")
class ArtikelFeaturedCard extends StatelessWidget {
  final Article article;
  final VoidCallback onTap;
  final String heroTag;

  const ArtikelFeaturedCard({
    super.key,
    required this.article,
    required this.onTap,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: ArtikelColors.softRoseShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Gambar utama dengan Hero animation
                  Hero(
                    tag: heroTag,
                    child: ArtikelImageWidget(
                      imageUrl: article.imageUrl,
                      fit: BoxFit.cover,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),

                  // Gradien gelap tipis di bawah
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.15),
                          Colors.black.withValues(alpha: 0.78),
                        ],
                        stops: const [0.4, 0.65, 1.0],
                      ),
                    ),
                  ),

                  // Badge "Artikel Unggulan" kecil di pojok kiri atas
                  Positioned(
                    top: 14,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ArtikelColors.primary.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Colors.amberAccent,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Unggulan',
                            style: GoogleFonts.poppins(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Konten di atas gambar (Kategori dan Judul Putih)
                  Positioned(
                    bottom: 14,
                    left: 16,
                    right: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ArtikelCategoryBadge(
                          category: article.category,
                          backgroundColor: Colors.white.withValues(alpha: 0.92),
                          textColor: ArtikelColors.primary,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          article.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.25,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.6),
                                blurRadius: 6,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Widget Skeleton Loading berkedip (pulsing animation)
class ArtikelSkeletonLoading extends StatefulWidget {
  const ArtikelSkeletonLoading({super.key});

  @override
  State<ArtikelSkeletonLoading> createState() => _ArtikelSkeletonLoadingState();
}

class _ArtikelSkeletonLoadingState extends State<ArtikelSkeletonLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.35, end: 0.85).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final opacity = _animation.value;
        return Column(
          children: [
            // Skeleton kartu featured
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Container(
                  decoration: BoxDecoration(
                    color: ArtikelColors.tint.withValues(alpha: opacity),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),

            // Skeleton 3 kartu artikel
            for (int i = 0; i < 3; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: ArtikelColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: ArtikelColors.tint.withValues(alpha: opacity),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 80,
                            height: 14,
                            decoration: BoxDecoration(
                              color:
                                  ArtikelColors.tint.withValues(alpha: opacity),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            height: 16,
                            decoration: BoxDecoration(
                              color:
                                  ArtikelColors.tint.withValues(alpha: opacity),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: 140,
                            height: 16,
                            decoration: BoxDecoration(
                              color:
                                  ArtikelColors.tint.withValues(alpha: opacity),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: 120,
                            height: 12,
                            decoration: BoxDecoration(
                              color:
                                  ArtikelColors.tint.withValues(alpha: opacity),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Bottom Navigation Bar yang SAMA PERSIS dengan layar Skrining / Beranda B-CARE
class ArtikelBottomNavigationBar extends StatelessWidget {
  final int activeIndex;
  final ValueChanged<int>? onTabSelected;

  const ArtikelBottomNavigationBar({
    super.key,
    this.activeIndex = 0,
    this.onTabSelected,
  });

  static const Color _activePillColor = Color(0xFFE89BA8);
  static const Color _maroonColor = Color(0xFFBD4560);
  static const Color _inactiveColor = Color(0xFF8E8E93);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
        border: const Border(
          top: BorderSide(color: Color(0xFFF0F0F0), width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              context: context,
              index: 0,
              label: 'Beranda',
              icon: Icons.home_rounded,
              isActive: activeIndex == 0,
            ),
            _buildNavItem(
              context: context,
              index: 1,
              label: 'Skrining',
              icon: Icons.edit_note_rounded,
              isActive: activeIndex == 1,
            ),
            _buildNavItem(
              context: context,
              index: 2,
              label: 'Profil',
              icon: Icons.person_outline_rounded,
              isActive: activeIndex == 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required int index,
    required String label,
    required IconData icon,
    required bool isActive,
  }) {
    return InkWell(
      onTap: () {
        if (onTabSelected != null) {
          onTabSelected!(index);
          return;
        }

        if (index == 0) {
          // Beralih ke Beranda
          Navigator.of(context).popUntil((route) => route.isFirst);
        } else if (index == 1) {
          // Beralih ke Skrining
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const SkriningScreen(showBackButton: true),
            ),
          );
        } else if (index == 2) {
          // Beralih ke Profil
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const ProfilScreen(showBottomNav: true),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? _activePillColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isActive ? _maroonColor : _inactiveColor,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: isActive ? _maroonColor : _inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

