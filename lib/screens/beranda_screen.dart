import 'package:flutter/material.dart';
import 'edukasi_screen.dart';
import 'artikel_screen.dart';
import 'faskes_screen.dart';
import 'profil_screen.dart';
import '../theme/app_colors.dart';

/// Data Model untuk Artikel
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

  const MainMenuItem({
    required this.title,
    required this.iconAsset,
  });
}

/// Halaman Beranda (Home) B-Care
class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  // Palet Warna Utama B-Care sesuai panduan & screenshot
  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _darkerPink = Color(0xFFC73E58);
  static const Color _palePinkBg = Color(0xFFFFECEF);
  static const Color _menuBoxGradientStart = Color(0xFFFFEBF0);
  static const Color _menuBoxGradientEnd = Color(0xFFFBD7DE);
  static const Color _activeNavPillColor = Color(0xFFE89BA8);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textGrey = Color(0xFF757575);
  static const Color _cardBorderColor = Color(0xFFE8E8E8);

  // State Indeks Navigasi Bawah (0 = Beranda, 1 = Skrining, 2 = Profil)
  int _selectedNavIndex = 0;

  // State Data Nama Pengguna
  // [FIREBASE / API HOOK]: Ganti nilai ini dengan data dari FirebaseAuth atau Firestore User Document
  String _userName = 'Carmenita Lestari';

  // State List Menu 6 Item
  final List<MainMenuItem> _menuItems = const [
    MainMenuItem(title: 'Skrining', iconAsset: 'assets/images/ilustrasi_skrining.jpeg'),
    MainMenuItem(title: 'Faskes', iconAsset: 'assets/images/ilustrasi_faskes.jpeg'),
    MainMenuItem(title: 'SADARI', iconAsset: 'assets/images/ilustrasi_sadari.jpeg'),
    MainMenuItem(title: 'Edukasi', iconAsset: 'assets/images/ilustrasi_edukasi.jpeg'),
    MainMenuItem(title: 'Komunitas', iconAsset: 'assets/images/ilustrasi_komunitas.jpeg'),
    MainMenuItem(title: 'Jadwal Kemo', iconAsset: 'assets/images/ilustrasi_jadwal_kemo.jpeg'),
  ];

  // State List Artikel Contoh
  // [FIREBASE / API HOOK]: Sambungkan ke Cloud Firestore collection 'articles' atau REST API artikel
  late final List<ArticleItem> _articles;

  // State List Postingan Forum Contoh
  // [FIREBASE / API HOOK]: Sambungkan ke Cloud Firestore collection 'forum_posts' atau REST API forum
  late final List<ForumPostItem> _forumPosts;

  @override
  void initState() {
    super.initState();
    _articles = const [
      ArticleItem(
        id: '1',
        date: '03 Agustus 2025',
        title: '5 Tahap Stadium Kanker Payudara dan Pengobatannya',
        imageUrl: 'assets/images/artikel_stadium_kanker.png',
      ),
      ArticleItem(
        id: '2',
        date: '02 Agustus 2025',
        title: 'Terlalu Lama Duduk Bisa Picu Kanker? Kok Bisa',
        imageUrl: 'assets/images/artikel_duduk_lama.png',
      ),
      ArticleItem(
        id: '3',
        date: '02 Agustus 2025',
        title: 'Terkena Kanker Payudara, Tingkat Stress Tinggi Bisa Jadi Pemicu',
        imageUrl: 'assets/images/artikel_stress_tinggi.png',
      ),
    ];

    _forumPosts = const [
      ForumPostItem(
        id: '1',
        authorName: 'Sarah Gunawan',
        content:
            '5 tahun lalu aku sempet berjuang demi hidup yang lebih sehat sekarang. Keluargaku selalu menyemangatiku...',
        repliesCount: '1 Tanggapan',
      ),
      ForumPostItem(
        id: '2',
        authorName: 'Suster Peni',
        content:
            'Teman-teman, gimana pengalaman kalian, apakah masih bingung soal itu? Kok, mau kubagi tapi belum bahwa melewati ini, aku...',
        repliesCount: '7 Tanggapan',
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
    if (title == 'Faskes') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const FaskesScreen()),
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Menu "$title" ditekan'),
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

  /// Konten Utama Beranda
  Widget _buildBerandaContent() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1 & 2. Header Gradasi Pink dengan Card Putih Overlap
          _buildHeaderWithOverlapCard(),

          const SizedBox(height: 24),

          // 3. Grid Menu 6 Item
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: _buildGridMenu(),
          ),

          const SizedBox(height: 24),

          // 4. Section Riwayat Skrining (Empty State)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: _buildRiwayatSkriningSection(),
          ),

          const SizedBox(height: 12),

          // 5. Garis Pembatas Horizontal Tipis
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Divider(
              color: Color(0xFFEEEEEE),
              thickness: 1,
              height: 28,
            ),
          ),

          const SizedBox(height: 6),

          // 6. Section Artikel
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: _buildArtikelSection(),
          ),

          const SizedBox(height: 24),

          // 7. Section Forum B-Care
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: _buildForumSection(),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  /// Placeholder Tab Skrining yang Terhubung
  Widget _buildSkriningTab() {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                  color: AppColors.lightPinkCard,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.edit_note_rounded,
                  size: 48,
                  color: AppColors.textMaroon,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Skrining Mandiri B-Care',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryMaroonDark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Lakukan pemeriksaan SADARI dan pantau indeks massa tubuh secara rutin.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _selectedNavIndex = 2; // Buka tab Profil
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentPink,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: const Text(
                  'Buka Menu Profil',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 1 & 2. Header dengan latar belakang gradasi pink dan Card Overlap di atasnya
  Widget _buildHeaderWithOverlapCard() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Latar Belakang Header: Gradasi Pink + Gambar Background Dekoratif
        ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(26),
            bottomRight: Radius.circular(26),
          ),
          child: SizedBox(
            height: 195,
            width: double.infinity,
            child: Stack(
              children: [
                // Warna dasar gradasi pink
                Container(
                  height: 195,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        _primaryPink,
                        _darkerPink,
                      ],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(26),
                      bottomRight: Radius.circular(26),
                    ),
                  ),
                ),
                // Gambar background dekoratif di atas warna pink dengan opacity 70%
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.7,
                    child: Image.asset(
                      'assets/images/bg_header_beranda.jpeg',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Image.asset(
                            'assets/images/bg_header_beranda.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const SizedBox.shrink(),
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Konten Header: Teks Salam & Ikon Notifikasi, disusul Card Overlap
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: MediaQuery.of(context).padding.top + 12),

              // Baris Salam & Ikon Notifikasi
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selamat datang',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _userName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),

                  // Ikon Notifikasi bentuk struk/dokumen dengan latar putih transparan
                  InkWell(
                    onTap: () {
                      debugPrint('Ikon Notifikasi ditekan');
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35),
                          width: 1,
                        ),
                      ),
                      child: const Icon(
                        Icons.receipt_long_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // 2. Card Putih Menumpuk di Atas Header
              _buildBannerCard(),
            ],
          ),
        ),
      ],
    );
  }

  /// Card Putih "Hai! Sudah kenal kondisi payudaramu?"
  Widget _buildBannerCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
        border: Border.all(
          color: const Color(0xFFF3D5DC),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Teks Judul & Deskripsi
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Hai! Sudah kenal kondisi payudaramu?',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: _primaryPink,
                    height: 1.25,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Yuk, lakukan skrining sederhana dan dapatkan informasi kesehatan payudara yang sesuai dengan jawabanmu',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: _textGrey,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Ilustrasi Kecil di Kanan Card
          _buildBannerIllustration(),
        ],
      ),
    );
  }

  /// Ilustrasi Banner di sisi kanan card (onboarding_4)
  Widget _buildBannerIllustration() {
    return Image.asset(
      'assets/images/onboarding_4.png',
      width: 110,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => Image.asset(
        'assets/images/onboarding_4',
        width: 110,
        fit: BoxFit.contain,
      ),
    );
  }

  /// 3. GRID MENU 6 ITEM (2 Baris x 3 Kolom)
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

  /// Item individual Menu Grid
  Widget _buildMenuItemBox(MainMenuItem item) {
    return InkWell(
      onTap: () => _onMenuItemTapped(item.title),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Kotak rounded container persegi (rasio 1:1) yang diisi penuh oleh gambar ilustrasi
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _menuBoxGradientStart,
                    _menuBoxGradientEnd,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFF3CBD4),
                  width: 1,
                ),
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
                    final fallbackWithoutExt =
                        item.iconAsset.replaceAll('.jpeg', '');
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

          // Label teks di bawah kotak
          Text(
            item.title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: _textDark,
            ),
          ),
        ],
      ),
    );
  }

  /// 4. SECTION "Riwayat Skrining" (Kondisi Kosong / Empty State)
  Widget _buildRiwayatSkriningSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Riwayat Skrining',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: _textDark,
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(
                Icons.history_rounded,
                size: 72,
                color: Color(0xFFDCA4AD),
              ),
              SizedBox(height: 8),
              Text(
                'Belum ada riwayat',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF707070),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 6. SECTION "Artikel"
  Widget _buildArtikelSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row: Judul & Link Baca Selengkapnya
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'Artikel',
              style: TextStyle(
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
              child: const Text(
                'Baca selengkapnya',
                style: TextStyle(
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
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final article = _articles[index];
            return _buildArticleCard(article);
          },
        ),
      ],
    );
  }

  /// Card Item Artikel Individual
  Widget _buildArticleCard(ArticleItem article) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ArtikelScreen()),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _cardBorderColor,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Thumbnail Gambar di Kiri
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 92,
                height: 70,
                child: article.imageUrl != null
                    ? Image.asset(
                        article.imageUrl!,
                        width: 92,
                        height: 70,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          final alt = article.imageUrl!.endsWith('.png')
                              ? article.imageUrl!.replaceAll('.png', '.jpeg')
                              : article.imageUrl!.replaceAll('.jpeg', '.png');
                          return Image.asset(
                            alt,
                            width: 92,
                            height: 70,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                _buildArticleThumbnailFallback(),
                          );
                        },
                      )
                    : _buildArticleThumbnailFallback(),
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
                    article.date,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF888888),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: _textDark,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Baca Artikel',
                    style: TextStyle(
                      fontSize: 11.5,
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

  /// Placeholder Visual Thumbnail Artikel
  Widget _buildArticleThumbnailFallback() {
    return Container(
      color: const Color(0xFFF8E7EA),
      alignment: Alignment.center,
      child: const Icon(
        Icons.article_outlined,
        color: _primaryPink,
        size: 32,
      ),
    );
  }

  /// 7. SECTION "Forum B-Care"
  Widget _buildForumSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row: Judul & Link Baca Selengkapnya
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'Forum B-Care',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _textDark,
              ),
            ),
            InkWell(
              onTap: () {
                debugPrint('Baca selengkapnya forum ditekan');
              },
              child: const Text(
                'Baca selengkapnya',
                style: TextStyle(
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
        debugPrint('Forum post ditekan dari: ${post.authorName}');
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _cardBorderColor,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Isi Postingan Singkat (2-3 baris)
            Text(
              post.content,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF333333),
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
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF7A7A7A),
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
                  child: const Icon(
                    Icons.person,
                    size: 14,
                    color: _primaryPink,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    post.authorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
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

  /// 8. BOTTOM NAVIGATION BAR (Fixed di bawah)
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
          top: BorderSide(
            color: Color(0xFFF0F0F0),
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              index: 0,
              label: 'Beranda',
              icon: Icons.home_rounded,
            ),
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

  /// Item Navigasi Bawah dengan pill highlighted untuk item aktif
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
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                color: isActive ? AppColors.textMaroon : const Color(0xFF8E8E93),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
