import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../widgets/skrining_blob_background.dart';
import 'skrining_screen.dart';

/// Halaman Detail Video Panduan SADARI dengan Pemutar YouTube,
/// Pertanyaan Interaktif Pemeriksaan, dan Kartu Edukasi
class VideoSadariScreen extends StatefulWidget {
  final String videoId;
  final String? title;

  const VideoSadariScreen({
    super.key,
    required this.videoId,
    this.title,
  });

  @override
  State<VideoSadariScreen> createState() => _VideoSadariScreenState();
}

class _VideoSadariScreenState extends State<VideoSadariScreen> {
  // Controller pemutar YouTube
  late final YoutubePlayerController _controller;

  // State jawaban SADARI: null (awal), "tidak", atau "ya"
  String? _jawabanSadari;

  // Design tokens warna selaras dengan B-CARE
  static const Color _primary = Color(0xFFB5405E);
  static const Color _primarySoft = Color(0xFFF0708F);
  static const Color _textTitle = Color(0xFF3A3A3A);
  static const Color _textBody = Color(0xFF4A4A4A);
  static const Color _border = Color(0xFFF0D9DE);
  static const Color _disclaimerBg = Color(0xFFFFF1F4);

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        mute: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller.close();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return YoutubePlayerScaffold(
      controller: _controller,
      aspectRatio: 16 / 9,
      builder: (context, player) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          child: Scaffold(
            backgroundColor: Colors.white,
            body: SkriningBlobBackground(
              variant: SkriningBlobVariant.opening,
              child: SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Header Bar: Tombol Back Bulat Solid #F0708F
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
                        child: Row(
                          children: [
                            _buildBackButton(context),
                          ],
                        ),
                      ),

                      // 2. Judul Video Rata Kiri & Subjudul
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24.0,
                          vertical: 6.0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title ?? 'Video Panduan SADARI',
                              style: GoogleFonts.poppins(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: _textTitle,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Sayangi Dirimu dengan SADARI !',
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: _primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // 3. Video Player dalam Card Radius 20 dengan Shadow Rose
                      _buildVideoPlayerCard(player),

                      // 4. Kartu Pertanyaan & Feedback
                      _buildQuestionCard(context),

                      // 5. Kartu Info "Tentang SADARI"
                      _buildInfoCard(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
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

  /// 3. Video Player Card: Card putih radius 20, border #F0D9DE, shadow rose lembut
  Widget _buildVideoPlayerCard(Widget player) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _border, width: 1),
          boxShadow: [
            BoxShadow(
              color: _primary.withValues(alpha: 0.15),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(19),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: player,
          ),
        ),
      ),
    );
  }

  /// 4. Kartu Pertanyaan: Card putih radius 20, tombol pill, feedback box interaktif
  Widget _buildQuestionCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 24.0, right: 24.0, top: 16.0),
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _border,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.10),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Teks Pertanyaan
          Text(
            'Apakah kamu menemukan benjolan atau perubahan lain saat SADARI?',
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: _textTitle,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),

          // Baris Dua Tombol Jawaban: "Tidak" dan "Ya" (Pill)
          Row(
            children: [
              Expanded(
                child: _AnswerButton(
                  title: 'Tidak',
                  isSelected: _jawabanSadari == 'tidak',
                  onTap: () {
                    setState(() {
                      _jawabanSadari = 'tidak';
                    });
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _AnswerButton(
                  title: 'Ya',
                  isSelected: _jawabanSadari == 'ya',
                  onTap: () {
                    setState(() {
                      _jawabanSadari = 'ya';
                    });
                  },
                ),
              ),
            ],
          ),

          // Feedback Box Interaktif dengan animasi Fade
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) {
              return FadeTransition(opacity: animation, child: child);
            },
            child: _jawabanSadari == null
                ? const SizedBox.shrink(key: ValueKey('empty_feedback'))
                : Padding(
                    key: ValueKey(_jawabanSadari),
                    padding: const EdgeInsets.only(top: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Kotak Feedback
                        _FeedbackBox(
                          isYes: _jawabanSadari == 'ya',
                        ),

                        // Tombol CTA Skrining (Hanya jika "ya")
                        if (_jawabanSadari == 'ya') ...[
                          const SizedBox(height: 16),
                          _buildCtaButton(context),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// Tombol CTA "Lakukan Skrining Sekarang" Pill
  Widget _buildCtaButton(BuildContext context) {
    return Center(
      child: FractionallySizedBox(
        widthFactor: 0.85,
        child: SizedBox(
          height: 44,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SkriningScreen(showBackButton: true),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              foregroundColor: Colors.white,
              elevation: 2,
              shadowColor: _primary.withValues(alpha: 0.35),
              padding: EdgeInsets.zero,
              shape: const StadiumBorder(),
            ),
            child: Text(
              'Lakukan Skrining Sekarang',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 5. Kartu Info "Tentang SADARI": Card berlatar #FFF1F4, border #F0D9DE, radius 20
  Widget _buildInfoCard() {
    return Container(
      margin: const EdgeInsets.only(
        left: 24.0,
        right: 24.0,
        top: 16.0,
      ),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: _disclaimerBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _border,
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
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
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tentang SADARI',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: _primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Lakukan SADARI pada hari ke-7 sampai ke-10 setelah hari pertama haid. Pada periode ini, payudara dalam kondisi paling lunak dan tidak bengkak, sehingga perubahan atau benjolan lebih mudah terdeteksi.',
                  textAlign: TextAlign.start,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    height: 1.55,
                    color: _textBody,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget Tombol Jawaban ("Tidak" / "Ya") Pill
class _AnswerButton extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _AnswerButton({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFFB5405E);
    const border = Color(0xFFE0D0D4);
    const unselectedBg = Color(0xFFF7F7F7);
    const unselectedText = Color(0xFF6B6B6B);

    return SizedBox(
      height: 42,
      child: Material(
        color: isSelected ? primary : unselectedBg,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isSelected ? primary : border,
                width: 1.2,
              ),
            ),
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? Colors.white : unselectedText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Widget Kotak Feedback Hasil Pemeriksaan SADARI dengan Desain Bersih
class _FeedbackBox extends StatelessWidget {
  final bool isYes;

  const _FeedbackBox({
    required this.isYes,
  });

  @override
  Widget build(BuildContext context) {
    // Palet Feedback "Tidak" (Hijau Lembut)
    const feedbackGreenBg = Color(0xFFEBF9EE);
    const feedbackGreenBorder = Color(0xFFA3E2B8);
    const feedbackGreenAccent = Color(0xFF2E7D32);
    const feedbackGreenText = Color(0xFF1B5E20);

    // Palet Feedback "Ya" (Rose Lembut)
    const feedbackRedBg = Color(0xFFFFF1F4);
    const feedbackRedBorder = Color(0xFFF0D9DE);
    const feedbackRedAccent = Color(0xFFB5405E);
    const feedbackRedText = Color(0xFF8B213E);

    final bgColor = isYes ? feedbackRedBg : feedbackGreenBg;
    final borderColor = isYes ? feedbackRedBorder : feedbackGreenBorder;
    final accentColor = isYes ? feedbackRedAccent : feedbackGreenAccent;
    final textColor = isYes ? feedbackRedText : feedbackGreenText;
    final textContent = isYes
        ? 'Kamu menemukan perubahan atau benjolan pada payudara. Ini tidak selalu berarti kanker, tapi sebaiknya periksa lebih lanjut. Lakukan skrining sekarang untuk mengetahui tingkat risikonya.'
        : 'Tidak ditemukan benjolan atau perubahan pada pemeriksaan kali ini. Jangan lupa cek lagi bulan depan!';

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Garis aksen kiri 4px
            Container(
              width: 4,
              color: accentColor,
            ),
            // Teks pesan feedback
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14.0,
                  vertical: 12.0,
                ),
                child: Text(
                  textContent,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: textColor,
                    height: 1.5,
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
