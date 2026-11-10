import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/artikel_common.dart';
import 'login_screen.dart';

/// Model data untuk halaman onboarding B-CARE
class OnboardingData {
  final String title;
  final String description;
  final String assetImagePath;

  const OnboardingData({
    required this.title,
    required this.description,
    required this.assetImagePath,
  });
}

/// Halaman Onboarding B-CARE — Redesign Selaras dengan Layar Skrining, Artikel, dan Komunitas
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  // 4 Halaman onboarding dengan teks dan gambar persis sesuai referensi
  final List<OnboardingData> _pages = const [
    OnboardingData(
      title: 'Selamat Datang di\nB-CARE',
      description:
          'Temanmu untuk lebih peduli pada kesehatan payudara. Kenali, periksa, dan peduli dengan langkah sederhana untuk mengenali perubahan pada payudaramu sejak dini.',
      assetImagePath: 'assets/images/onboarding_1.png',
    ),
    OnboardingData(
      title: 'Yuk, Kenali\nPayudaramu',
      description:
          'B-CARE adalah langkah sederhana yang dapat kamu lakukan secara mandiri untuk mengenali kondisi normal payudaramu dan menyadari adanya perubahan sejak dini.',
      assetImagePath: 'assets/images/onboarding_2.png',
    ),
    OnboardingData(
      title: 'Kenali Lebih Awal\ndengan AI',
      description:
          'Gunakan fitur skrining untuk membantu mengenali tanda atau perubahan pada payudara yang perlu diperhatikan. Hasil skrining bukan merupakan diagnosis medis.',
      assetImagePath: 'assets/images/onboarding_3.png',
    ),
    OnboardingData(
      title: 'Ada Benjolan atau\nPerubahan?',
      description:
          'Jangan panik dan jangan abaikan. Jika menemukan benjolan atau perubahan yang mencurigakan, segera kunjungi fasilitas pelayanan kesehatan terdekat untuk berkonsultasi dengan dokter.',
      assetImagePath: 'assets/images/onboarding_4.png',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. Lingkaran Gradien Pink Lembut di pojok kiri atas (Latar statis saat swipe)
          const Positioned(
            top: -80,
            left: -80,
            child: ArtikelTopBlobDecoration(),
          ),

          // 2. Konten Utama
          SafeArea(
            child: Column(
              children: [
                // ── Top Bar: Tombol "Lewati" di kanan atas (Halaman 1-3) ──
                Padding(
                  padding: const EdgeInsets.only(
                    left: 24,
                    right: 24,
                    top: 12,
                    bottom: 4,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 250),
                        opacity: isLastPage ? 0.0 : 1.0,
                        child: IgnorePointer(
                          ignoring: isLastPage,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: _navigateToLogin,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: ArtikelColors.disclaimerBg,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: ArtikelColors.border,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                'Lewati',
                                style: GoogleFonts.poppins(
                                  color: ArtikelColors.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── PageView: Ilustrasi, Judul, Deskripsi ──
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const BouncingScrollPhysics(),
                    itemCount: _pages.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return _buildPageItem(_pages[index], index);
                    },
                  ),
                ),

                // ── Bottom Bar: Indikator & Navigasi ──
                _buildBottomBar(isLastPage),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Konten visual tiap halaman
  Widget _buildPageItem(OnboardingData pageData, int index) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;

        // Ilustrasi: lebar sekitar 78% layar, tinggi maksimal 40% layar agar tidak overflow
        final imgWidth = (screenWidth * 0.78).clamp(210.0, 340.0);
        final imgMaxHeight = (screenHeight * 0.40).clamp(200.0, 320.0);

        final isActive = _currentPage == index;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 8),

                  // Animasi halus: fade + geser sedikit ke atas (350ms) saat halaman aktif
                  TweenAnimationBuilder<double>(
                    key: ValueKey('page_anim_$index'),
                    tween: Tween<double>(begin: 0.0, end: isActive ? 1.0 : 0.0),
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    builder: (context, animValue, child) {
                      return Opacity(
                        opacity: animValue.clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(0, 14 * (1.0 - animValue)),
                          child: child,
                        ),
                      );
                    },
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: imgWidth,
                        maxHeight: imgMaxHeight,
                      ),
                      child: Image.asset(
                        pageData.assetImagePath,
                        width: imgWidth,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: imgWidth,
                          height: imgMaxHeight * 0.8,
                          decoration: BoxDecoration(
                            color: ArtikelColors.tint.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Icon(
                            Icons.image_outlined,
                            color: ArtikelColors.primary,
                            size: 48,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Judul (Poppins Bold ~26, #B5405E, maksimal 2 baris)
                  Text(
                    pageData.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: ArtikelColors.primary,
                      height: 1.25,
                      letterSpacing: -0.3,
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Deskripsi (Poppins 14.5, #4A4A4A sedikit transparan, line-height 1.65, rata tengah, padding horizontal 32)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      pageData.description,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 14.5,
                        color: ArtikelColors.textBody.withValues(alpha: 0.88),
                        height: 1.65,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Bagian navigasi bawah (Padding horizontal 24, bawah 24)
  Widget _buildBottomBar(bool isLastPage) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 24.0),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeOutCubic,
        child: isLastPage
            ? _buildLastPageNavigation()
            : _buildPagingNavigation(),
      ),
    );
  }

  /// Navigasi Halaman 1-3: [Kiri 56px kosong / < outline] [Dots Tengah] [Kanan 56px solid >]
  Widget _buildPagingNavigation() {
    return Row(
      key: const ValueKey('paging_nav'),
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Sisi Kiri: 56px kosong di halaman 1 agar dot tetap presisi di tengah,
        // tombol bulat `<` outline di halaman 2-3
        SizedBox(
          width: 56,
          height: 56,
          child: _currentPage > 0
              ? Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: _previousPage,
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(
                          color: ArtikelColors.border,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        color: ArtikelColors.primary,
                        size: 30,
                      ),
                    ),
                  ),
                )
              : null,
        ),

        // Indikator halaman: titik aktif berubah menjadi pill (24x8), nonaktif (8x8)
        _buildDotIndicators(),

        // Sisi Kanan: tombol bulat `>` solid #B5405E (56px) dengan icon putih & shadow rose
        Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: _nextPage,
            customBorder: const CircleBorder(),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ArtikelColors.primary,
                boxShadow: [
                  BoxShadow(
                    color: ArtikelColors.primary.withValues(alpha: 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.chevron_right_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Navigasi Halaman 4 (Terakhir): Dot indicators + Tombol Pill Lebar "Mulai Periksa"
  Widget _buildLastPageNavigation() {
    return Column(
      key: const ValueKey('last_page_nav'),
      mainAxisSize: MainAxisSize.min,
      children: [
        // Indikator Titik
        _buildDotIndicators(),

        const SizedBox(height: 18),

        // Tombol Pill Lebar "Mulai Periksa" (#B5405E, tinggi 54, shadow rose)
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: _navigateToLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: ArtikelColors.primary,
              foregroundColor: Colors.white,
              elevation: 4,
              shadowColor: ArtikelColors.primary.withValues(alpha: 0.35),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            child: Text(
              'Mulai Periksa',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Indikator halaman: titik aktif pill (lebar 24, tinggi 8, #B5405E), titik nonaktif bulat (8px #F0D9DE)
  Widget _buildDotIndicators() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (index) {
        final isActive = index == _currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4.0),
          width: isActive ? 24.0 : 8.0,
          height: 8.0,
          decoration: BoxDecoration(
            color: isActive ? ArtikelColors.primary : ArtikelColors.border,
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}
