import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../data/artikel_data.dart';
import '../data/mock_data.dart';
import '../models/artikel_model.dart';
import '../models/post.dart';
import '../models/skrining_model.dart';
import '../providers/post_provider.dart';
import '../services/skrining_service.dart';
import '../theme/app_colors.dart';
import '../widgets/section_header.dart';
import 'artikel_detail_screen.dart';
import 'artikel_screen.dart';
import 'edukasi_screen.dart';
import 'faskes_screen.dart';
import 'home_feed_screen.dart';
import 'jadwal_kemo_screen.dart';
import 'notifikasi_screen.dart';
import 'post_detail_screen.dart';
import 'profil_screen.dart';
import 'riwayat_skrining_screen.dart';
import 'sadari_screen.dart';
import 'skrining_hasil_screen.dart';
import 'skrining_screen.dart';

/// Data Model untuk Item Menu Utama
class MainMenuItem {
  final String title;
  final String iconAsset;

  const MainMenuItem({required this.title, required this.iconAsset});
}

/// Halaman Beranda (Home) B-Care sesuai desain Figma (Screen 4)
class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  static const Color _crimson = Color(0xFFD32F2F);
  static const Color _softPinkCard = Color(0xFFFFF0F3);
  static const Color _cardBorderColor = Color(0xFFF3CBD4);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textGrey = Color(0xFF757575);
  static const Color _activeNavPillColor = Color(0xFFE89BA8);

  // State Indeks Navigasi Bawah (0 = Beranda, 1 = Skrining, 2 = Profil)
  int _selectedNavIndex = 0;

  String _userName = 'Carmenita Lestari';

  // 6 Menu Grid
  final List<MainMenuItem> _menuItems = const [
    MainMenuItem(
      title: 'Skrining',
      iconAsset: 'assets/images/ic_menu_skrining.png',
    ),
    MainMenuItem(
      title: 'Faskes',
      iconAsset: 'assets/images/ic_menu_faskes.png',
    ),
    MainMenuItem(
      title: 'SADARI',
      iconAsset: 'assets/images/ic_menu_sadari.png',
    ),
    MainMenuItem(
      title: 'Edukasi',
      iconAsset: 'assets/images/ic_menu_edukasi.png',
    ),
    MainMenuItem(
      title: 'Komunitas',
      iconAsset: 'assets/images/ic_menu_komunitas.png',
    ),
    MainMenuItem(
      title: 'Jadwal Kemo',
      iconAsset: 'assets/images/ic_menu_jadwal_kemo.png',
    ),
  ];

  @override
  void initState() {
    super.initState();
    try {
      _userName = mockCurrentUser.name;
    } catch (_) {
      _userName = 'Carmenita Lestari';
    }
  }

  void _onMenuItemTapped(String title) {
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
          const SkriningScreen(),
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

  /// Konten Utama Beranda
  Widget _buildBerandaContent() {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final skriningService = Provider.of<SkriningService>(context);
    final riwayatList = skriningService.daftarRiwayat;

    final postProvider = Provider.of<PostProvider>(context);
    final forumPosts = postProvider.posts.take(3).toList();
    final articles = artikelList.take(4).toList();

    return Stack(
      children: [
        // 1. Soft pink blob background di bagian atas
        Positioned(
          top: -screenWidth * 0.25,
          right: -screenWidth * 0.20,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.55,
              child: Image.asset(
                'assets/images/bg_blob_pink.png',
                width: screenWidth * 0.95,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  'assets/images/bg_blob_pink.png.png',
                  width: screenWidth * 0.95,
                  fit: BoxFit.contain,
                  errorBuilder: (ctx, err, stack) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),

        // Konten Scrollable
        SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),

                // 2. Header: Selamat datang & Nama Pengguna (kiri), Lonceng (kanan)
                _buildTopGreeting(),

                const SizedBox(height: 20),

                // 3. Hero Card: "Hai! Sudah kenal kondisi payudaramu?" + Tombol "Mulai sekarang" + Ilustrasi wanita pita
                _buildHeroCard(screenWidth),

                const SizedBox(height: 24),

                // 4. 3x2 Menu Grid
                _buildMenuGrid(),

                const SizedBox(height: 28),

                // 5. Section Riwayat Skrining
                _buildRiwayatSkriningSection(riwayatList),

                const SizedBox(height: 28),

                // 6. Section Artikel dengan horizontal scroll
                _buildArtikelSection(articles),

                const SizedBox(height: 28),

                // 7. Section Forum B-Care dengan post vertical
                _buildForumSection(forumPosts),

                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// 2. Header Atas: Greeting & Lonceng
  Widget _buildTopGreeting() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selamat datang',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: _textGrey,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _userName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _crimson,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
        // Ikon lonceng crimson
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
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _softPinkCard,
                shape: BoxShape.circle,
                border: Border.all(color: _cardBorderColor, width: 1.2),
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: _crimson,
                size: 24,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 3. Hero Card Pink dengan Tombol Mulai Sekarang & Ilustrasi Wanita Pita
  Widget _buildHeroCard(double screenWidth) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _softPinkCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _cardBorderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _crimson.withAlpha(12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Konten teks di sebelah kiri
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 130, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hai! Sudah kenal\nkondisi payudaramu?',
                    style: GoogleFonts.poppins(
                      fontSize: 16.5,
                      fontWeight: FontWeight.bold,
                      color: _crimson,
                      height: 1.28,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Yuk, lakukan skrining sederhana dan dapatkan informasi kesehatan payudara yang sesuai dengan jawabanmu',
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: const Color(0xFF444444),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Tombol "Mulai sekarang"
                  Material(
                    color: _crimson,
                    borderRadius: BorderRadius.circular(24),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedNavIndex = 1;
                        });
                      },
                      borderRadius: BorderRadius.circular(24),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Mulai sekarang',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Ilustrasi wanita pita di sisi kanan kartu, bergeser keluar sedikit
            Positioned(
              right: -18,
              bottom: -10,
              top: 10,
              child: IgnorePointer(
                child: Image.asset(
                  'assets/images/ilus_wanita_pita.png',
                  width: 155,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Image.asset(
                    'assets/images/ilus_wanita_pita.png.png',
                    width: 155,
                    fit: BoxFit.contain,
                    errorBuilder: (ctx, err, stack) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 4. 3x2 Grid Menu Fitur
  Widget _buildMenuGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - 24) / 3;

        return Wrap(
          spacing: 12,
          runSpacing: 14,
          children: _menuItems.map((item) {
            return SizedBox(
              width: itemWidth,
              child: InkWell(
                onTap: () => _onMenuItemTapped(item.title),
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  children: [
                    Container(
                      width: itemWidth,
                      height: itemWidth * 0.95,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFF9FA), Color(0xFFFFF0F3)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _cardBorderColor, width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: _crimson.withAlpha(10),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Image.asset(
                          item.iconAsset,
                          width: 46,
                          height: 46,
                          fit: BoxFit.contain,
                          errorBuilder: (ctx, err, stack) => const Icon(
                            Icons.favorite,
                            color: _crimson,
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _textDark,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  /// 5. Riwayat Skrining Section
  Widget _buildRiwayatSkriningSection(List<SkriningRiwayat> riwayatList) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Riwayat Skrining',
          actionText: riwayatList.isNotEmpty ? 'Lihat semua' : null,
          onActionTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const RiwayatSkriningScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 8),

        // Jika riwayat kosong -> Tampilkan banner daun pink sesuai Figma
        if (riwayatList.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _softPinkCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _cardBorderColor, width: 1.2),
              image: const DecorationImage(
                image: AssetImage('assets/images/banner_daun_pink.png'),
                fit: BoxFit.cover,
                opacity: 0.28,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Belum ada riwayat skrining',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _crimson,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Mulai skrining sekarang untuk memantau kesehatan payudramu!',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF444444),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                Material(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: _crimson, width: 1.2),
                  ),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedNavIndex = 1;
                      });
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Text(
                        'Mulai >',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: _crimson,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          // Jika ada riwayat, tampilkan riwayat terakhir
          Builder(
            builder: (context) {
              final item = riwayatList.first;
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _softPinkCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _cardBorderColor, width: 1.2),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        item.berisiko
                            ? Icons.warning_amber_rounded
                            : Icons.check_circle_outline_rounded,
                        color: item.berisiko ? _crimson : Colors.green,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.berisiko
                                ? 'Perlu Pemeriksaan Lebih Lanjut'
                                : 'Kondisi Cenderung Normal',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Skrining pada ${item.tanggal.day}/${item.tanggal.month}/${item.tanggal.year}',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: _textGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SkriningHasilScreen(
                              berisiko: item.berisiko,
                              tanggal: item.tanggal,
                              nama: item.nama,
                              isReadOnly: true,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: _crimson,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  /// 6. Section Artikel dengan horizontal scroll cards
  Widget _buildArtikelSection(List<ArtikelModel> articles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Artikel',
          actionText: 'Baca selengkapnya',
          onActionTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ArtikelScreen()),
            );
          },
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 240,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: articles.length,
            itemBuilder: (context, index) {
              final artikel = articles[index];
              return Container(
                width: 220,
                margin: const EdgeInsets.only(right: 14, bottom: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _cardBorderColor, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: _crimson.withAlpha(8),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ArtikelDetailScreen(artikel: artikel),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Foto Artikel
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          child: artikel.gambar.startsWith('assets/')
                              ? Image.asset(
                                  artikel.gambar,
                                  height: 110,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (ctx, err, stack) => Container(
                                    height: 110,
                                    color: _softPinkCard,
                                    child: const Icon(
                                      Icons.image,
                                      color: _crimson,
                                    ),
                                  ),
                                )
                              : Container(
                                  height: 110,
                                  color: _softPinkCard,
                                  child: const Icon(
                                    Icons.article_rounded,
                                    color: _crimson,
                                  ),
                                ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                artikel.tanggal,
                                style: GoogleFonts.poppins(
                                  fontSize: 10.5,
                                  color: _textGrey,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                artikel.judul,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: _textDark,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: _crimson,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// 7. Section Forum B-Care dengan post vertical cards
  Widget _buildForumSection(List<Post> forumPosts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Forum B-Care',
          actionText: 'Baca selengkapnya',
          onActionTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HomeFeedScreen()),
            );
          },
        ),
        const SizedBox(height: 8),
        ...forumPosts.map((post) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _cardBorderColor, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: _crimson.withAlpha(8),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PostDetailScreen(postId: post.id),
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Crimson chat-bubble-with-heart icon (dibuat dari built-in Flutter icons)
                        Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: _softPinkCard,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.favorite_rounded,
                              color: _crimson,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Konten & Author
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                post.text,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  color: const Color(0xFF333333),
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 11,
                                    backgroundColor: _softPinkCard,
                                    backgroundImage: post.author.avatarUrl.isNotEmpty
                                        ? (post.author.avatarUrl.startsWith('http')
                                            ? NetworkImage(post.author.avatarUrl) as ImageProvider
                                            : AssetImage(post.author.avatarUrl))
                                        : null,
                                    child: post.author.avatarUrl.isEmpty
                                        ? Text(
                                            post.author.initials,
                                            style: GoogleFonts.poppins(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: _crimson,
                                            ),
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      post.author.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontSize: 11.5,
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
                        // Small circular arrow button
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: _crimson,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 13,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  /// BOTTOM NAVIGATION BAR
  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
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
