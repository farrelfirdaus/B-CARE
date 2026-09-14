import 'package:flutter/material.dart';
import 'onboarding_screen.dart';

/// Splash screen animasi untuk aplikasi B-Care.
///
/// Urutan animasi:
/// 1. Tampilkan lingkaran/oval pink kecil ("lubang", diameter 26px) di tengah layar.
/// 2. Lingkaran membesar (~800ms - 1s) dari kecil ke ukuran penuh logo,
///    sambil logo B-Care ke-reveal dari dalam lingkaran menggunakan [ClipOval].
/// 3. Setelah logo full ter-reveal, logo bergeser ke kiri.
/// 4. Teks "B-Care", tagline, dan garis ornamen hati muncul di sebelah kanan logo.
/// 5. Jeda 500ms setelah animasi selesai, lalu otomatis pindah ke [OnboardingScreen].
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // ==================== KONFIGURASI ASET & WARNA ====================
  // Path gambar logo B-Care
  static const String _logoAssetPath = 'assets/images/logo_bcare.png';

  // Warna lingkaran/oval pink pembuka (Frame 1-2)
  static const Color _ovalColor = Color(0xFFE8A0A8);

  // Warna utama teks "B-Care" (Frame 3)
  static const Color _titleColor = Color(0xFFD9536B);

  // Warna teks tagline "Care Today, Protect Tomorrow" (Frame 3)
  static const Color _taglineColor = Color(0xFF8E8E93);

  // Warna latar belakang
  static const Color _backgroundColor = Colors.white;

  // ==================== KONFIGURASI UKURAN & POSISI ====================
  static const double _logoSize = 88.0; // Ukuran logo penuh (lebar & tinggi)
  static const double _initialHoleRadius = 13.0; // Radius awal lubang (diameter 26px)
  static const double _finalRevealRadius = 65.0; // Radius akhir clip (membuka penuh logo 88x88)
  static const double _logoShiftLeftX = -62.0; // Jarak pergeseran logo ke kiri
  static const double _textOffsetX = 56.0; // Posisi horizontal teks di kanan logo

  // ==================== ANIMATION CONTROLLER & TWEENS ====================
  late final AnimationController _controller;

  // 1. Animasi Lingkaran Pink ("Lubang")
  late final Animation<double> _pinkHoleRadius;
  late final Animation<double> _pinkHoleOpacity;

  // 2. Animasi Reveal Logo (ClipOval Radius)
  late final Animation<double> _revealRadius;
  late final Animation<double> _logoOpacity;

  // 3. Animasi Geser Kiri Logo
  late final Animation<double> _logoTranslateX;

  // 4. Animasi Teks & Tagline Muncul
  late final Animation<double> _textOpacity;
  late final Animation<double> _textSlideX;

  @override
  void initState() {
    super.initState();

    // Total durasi animasi: 2800 milidetik (~2.8 detik)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );

    _setupAnimations();

    // Listener setelah animasi selesai: jeda 500ms lalu pindah ke OnboardingScreen
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (!mounted) return;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const OnboardingScreen(),
            ),
          );
        });
      }
    });

    // Mulai animasi
    _controller.forward();
  }

  void _setupAnimations() {
    // ----------------- FASE 1: Reveal Lingkaran & Logo (0.00 - 0.48) -----------------
    // Radius lingkaran pink pembuka membesar dari 13px (diameter 26px) hingga 48px
    _pinkHoleRadius = Tween<double>(begin: _initialHoleRadius, end: 48.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.08, 0.46, curve: Curves.easeOutCubic),
      ),
    );

    // Lingkaran pink memudar saat membesar dan logo mulai full ter-reveal
    _pinkHoleOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.20, 0.46, curve: Curves.easeOut),
      ),
    );

    // Fade in opacity logo saat reveal dimulai
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.08, 0.20, curve: Curves.easeIn),
      ),
    );

    // Radius ClipOval membesar dari 0px hingga 65px (membuka penuh seluruh logo)
    _revealRadius = Tween<double>(begin: 0.0, end: _finalRevealRadius).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.08, 0.48, curve: Curves.easeOutCubic),
      ),
    );

    // ----------------- FASE 2: Logo Geser ke Kiri (0.58 - 0.80) -----------------
    _logoTranslateX = Tween<double>(begin: 0.0, end: _logoShiftLeftX).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.58, 0.80, curve: Curves.easeInOutCubic),
      ),
    );

    // ----------------- FASE 3: Teks "B-Care" & Tagline Muncul (0.68 - 0.95) -----------------
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.68, 0.95, curve: Curves.easeOut),
      ),
    );

    // Efek slide halus teks dari kanan ke kiri
    _textSlideX = Tween<double>(begin: 14.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.68, 0.95, curve: Curves.easeOutCubic),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Stack(
              alignment: Alignment.center,
              children: [
                // 1. Lingkaran Pink ("Lubang") yang Membesar & Memudar
                _buildPinkHole(),

                // 2. Logo B-Care yang di-reveal dengan ClipOval
                _buildLogo(),

                // 3. Teks "B-Care" dan Tagline (muncul di sebelah kanan)
                _buildBrandText(),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Lingkaran pink di tengah layar yang membesar dari lubang kecil
  Widget _buildPinkHole() {
    final opacity = _pinkHoleOpacity.value.clamp(0.0, 1.0);
    if (opacity <= 0.0) return const SizedBox.shrink();

    final diameter = (_pinkHoleRadius.value * 2).clamp(0.0, _logoSize * 1.5);

    return Transform.translate(
      offset: Offset(_logoTranslateX.value, 0.0),
      child: Opacity(
        opacity: opacity,
        child: Container(
          width: diameter,
          height: diameter,
          decoration: const BoxDecoration(
            color: _ovalColor,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  /// Logo B-Care yang ter-reveal dari dalam lingkaran menggunakan [ClipOval]
  Widget _buildLogo() {
    final opacity = _logoOpacity.value.clamp(0.0, 1.0);
    if (opacity <= 0.0) return const SizedBox.shrink();

    final currentRadius = _revealRadius.value.clamp(0.0, _finalRevealRadius);

    return Transform.translate(
      offset: Offset(_logoTranslateX.value, 0.0),
      child: Opacity(
        opacity: opacity,
        child: ClipOval(
          clipper: CircleRevealClipper(currentRadius),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            _logoAssetPath,
            width: _logoSize,
            height: _logoSize,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            isAntiAlias: true,
            errorBuilder: (context, error, stackTrace) => _buildFallbackLogo(),
          ),
        ),
      ),
    );
  }

  /// Tampilan cadangan elegan jika gambar logo belum tersedia
  Widget _buildFallbackLogo() {
    return Container(
      width: _logoSize,
      height: _logoSize,
      decoration: BoxDecoration(
        color: _ovalColor.withAlpha(40),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.favorite_rounded,
        size: 46,
        color: _titleColor,
      ),
    );
  }

  /// Widget teks "B-Care" beserta tagline dan ornamen hati
  Widget _buildBrandText() {
    final opacity = _textOpacity.value.clamp(0.0, 1.0);
    if (opacity <= 0.0) return const SizedBox.shrink();

    return Transform.translate(
      offset: Offset(_textOffsetX + _textSlideX.value, 0.0),
      child: Opacity(
        opacity: opacity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Judul "B-Care"
            const Text(
              'B-Care',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                color: _titleColor,
                letterSpacing: -0.5,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 3),

            // Tagline "Care Today, Protect Tomorrow"
            const Text(
              'Care Today, Protect Tomorrow',
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w500,
                color: _taglineColor,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 4),

            // Ornamen garis halus dengan ikon hati di tengah
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 32,
                  height: 0.8,
                  color: _ovalColor.withAlpha(140),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.favorite,
                  size: 8,
                  color: _titleColor,
                ),
                const SizedBox(width: 4),
                Container(
                  width: 32,
                  height: 0.8,
                  color: _ovalColor.withAlpha(140),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// [CustomClipper] berbentuk lingkaran untuk efek reveal bertahap dari tengah ke luar
class CircleRevealClipper extends CustomClipper<Rect> {
  final double radius;

  const CircleRevealClipper(this.radius);

  @override
  Rect getClip(Size size) {
    final safeRadius = radius < 0.0 ? 0.0 : radius;
    return Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: safeRadius,
    );
  }

  @override
  bool shouldReclip(CircleRevealClipper oldClipper) {
    return oldClipper.radius != radius;
  }
}
