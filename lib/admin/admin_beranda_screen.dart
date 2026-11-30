import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/pasien_skrining_model.dart';
import '../screens/kelola_artikel_screen.dart';
import '../screens/kelola_komunitas_screen.dart';
import '../screens/login_screen.dart';
import '../screens/petugas_pasien_detail_screen.dart';
import '../screens/petugas_pasien_screen.dart';
import '../screens/profil_screen.dart';
import '../widgets/konfirmasi_keluar_dialog.dart';
import '../services/admin_user_service.dart';
import '../services/artikel_service.dart';
import '../services/auth_service.dart';
import '../services/community_service.dart';
import '../services/pasien_skrining_service.dart';
import '../services/skrining_repository.dart';
import '../services/skrining_statistik_service.dart';
import '../services/user_service.dart';
import '../theme/app_colors.dart';
import '../widgets/artikel_common.dart';
import 'admin_constants.dart';
import 'admin_laporan_screen.dart';
import 'admin_route_guard.dart';
import 'manajemen_pengguna_screen.dart';

/// Halaman Dashboard Admin & Petugas B-CARE
class AdminBerandaScreen extends StatefulWidget {
  final SkriningRepository? repository;

  const AdminBerandaScreen({super.key, this.repository});

  @override
  State<AdminBerandaScreen> createState() => _AdminBerandaScreenState();
}

class _AdminBerandaScreenState extends State<AdminBerandaScreen> {
  int _selectedNavIndex = 0;
  bool _isExitDialogShowing = false;
  late final SkriningRepository _repository;

  // State untuk interaksi grafik tren mingguan
  bool _isWeeklyView = false;
  int _selectedMonthIndex = 5; // Index 0 s.d. 5 dari 6 bulan terakhir (default: bulan terbaru/terakhir)

  SkriningRepository get repository => _repository;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? SkriningRepository();
    PasienSkriningService.instance.addListener(_onDataChanged);
    AdminUserService.instance.addListener(_onDataChanged);
    UserService.instance.addListener(_onDataChanged);
    SkriningStatistikService.instance.addListener(_onDataChanged);
  }

  @override
  void dispose() {
    PasienSkriningService.instance.removeListener(_onDataChanged);
    AdminUserService.instance.removeListener(_onDataChanged);
    UserService.instance.removeListener(_onDataChanged);
    SkriningStatistikService.instance.removeListener(_onDataChanged);
    super.dispose();
  }

  void _onDataChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _handleRefresh() async {
    final artikelService = context.read<ArtikelService>();
    final communityService = context.read<CommunityService>();

    await PasienSkriningService.instance.refresh();
    await AdminUserService.instance.fetchUsers(notify: false);
    await SkriningStatistikService.instance.refresh();

    try {
      await artikelService.refresh();
      await communityService.refresh();
    } catch (_) {}

    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Data dashboard diperbarui',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          backgroundColor: AdminColors.primary,
          duration: const Duration(seconds: 1),
        ),
      );
  }

  void _showNotificationSheet() {
    final berisikoList = PasienSkriningService.instance.semuaPasien
        .where((p) => p.berisiko)
        .toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pemberitahuan Sistem',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AdminColors.textDark,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AdminColors.statusRedBg,
                      borderRadius: BorderRadius.circular(AdminRadius.pill),
                    ),
                    child: Text(
                      '${berisikoList.length} Penting',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AdminColors.statusRed,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (berisikoList.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      'Tidak ada notifikasi penting saat ini.',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        color: AdminColors.textMuted,
                      ),
                    ),
                  ),
                )
              else
                ...berisikoList.take(3).map((item) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AdminColors.statusRedBg,
                      borderRadius: BorderRadius.circular(
                        AdminRadius.cardSmall,
                      ),
                      border: Border.all(color: AdminColors.statusRedBorder),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: AdminColors.statusRed,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Perlu Tinjauan: ${item.nama}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: AdminColors.statusRed,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Hasil estimasi AI menunjukkan Stadium Lanjut (Risiko Tinggi). Disarankan untuk segera divalidasi.',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: AdminColors.textBody,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PetugasPasienScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AdminRadius.pill),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Buka Semua Skrining',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleBackPress() async {
    if (_isExitDialogShowing) return;

    if (_selectedNavIndex != 0) {
      setState(() {
        _selectedNavIndex = 0;
      });
      return;
    }

    _isExitDialogShowing = true;
    try {
      final shouldLogout = await showKonfirmasiKeluar(context);
      if (shouldLogout && mounted) {
        await AuthService.logout();
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    } finally {
      _isExitDialogShowing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackPress();
      },
      child: AdminRouteGuard(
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
      ),
    );
  }

  Widget _buildAdminDashboardContent() {
    final double topPadding = MediaQuery.of(context).padding.top;
    final skriningService = PasienSkriningService.instance;
    final userService = UserService.instance;
    final artikelService = context.watch<ArtikelService>();

    final skriningStatsService = SkriningStatistikService.instance;
    final totalScreening = skriningStatsService.totalSkriningKeseluruhan;
    final awalCount = skriningStatsService.totalStadiumAwalKeseluruhan;
    final lanjutCount = skriningStatsService.totalStadiumLanjutKeseluruhan;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: RefreshIndicator(
        color: AdminColors.primary,
        backgroundColor: Colors.white,
        strokeWidth: 3,
        displacement: 40,
        edgeOffset: topPadding,
        onRefresh: _handleRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          child: Stack(
            children: [
              // Latar dekoratif lingkaran gradien pink lembut di pojok kiri atas
              const ArtikelTopBlobDecoration(),

              // Konten dashboard
              Padding(
                padding: EdgeInsets.fromLTRB(18, topPadding + 14, 18, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. HEADER DASHBOARD
                    _buildHeader(0),

                    const SizedBox(height: 14),

                    // 2. STATISTIK UTAMA (TOTAL PENGGUNA, ARTIKEL EDUKASI, TOTAL SKRINING FULL WIDTH)
                    _buildMainStatisticsGrid(
                      totalUsers: userService.total,
                      totalScreening: totalScreening,
                      stadiumAwal: awalCount,
                      stadiumLanjut: lanjutCount,
                      totalArticles: artikelService.jumlahDipublikasikan,
                    ),

                    const SizedBox(height: 12),

                    // 3. GRAFIK STATISTIK TREN SKRINING AI (BULANAN)
                    _buildScreeningTrendChart(),

                    const SizedBox(height: 16),

                    // 4. MENU AKSES CEPAT (QUICK ACTIONS GRID - 5 MENU)
                    Text(
                      'Menu Akses Cepat',
                      style: GoogleFonts.poppins(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: AdminColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildQuickActionsGrid(),

                    const SizedBox(height: 18),

                    // 5. AKTIVITAS TERBARU
                    _buildRecentActivitiesSection(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 1. HEADER DASHBOARD (SEPERTI HEADER HOME FEED PASIEN)
  Widget _buildHeader(int needReviewCount) {
    final adminName = AuthService.activeUserName != 'Pengguna'
        ? AuthService.activeUserName
        : 'Admin B-CARE';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Identitas & Salam
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Selamat datang,',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: AdminColors.textMuted,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                adminName,
                style: GoogleFonts.poppins(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: AdminColors.primary,
                  letterSpacing: -0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 1),
              Text(
                'Kelola dan pantau aktivitas B-CARE',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: AdminColors.textMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),

        // Aksi Kanan: Hanya Ikon Lonceng Notifikasi Saja
        InkWell(
          onTap: _showNotificationSheet,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.notifications_rounded,
                  color: AdminColors.primary,
                  size: 28,
                ),
                if (needReviewCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: AdminColors.statusRed,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// 2. STATISTIK UTAMA (TOTAL PENGGUNA, ARTIKEL EDUKASI, TOTAL SKRINING FULL WIDTH)
  Widget _buildMainStatisticsGrid({
    required int totalUsers,
    required int totalScreening,
    required int stadiumAwal,
    required int stadiumLanjut,
    required int totalArticles,
  }) {
    return Column(
      children: [
        // Baris atas: dua kartu sejajar sama lebar (Total Pengguna & Artikel Edukasi)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildMetricClickableCard(
                  title: 'Total Pengguna',
                  value: '$totalUsers',
                  subtitle: 'Pengguna terdaftar',
                  icon: Icons.people_alt_rounded,
                  iconColor: AdminColors.primary,
                  bgColor: AdminColors.tint,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ManajemenPenggunaScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricClickableCard(
                  title: 'Artikel Edukasi',
                  value: '$totalArticles',
                  subtitle: 'Artikel terbit',
                  icon: Icons.article_rounded,
                  iconColor: AdminColors.statusGreen,
                  bgColor: AdminColors.statusGreenBg,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const KelolaArtikelScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Di bawahnya: satu kartu "Total Skrining" selebar penuh
        _buildTotalSkriningFullCard(
          totalScreening: totalScreening,
          stadiumAwal: stadiumAwal,
          stadiumLanjut: stadiumLanjut,
        ),
      ],
    );
  }

  /// Kartu Total Skrining selebar penuh dengan rincian Stadium Awal & Lanjut di sisi kanan
  Widget _buildTotalSkriningFullCard({
    required int totalScreening,
    required int stadiumAwal,
    required int stadiumLanjut,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AdminRadius.card),
        border: Border.all(
          color: AdminColors.border,
          width: 1.1,
        ),
        boxShadow: AdminShadows.subtle,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AdminRadius.card),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const PetugasPasienScreen(),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Sisi Kiri: Ikon, angka total, label "Total Skrining", subteks "Pemeriksaan AI"
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AdminColors.statusBlueBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.medical_services_rounded,
                          color: AdminColors.statusBlue,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$totalScreening',
                              style: GoogleFonts.poppins(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AdminColors.primary,
                                height: 1.1,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Total Skrining',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AdminColors.textDark,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Pemeriksaan AI',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: AdminColors.textMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),

                // Sisi Kanan: dua label ditumpuk atas-bawah dengan jarak kecil, lebar kolom sekitar 128
                SizedBox(
                  width: 128,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Stadium Awal: latar #FCE4EA, teks #7A2A45
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFCE4EA),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Stadium Awal',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF7A2A45),
                              ),
                            ),
                            Text(
                              '$stadiumAwal',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF7A2A45),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 5),
                      // Stadium Lanjut: latar #7A2A45, teks putih
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7A2A45),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Stadium Lanjut',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '$stadiumLanjut',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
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

  Widget _buildMetricClickableCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AdminRadius.card),
        border: Border.all(
          color: AdminColors.border,
          width: 1.1,
        ),
        boxShadow: AdminShadows.subtle,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AdminRadius.card),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(icon, color: iconColor, size: 18),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: AdminColors.textSubtle,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AdminColors.primary,
                        height: 1.1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: AdminColors.textDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AdminColors.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 3. GRAFIK STATISTIK TREN SKRINING (6 BULAN ATAU PER MINGGU)
  Widget _buildScreeningTrendChart() {
    final stats = SkriningStatistikService.instance.hitungStatistik(
      periode: PeriodeFilter.enamBulan,
    );
    final bulananList = stats.trenBulanan;

    // Pastikan selected index valid di dalam rentang bulanan (0 .. length - 1)
    if (_selectedMonthIndex >= bulananList.length) {
      _selectedMonthIndex = bulananList.isNotEmpty ? bulananList.length - 1 : 0;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AdminRadius.card),
        border: Border.all(color: AdminColors.border, width: 1.2),
        boxShadow: AdminShadows.subtle,
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        child: _isWeeklyView
            ? _buildWeeklyTrendView(bulananList)
            : _buildMonthlyTrendView(stats, bulananList),
      ),
    );
  }

  /// Tampilan 1: Grafik Garis 6 Bulan Terakhir
  Widget _buildMonthlyTrendView(
    SkriningStatistikResult stats,
    List<BulananTrenItem> bulananList,
  ) {
    final trendValues = bulananList.map((b) => b.count.toDouble()).toList();
    final xLabels = bulananList.map((b) => b.label).toList();
    final periodSummary =
        '${stats.totalSkrining} skrining dalam 6 bulan terakhir';
    final isEmpty = stats.isEmpty || trendValues.every((v) => v == 0);

    return Column(
      key: const ValueKey('monthly_trend_view'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tren Skrining',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AdminColors.textDark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    periodSummary,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      color: AdminColors.statusGreen,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'Ketuk bulan untuk melihat per minggu',
                    style: GoogleFonts.poppins(
                      fontSize: 9.5,
                      color: AdminColors.textMuted,
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        if (isEmpty)
          const SizedBox(
            height: 90,
            child: Center(
              child: Text(
                'Belum ada data',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AdminColors.textMuted,
                ),
              ),
            ),
          )
        else ...[
          // Area Sentuh Titik pada Grafik
          LayoutBuilder(
            builder: (context, constraints) {
              final double chartWidth = constraints.maxWidth;
              const double chartHeight = 90.0;
              final int count = trendValues.length;

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) {
                  if (count == 0) return;
                  final double dx = details.localPosition.dx;
                  final double segmentWidth = chartWidth / count;
                  int tappedIndex = (dx / segmentWidth).floor();
                  if (tappedIndex < 0) tappedIndex = 0;
                  if (tappedIndex >= count) tappedIndex = count - 1;
                  _switchToWeeklyView(tappedIndex);
                },
                child: SizedBox(
                  height: chartHeight,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _TrendChartPainter(
                      values: trendValues,
                      lineColor: AdminColors.primary,
                      fillGradientStart: AdminColors.primarySoft.withValues(
                        alpha: 0.35,
                      ),
                      fillGradientEnd:
                          AdminColors.primary.withValues(alpha: 0.02),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 6),

          // Label Sumbu X yang dapat diketuk
          Row(
            children: bulananList.asMap().entries.map((entry) {
              final idx = entry.key;
              final b = entry.value;

              return Expanded(
                child: InkWell(
                  onTap: () => _switchToWeeklyView(idx),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Center(
                      child: Text(
                        b.label,
                        style: GoogleFonts.poppins(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: AdminColors.primaryDark,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  /// Tampilan 2: Grafik Garis Per Minggu untuk Bulan Terpilih
  Widget _buildWeeklyTrendView(List<BulananTrenItem> bulananList) {
    if (bulananList.isEmpty) {
      return const SizedBox.shrink();
    }

    final currentMonthItem = bulananList[_selectedMonthIndex];
    final weeklyResult = SkriningStatistikService.instance.hitungTrenMingguan(
      year: currentMonthItem.year,
      month: currentMonthItem.month,
    );

    final trendValues =
        weeklyResult.trenMingguan.map((w) => w.count.toDouble()).toList();
    final xLabels = weeklyResult.trenMingguan.map((w) => w.label).toList();
    final isEmpty = weeklyResult.isEmpty;

    final bool canPrev = _selectedMonthIndex > 0;
    final bool canNext = _selectedMonthIndex < bulananList.length - 1;

    return Column(
      key: ValueKey('weekly_trend_view_${weeklyResult.year}_${weeklyResult.month}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Baris Header: Judul + Tombol Kembali "< 6 bulan" di kanan atas
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Tren Skrining',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AdminColors.textDark,
              ),
            ),
            InkWell(
              onTap: () {
                setState(() {
                  _isWeeklyView = false;
                });
              },
              borderRadius: BorderRadius.circular(AdminRadius.pill),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AdminColors.tint,
                  borderRadius: BorderRadius.circular(AdminRadius.pill),
                  border: Border.all(color: AdminColors.border, width: 0.9),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.arrow_back_ios_rounded,
                      size: 10,
                      color: AdminColors.primaryDark,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '6 bulan',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AdminColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),

        // Navigasi Bulan: Panah kiri & kanan, di tengahnya Nama Bulan + Tahun dan Subteks "N skrining, per minggu"
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Panah Kiri (Bulan Sebelumnya)
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              icon: Icon(
                Icons.chevron_left_rounded,
                size: 24,
                color: canPrev ? AdminColors.primaryDark : const Color(0xFFD4D4D4),
              ),
              onPressed: canPrev
                  ? () {
                      setState(() {
                        _selectedMonthIndex--;
                      });
                    }
                  : null,
            ),

            // Keterangan Bulan & Jumlah Skrining
            Expanded(
              child: Column(
                children: [
                  Text(
                    weeklyResult.namaBulan,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AdminColors.primary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${weeklyResult.totalBulan} skrining, per minggu',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: AdminColors.statusGreen,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Panah Kanan (Bulan Berikutnya)
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              icon: Icon(
                Icons.chevron_right_rounded,
                size: 24,
                color: canNext ? AdminColors.primaryDark : const Color(0xFFD4D4D4),
              ),
              onPressed: canNext
                  ? () {
                      setState(() {
                        _selectedMonthIndex++;
                      });
                    }
                  : null,
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Konten Grafik atau Keterangan Belum Ada Skrining
        if (isEmpty)
          Container(
            height: 90,
            alignment: Alignment.center,
            child: Text(
              'Belum ada skrining pada bulan ini',
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: AdminColors.textMuted,
              ),
            ),
          )
        else ...[
          SizedBox(
            height: 90,
            width: double.infinity,
            child: CustomPaint(
              painter: _TrendChartPainter(
                values: trendValues,
                lineColor: AdminColors.primary,
                fillGradientStart: AdminColors.primarySoft.withValues(
                  alpha: 0.35,
                ),
                fillGradientEnd: AdminColors.primary.withValues(alpha: 0.02),
              ),
            ),
          ),
          const SizedBox(height: 6),

          // Label Sumbu X per Minggu (M1 .. M4/M5)
          Row(
            children: weeklyResult.trenMingguan.map((item) {
              return Expanded(
                child: Center(
                  child: Tooltip(
                    message: '${item.startDay}-${item.endDay}: ${item.count} skrining',
                    child: Text(
                      item.label,
                      style: GoogleFonts.poppins(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w500,
                        color: AdminColors.textMuted,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  void _switchToWeeklyView(int index) {
    setState(() {
      _selectedMonthIndex = index;
      _isWeeklyView = true;
    });
  }

  /// 4. MENU AKSES CEPAT (QUICK ACTIONS GRID - 5 MENU DALAM GRID 3 KOLOM)
  Widget _buildQuickActionsGrid() {
    return Column(
      children: [
        // Baris Pertama: 3 Kolom
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _AdminMenuGridCard(
                  label: 'Manajemen\nPengguna',
                  icon: Icons.manage_accounts_rounded,
                  color: AdminColors.primary,
                  bgColor: AdminColors.tint,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ManajemenPenggunaScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _AdminMenuGridCard(
                  label: 'Hasil\nSkrining AI',
                  icon: Icons.fact_check_rounded,
                  color: AdminColors.statusGreen,
                  bgColor: AdminColors.statusGreenBg,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PetugasPasienScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _AdminMenuGridCard(
                  label: 'Manajemen\nEdukasi',
                  icon: Icons.menu_book_rounded,
                  imageAsset: 'assets/images/ic_menu_edukasi.png',
                  color: const Color(0xFFF57C00),
                  bgColor: const Color(0xFFFFF3E0),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const KelolaArtikelScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Baris Kedua: 2 Menu + 1 Kotak Kosong (tanpa border, tanpa background)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _AdminMenuGridCard(
                  label: 'Manajemen\nKomunitas',
                  icon: Icons.forum_rounded,
                  imageAsset: 'assets/images/ic_menu_komunitas.png',
                  color: const Color(0xFF7B1FA2),
                  bgColor: const Color(0xFFF3E5F5),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const KelolaKomunitasScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _AdminMenuGridCard(
                  label: 'Laporan &\nStatistik',
                  icon: Icons.insights_rounded,
                  color: AdminColors.primaryDark,
                  bgColor: AdminColors.tint,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            const AdminLaporanScreen(showBackButton: true),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              // Kolom ketiga dibiarkan kosong
              const Expanded(
                child: SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Konversi data skrining Firestore (SkriningPasien) ke PasienSkriningModel
  /// untuk kebutuhan tampilan Aktivitas Terbaru dan navigasi detail pasien.
  PasienSkriningModel _konversiKePasienModel(SkriningPasien sp) {
    final r = sp.riwayat;

    // Ambil usia dari jawaban kuesioner no. 1 jika ada (tanpa nilai buatan)
    final rawUsia = r.jawaban[1]?.toString().trim() ?? '';
    final match = RegExp(r'\d+').firstMatch(rawUsia);
    final usia = match != null ? (int.tryParse(match.group(0)!) ?? 0) : 0;

    // Petakan jawaban kuesioner langsung dari dokumen Firestore
    final Map<int, String> convertedJawaban = {};
    r.jawaban.forEach((key, val) {
      if (val != null) {
        convertedJawaban[key] = val.toString();
      }
    });

    return PasienSkriningModel(
      id: r.id,
      nama: r.nama.trim().isNotEmpty ? r.nama.trim() : 'Pengguna',
      tanggal: r.tanggal,
      berisiko: r.berisiko,
      usia: usia,
      beratBadan: r.beratBadan ?? 0.0,
      tinggiBadan: r.tinggiBadan ?? 0.0,
      imt: r.nilaiIMT ?? 0.0,
      jawaban: convertedJawaban,
    );
  }

  /// 5. AKTIVITAS TERBARU (MAKSIMAL 5 DATA SKRINING TERBARU DARI CLOUD FIRESTORE)
  Widget _buildRecentActivitiesSection() {
    final rawList = SkriningStatistikService.instance.rawPasienList;

    // Pastikan terurut berdasarkan tanggal skrining terbaru dan ambil maksimal 5
    final sorted = List<SkriningPasien>.from(rawList)
      ..sort((a, b) => b.riwayat.tanggal.compareTo(a.riwayat.tanggal));
    final activities = sorted.take(5).map(_konversiKePasienModel).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Aktivitas Terbaru',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AdminColors.textDark,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PetugasPasienScreen(),
                  ),
                );
              },
              child: Text(
                'Lihat Semua',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: AdminColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (activities.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: AdminColors.cardBgLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AdminColors.border, width: 1.0),
            ),
            child: Center(
              child: Text(
                'Belum ada aktivitas skrining terbaru',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: AdminColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          )
        else
          Column(
            children: activities
                .map((item) => _buildActivityCard(item))
                .toList(),
          ),
      ],
    );
  }

  Widget _buildActivityCard(PasienSkriningModel item) {
    final statusLabel = item.berisiko ? 'Stadium Lanjut' : 'Stadium Awal';
    final statusColor = item.berisiko
        ? AdminColors.statusRed
        : AdminColors.statusGreen;
    final nama = item.nama.trim().isNotEmpty ? item.nama : 'Pengguna';
    final tanggalStr = item.tanggalFormatted;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminColors.border, width: 1.0),
        boxShadow: AdminShadows.subtle,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PetugasPasienDetailScreen(
                  pasien: item,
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
                  width: 38,
                  height: 38,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: AdminColors.tint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite,
                      color: AdminColors.primary,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Skrining baru - $nama',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AdminColors.textDark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: AdminColors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Bottom Navigation Bar Admin (2 Tab: Beranda dan Profil)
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
            _buildAdminNavItem(
              index: 0,
              label: 'Beranda',
              icon: Icons.home_rounded,
            ),
            _buildAdminNavItem(
              index: 1,
              label: 'Profil',
              icon: Icons.person_outline_rounded,
            ),
          ],
        ),
      ),
    );
  }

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
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AdminColors.secondaryPink : Colors.transparent,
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

/// Custom Card untuk Grid Menu Akses Cepat dengan efek AnimatedScale & Tinggi Seragam
class _AdminMenuGridCard extends StatefulWidget {
  final String label;
  final IconData icon;
  final String? imageAsset;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const _AdminMenuGridCard({
    required this.label,
    required this.icon,
    this.imageAsset,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  State<_AdminMenuGridCard> createState() => _AdminMenuGridCardState();
}

class _AdminMenuGridCardState extends State<_AdminMenuGridCard> {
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
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AdminColors.border, width: 1.1),
            boxShadow: AdminShadows.subtle,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: widget.bgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(7),
                child: widget.imageAsset != null
                    ? Image.asset(
                        widget.imageAsset!,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(widget.icon, color: widget.color, size: 22),
                      )
                    : Icon(widget.icon, color: widget.color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                widget.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AdminColors.textDark,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom Painter untuk Menggambar Grafik Tren Skrining yang Modern & Elegan
class _TrendChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final Color fillGradientStart;
  final Color fillGradientEnd;

  _TrendChartPainter({
    required this.values,
    required this.lineColor,
    required this.fillGradientStart,
    required this.fillGradientEnd,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final double maxVal = values.reduce(
      (curr, next) => curr > next ? curr : next,
    );
    final double minVal = 0.0;
    final double range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    final double dx = size.width / (values.length - 1);
    final List<Offset> points = [];

    for (int i = 0; i < values.length; i++) {
      final double normalized = (values[i] - minVal) / range;
      final double y = size.height - (normalized * (size.height - 20)) - 10;
      final double x = i * dx;
      points.add(Offset(x, y));
    }

    // Grid garis horizontal halus
    final Paint gridPaint = Paint()
      ..color = const Color(0xFFF0F0F0)
      ..strokeWidth = 1.0;

    for (int i = 1; i <= 3; i++) {
      final double gridY = size.height * (i / 4);
      canvas.drawLine(Offset(0, gridY), Offset(size.width, gridY), gridPaint);
    }

    // Path kurva garis halus
    final Path path = Path();
    path.moveTo(points[0].dx, points[0].dy);

    for (int i = 0; i < points.length - 1; i++) {
      final Offset p0 = points[i];
      final Offset p1 = points[i + 1];
      final double cx = (p0.dx + p1.dx) / 2;
      path.cubicTo(cx, p0.dy, cx, p1.dy, p1.dx, p1.dy);
    }

    // Path untuk gradient area di bawah kurva
    final Path fillPath = Path.from(path);
    fillPath.lineTo(points.last.dx, size.height);
    fillPath.lineTo(points.first.dx, size.height);
    fillPath.close();

    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [fillGradientStart, fillGradientEnd],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    // Garis kurva utama
    final Paint linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    // Titik data (Dots) & Lingkaran Luar
    final Paint dotInnerPaint = Paint()..color = Colors.white;
    final Paint dotOuterPaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 4.5, dotInnerPaint);
      canvas.drawCircle(points[i], 4.5, dotOuterPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendChartPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.lineColor != lineColor;
  }
}

/// Type alias untuk kompatibilitas
typedef PetugasBerandaScreen = AdminBerandaScreen;
