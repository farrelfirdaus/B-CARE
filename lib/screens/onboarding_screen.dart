import 'package:flutter/material.dart';
import 'login_screen.dart';

/// Model data untuk halaman onboarding B-Care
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

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  // Palet warna sesuai gambar referensi Figma B-Care
  static const Color _primaryPink = Color(0xFFBD4560);
  static const Color _inactiveDotColor = Color(0xFFF3BDC8);
  static const Color _descriptionColor = Color(0xFF808080);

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
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Konten halaman (Ilustrasi, Judul, Deskripsi)
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  return _buildPageItem(_pages[index]);
                },
              ),
            ),

            // Bagian bawah: Navigasi (Lewati/Prev, Dots, Next) atau tombol "Mulai Periksa"
            _buildBottomBar(isLastPage),
          ],
        ),
      ),
    );
  }

  /// Konten visual tiap halaman
  Widget _buildPageItem(OnboardingData pageData) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Skala ilustrasi proporsional sesuai tinggi layar
        final illustrationSize =
            (constraints.maxHeight * 0.44).clamp(210.0, 290.0);

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 28.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 12),

                // Ilustrasi
                Image.asset(
                  pageData.assetImagePath,
                  width: illustrationSize,
                  height: illustrationSize,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: illustrationSize,
                    height: illustrationSize,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCE4EC),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.image_outlined,
                      color: _primaryPink,
                      size: 48,
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Judul
                Text(
                  pageData.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _primaryPink,
                    height: 1.25,
                    letterSpacing: -0.2,
                  ),
                ),

                const SizedBox(height: 16),

                // Deskripsi
                Text(
                  pageData.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: _descriptionColor,
                    height: 1.55,
                    letterSpacing: 0.1,
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Bagian navigasi bawah
  Widget _buildBottomBar(bool isLastPage) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 28.0),
      child: isLastPage
          ? _buildFullWidthButton()
          : Stack(
              alignment: Alignment.center,
              children: [
                // 4 Indikator Titik (Dot Indicator) persis di tengah
                _buildDotIndicators(),

                // Tombol Navigasi Kiri (Lewati / Prev) & Kanan (Next)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Halaman pertama: Teks "Lewati", Halaman 2-3: Tombol panah kiri
                    if (_currentPage == 0)
                      TextButton(
                        onPressed: _navigateToLogin,
                        style: TextButton.styleFrom(
                          foregroundColor: _primaryPink,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          minimumSize: const Size(46, 46),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Lewati',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _primaryPink,
                          ),
                        ),
                      )
                    else
                      _buildCircularArrowButton(
                        icon: Icons.chevron_left_rounded,
                        onTap: _previousPage,
                        tooltip: 'Sebelumnya',
                      ),

                    // Tombol panah kanan
                    _buildCircularArrowButton(
                      icon: Icons.chevron_right_rounded,
                      onTap: _nextPage,
                      tooltip: 'Selanjutnya',
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  /// 4 Indikator Titik (Bulat semua, sesuai desain referensi)
  Widget _buildDotIndicators() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        final isActive = index == _currentPage;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4.0),
          width: 8.0,
          height: 8.0,
          decoration: BoxDecoration(
            color: isActive ? _primaryPink : _inactiveDotColor,
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }

  /// Tombol bulat panah dengan warna pink tua (#BD4560)
  Widget _buildCircularArrowButton({
    required IconData icon,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Material(
      color: _primaryPink,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            icon,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),
    );
  }

  /// Tombol penuh lebar "Mulai Periksa" untuk halaman terakhir
  Widget _buildFullWidthButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _navigateToLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryPink,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Text(
          'Mulai Periksa',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}
