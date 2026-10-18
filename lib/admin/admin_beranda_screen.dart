import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../screens/kelola_artikel_screen.dart';
import '../screens/kelola_komunitas_screen.dart';
import '../screens/petugas_pasien_screen.dart';
import '../screens/profil_screen.dart';
import '../theme/app_colors.dart';
import 'admin_route_guard.dart';

/// Halaman Beranda Admin ("Dashboard Petugas")
///
/// Halaman ini hanya diperuntukkan bagi petugas/admin B-Care.
/// Dilindungi oleh [AdminRouteGuard] agar user biasa tidak dapat mengaksesnya.
class AdminBerandaScreen extends StatefulWidget {
  const AdminBerandaScreen({super.key});

  @override
  State<AdminBerandaScreen> createState() => _AdminBerandaScreenState();
}

class _AdminBerandaScreenState extends State<AdminBerandaScreen> {
  // Palet Warna Utama B-Care sesuai tema
  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _magenta = Color(0xFFBD4560);
  static const Color _activeNavPillColor = Color(0xFFE89BA8);
  static const Color _cardBorderColor = Color(0xFFF3CBD4);
  static const Color _textDark = Color(0xFF222222);

  // Tab yang aktif: 0 = Beranda (Dashboard Petugas), 1 = Profil
  int _selectedNavIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AdminRouteGuard(
      child: Scaffold(
        backgroundColor: Colors.white,
        bottomNavigationBar: _buildAdminBottomNavigationBar(),
        body: IndexedStack(
          index: _selectedNavIndex,
          children: [
            _buildAdminDashboardContent(),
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
    );
  }

  /// Konten Utama Dashboard Petugas sesuai desain Figma
  Widget _buildAdminDashboardContent() {
    final double topPadding = MediaQuery.of(context).padding.top;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Stack(
        children: [
          // 1. HEADER: Background gradient pink (pink muda di atas ke dusty rose/pink tua di bawah)
          Container(
            width: double.infinity,
            height: topPadding + 145,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFE89BA8), // pink muda
                  Color(0xFFBD4560), // dusty rose/pink tua
                ],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat datang di Dashboard Petugas',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withAlpha(240),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Ayu Rahma',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Body putih di bawahnya dengan sudut atas melengkung (radius sekitar 30) yang menimpa sedikit bagian bawah header
          Container(
            margin: EdgeInsets.only(top: topPadding + 105),
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 2. KARTU STATISTIK UTAMA (full width)
                _buildMainStatCard(),

                const SizedBox(height: 14),

                // 3. DUA KARTU STATISTIK KECIL (Row, sama lebar, ada jarak di antaranya)
                _buildSmallStatCards(),

                const SizedBox(height: 24),

                // 4. MENU (Row 3 item, rata dengan jarak sama)
                _buildMenuItems(context),

                const SizedBox(height: 28),

                // 5. AKTIVITAS TERBARU
                Text(
                  'Aktivitas Terbaru',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF444444),
                  ),
                ),

                const SizedBox(height: 12),

                _buildActivityList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 2. KARTU STATISTIK UTAMA (full width)
  /// Card putih rounded, border pink tipis, shadow lembut
  /// Kiri: angka "128" (bold, warna pink tua/maroon, sangat besar) dan di bawahnya "Pasien Skrining Bulan Ini" (bold, abu-abu gelap)
  /// Kanan: ilustrasi wanita memeluk hati dengan Image.asset('assets/images/onboarding_4.png'), lebar sekitar 110, fit: BoxFit.contain
  Widget _buildMainStatCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _cardBorderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withAlpha(14),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '128',
                  style: GoogleFonts.poppins(
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                    color: _magenta,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Pasien Skrining Bulan Ini',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF444444),
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Image.asset(
            'assets/images/onboarding_4.png',
            width: 110,
            height: 95,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }

  /// 3. DUA KARTU STATISTIK KECIL (Row, sama lebar, ada jarak di antaranya)
  /// Kiri: angka "32" dan teks "Artikel Edukasi Terbit"
  /// Kanan: angka "86" dan teks "Postingan Komunitas"
  /// Gaya sama seperti kartu utama: putih, rounded, border pink tipis, shadow. Angka bold pink tua besar, teks bold abu-abu gelap, rata kiri
  Widget _buildSmallStatCards() {
    return Row(
      children: [
        Expanded(
          child: _buildSmallStatCard(
            value: '32',
            label: 'Artikel Edukasi Terbit',
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _buildSmallStatCard(
            value: '86',
            label: 'Postingan Komunitas',
          ),
        ),
      ],
    );
  }

  Widget _buildSmallStatCard({
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withAlpha(14),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: _magenta,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF444444),
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }

  /// 4. MENU (Row 3 item, rata dengan jarak sama)
  /// Setiap item berupa kotak persegi (AspectRatio 1:1) dengan border radius rounded dan shadow lembut,
  /// berisi gambar ilustrasi (fit: BoxFit.cover, dibungkus ClipRRect dengan radius sama),
  /// dan label di bawahnya (bold, abu-abu gelap, center, maksimal 2 baris)
  Widget _buildMenuItems(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _AdminMenuCard(
            label: 'Pasien Skrining',
            imageAsset: 'assets/images/ilustrasi_skrining.png',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const PetugasPasienScreen(),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _AdminMenuCard(
            label: 'Tambah Edukasi',
            imageAsset: 'assets/images/ilustrasi_edukasi.png',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const KelolaArtikelScreen(),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _AdminMenuCard(
            label: 'Komunitas',
            imageAsset: 'assets/images/ilustrasi_komunitas.png',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const KelolaKomunitasScreen(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// 5. AKTIVITAS TERBARU
  /// Daftar 5 card (non-scrollable sendiri, ikut scroll halaman utama), jarak antar card sekitar 10 px.
  /// Tiap card putih rounded dengan border pink tipis, berisi:
  /// - Kiri: ikon kecil bunga/lotus pink Image.asset('assets/images/petugas_aktivitas.png'), ukuran sekitar 40
  /// - Kanan: baris 1 judul bold hitam, baris 2 teks kecil merah/pink "Hasil : Beresiko - 10 Menit yang lalu"
  Widget _buildActivityList() {
    const activities = [
      'Skrining baru - Carmenita Lestari',
      'Skrining baru - Dewi Anggraeni',
      'Skrining baru - Ratna Sari',
      'Skrining baru - Yuni Kartika',
      'Skrining baru - Siti Rahma',
    ];

    return Column(
      children: activities.map((title) => _buildActivityCard(title)).toList(),
    );
  }

  Widget _buildActivityCard(String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorderColor, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withAlpha(10),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/images/petugas_aktivitas.png',
            width: 40,
            height: 40,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Hasil : Beresiko - 10 Menit yang lalu',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFD32F2F),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Bottom Navigation Bar Admin (Hanya 2 Tab: Beranda dan Profil)
  Widget _buildAdminBottomNavigationBar() {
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
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildAdminNavItem(index: 0, label: 'Beranda', icon: Icons.home_rounded),
            _buildAdminNavItem(index: 1, label: 'Profil', icon: Icons.person_outline_rounded),
          ],
        ),
      ),
    );
  }

  /// Item Navigasi Bawah dengan Pill Highlighted untuk Item Aktif
  Widget _buildAdminNavItem({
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
        debugPrint('Admin navigasi ke tab: $label (index: $index)');
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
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
                color: isActive ? AppColors.textMaroon : const Color(0xFF8E8E93),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget Menu Petugas dengan efek scale AnimatedScale (0.95 saat ditekan)
class _AdminMenuCard extends StatefulWidget {
  final String label;
  final String imageAsset;
  final VoidCallback onTap;

  const _AdminMenuCard({
    required this.label,
    required this.imageAsset,
    required this.onTap,
  });

  @override
  State<_AdminMenuCard> createState() => _AdminMenuCardState();
}

class _AdminMenuCardState extends State<_AdminMenuCard> {
  double _scale = 1.0;
  bool _isNavigating = false;

  void _onTapDown(TapDownDetails details) {
    if (_isNavigating) return;
    setState(() => _scale = 0.95);
  }

  void _onTapUp(TapUpDetails details) {
    if (_isNavigating) return;
    setState(() => _scale = 1.0);
    _isNavigating = true;
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        widget.onTap();
        _isNavigating = false;
      }
    });
  }

  void _onTapCancel() {
    if (mounted) setState(() => _scale = 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AspectRatio(
              aspectRatio: 1.0,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF3CBD4), width: 1.0),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD9536B).withAlpha(16),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.asset(
                    widget.imageAsset,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF444444),
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Type alias untuk kompatibilitas nama file dan kelas PetugasBerandaScreen
typedef PetugasBerandaScreen = AdminBerandaScreen;
