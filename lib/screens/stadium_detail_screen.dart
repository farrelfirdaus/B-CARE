import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/stadium_data.dart';
import '../widgets/dialog_lengkapi_identitas.dart';
import '../widgets/skrining_blob_background.dart';
import 'skrining_screen.dart';

/// Halaman Detail Stadium Kanker Payudara dengan navigasi bolak-balik panah ← dan →
/// Desain selaras dengan B-CARE (Masuk, Skrining, Jadwal Kemo)
class StadiumDetailScreen extends StatefulWidget {
  final int initialIndex;

  const StadiumDetailScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<StadiumDetailScreen> createState() => _StadiumDetailScreenState();
}

class _StadiumDetailScreenState extends State<StadiumDetailScreen> {
  late int _currentIndex;

  // Design tokens
  static const Color _primary = Color(0xFFB5405E);
  static const Color _primarySoft = Color(0xFFF0708F);
  static const Color _border = Color(0xFFF0D9DE);
  static const Color _tint = Color(0xFFFFE3EA);
  static const Color _textTitle = Color(0xFF3A3A3A);
  static const Color _textBody = Color(0xFF4A4A4A);
  static const Color _disclaimerBg = Color(0xFFFFF1F4);

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, stadiumList.length - 1);
  }

  void _goToPrevious() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    }
  }

  void _goToNext() {
    if (_currentIndex < stadiumList.length - 1) {
      setState(() {
        _currentIndex++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final stadium = stadiumList[_currentIndex];
    final bool canGoPrevious = _currentIndex > 0;
    final bool canGoNext = _currentIndex < stadiumList.length - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SkriningBlobBackground(
        variant: SkriningBlobVariant.opening,
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Tombol Back Bulat Solid #F0708F (40px)
                _buildBackButton(context),
                const SizedBox(height: 16),

                // 2. Baris Navigasi Antar Stadium (Panah Kiri, Badge Pill, Panah Kanan)
                Row(
                  children: [
                    // Tombol Panah Kiri
                    if (canGoPrevious)
                      InkWell(
                        onTap: _goToPrevious,
                        borderRadius: BorderRadius.circular(19),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: _tint,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.arrow_back_rounded,
                              color: _primary,
                              size: 20,
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 38),

                    // Badge Pill Header Stadium di Tengah
                    Expanded(
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _tint,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            stadium.headerTitle,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: _primary,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Tombol Panah Kanan
                    if (canGoNext)
                      InkWell(
                        onTap: _goToNext,
                        borderRadius: BorderRadius.circular(19),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: _tint,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              color: _primary,
                              size: 20,
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 38),
                  ],
                ),
                const SizedBox(height: 18),

                // 3. Foto Stadium dalam Card Radius 20 dengan Shadow Rose
                Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _border, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: _primary.withValues(alpha: 0.12),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(19),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Center(
                        child: Image.asset(
                          stadium.imageAsset,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            color: _tint,
                            child: const Center(
                              child: Icon(
                                Icons.broken_image,
                                size: 50,
                                color: _primarySoft,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // 4. Nama Stadium + Subjudul
                Text(
                  stadium.nameTitle,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _textTitle,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  stadium.subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _primary,
                  ),
                ),
                const SizedBox(height: 16),

                // 5. Paragraf Deskripsi Lengkap Rata Kiri
                Text(
                  stadium.description,
                  textAlign: TextAlign.start,
                  style: GoogleFonts.poppins(
                    fontSize: 14.5,
                    fontWeight: FontWeight.normal,
                    color: _textBody,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 24),

                // 6. Kotak Disclaimer
                _buildDisclaimerBox(),
                const SizedBox(height: 20),

                // 7. Tombol Pill "Mulai Skrining Sekarang"
                _buildCtaButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Tombol back bulat solid #F0708F (40px, chevron putih 26px)
  Widget _buildBackButton(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.maybePop(context),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: _primarySoft,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: _primary.withValues(alpha: 0.20),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Center(
          child: Icon(
            Icons.chevron_left_rounded,
            size: 26,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  /// Kotak Disclaimer #FFF1F4
  Widget _buildDisclaimerBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _disclaimerBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _primary.withValues(alpha: 0.12),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Center(
              child: Icon(
                Icons.info_outline_rounded,
                color: _primary,
                size: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Informasi ini bersifat edukatif dan tidak menggantikan pemeriksaan atau saran dokter.',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: _textBody,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Tombol Pill CTA Skrining
  Widget _buildCtaButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: () async {
          final canProceed = await checkIdentitasLengkap(context);
          if (canProceed && context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SkriningScreen(showBackButton: true),
              ),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          elevation: 3,
          shadowColor: _primary.withValues(alpha: 0.35),
          shape: const StadiumBorder(),
        ),
        child: Text(
          'Mulai Skrining Sekarang',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}
