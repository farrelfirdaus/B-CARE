import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../admin/admin_beranda_screen.dart';
import '../services/auth_session.dart';
import '../services/preference_service.dart';
import 'beranda_screen.dart';
import 'onboarding_screen.dart';
import 'verifikasi_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'B-Care',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFFFFFF),
        useMaterial3: true,
      ),
      home: const PreciseSplashScreen(),
    );
  }
}

class PreciseSplashScreen extends StatefulWidget {
  const PreciseSplashScreen({super.key});

  @override
  State<PreciseSplashScreen> createState() => _PreciseSplashScreenState();
}

class _PreciseSplashScreenState extends State<PreciseSplashScreen> {
  // Pengatur ukuran oval (Layar 1)
  double _ovalWidth = 160.0;
  double _ovalHeight = 70.0;
  double _ovalOpacity = 1.0;

  // Pengatur status posisi dan kemunculan Logo B Tunggal (Layar 2, 3, 4, 5)
  double _logoOpacity = 0.0;
  double _logoScale = 0.0;
  Alignment _logoAlignment = Alignment.center; 
  double _logoTopPadding = 0.0;
  double _logoLeftPadding = 0.0;

  // Pengatur Gambar Lengkap + Teks (Layar 5)
  double _fullLogoOpacity = 0.0;
  final double _fullLogoWidth = 238.0; 

  @override
  void initState() {
    super.initState();
    _playPreciseAnimation();
  }

  void _playPreciseAnimation() async {
    // === LAYAR 1 ===
    // Menampilkan oval pink di tengah awal
    await Future.delayed(const Duration(milliseconds: 1200));

    // === LAYAR 2 ===
    // Oval mengecil dan menghilang, Logo B muncul di TENGAH AGAK ATAS
    setState(() {
      _ovalWidth = 40.0;
      _ovalHeight = 20.0;
      _ovalOpacity = 0.0;
      
      _logoOpacity = 1.0;
      _logoScale = 1.0;
      _logoAlignment = Alignment.topCenter;
      _logoTopPadding = 180.0; 
    });

    // === LAYAR 3 ===
    // Logo B meluncur turun TEPAT DI TENGAH PAS
    await Future.delayed(const Duration(milliseconds: 1000));
    setState(() {
      _logoAlignment = Alignment.center;
      _logoTopPadding = 0.0;
      _logoLeftPadding = 0.0;
    });

    // === LAYAR 4 ===
    // Logo B bergeser ke arah PINGGIR KIRI 
    await Future.delayed(const Duration(milliseconds: 1000));
    setState(() {
      _logoAlignment = Alignment.centerLeft;
      _logoLeftPadding = 40.0; 
    });

    // === LAYAR 5 (SOLUSI ANTI-KEDIP) ===
    // 1. Munculkan gambar lengkap terlebih dahulu di atas logo tunggal yang MASIH NYALA
    await Future.delayed(const Duration(milliseconds: 800));
    setState(() {
      _fullLogoOpacity = 1.0; // Gambar lengkap memudar muncul dengan halus
    });

    // 2. Tunggu transisi pudar selesai (400 milidetik), baru matikan logo tunggal di bawahnya secara rahasia
    await Future.delayed(const Duration(milliseconds: 400));
    setState(() {
      _logoOpacity = 0.0; // Dimatikan setelah gambar lengkap menutupinya dengan sempurna
    });

    // SELESAI: Arahkan sesuai status sesi aktif
    await Future.delayed(const Duration(milliseconds: 2500));
    if (mounted) {
      const unverifiedBypassEmails = {
        'admin12345@gmail.com',
        'carmenayu@gmail.com',
      };
      final isLoggedIn = await PreferenceService.instance.isLoggedIn();
      if (isLoggedIn) {
        try {
          var fbUser = FirebaseAuth.instance.currentUser;
          if (fbUser != null) {
            final normalizedEmail = (fbUser.email ?? '').trim().toLowerCase();
            if (!unverifiedBypassEmails.contains(normalizedEmail)) {
              try {
                await fbUser.reload();
                fbUser = FirebaseAuth.instance.currentUser ?? fbUser;
              } catch (_) {}
              if (fbUser != null && !fbUser.emailVerified) {
                AuthSession.instance.logout();
                if (!mounted) return;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => VerifikasiScreen(
                      email: fbUser?.email ?? '',
                      sendOnInit: true,
                    ),
                  ),
                );
                return;
              }
            }
          }
        } catch (_) {}

        await PreferenceService.instance.restoreSession();
        final role = await PreferenceService.instance.getSavedRole();
        if (!mounted) return;
        if (role == 'admin') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const AdminBerandaScreen()),
          );
          return;
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const BerandaScreen()),
          );
          return;
        }
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // 1. ANIMASI OVAL (Layar 1)
            Center(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 500),
                opacity: _ovalOpacity,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  width: _ovalWidth,
                  height: _ovalHeight,
                  child: Image.asset('assets/oval.png', fit: BoxFit.contain),
                ),
              ),
            ),

            // 2. ANIMASI LOGO B TUNGGAL (Layar 2, 3, 4, dan awal 5)
            // Dijaga tetap hidup saat langkah 5 dimulai agar tidak memicu kedipan kosong
            AnimatedAlign(
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeInOutCubic, 
              alignment: _logoAlignment,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeInOutCubic,
                padding: EdgeInsets.only(top: _logoTopPadding, left: _logoLeftPadding),
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 500),
                  scale: _logoScale,
                  curve: Curves.easeOutBack, 
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 300), 
                    opacity: _logoOpacity,
                    child: Image.asset('assets/logo_b.png', width: 95, height: 95),
                  ),
                ),
              ),
            ),

            // 3. ANIMASI LOGO + TEKS LENGKAP (Layar 5)
            // Menumpuk persis di koordinat yang sama untuk memunculkan teks B-Care secara gaib
            AnimatedAlign(
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeInOutCubic,
              alignment: Alignment.centerLeft,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeInOutCubic,
                padding: const EdgeInsets.only(left: 40.0), 
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 400), // Efek pudar yang sangat lembut
                  opacity: _fullLogoOpacity,
                  child: Image.asset(
                    'assets/logo_bcare_lengkap.png',
                    width: _fullLogoWidth, 
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard B-Care'),
        backgroundColor: const Color(0xFFF48FB1),
      ),
      body: const Center(
        child: Text(
          'Selamat Datang di Aplikasi B-Care Utama!',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

typedef SplashScreen = PreciseSplashScreen;
