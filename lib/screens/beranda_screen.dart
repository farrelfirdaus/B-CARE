import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../data/artikel_data.dart';
import '../data/mock_data.dart';
import '../models/artikel_model.dart';
import '../models/skrining_model.dart';
import '../services/skrining_service.dart';
import '../theme/app_colors.dart';
import 'artikel_detail_screen.dart';
import 'artikel_screen.dart';
import 'edukasi_screen.dart';
import 'faskes_screen.dart';
import 'home_feed_screen.dart';
import 'jadwal_kemo_screen.dart';
import 'profil_screen.dart';
import 'riwayat_skrining_screen.dart';
import 'sadari_screen.dart';
import 'skrining_screen.dart';
import 'notifikasi_screen.dart';

/// Data Model untuk Artikel (kompatibilitas mundur)
class ArticleItem {
  final String id;
  final String date;
  final String title;
  final String? imageUrl;

  const ArticleItem({
    required this.id,
    required this.date,
    required this.title,
    this.imageUrl,
  });
}

/// Data Model untuk Postingan Forum B-Care
class ForumPostItem {
  final String id;
  final String authorName;
  final String content;
  final String repliesCount;
  final String? avatarUrl;

  const ForumPostItem({
    required this.id,
    required this.authorName,
    required this.content,
    required this.repliesCount,
    this.avatarUrl,
  });
}

/// Data Model untuk Item Menu Utama
class MainMenuItem {
  final String title;
  final String iconAsset;

  const MainMenuItem({required this.title, required this.iconAsset});
}

/// Data Model untuk Notifikasi B-Care
class NotificationItem {
  final String id;
  final String title;
  final String time;
  final IconData icon;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.time,
    required this.icon,
  });
}

/// Halaman Beranda (Home) B-Care
class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  // Palet Warna Utama B-Care sesuai panduan & screenshot referensi
  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _darkerPink = Color(0xFFC73E58);
  static const Color _palePinkBg = Color(0xFFFFECEF);
  static const Color _menuBoxGradientStart = Color(0xFFFFEBF0);
  static const Color _menuBoxGradientEnd = Color(0xFFFBD7DE);
  static const Color _activeNavPillColor = Color(0xFFE89BA8);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textGrey = Color(0xFF757575);
  static const Color _cardBorderColor = Color(0xFFF3CBD4);

  // State Indeks Navigasi Bawah (0 = Beranda, 1 = Skrining, 2 = Profil)
  int _selectedNavIndex = 0;

  // State Data Nama Pengguna (diambil dari mockCurrentUser / Firebase jika terpasang)
  String _userName = 'Carmenita Lestari';

  // State List Menu 6 Item
  final List<MainMenuItem> _menuItems = const [
    MainMenuItem(
      title: 'Skrining',
      iconAsset: 'assets/images/ilustrasi_skrining.jpeg',
    ),
    MainMenuItem(
      title: 'Faskes',
      iconAsset: 'assets/images/ilustrasi_faskes.jpeg',
    ),
    MainMenuItem(
      title: 'SADARI',
      iconAsset: 'assets/images/ilustrasi_sadari.jpeg',
    ),
    MainMenuItem(
      title: 'Edukasi',
      iconAsset: 'assets/images/ilustrasi_edukasi.jpeg',
    ),
    MainMenuItem(
      title: 'Komunitas',
      iconAsset: 'assets/images/ilustrasi_komunitas.jpeg',
    ),
    MainMenuItem(
      title: 'Jadwal Kemo',
      iconAsset: 'assets/images/ilustrasi_jadwal_kemo.jpeg',
    ),
  ];

  // State List Artikel (menggunakan data dari artikel_data.dart)
  late final List<ArtikelModel> _articles;

  // State List Postingan Forum Contoh
  late final List<ForumPostItem> _forumPosts;

  // Fallback data skrining jika service provider tidak tersedia
  final List<SkriningRiwayat> _fallbackRiwayatList = [
    SkriningRiwayat(
      id: 'SKR-001',
      nama: 'Carmenita Lestari',
      tanggal: DateTime(2026, 2, 3),
      berisiko: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Ambil nama pengguna aktual dari mockCurrentUser jika tersedia
    try {
      _userName = mockCurrentUser.name;
    } catch (_) {
      _userName = 'Carmenita Lestari';
    }

    // Ambil 3 artikel pertama dari data artikel resmi project
    if (artikelList.isNotEmpty) {
      _articles = artikelList.take(3).toList();
    } else {
      _articles = [];
    }

    _forumPosts = const [
      ForumPostItem(
        id: '1',
        authorName: 'Sarah Gunawan',
        content: '5 tahun lalu aku sempet berjuang demi hidup yang lebih sehat sekarang. Keluargaku selalu menyemangatiku...',
        repliesCount: '1 Tanggapan',
        avatarUrl: 'assets/images/profiles/sarah_gunawan.png',
      ),
      ForumPostItem(
        id: '2',
        authorName: 'Suster Peni',
        content: 'Teman-teman, gimana pengalaman kalian, apakah masih bingung soal itu? Kok, mau kubagi tapi belum bahwa melewati ini, aku...',
        repliesCount: '7 Tanggapan',
        avatarUrl: 'assets/images/profiles/suster_permata.png',
      ),
    ];
  }

  /// Helper untuk memperbarui nama pengguna saat integrasi API/Firebase
  void updateUserName(String newName) {
    setState(() {
      _userName = newName;
    });
  }

  /// Handler saat item menu 6 grid ditekan
  void _onMenuItemTapped(String title) {
    debugPrint('Menu ditekan: $title');
    if (title == 'Skrining') {
      setState(() {
        _selectedNavIndex = 1;
      });
      return;
    }
    if (title == 'Faskes') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const FaskesScreen()),
      );
      return;
    }
    if (title == 'SADARI') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SadariScreen()),
      );
      return;
    }
    if (title == 'Edukasi') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const EdukasiScreen()),
      );
      return;
    }
    if (title == 'Jadwal Kemo') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const JadwalKemoScreen()),
      );
      return;
    }
    if (title == 'Komunitas') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const HomeFeedScreen()),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Menu "$title" ditekan',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        duration: const Duration(milliseconds: 1000),
        behavior: SnackBarBehavior.floating,
        backgroundColor: _primaryPink,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: _buildBottomNavigationBar(),
      body: IndexedStack(
        index: _selectedNavIndex,
        children: [
          _buildBerandaContent(),
          _buildSkriningTab(),
          ProfilScreen(
            onTabSelected: (index) {
              setState(() {
                _selectedNavIndex = index;
              });
            },
          ),
        ],
      ),
    );
  }

  /// Konten Utama Beranda dengan Background Halus Organik & Vertical Scroll
  Widget _buildBerandaContent() {
    return Stack(
      children: [
        // 4. Background Dekoratif Abstrak & Halus di Belakang Konten
        Positioned.fill(
          child: Container(
            color: Colors.white,
            child: Stack(
              children: [
                // Bentuk lingkaran gradasi lembut di kanan tengah
                Positioned(
                  top: 320,
                  right: -70,
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFFFFECEF).withValues(alpha: 0.5),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                // Bentuk lingkaran gradasi lembut di kiri bawah
                Positioned(
                  top: 680,
                  left: -80,
                  child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFFFFF0F3).withValues(alpha: 0.6),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                // Tekstur halus dari background asset jika ada
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.025,
                    child: Image.asset(
                      'assets/images/bg_leaf_pattern.png',
                      fit: BoxFit.cover,
                      repeat: ImageRepeat.repeat,
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox.shrink(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Konten Beranda yang Dapat Di-scroll Secara Vertikal
        SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1 & 2. Header Gradasi Pink + Card Overlap
              _buildHeaderWithOverlapCard(),

              const SizedBox(height: 24),

              // 6. Enam Menu Fitur (2 Baris x 3 Kolom)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildGridMenu(),
              ),

              const SizedBox(height: 24),

              // 8. Riwayat Skrining (Kondisi 1: Kosong / Kondisi 2: Ada Riwayat)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildRiwayatSkriningSection(),
              ),

              const SizedBox(height: 12),

              // Garis Pembatas Tipis
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Divider(
                  color: Color(0xFFEEEEEE),
                  thickness: 1,
                  height: 28,
                ),
              ),

              const SizedBox(height: 6),

              // 9. Section Artikel Edukasi
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildArtikelSection(),
              ),

              const SizedBox(height: 24),

              // 10. Section Forum B-Care
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildForumSection(),
              ),

              const SizedBox(height: 36),
            ],
          ),
        ),
      ],
    );
  }

  /// Tab Skrining yang Terhubung
  Widget _buildSkriningTab() {
    return const SkriningScreen();
  }

  /// 2. Header Beranda dengan Latar Pink Lembut, Dekorasi Abstrak & Card Overlap
  Widget _buildHeaderWithOverlapCard() {
    final double topPadding = MediaQuery.of(context).padding.top;
    final double bgHeaderHeight = topPadding + 160;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Latar Belakang Header: Gradasi Pink Halus + Gambar Dekoratif Abstrak
        ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(28),
            bottomRight: Radius.circular(28),
          ),
          child: SizedBox(
            height: bgHeaderHeight,
            width: double.infinity,
            child: Stack(
              children: [
                // Warna dasar gradasi pink/salmon lembut
                Container(
                  height: bgHeaderHeight,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [_primaryPink, _darkerPink],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(28),
                      bottomRight: Radius.circular(28),
                    ),
                  ),
                ),
                // Gambar background dekorasi abstrak dengan opacity halus
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.65,
                    child: Image.asset(
                      'assets/images/bg_header_beranda.jpeg',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Image.asset(
                        'assets/images/bg_header_beranda.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Konten Header: Teks Salam & Ikon Bell Notifikasi, disusul Card Overlap
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: topPadding + 12),

              // Baris Salam & Ikon Notifikasi Bell
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selamat datang',
                        style: GoogleFonts.poppins(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 13,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _userName,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),

                  // 3. Ikon Notifikasi Berbentuk Bell Putih yang Mudah Ditekan
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NotifikasiScreen(),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.notifications_none_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // 5. Welcome Card Putih Menumpuk di Atas Header
              _buildBannerCard(),
            ],
          ),
        ),
      ],
    );
  }

  /// 5. WELCOME CARD "Hai! Sudah kenal kondisi payudaramu?"
  Widget _buildBannerCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: const Color(0xFFF3D5DC), width: 1),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Teks Judul & Deskripsi Sederhana
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Hai! Sudah kenal kondisi payudaramu?',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _primaryPink,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Yuk, lakukan skrining sederhana dan dapatkan informasi kesehatan payudara yang sesuai dengan jawabanmu',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.normal,
                    color: _textGrey,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // Ilustrasi Perempuan di Sisi Kanan Card
          _buildBannerIllustration(),
        ],
      ),
    );
  }

  /// Ilustrasi Banner di Sisi Kanan Card
  Widget _buildBannerIllustration() {
    return Image.asset(
      'assets/images/onboarding_4.png',
      width: 95,
      height: 95,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => Image.asset(
        'assets/images/sadari.png',
        width: 95,
        height: 95,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) =>
            const SizedBox(width: 80, height: 80),
      ),
    );
  }

  /// 6. ENAM MENU FITUR (2 Baris x 3 Kolom)
  Widget _buildGridMenu() {
    return Column(
      children: [
        // Baris Pertama: Skrining, Faskes, SADARI
        Row(
          children: [
            Expanded(child: _buildMenuItemBox(_menuItems[0])),
            const SizedBox(width: 12),
            Expanded(child: _buildMenuItemBox(_menuItems[1])),
            const SizedBox(width: 12),
            Expanded(child: _buildMenuItemBox(_menuItems[2])),
          ],
        ),

        const SizedBox(height: 16),

        // Baris Kedua: Edukasi, Komunitas, Jadwal Kemo
        Row(
          children: [
            Expanded(child: _buildMenuItemBox(_menuItems[3])),
            const SizedBox(width: 12),
            Expanded(child: _buildMenuItemBox(_menuItems[4])),
            const SizedBox(width: 12),
            Expanded(child: _buildMenuItemBox(_menuItems[5])),
          ],
        ),
      ],
    );
  }

  /// Item Individual Menu Grid Berbentuk Card Rounded dengan Shadow Lembut
  Widget _buildMenuItemBox(MainMenuItem item) {
    return InkWell(
      onTap: () => _onMenuItemTapped(item.title),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Kotak rounded container persegi (rasio 1:1)
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_menuBoxGradientStart, _menuBoxGradientEnd],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _cardBorderColor, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: _primaryPink.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  item.iconAsset,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) {
                    final fallbackWithoutExt = item.iconAsset.replaceAll(
                      '.jpeg',
                      '',
                    );
                    return Image.asset(
                      fallbackWithoutExt,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (context, error, stackTrace) {
                        return Image.asset(
                          '$fallbackWithoutExt.png',
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Label Nama Fitur di Bawah Kotak
          Text(
            item.title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: _textDark,
            ),
          ),
        ],
      ),
    );
  }

  /// 8. SECTION "Riwayat Skrining" (Mendukung 2 Kondisi: Kosong vs Ada Riwayat)
  Widget _buildRiwayatSkriningSection() {
    // Ambil data riwayat dari SkriningService atau fallback
    List<SkriningRiwayat> listRiwayat = [];
    try {
      final service = Provider.of<SkriningService>(context, listen: true);
      listRiwayat = service.daftarRiwayat;
    } catch (_) {
      listRiwayat = _fallbackRiwayatList;
    }

    final bool hasHistory = listRiwayat.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Judul Section & Link Lihat Semua (jika ada data)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Riwayat Skrining',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _textDark,
              ),
            ),
            if (hasHistory)
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RiwayatSkriningScreen(),
                    ),
                  );
                },
                child: Text(
                  'Lihat semua',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _primaryPink,
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: 14),

        // KONDISI 1: Belum ada riwayat
        if (!hasHistory)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.history_rounded,
                    size: 68,
                    color: Color(0xFFDCA4AD),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Belum ada riwayat',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF707070),
                    ),
                  ),
                ],
              ),
            ),
          )
        // KONDISI 2: Sudah ada riwayat (Tampilkan Card Riwayat Skrining)
        else
          SizedBox(
            height: 155,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: listRiwayat.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final riwayat = listRiwayat[index];
                return _buildRiwayatCard(riwayat);
              },
            ),
          ),
      ],
    );
  }

  /// Card Riwayat Skrining Individual (Sesuai Desain Referensi)
  Widget _buildRiwayatCard(SkriningRiwayat riwayat) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RiwayatSkriningScreen()),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 130,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _cardBorderColor, width: 1),
          boxShadow: [
            BoxShadow(
              color: _primaryPink.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Teks "Skrining"
            Text(
              'Skrining',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: _textDark,
              ),
            ),

            // Ilustrasi Skrining di Tengah
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 60,
                height: 60,
                child: Image.asset(
                  'assets/images/ilustrasi_skrining.jpeg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: _palePinkBg,
                    child: const Icon(
                      Icons.assignment_outlined,
                      color: _primaryPink,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),

            // Tanggal Skrining Terformat
            Text(
              riwayat.tanggalFormatted,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: _textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 9. SECTION "Artikel"
  Widget _buildArtikelSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row: Judul & Link Baca Selengkapnya
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Artikel',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _textDark,
              ),
            ),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ArtikelScreen()),
                );
              },
              child: Text(
                'Baca selengkapnya',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _primaryPink,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // List 3 Card Artikel Vertikal
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _articles.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final article = _articles[index];
            return _buildArticleCard(article);
          },
        ),
      ],
    );
  }

  /// Card Item Artikel Individual Horizontal
  Widget _buildArticleCard(ArtikelModel artikel) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ArtikelDetailScreen(artikel: artikel),
          ),
        );
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF3D5DC), width: 1),
          boxShadow: [
            BoxShadow(
              color: _primaryPink.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Thumbnail Gambar di Kiri
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 90,
                height: 72,
                child: Image.asset(
                  artikel.gambar,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    final alt = artikel.gambar.endsWith('.png')
                        ? artikel.gambar.replaceAll('.png', '.jpeg')
                        : artikel.gambar.replaceAll('.jpeg', '.png');
                    return Image.asset(
                      alt,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: _palePinkBg,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.article_outlined,
                          color: _primaryPink,
                          size: 28,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Informasi Artikel di Kanan
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    artikel.tanggal,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.normal,
                      color: const Color(0xFF888888),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    artikel.judul,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: _textDark,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Baca Artikel',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _primaryPink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 10. SECTION "Forum B-Care"
  Widget _buildForumSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row: Judul & Link Baca Selengkapnya
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Forum B-Care',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _textDark,
              ),
            ),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeFeedScreen()),
                );
              },
              child: Text(
                'Baca selengkapnya',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _primaryPink,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // 2 Card Postingan Bersebelahan
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildForumCard(_forumPosts[0])),
            const SizedBox(width: 12),
            Expanded(child: _buildForumCard(_forumPosts[1])),
          ],
        ),
      ],
    );
  }

  /// Card Item Postingan Forum Individual
  Widget _buildForumCard(ForumPostItem post) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HomeFeedScreen()),
        );
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF3D5DC), width: 1),
          boxShadow: [
            BoxShadow(
              color: _primaryPink.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Isi Postingan Singkat
            Text(
              post.content,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.normal,
                color: const Color(0xFF333333),
                height: 1.35,
              ),
            ),

            const SizedBox(height: 12),

            // Jumlah Komentar / Tanggapan
            Row(
              children: [
                const Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 13,
                  color: Color(0xFF7A7A7A),
                ),
                const SizedBox(width: 4),
                Text(
                  post.repliesCount,
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.normal,
                    color: const Color(0xFF7A7A7A),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Penulis Postingan (Avatar & Nama)
            Row(
              children: [
                CircleAvatar(
                  radius: 11,
                  backgroundColor: _palePinkBg,
                  backgroundImage: post.avatarUrl != null
                      ? AssetImage(post.avatarUrl!)
                      : null,
                  child: post.avatarUrl == null
                      ? const Icon(Icons.person, size: 13, color: _primaryPink)
                      : null,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    post.authorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: _textDark,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// BOTTOM NAVIGATION BAR (Fixed di Bawah dengan Tab Beranda, Skrining, Profil)
  Widget _buildBottomNavigationBar() {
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
            _buildNavItem(index: 0, label: 'Beranda', icon: Icons.home_rounded),
            _buildNavItem(
              index: 1,
              label: 'Skrining',
              icon: Icons.edit_note_rounded,
            ),
            _buildNavItem(
              index: 2,
              label: 'Profil',
              icon: Icons.person_outline_rounded,
            ),
          ],
        ),
      ),
    );
  }

  /// Item Navigasi Bawah dengan Pill Highlighted untuk Item Aktif
  Widget _buildNavItem({
    required int index,
    required String label,
    required IconData icon,
  }) {
    final bool isActive = _selectedNavIndex == index;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedNavIndex = index;
        });
        debugPrint('Navigasi ke tab: $label (index: $index)');
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? _activeNavPillColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isActive ? AppColors.textMaroon : const Color(0xFF8E8E93),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: isActive
                    ? AppColors.textMaroon
                    : const Color(0xFF8E8E93),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
