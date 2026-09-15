import 'package:flutter/material.dart';
import 'onboarding_screen.dart';

/// Splash screen animasi B-Care.
///
/// Urutan animasi (total ~3.5 detik):
/// FASE 1 (0% - 35%)  : Oval pink pipih horizontal muncul di tengah layar.
/// FASE 2 (35% - 55%) : Oval fade-out; logo B-Care fade-in & scale-up di tengah.
/// FASE 3 (55% - 78%) : Logo bergeser ke kiri.
/// FASE 4 (70% - 96%) : Teks "B-Care" & tagline fade-in di sebelah kanan logo.
/// FASE 5             : Delay 500ms → navigasi ke [OnboardingScreen].
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // ── Konfigurasi Aset ──────────────────────────────────────────────────────
  /// Logo lengkap B-Care (satu-satunya gambar yang tersedia di assets/images/)
  static const String _logoAssetPath = 'assets/images/logo_bcare.png';

  // ── Konfigurasi Warna ─────────────────────────────────────────────────────
  static const Color _ovalColor   = Color(0xFFE8A0A8); // pink oval
  static const Color _titleColor  = Color(0xFFD9536B); // merah pink teks
  static const Color _taglineColor = Color(0xFF8E8E93); // abu tagline

  // ── Konfigurasi Ukuran ────────────────────────────────────────────────────
  static const double _logoSize       = 88.0;  // ukuran logo penuh
  static const double _logoShiftLeft  = -68.0; // delta X pergeseran ke kiri
  static const double _textOffsetX    =  52.0; // posisi teks dari pusat

  // ── AnimationController ───────────────────────────────────────────────────
  late final AnimationController _ctrl;

  // FASE 1 — Oval
  late final Animation<double> _ovalOpacity;
  late final Animation<double> _ovalScaleX; // scale horizontal (lebar oval)
  late final Animation<double> _ovalScaleY; // scale vertikal  (tinggi oval)

  // FASE 2 — Logo muncul di tengah
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;

  // FASE 3 — Logo geser kiri
  late final Animation<double> _logoTranslateX;

  // FASE 4 — Teks & tagline
  late final Animation<double> _textOpacity;
  late final Animation<double> _textSlideX;

  @override
  void initState() {
    super.initState();

    // Total durasi animasi: 3500 ms
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    );

    _setupAnimations();

    // Setelah animasi selesai: delay 500ms → navigasi
    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (!mounted) return;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const OnboardingScreen(),
            ),
          );
        });
      }
    });

    _ctrl.forward();
  }

  void _setupAnimations() {
    // ── FASE 1 (0% - 35%): Oval pipih muncul & diam ──────────────────────
    // Oval fade-in cepat (0% - 10%) lalu tetap tampil sampai 35%
    _ovalOpacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 10,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 25),
      // Fade-out overlap dengan fase 2 (35%-55%)
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 20,
      ),
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 45),
    ]).animate(_ctrl);

    // Oval: mulai kecil, scale ke bentuk pipih horizontal
    _ovalScaleX = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 15,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 85),
    ]).animate(_ctrl);

    _ovalScaleY = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 15,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 85),
    ]).animate(_ctrl);

    // ── FASE 2 (35% - 55%): Logo muncul di tengah ─────────────────────────
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.35, 0.55, curve: Curves.easeIn),
      ),
    );

    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.35, 0.55, curve: Curves.easeOutBack),
      ),
    );

    // ── FASE 3 (55% - 78%): Logo geser kiri ───────────────────────────────
    _logoTranslateX = Tween<double>(begin: 0.0, end: _logoShiftLeft).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.55, 0.78, curve: Curves.easeInOutCubic),
      ),
    );

    // ── FASE 4 (70% - 96%): Teks & tagline muncul ─────────────────────────
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.70, 0.96, curve: Curves.easeOut),
      ),
    );

    // Efek slide halus teks dari kanan
    _textSlideX = Tween<double>(begin: 16.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.70, 0.96, curve: Curves.easeOutCubic),
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            return Stack(
              alignment: Alignment.center,
              children: [
                // ── Oval pink pipih horizontal (Fase 1) ────────────────────
                _buildOval(),

                // ── Logo B-Care full + geser kiri (Fase 2 & 3) ────────────
                _buildLogo(),

                // ── Teks B-Care & tagline (Fase 4) ────────────────────────
                _buildBrandText(),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── Builder: Oval ─────────────────────────────────────────────────────────
  Widget _buildOval() {
    final opacity = _ovalOpacity.value;
    if (opacity <= 0.0) return const SizedBox.shrink();

    return Opacity(
      opacity: opacity.clamp(0.0, 1.0),
      child: Transform.scale(
        scaleX: _ovalScaleX.value,
        scaleY: _ovalScaleY.value,
        child: Container(
          // Oval pipih horizontal: lebar ~120px, tinggi ~46px
          width: 120,
          height: 46,
          decoration: BoxDecoration(
            color: _ovalColor,
            borderRadius: BorderRadius.circular(100),
          ),
        ),
      ),
    );
  }

  // ── Builder: Logo ─────────────────────────────────────────────────────────
  Widget _buildLogo() {
    final opacity = _logoOpacity.value;
    if (opacity <= 0.0) return const SizedBox.shrink();

    return Transform.translate(
      offset: Offset(_logoTranslateX.value, 0),
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: _logoScale.value,
          child: SizedBox(
            width: _logoSize,
            height: _logoSize,
            child: Image.asset(
              _logoAssetPath,
              width: _logoSize,
              height: _logoSize,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              isAntiAlias: true,
              // Fallback elegan jika asset belum tersedia
              errorBuilder: (ctx, e, st) => Container(
                width: _logoSize,
                height: _logoSize,
                decoration: BoxDecoration(
                  color: _ovalColor.withAlpha(40),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  size: 48,
                  color: _titleColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Builder: Teks B-Care & tagline ───────────────────────────────────────
  Widget _buildBrandText() {
    final opacity = _textOpacity.value;
    if (opacity <= 0.0) return const SizedBox.shrink();

    return Transform.translate(
      offset: Offset(_textOffsetX + _textSlideX.value, 0),
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Judul "B-Care"
            const Text(
              'B-Care',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: _titleColor,
                letterSpacing: -0.5,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 4),

            // Tagline
            const Text(
              'Care Today, Protect Tomorrow',
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w500,
                color: _taglineColor,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 5),

            // Ornamen garis + hati
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 32,
                  height: 0.8,
                  color: _ovalColor.withAlpha(160),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.favorite, size: 8, color: _titleColor),
                const SizedBox(width: 4),
                Container(
                  width: 32,
                  height: 0.8,
                  color: _ovalColor.withAlpha(160),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
