import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../screens/kelola_artikel_screen.dart';
import '../screens/kelola_komunitas_screen.dart';
import '../screens/petugas_pasien_detail_screen.dart';
import '../screens/petugas_pasien_screen.dart';
import '../screens/profil_screen.dart';
import '../services/artikel_service.dart';
import '../services/community_service.dart';
import '../services/pasien_skrining_service.dart';
import '../services/skrining_repository.dart';
import '../utils/skrining_helper.dart';
import '../theme/app_colors.dart';
import '../services/auth_service.dart';
import 'admin_route_guard.dart';

/// Halaman Beranda Admin ("Dashboard Petugas")
///
/// Halaman ini hanya diperuntukkan bagi petugas/admin B-Care.
/// Dilindungi oleh [AdminRouteGuard] agar user biasa tidak dapat mengaksesnya.
class AdminBerandaScreen extends StatefulWidget {
  final SkriningRepository? repository;

  const AdminBerandaScreen({
    super.key,
    this.repository,
  });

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
  late final SkriningRepository _repository;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? SkriningRepository();
    PasienSkriningService.instance.addListener(_onSkriningDataChanged);
  }

  @override
  void dispose() {
    PasienSkriningService.instance.removeListener(_onSkriningDataChanged);
    super.dispose();
  }

  void _onSkriningDataChanged() {
    if (mounted) setState(() {});
  }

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
              isAdmin: true,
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

  /// Fungsi pull-to-refresh: pemuatan ulang data skrining dan menampilkan SnackBar
  Future<void> _handleRefresh() async {
    await PasienSkriningService.instance.refresh();
    try {
      if (mounted) {
        await context.read<ArtikelService>().refresh();
        await context.read<CommunityService>().refresh();
      }
    } catch (_) {}
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Data diperbarui',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          backgroundColor: const Color(0xFFBD4560),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  /// Konten Utama Dashboard Petugas sesuai desain Figma
  Widget _buildAdminDashboardContent() {
    final double topPadding = MediaQuery.of(context).padding.top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      // RefreshIndicator langsung membungkus scroll view — tidak ada Stack/lapisan
      // tetap di belakangnya. Header gradient ada di dalam scroll (posisi awal
      // selalu di paling atas) sehingga tidak pernah ada garis sambungan.
      child: RefreshIndicator(
        color: const Color(0xFFBD4560),
        backgroundColor: Colors.white,
        strokeWidth: 3,
        displacement: 56,
        edgeOffset: topPadding + 8,
        onRefresh: _handleRefresh,
        child: SingleChildScrollView(
          // ClampingScrollPhysics: konten diam di tempat saat ditarik dari posisi
          // paling atas — tidak ada geseran atau celah putih di atas header.
          // AlwaysScrollableScrollPhysics memastikan RefreshIndicator selalu bisa
          // dipicu meski konten lebih pendek dari tinggi layar.
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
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
                          AuthService.activeUserName != 'Pengguna'
                              ? AuthService.activeUserName
                              : 'Petugas B-Care',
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
        ),
      ),
    );
  }


  /// 2. KARTU STATISTIK UTAMA (full width)
  /// Gaya kartu disamakan dengan kartu hero di beranda_screen.dart user:
  /// - Radius 20, gradasi horizontal (#FEFAFB ke #FFE1E7), border 1 dp #F6DCE3, shadow lembut, tinggi ~150 dp
  /// - Ilustrasi wanita pita Image.asset('assets/images/ilus_wanita_pita.png'), sisi kanan, setinggi kartu, ClipRRect sama persis
  /// - Teks tetap di kiri: "128" dan "Pasien Skrining Bulan Ini", kolom teks dibatasi maksimal 165 dp
  Widget _buildMainStatCard() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 150),
      height: 150,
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
            color: _primaryPink.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Konten teks di sebelah kiri, lebar maksimal 165 dp
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 165),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${PasienSkriningService.instance.countBulanIni}',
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
              ),
            ),

            // Ilustrasi wanita pita di sisi kanan kartu setinggi kartu, ClipRRect dengan radius kartu
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: IgnorePointer(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/images/ilus_wanita_pita.png',
                    height: 150,
                    fit: BoxFit.contain,
                    alignment: Alignment.centerRight,
                    errorBuilder: (context, error, stackTrace) => Image.asset(
                      'assets/images/ilus_wanita_pita.png.png',
                      height: 150,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerRight,
                      errorBuilder: (ctx, err, stack) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 3. DUA KARTU STATISTIK KECIL (Row, sama lebar, ada jarak di antaranya)
  /// Kiri: jumlah artikel terbit dan teks "Artikel Edukasi Terbit"
  /// Kanan: jumlah postingan komunitas dan teks "Postingan Komunitas"
  /// Gaya sama seperti kartu utama: putih, rounded, border pink tipis, shadow. Angka bold pink tua besar, teks bold abu-abu gelap, rata kiri
  Widget _buildSmallStatCards() {
    final artikelService = context.watch<ArtikelService>();
    final communityService = context.watch<CommunityService>();

    return Row(
      children: [
        Expanded(
          child: _buildSmallStatCard(
            value: '${artikelService.jumlahDipublikasikan}',
            label: 'Artikel Edukasi Terbit',
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _buildSmallStatCard(
            value: '${communityService.jumlahPostingan}',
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

  /// 4. MENU (Row 3 item, susunan 3 kartu sejajar seperti di beranda user)
  Widget _buildMenuItems(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AdminMenuCard(
          label: 'Pasien Skrining',
          imageAsset: 'assets/images/ic_menu_skrining.png',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PetugasPasienScreen(repository: _repository),
              ),
            );
          },
        ),
        _AdminMenuCard(
          label: 'Tambah Edukasi',
          imageAsset: 'assets/images/ic_menu_edukasi.png',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const KelolaArtikelScreen(),
              ),
            );
          },
        ),
        _AdminMenuCard(
          label: 'Komunitas',
          imageAsset: 'assets/images/ic_menu_komunitas.png',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const KelolaKomunitasScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  /// 5. AKTIVITAS TERBARU
  /// Diturunkan dari single source of truth data skrining Firebase (streamSemuaPasien, maksimal 5 item terbaru).
  /// Tiap card putih rounded dengan border pink tipis, berisi:
  /// - Kiri: ikon bunga/lotus pink Image.asset('assets/images/petugas_aktivitas.png'), ukuran sekitar 40
  /// - Kanan: baris 1 judul bold hitam ('Skrining baru - {nama}'),
  ///   baris 2 status hasil (Stadium Lanjut / Stadium Awal) & tanggal (dd-MM-yyyy).
  /// - Tap: membuka detail skrining pasien yang bersangkutan (kembaliKeBeranda = false).
  Widget _buildActivityList() {
    return StreamBuilder<List<SkriningPasien>>(
      stream: _repository.streamSemuaPasien(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: _primaryPink,
                ),
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          final errorMsg = snapshot.error?.toString() ??
              'Tidak dapat memuat data skrining. Pastikan akun Anda memiliki izin petugas.';
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF9FB),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _cardBorderColor, width: 1.0),
            ),
            child: Center(
              child: Text(
                errorMsg,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFF888888),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        }

        final list = snapshot.data ?? [];
        if (list.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF9FB),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _cardBorderColor, width: 1.0),
            ),
            child: Center(
              child: Text(
                'Belum ada aktivitas skrining',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: const Color(0xFF888888),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        }

        final activities = list.take(5).toList();

        return Column(
          children: activities.map((item) => _buildActivityCard(item)).toList(),
        );
      },
    );
  }

  Widget _buildActivityCard(SkriningPasien item) {
    final riwayat = item.riwayat;
    final info = SkriningHasilInfo.fromBerisiko(riwayat.berisiko);
    final statusLabel = info.label;
    final statusColor = info.badgeColor;

    final rawNama = riwayat.nama.trim();
    final nama = rawNama.isNotEmpty ? rawNama : 'Pengguna';
    final tanggalStr = riwayat.tanggalFormatted;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PetugasPasienDetailScreen(
                  riwayat: riwayat,
                  kembaliKeBeranda: false,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                        'Skrining baru - $nama',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text.rich(
                        TextSpan(
                          text: 'Hasil : ',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF757575),
                          ),
                          children: [
                            TextSpan(
                              text: statusLabel,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: statusColor,
                              ),
                            ),
                            TextSpan(
                              text: ' - $tanggalStr',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF757575),
                              ),
                            ),
                          ],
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
/// Gaya sama persis dengan kartu menu di beranda_screen.dart user:
/// - Ukuran 85 x 85 dp, radius 14, gradasi #FFF6F7 ke #FFEAEE, border 1 dp #F6DCE2, shadow lembut
/// - Ikon BoxFit.contain dengan padding 6 dp
/// - Label maxLines 2, center, lebar 85 dp, font Poppins 13 w600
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
        child: SizedBox(
          width: 85,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 85,
                height: 85,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFF6F7), Color(0xFFFFEAEE)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFF6DCE2), width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD9536B).withValues(alpha: 0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(6),
                child: Image.asset(
                  widget.imageAsset,
                  fit: BoxFit.contain,
                  errorBuilder: (ctx, err, stack) => const Icon(
                    Icons.favorite,
                    color: Color(0xFFD9536B),
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: 85,
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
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

/// Type alias untuk kompatibilitas nama file dan kelas PetugasBerandaScreen
typedef PetugasBerandaScreen = AdminBerandaScreen;
