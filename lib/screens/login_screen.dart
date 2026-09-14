import 'package:flutter/material.dart';
import '../widgets/top_wave_header.dart';
import 'masuk_screen.dart';
import 'daftar_screen.dart';

/// Halaman Welcome / Login Landing Screen B-Care
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Palet warna sesuai tema B-Care
  static const Color _primaryPink = Color(0xFFBD4560);
  static const Color _secondaryGrey = Color(0xFFA09C9B);
  static const Color _descriptionGrey = Color(0xFF757575);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. Elemen dekoratif lingkaran transparan pink pucat di sisi kiri tengah
          Positioned(
            left: -50,
            top: MediaQuery.sizeOf(context).height * 0.42,
            child: IgnorePointer(
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFBD7DC).withAlpha(150),
                ),
              ),
            ),
          ),

          // 2. Elemen dekoratif lingkaran transparan pink pucat di pojok kanan bawah
          Positioned(
            right: -45,
            bottom: 40,
            child: IgnorePointer(
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFF7D2D8).withAlpha(170),
                ),
              ),
            ),
          ),

          // 3. Gelombang dekoratif multi-layer gradasi pink di bagian atas layar
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: TopWaveHeader(
              height: 190,
              showBackButton: false,
            ),
          ),

          // 4. Konten utama layar
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 28.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 120),

                    // Logo B-Care besar
                    Image.asset(
                      'assets/images/logo_bcare.png',
                      width: 150,
                      height: 150,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFCE4EC),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _primaryPink.withAlpha(50),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.favorite_rounded,
                              size: 48,
                              color: _primaryPink,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'B-Care',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: _primaryPink,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const Text(
                            'Care Today, Protect Tomorrow',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 36),

                    // Judul Selamat Datang
                    const Text(
                      'Selamat Datang di B-Care',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: _primaryPink,
                        letterSpacing: -0.2,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Deskripsi ajakan masuk/daftar
                    const Text(
                      'Yuk daftar atau masuk ke akunmu untuk bisa melanjutkan ke aplikasi',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: _descriptionGrey,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 36),

                    // Tombol Masuk (Solid Pink Tua)
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const MasukScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryPink,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Masuk',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Tombol Daftar (Solid Abu-Abu Muda)
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const DaftarScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _secondaryGrey,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Daftar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
