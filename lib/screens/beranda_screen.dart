import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../data/artikel_data.dart';
import '../data/mock_data.dart';
import '../models/artikel_model.dart';
import '../models/post.dart';
import '../models/skrining_model.dart';
import '../providers/post_provider.dart';
import '../services/artikel_service.dart';
import '../services/skrining_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_avatar.dart';
import '../widgets/auth_guard.dart';
import '../widgets/dialog_lengkapi_identitas.dart';
import '../widgets/konfirmasi_keluar_dialog.dart';
import '../widgets/pink_blob_background.dart';
import '../services/auth_service.dart';
import '../services/preference_service.dart';
import '../services/reminder_notification_service.dart';
import '../services/skrining_repository.dart';
import 'artikel_detail_screen.dart';
import 'artikel_screen.dart';
import 'edukasi_screen.dart';
import 'faskes_screen.dart';
import 'home_feed_screen.dart';
import 'jadwal_kemo_screen.dart';
import 'notifikasi_screen.dart';
import 'petugas_pasien_detail_screen.dart';
import 'post_detail_screen.dart';
import 'profil_screen.dart';
import 'sadari_screen.dart';
import 'skrining_riwayat_screen.dart';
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
  static const Color _primary = Color(0xFFBD4560);
  static const Color _accentLink = Color(0xFFAE2758);
  static const Color _sectionTitle = Color(0xFF484545);
  static const Color _menuLabel = Color(0xFF4D4D4D);
  static const Color _greetingGrey = Color(0xFF847475);
  static const Color _activeNavPillColor = Color(0xFFE89BA8);

  // State Indeks Navigasi Bawah (0 = Beranda, 1 = Skrining, 2 = Profil)
  int _selectedNavIndex = 0;

  String _userName = 'Pengguna';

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
      iconAsset: 'assets/images/menu_sadari.png',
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
    _loadUserName();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _kirimPengingatOtomatis();
    });
  }

  Future<void> _kirimPengingatOtomatis() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.uid.isEmpty) return;
      final uid = user.uid;

      // 1. Pengingat SADARI bulanan
      await ReminderNotificationService.sadariBulanan(uid);

      // 2. Ajakan skrining ulang (acuan: skrining terakhir atau waktu daftar)
      DateTime? acuan = user.metadata.creationTime;
      try {
        final riwayatTerbaru = await SkriningRepository()
            .streamTerbaru(1)
            .first
            .timeout(const Duration(seconds: 5));
        if (riwayatTerbaru.isNotEmpty) {
          acuan = riwayatTerbaru.first.tanggal;
        }
      } catch (_) {}
      if (acuan != null) {
        await ReminderNotificationService.ajakSkrining(uid, acuan);
      }

      // 3. Notifikasi artikel terbaru berstatus Dipublikasikan
      if (!mounted) return;
      List<ArtikelModel> published =
          context.read<ArtikelService>().artikelDipublikasikan;
      if (published.isEmpty) {
        try {
          final snap = await FirebaseFirestore.instance
              .collection('artikel')
              .where('status', isEqualTo: 'Dipublikasikan')
              .get();
          published = snap.docs
              .map((doc) => ArtikelModel.fromFirestore(doc))
              .toList();
          ArtikelService.sortArticles(published);
        } catch (_) {}
      }
      if (published.isNotEmpty) {
        final terbaru = published.first;
        await ReminderNotificationService.artikelBaru(
          uid,
          terbaru.id,
          terbaru.judul,
        );
      }
    } catch (_) {
      // Abaikan agar tidak memblokir UI atau memunculkan error ke pengguna
    }
  }

  void _loadUserName() {
    _userName = AuthService.activeUserName;
    PreferenceService.instance.syncUserDataFromFirestore().then((_) {
      if (mounted) {
        setState(() {
          _userName = AuthService.activeUserName;
        });
      }
    });
  }

  /// Memuat ulang seluruh data halaman beranda (Riwayat Skrining, Artikel, Forum).
  /// SkriningService dan ArtikelService menggunakan data statis/in-memory;
  /// PostProvider menggunakan stream Firestore yang sudah live.
  /// Simulasi jeda 1,5 detik agar spinner terlihat, lalu rebuild via setState.
  Future<void> _handleRefresh() async {
    await PreferenceService.instance.syncUserDataFromFirestore();
    if (mounted) {
      setState(() {
        _userName = AuthService.activeUserName;
      });
    }
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    setState(() {});
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Data diperbarui',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Color(0xFFBD4560),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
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

  Future<void> _handleBackPress() async {
    if (_selectedNavIndex != 0) {
      setState(() {
        _selectedNavIndex = 0;
      });
      return;
    }

    await konfirmasiDanKeluarAplikasi(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackPress();
      },
      child: AuthGuard(
        requiredRole: 'user',
        child: Scaffold(
          backgroundColor: Colors.white,
          bottomNavigationBar: _buildBottomNavigationBar(),
          body: IndexedStack(
            index: _selectedNavIndex,
            children: [
              _buildBerandaContent(),
              SkriningScreen(
                isTabActive: _selectedNavIndex == 1,
                onBackToBeranda: () {
                  setState(() {
                    _selectedNavIndex = 0;
                  });
                },
              ),
              ProfilScreen(
                onTabSelected: (index) {
                  setState(() {
                    _selectedNavIndex = index;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Konten Utama Beranda
  Widget _buildBerandaContent() {
    final mediaQuery = MediaQuery.sizeOf(context);
    final screenHeight = mediaQuery.height;
    final screenWidth = mediaQuery.width;
    final blobHeight = screenHeight * 0.20;

    SkriningService? skriningService;
    try {
      skriningService = Provider.of<SkriningService>(context);
    } catch (_) {}
    final riwayatList = skriningService?.daftarRiwayat ?? const [];

    PostProvider? postProvider;
    try {
      postProvider = Provider.of<PostProvider>(context);
    } catch (_) {}
    final forumPosts = postProvider != null
        ? postProvider.posts.where((p) => !p.isDeleted && p.isVisible).take(3).toList()
        : getInitialMockPosts().where((p) => !p.isDeleted && p.isVisible).take(3).toList();
    ArtikelService? artikelService;
    try {
      artikelService = Provider.of<ArtikelService>(context);
    } catch (_) {}
    final articles = (artikelService != null
            ? artikelService.artikelDipublikasikan
            : artikelList.where((a) => a.status == 'Dipublikasikan').toList())
        .take(4)
        .toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: const Color(0xFFBD4560),
        backgroundColor: Colors.white,
        strokeWidth: 3,
        displacement: 56,
        edgeOffset: MediaQuery.of(context).padding.top + 8,
        child: SingleChildScrollView(
          // ClampingScrollPhysics mencegah konten dan blob bergeser turun saat
          // ditarik dari posisi paling atas — tidak ada celah putih di atas.
          // AlwaysScrollableScrollPhysics diperlukan agar RefreshIndicator selalu
          // bisa dipicu meski konten lebih pendek dari layar.
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          child: Stack(
            children: [
              // 1. Blob atas: 20% tinggi layar, CustomPainter + Path (cubicTo) dan gradasi halus
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: buildSoftBlobWidget(
                  width: screenWidth,
                  height: blobHeight,
                  painter: const BerandaTopBlobPainter(),
                ),
              ),

              // 2. Konten halaman
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Spacing dari atas agar "Selamat datang" berpusat di ~71 dp
                    const SizedBox(height: 56),

                    // Header: Selamat datang & Nama Pengguna (kiri), Lonceng (kanan)
                    _buildTopGreeting(),

                    const SizedBox(height: 14),

                    // Kartu Hero: atas sekitar 123 dp, tinggi 150 dp
                    _buildHeroCard(),

                    const SizedBox(height: 26),

                    // Grid Menu: 2 baris x 3 kolom, kartu 85 x 85 dp
                    _buildMenuGrid(),

                    const SizedBox(height: 22),

                    // Section Riwayat Skrining: judul pusat ~587 dp
                    _buildRiwayatSkriningSection(riwayatList),

                    const SizedBox(height: 24),

                    // Section Artikel: horizontal cards 165 x 165 dp
                    _buildArtikelSection(articles),

                    const SizedBox(height: 24),

                    // Section Forum B-Care: 3 kartu vertikal ~88 dp
                    _buildForumSection(forumPosts),

                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 2. Header Atas: Greeting & Lonceng
  Widget _buildTopGreeting() {
    final displayName = (_userName.isNotEmpty &&
            _userName.toLowerCase() != 'carmenita lestari')
        ? _userName
        : AuthService.activeUserName;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selamat datang,',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: _greetingGrey,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: _primary,
                ),
              ),
            ],
          ),
        ),
        // Ikon lonceng solid dengan badge belum-dibaca realtime dari users/{uid}/notifications
        Padding(
          padding: const EdgeInsets.only(right: 2.0),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotifikasiScreen(),
                ),
              );
            },
            borderRadius: BorderRadius.circular(14),
            child: _buildNotificationBellWithBadge(),
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationBellWithBadge() {
    final fbUid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final uid = fbUid.isNotEmpty ? fbUid : AuthService.currentUserId;

    if (uid.isEmpty) {
      return const Icon(
        Icons.notifications_rounded,
        color: _primary,
        size: 28,
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('notifications')
          .snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? const [];
        final unreadCount = docs.where((d) {
          final data = d.data();
          final read = (data['read'] as bool?) ?? (data['isRead'] as bool?) ?? false;
          return !read;
        }).length;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(
              Icons.notifications_rounded,
              color: _primary,
              size: 28,
            ),
            if (unreadCount > 0)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD32F2F),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Center(
                    child: Text(
                      unreadCount > 99 ? '99+' : '$unreadCount',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// 3. Hero Card: atas ~123 dp, tinggi ~150 dp, radius 20, gradasi horizontal #FEFAFB ke #FFE1E7
  Widget _buildHeroCard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth;
        // Alokasikan area teks ~62% dari kiri dan ilustrasi ~42% di kanan
        final textWidth = cardWidth * 0.62;
        final imageWidth = cardWidth * 0.42;

        return Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 150),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFFFEFAFB), Color(0xFFFFE1E7)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF6DCE3), width: 1),
            boxShadow: [
              BoxShadow(
                color: _primary.withValues(alpha: 0.15),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                // 1. ELEMEN PERTAMA (LATAR BELAKANG): Ilustrasi perempuan & pita di sisi kanan
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: imageWidth,
                  child: IgnorePointer(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Image.asset(
                        'assets/images/bcare_skrining.png',
                        fit: BoxFit.contain,
                        alignment: Alignment.centerRight,
                        errorBuilder: (context, error, stackTrace) => Image.asset(
                          'assets/images/bcare_skrining.png',
                          fit: BoxFit.contain,
                          alignment: Alignment.centerRight,
                          errorBuilder: (ctx, err, stack) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                ),

                // 2. ELEMEN KEDUA (LAPISAN DEPAN): Konten teks judul, deskripsi, dan tombol
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: SizedBox(
                    width: textWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Hai! Sudah kenal kondisi\npayudaramu?',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: _primary,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Yuk, lakukan skrining sederhana dan dapatkan informasi kesehatan payudara yang sesuai dengan jawabanmu',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: const Color(0xFF333333),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Warna seragam tema pink untuk semua kartu menu
  static const Color _menuCardBgColor = Color(0xFFFFF0F3);
  static const Color _menuCardBorderColor = Color(0xFFF8C8D4);

  /// 4. 2 baris x 3 kolom Menu Grid: 95 x 95 dp, ikon besar, label 8 dp di bawah, animasi scale
  Widget _buildMenuGrid() {
    final row1 = _menuItems.sublist(0, 3);
    final row2 = _menuItems.sublist(3, 6);

    Widget buildMenuItem(MainMenuItem item) {
      return _AnimatedMenuCard(
        item: item,
        bgColor: _menuCardBgColor,
        borderColor: _menuCardBorderColor,
        onTap: () => _onMenuItemTapped(item.title),
      );
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(3, (i) => buildMenuItem(row1[i])),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(3, (i) => buildMenuItem(row2[i])),
        ),
      ],
    );
  }

  /// 5. Riwayat Skrining Section
  Widget _buildRiwayatSkriningSection(List<SkriningRiwayat> fallbackLocalList) {
    return StreamBuilder<List<SkriningRiwayat>>(
      stream: SkriningRepository().streamTerbaru(2),
      builder: (context, snapshot) {
        List<SkriningRiwayat> items;
        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          items = snapshot.data!;
        } else if (snapshot.connectionState == ConnectionState.waiting &&
            fallbackLocalList.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildRiwayatHeader(hasItems: false),
              const SizedBox(height: 10),
              const SizedBox(
                height: 50,
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _primary,
                    ),
                  ),
                ),
              ),
            ],
          );
        } else if (snapshot.hasError && fallbackLocalList.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildRiwayatHeader(hasItems: false),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  'Gagal memuat riwayat skrining',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: const Color(0xFF757575),
                  ),
                ),
              ),
            ],
          );
        } else {
          items = fallbackLocalList.take(2).toList();
        }

        final bool hasItems = items.isNotEmpty;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildRiwayatHeader(hasItems: hasItems),
            const SizedBox(height: 10),
            if (!hasItems)
              _buildEmptyRiwayatBanner()
            else
              Column(
                children: [
                  for (int i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    _buildRiwayatCard(items[i]),
                  ],
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _buildRiwayatHeader({required bool hasItems}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Riwayat Skrining',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: _sectionTitle,
          ),
        ),
        if (hasItems)
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SkriningRiwayatScreen(),
                ),
              );
            },
            child: Text(
              'Lihat semua',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _accentLink,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRiwayatCard(SkriningRiwayat item) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PetugasPasienDetailScreen(
              riwayat: item,
              kembaliKeBeranda: false,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _primary.withValues(alpha: 0.7),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: item.berisiko
                    ? const Color(0xFFFFF0F3)
                    : const Color(0xFFFFF8E1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                item.berisiko
                    ? Icons.warning_amber_rounded
                    : Icons.check_circle_outline_rounded,
                color: item.berisiko
                    ? const Color(0xFFD93A3A)
                    : const Color(0xFFF29F05),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.berisiko ? 'Stadium Lanjut' : 'Stadium Awal',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF222222),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Skrining pada ${item.tanggal.day}/${item.tanggal.month}/${item.tanggal.year}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF757575),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: _primary,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 11,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyRiwayatBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFCDD7), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFBD4560).withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Ilustrasi/ikon dekoratif
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE4EC),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFFFB3C6), width: 1.5),
            ),
            child: const Center(
              child: Icon(
                Icons.favorite_border_rounded,
                color: Color(0xFFBD4560),
                size: 30,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Belum Ada Riwayat Skrining',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _accentLink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Mulai skrining untuk mengetahui kondisi\nkesehatan payudaramu sejak dini.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              color: const Color(0xFF8A6570),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  /// 6. Section Artikel: horizontal cards 165 x 165 dp, radius 14, fill putih, border 1 dp #BD4560 opacity 70%
  Widget _buildArtikelSection(List<ArtikelModel> articles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Artikel',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _sectionTitle,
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
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _accentLink,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 165,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: articles.length,
            clipBehavior: Clip.none,
            itemBuilder: (context, index) {
              final artikel = articles[index];
              return Container(
                width: 165,
                height: 165,
                margin: const EdgeInsets.only(right: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _primary.withValues(alpha: 0.7),
                    width: 1,
                  ),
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
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Foto di atas: tinggi ~85 dp, radius 10
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Builder(
                              builder: (context) {
                                final gambar = artikel.gambar.trim();
                                Widget buildFallback(IconData icon) =>
                                    Container(
                                      height: 85,
                                      width: double.infinity,
                                      color: const Color(0xFFFFF0F3),
                                      child: Icon(
                                        icon,
                                        color: _primary,
                                      ),
                                    );

                                if (gambar.startsWith('http://') ||
                                    gambar.startsWith('https://')) {
                                  return Image.network(
                                    gambar,
                                    height: 85,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    loadingBuilder:
                                        (ctx, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return Container(
                                        height: 85,
                                        width: double.infinity,
                                        color: const Color(0xFFFFF0F3),
                                        child: const Center(
                                          child: SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: _primary,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                    errorBuilder: (ctx, err, stack) =>
                                        buildFallback(Icons.image),
                                  );
                                } else if (gambar.startsWith('assets/')) {
                                  return Image.asset(
                                    gambar,
                                    height: 85,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (ctx, err, stack) {
                                      final altPath =
                                          gambar.replaceAll('.png', '.jpeg');
                                      if (altPath != gambar) {
                                        return Image.asset(
                                          altPath,
                                          height: 85,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (c, e, s) =>
                                              buildFallback(Icons.image),
                                        );
                                      }
                                      return buildFallback(Icons.image);
                                    },
                                  );
                                } else {
                                  return buildFallback(Icons.article_rounded);
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            artikel.tanggal,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: const Color(0xFF757575),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Text(
                                    artikel.judul,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF111111),
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: const BoxDecoration(
                                    color: _primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 11,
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
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// 7. Section Forum B-Care: 3 kartu bertumpuk, tinggi ~88 dp, radius 14, fill putih, border 1 dp #BD4560 70%
  Widget _buildForumSection(List<Post> forumPosts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Forum B-Care',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _sectionTitle,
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
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _accentLink,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (forumPosts.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _primary.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.forum_outlined,
                  size: 32,
                  color: _primary.withValues(alpha: 0.7),
                ),
                const SizedBox(height: 8),
                Text(
                  'Belum ada cerita di forum',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF444444),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Jadilah yang pertama berbagi cerita dan saling menguatkan!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: const Color(0xFF777777),
                  ),
                ),
              ],
            ),
          )
        else
          ...forumPosts.map((post) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _primary.withValues(alpha: 0.7),
                  width: 1,
                ),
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
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Konten kartu (Avatar + Nama di atas, Teks 2 baris lebar penuh, Suka & Komentar di bawah)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Baris pertama: Avatar + Nama Penulis
                            Row(
                              children: [
                                AppAvatar(
                                  user: post.author,
                                  radius: 10,
                                  fontSize: 9,
                                  textColor: _primary,
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    post.author.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF333333),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),

                            // Baris kedua: Teks post terpotong 2 baris (lebar kartu penuh)
                            Text(
                              post.text,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: const Color(0xFF666666),
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Baris ketiga: Jumlah suka dan komentar di bagian bawah
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Jumlah like
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      post.isLiked
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      size: 12,
                                      color: post.isLiked
                                          ? _primary
                                          : const Color(0xFF888888),
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      '${post.likeCount}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: const Color(0xFF777777),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 10),
                                // Jumlah komentar
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.chat_bubble_outline_rounded,
                                      size: 11,
                                      color: Color(0xFF888888),
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      '${post.commentCount}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: const Color(0xFF777777),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Kanan: tombol panah bulat 22 dp primer
                      Container(
                        width: 22,
                        height: 22,
                        decoration: const BoxDecoration(
                          color: _primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 11,
                            color: Colors.white,
                          ),
                        ),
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

// ─── Widget animasi skala untuk kartu menu ───────────────────────────────────
class _AnimatedMenuCard extends StatefulWidget {
  final MainMenuItem item;
  final Color bgColor;
  final Color borderColor;
  final VoidCallback onTap;

  const _AnimatedMenuCard({
    required this.item,
    required this.bgColor,
    required this.borderColor,
    required this.onTap,
  });

  @override
  State<_AnimatedMenuCard> createState() => _AnimatedMenuCardState();
}

class _AnimatedMenuCardState extends State<_AnimatedMenuCard>
    with SingleTickerProviderStateMixin {
  double _scale = 1.0;

  void _onTapDown(TapDownDetails _) => setState(() => _scale = 0.93);
  void _onTapUp(TapUpDetails _) => setState(() => _scale = 1.0);
  void _onTapCancel() => setState(() => _scale = 1.0);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: SizedBox(
          width: 95,
          child: Column(
            children: [
              Container(
                width: 95,
                height: 95,
                decoration: BoxDecoration(
                  color: widget.bgColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: widget.borderColor, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: widget.borderColor.withValues(alpha: 0.55),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(10),
                child: Image.asset(
                  widget.item.iconAsset,
                  fit: BoxFit.contain,
                  errorBuilder: (ctx, err, stack) => const Icon(
                    Icons.favorite,
                    color: Color(0xFFBD4560),
                    size: 44,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: 95,
                child: Text(
                  widget.item.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF4D4D4D),
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
