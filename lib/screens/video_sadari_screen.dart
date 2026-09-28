import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../theme/app_colors.dart';
import 'skrining_screen.dart';

// Palet Warna Lokal sesuai spesifikasi Figma (yang tidak ada di AppColors)
const Color _crimson = Color(0xFFBB4460); // Tombol terpilih & CTA
const Color _unselectedButtonBg = Color(0xFFD9D9D9);
const Color _unselectedButtonBorder = Color(0xFFBDBDBD);
const Color _unselectedButtonText = Color(0xFF6B6B6B);
const Color _questionCardBorder = Color(0xFFDDDDDD);
const Color _questionTextColor = Color(0xFF333333);

// Palet Feedback "Tidak" (Hijau)
const Color _feedbackGreenBg = Color(0xFFD3F6DC);
const Color _feedbackGreenBorder = Color(0xFF8FD9A5);
const Color _feedbackGreenAccent = Color(0xFF2FBF5B);
const Color _feedbackGreenText = Color(0xFF2C5A3A);

// Palet Feedback "Ya" (Merah)
const Color _feedbackRedBg = Color(0xFFFFD3D3);
const Color _feedbackRedBorder = Color(0xFFE88A8A);
const Color _feedbackRedAccent = Color(0xFFE53935);
const Color _feedbackRedText = Color(0xFF7A2323);

/// Halaman Detail Video Panduan SADARI dengan Pemutar YouTube,
/// Pertanyaan Interaktif Pemeriksaan, dan Kartu Edukasi
class VideoSadariScreen extends StatefulWidget {
  final String videoId;

  const VideoSadariScreen({
    super.key,
    required this.videoId,
  });

  @override
  State<VideoSadariScreen> createState() => _VideoSadariScreenState();
}

class _VideoSadariScreenState extends State<VideoSadariScreen> {
  // Controller pemutar YouTube
  late final YoutubePlayerController _controller;

  // State jawaban SADARI: null (awal), "tidak", atau "ya"
  String? _jawabanSadari;

  @override
  void initState() {
    super.initState();
    // Inisialisasi YoutubePlayerController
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
    // Pastikan orientasi layar kembali portrait saat keluar
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // YoutubePlayerScaffold untuk menangani fullscreen dan rotasi otomatis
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
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // 1. HEADER PILL (Fixed di atas)
                  _buildHeaderPill(context),

                  // Konten scrollable dari Headline sampai Kartu Info
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 2. HEADLINE
                          _buildHeadline(),

                          // 3. VIDEO PLAYER (Lebar penuh, edge-to-edge, rasio 16:9)
                          _buildVideoPlayer(player),

                          // 4. KARTU PERTANYAAN
                          _buildQuestionCard(context),

                          // 5. KARTU INFO "Tentang SADARI"
                          _buildInfoCard(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// 1. Header Pill: Latar putih, pill pink penuh dengan back button dan judul tengah
  Widget _buildHeaderPill(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 8.0, bottom: 12.0),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.accentPink,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Lingkaran tombol back di kiri (gaya konsisten dengan EdukasiAppBar / faskes_screen.dart)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 10.0),
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.chevron_left_rounded,
                      size: 28,
                      color: AppColors.accentPink,
                    ),
                  ),
                ),
              ),
            ),

            // Teks judul "Video Panduan SADARI" di tengah pill (sebanding dengan header menu lain ~18 bold)
            Center(
              child: Text(
                'Video Panduan SADARI',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 2. Headline: "Sayangi Dirimu dengan SADARI !"
  Widget _buildHeadline() {
    return Padding(
      padding: const EdgeInsets.only(top: 14.0, bottom: 14.0, left: 16.0, right: 16.0),
      child: Text(
        'Sayangi Dirimu dengan SADARI !',
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryMaroonDark,
        ),
      ),
    );
  }

  /// 3. Video Player: Edge-to-edge, tanpa margin samping dan tanpa radius
  Widget _buildVideoPlayer(Widget player) {
    return SizedBox(
      width: double.infinity,
      child: player,
    );
  }

  /// 4. Kartu Pertanyaan: Container pembungkus pertanyaan, tombol jawaban, dan feedback interaktif
  Widget _buildQuestionCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _questionCardBorder,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // a. Teks Pertanyaan (rata kiri, weight normal, ~13, abu gelap)
          Text(
            'Apakah kamu menemukan benjolan atau perubahan lain saat SADARI?',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.normal,
              color: _questionTextColor,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),

          // b. Baris Dua Tombol Jawaban: "Tidak" dan "Ya"
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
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
                const SizedBox(width: 24),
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
          ),

          // c. Feedback Box Interaktif dengan animasi Fade ~250ms
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) {
              return FadeTransition(opacity: animation, child: child);
            },
            child: _jawabanSadari == null
                ? const SizedBox.shrink(key: ValueKey('empty_feedback'))
                : Padding(
                    key: ValueKey(_jawabanSadari),
                    padding: const EdgeInsets.only(top: 12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Kotak Feedback (Hijau jika "tidak", Merah jika "ya")
                        _FeedbackBox(
                          isYes: _jawabanSadari == 'ya',
                        ),

                        // Tombol CTA Skrining (Hanya jika "ya")
                        if (_jawabanSadari == 'ya') ...[
                          const SizedBox(height: 14),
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

  /// Tombol CTA "Lakukan Skrining Sekarang"
  Widget _buildCtaButton(BuildContext context) {
    return Center(
      child: FractionallySizedBox(
        widthFactor: 0.75,
        child: SizedBox(
          height: 42,
          child: ElevatedButton(
            onPressed: () {
              // Navigasi ke awal alur skrining (SkriningScreen) dengan tombol back
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SkriningScreen(showBackButton: true),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _crimson,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            child: Text(
              'Lakukan Skrining Sekarang',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 5. Kartu Info "Tentang SADARI": Selalu tampil di bawah kartu pertanyaan
  Widget _buildInfoCard() {
    return Container(
      margin: const EdgeInsets.only(left: 16.0, right: 16.0, top: 12.0, bottom: 24.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: AppColors.lightPinkCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Lingkaran ikon (diameter ~20, warna aksen pink, huruf "i" putih kecil di tengah)
          Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              color: AppColors.accentPink,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              'i',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Kolom Kanan: Judul & Teks Isi sejajar
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tentang SADARI',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.accentPink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Lakukan SADARI pada hari ke-7 sampai ke-10 setelah hari pertama haid. Pada periode ini, payudara dalam kondisi paling lunak dan tidak bengkak, sehingga perubahan atau benjolan lebih mudah terdeteksi.',
                  textAlign: TextAlign.justify,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    height: 1.5,
                    color: AppColors.textMaroon,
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

/// Widget Tombol Jawaban ("Tidak" / "Ya")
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
    return SizedBox(
      height: 38,
      child: Material(
        color: isSelected ? _crimson : _unselectedButtonBg,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? _crimson : _unselectedButtonBorder,
                width: 1,
              ),
            ),
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                color: isSelected ? Colors.white : _unselectedButtonText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Widget Kotak Feedback Hasil Pemeriksaan SADARI
class _FeedbackBox extends StatelessWidget {
  final bool isYes;

  const _FeedbackBox({
    required this.isYes,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isYes ? _feedbackRedBg : _feedbackGreenBg;
    final borderColor = isYes ? _feedbackRedBorder : _feedbackGreenBorder;
    final accentColor = isYes ? _feedbackRedAccent : _feedbackGreenAccent;
    final textColor = isYes ? _feedbackRedText : _feedbackGreenText;
    final textContent = isYes
        ? 'Kamu menemukan perubahan atau benjolan pada payudara. Ini tidak selalu berarti kanker, tapi sebaiknya periksa lebih lanjut. Lakukan skrining sekarang untuk mengetahui tingkat risikonya'
        : 'Tidak ditemukan benjolan atau perubahan pada pemeriksaan kali ini. Jangan lupa cek lagi bulan depan!';

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Garis aksen kiri 3px
            Container(
              width: 3,
              color: accentColor,
            ),
            // Teks pesan feedback
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Text(
                  textContent,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: textColor,
                    height: 1.4,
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
