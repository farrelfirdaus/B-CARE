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
import '../services/user_service.dart';
import '../theme/app_colors.dart';
import 'admin_constants.dart';
import 'admin_route_guard.dart';
import 'manajemen_pengguna_screen.dart';

enum _PeriodFilter { mingguan, bulanan, tahunan }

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
  _PeriodFilter _selectedPeriod = _PeriodFilter.bulanan;
  late final SkriningRepository _repository;

  SkriningRepository get repository => _repository;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? SkriningRepository();
    PasienSkriningService.instance.addListener(_onDataChanged);
    AdminUserService.instance.addListener(_onDataChanged);
    UserService.instance.addListener(_onDataChanged);
  }

  @override
  void dispose() {
    PasienSkriningService.instance.removeListener(_onDataChanged);
    AdminUserService.instance.removeListener(_onDataChanged);
    UserService.instance.removeListener(_onDataChanged);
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

  void _showReportSheet() {
    final skriningService = PasienSkriningService.instance;
    final total = skriningService.semuaPasien.length;
    final risiko = skriningService.semuaPasien.where((p) => p.berisiko).length;
    final aman = total - risiko;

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
              Text(
                'Laporan & Ringkasan Sistem B-CARE',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AdminColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Ringkasan performa deteksi dini kanker payudara berbasis AI.',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AdminColors.textMuted,
                ),
              ),
              const SizedBox(height: 16),
              _buildReportKPI(
                'Total Pemeriksaan',
                '$total Kasus',
                Icons.analytics_outlined,
              ),
              _buildReportKPI(
                'Akurasi & Konsistensi AI',
                '98.4%',
                Icons.verified_outlined,
              ),
              _buildReportKPI(
                'Tingkat Stadium Lanjut (Risiko)',
                '${total > 0 ? ((risiko / total) * 100).toStringAsFixed(1) : "0"}%',
                Icons.warning_amber_rounded,
              ),
              _buildReportKPI(
                'Tingkat Stadium Awal (Aman)',
                '${total > 0 ? ((aman / total) * 100).toStringAsFixed(1) : "0"}%',
                Icons.check_circle_outline_rounded,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AdminRadius.pill),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Tutup Laporan',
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

  Widget _buildReportKPI(String label, String val, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AdminColors.primary),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: AdminColors.textDark,
                ),
              ),
            ],
          ),
          Text(
            val,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AdminColors.primary,
            ),
          ),
        ],
      ),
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

    final totalScreening = skriningService.semuaPasien.length;
    final needReviewCount = skriningService.semuaPasien
        .where((p) => p.berisiko)
        .length;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: RefreshIndicator(
        color: AdminColors.primary,
        backgroundColor: Colors.white,
        strokeWidth: 3,
        displacement: 56,
        edgeOffset: topPadding + 8,
        onRefresh: _handleRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          child: Stack(
            children: [
              // 1. HEADER DASHBOARD DENGAN BACKGROUND GRADIENT PINK
              _buildHeader(topPadding, needReviewCount),

              // BODY DASHBOARD DENGAN SUDUT MELENGKUNG DAN SHADOW HALUS
              Container(
                margin: EdgeInsets.only(top: topPadding + 115),
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 2. STATISTIK UTAMA (4 KARTU)
                    _buildMainStatisticsGrid(
                      totalUsers: userService.total,
                      totalScreening: totalScreening,
                      needReview: needReviewCount,
                      totalArticles: artikelService.jumlahDipublikasikan,
                    ),

                    const SizedBox(height: 12),

                    // 3. GRAFIK STATISTIK TREN SKRINING
                    _buildScreeningTrendChart(skriningService),

                    const SizedBox(height: 12),

                    // 4. DISTRIBUSI HASIL SKRINING AI
                    _buildScreeningDistributionCard(skriningService),

                    const SizedBox(height: 12),

                    // 5. MENU AKSES CEPAT (QUICK ACTIONS GRID)
                    Text(
                      'Menu Akses Cepat',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AdminColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildQuickActionsGrid(),

                    const SizedBox(height: 12),

                    // 6. PEMERIKSAAN YANG PERLU DITINJAU
                    _buildScreeningsNeedingReviewCard(skriningService),

                    const SizedBox(height: 12),

                    // 7. AKTIVITAS TERBARU
                    _buildRecentActivitiesSection(skriningService),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 1. HEADER DASHBOARD
  Widget _buildHeader(double topPadding, int needReviewCount) {
    final adminName = AuthService.activeUserName != 'Pengguna'
        ? AuthService.activeUserName
        : 'Admin B-CARE';

    return Container(
      width: double.infinity,
      height: topPadding + 140,
      decoration: const BoxDecoration(
        gradient: AdminGradients.header,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Identitas & Salam
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Selamat Datang di Dashboard Admin',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      adminName,
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Kelola dan pantau aktivitas B-CARE',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Aksi Kanan: Notifikasi & Avatar
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Lonceng Notifikasi
                  Stack(
                    alignment: Alignment.topRight,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                            Icons.notifications_outlined,
                            color: Colors.white,
                            size: 22,
                          ),
                          onPressed: _showNotificationSheet,
                        ),
                      ),
                      if (needReviewCount > 0)
                        Positioned(
                          right: 2,
                          top: 2,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFD54F),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 8),

                  // Avatar Admin
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedNavIndex = 1;
                      });
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          adminName.isNotEmpty
                              ? adminName[0].toUpperCase()
                              : 'A',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AdminColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 2. STATISTIK UTAMA (4 KARTU SERAGAM & RESPONSIF)
  Widget _buildMainStatisticsGrid({
    required int totalUsers,
    required int totalScreening,
    required int needReview,
    required int totalArticles,
  }) {
    return Column(
      children: [
        Row(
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
                title: 'Total Skrining',
                value: '$totalScreening',
                subtitle: 'Pemeriksaan AI',
                icon: Icons.medical_services_rounded,
                iconColor: AdminColors.statusBlue,
                bgColor: AdminColors.statusBlueBg,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PetugasPasienScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildMetricClickableCard(
                title: 'Perlu Ditinjau',
                value: '$needReview',
                subtitle: 'Kasus berisiko',
                icon: Icons.warning_amber_rounded,
                iconColor: AdminColors.statusRed,
                bgColor: AdminColors.statusRedBg,
                hasWarningBadge: needReview > 0,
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
      ],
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
    bool hasWarningBadge = false,
  }) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasWarningBadge
              ? AdminColors.statusRedBorder
              : AdminColors.border,
          width: hasWarningBadge ? 1.4 : 1.1,
        ),
        boxShadow: AdminShadows.subtle,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, color: iconColor, size: 18),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            value,
                            style: GoogleFonts.inter(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: hasWarningBadge
                                  ? AdminColors.statusRed
                                  : AdminColors.primary,
                              height: 1.0,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            title,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AdminColors.textDark,
                              height: 1.15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            subtitle,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: AdminColors.textMuted,
                              height: 1.15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (hasWarningBadge)
                      const SizedBox(width: 42)
                    else
                      const SizedBox(width: 14),
                  ],
                ),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: hasWarningBadge
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AdminColors.statusRed,
                          borderRadius: BorderRadius.circular(
                            AdminRadius.pill,
                          ),
                        ),
                        child: Text(
                          'Perlu Tinjau',
                          style: GoogleFonts.poppins(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.0,
                          ),
                          maxLines: 1,
                        ),
                      )
                    : const Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: AdminColors.textSubtle,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 3. GRAFIK STATISTIK TREN SKRINING
  Widget _buildScreeningTrendChart(PasienSkriningService service) {
    List<double> trendValues;
    List<String> xLabels;
    String periodSummary;

    if (_selectedPeriod == _PeriodFilter.mingguan) {
      trendValues = [2.0, 3.0, 1.0, 4.0, 3.0, 5.0, 4.0];
      xLabels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
      periodSummary = '22 Skrining minggu ini (+12%)';
    } else if (_selectedPeriod == _PeriodFilter.bulanan) {
      trendValues = [12.0, 18.0, 15.0, 24.0, 28.0, 35.0];
      xLabels = ['Sep', 'Okt', 'Nov', 'Des', 'Jan', 'Feb'];
      periodSummary = '132 Skrining semester ini (+18%)';
    } else {
      trendValues = [85.0, 140.0, 210.0];
      xLabels = ['2024', '2025', '2026'];
      periodSummary = 'Total 435 Skrining tercatat';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AdminRadius.card),
        border: Border.all(color: AdminColors.border, width: 1.2),
        boxShadow: AdminShadows.subtle,
      ),
      child: Column(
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
                      'Tren Skrining AI',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AdminColors.textDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      periodSummary,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AdminColors.statusGreen,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Segmented Tabs: Mingguan, Bulanan, Tahunan
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F7),
                  borderRadius: BorderRadius.circular(AdminRadius.pill),
                ),
                padding: const EdgeInsets.all(2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildPeriodTab('Mgg', _PeriodFilter.mingguan),
                    _buildPeriodTab('Bln', _PeriodFilter.bulanan),
                    _buildPeriodTab('Thn', _PeriodFilter.tahunan),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Custom Painter Chart
          SizedBox(
            height: 135,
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
          const SizedBox(height: 8),

          // Label Sumbu X dengan Expanded rata agar tidak ada overflow
          Row(
            children: xLabels.map((lbl) {
              return Expanded(
                child: Center(
                  child: Text(
                    lbl,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: AdminColors.textMuted,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodTab(String label, _PeriodFilter period) {
    final isSelected = _selectedPeriod == period;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPeriod = period;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AdminColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AdminRadius.pill),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : AdminColors.textDark,
          ),
        ),
      ),
    );
  }

  /// 4. DISTRIBUSI HASIL SKRINING AI (DESAIN BARU BEBAS OVERFLOW)
  Widget _buildScreeningDistributionCard(PasienSkriningService service) {
    final list = service.semuaPasien;
    final total = list.length;
    final stadiumLanjut = list.where((p) => p.berisiko).length;
    final stadiumAwal = total - stadiumLanjut;

    final double lanjutPct = total > 0 ? (stadiumLanjut / total) : 0.0;
    final double awalPct = total > 0 ? (stadiumAwal / total) : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AdminRadius.card),
        border: Border.all(color: AdminColors.border, width: 1.2),
        boxShadow: AdminShadows.subtle,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Judul dan Badge (dengan Wrap / Expanded agar tidak bertabrakan)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Distribusi Hasil Skrining AI',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AdminColors.textDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Estimasi risiko berdasarkan model AI B-CARE',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AdminColors.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3.5,
                ),
                decoration: BoxDecoration(
                  color: AdminColors.tint,
                  borderRadius: BorderRadius.circular(AdminRadius.pill),
                  border: Border.all(color: AdminColors.border, width: 0.8),
                ),
                child: Text(
                  '$total Data Teranalisis',
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: AdminColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Progress Bar Segmented
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 14,
              child: Row(
                children: [
                  Expanded(
                    flex: (awalPct * 100).toInt().clamp(1, 100),
                    child: Container(color: AdminColors.statusGreen),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: (lanjutPct * 100).toInt().clamp(1, 100),
                    child: Container(color: AdminColors.statusRed),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Legend & Counts Cards dalam IntrinsicHeight agar seragam
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Kartu Stadium Awal (Risiko Rendah)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AdminColors.statusGreenBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AdminColors.statusGreenBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AdminColors.statusGreen,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Stadium Awal',
                                style: GoogleFonts.poppins(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: AdminColors.statusGreen,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$stadiumAwal Kasus (${(awalPct * 100).toStringAsFixed(0)}%)',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AdminColors.statusGreen,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Estimasi risiko rendah',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: const Color(0xFF388E3C),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Kartu Stadium Lanjut (Risiko Tinggi / Perlu Rujukan)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AdminColors.statusRedBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AdminColors.statusRedBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AdminColors.statusRed,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Stadium Lanjut',
                                style: GoogleFonts.poppins(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: AdminColors.statusRed,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$stadiumLanjut Kasus (${(lanjutPct * 100).toStringAsFixed(0)}%)',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AdminColors.statusRed,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Perlu rujukan klinis',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: const Color(0xFFC62828),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 5. MENU AKSES CEPAT (QUICK ACTIONS GRID - 6 MENU SERAGAM)
  Widget _buildQuickActionsGrid() {
    return Column(
      children: [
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
                  label: 'Data Pasien\nSkrining',
                  icon: Icons.people_alt_rounded,
                  imageAsset: 'assets/images/ic_menu_skrining.png',
                  color: AdminColors.statusBlue,
                  bgColor: AdminColors.statusBlueBg,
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
            ],
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
              const SizedBox(width: 10),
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
                  onTap: _showReportSheet,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 6. PEMERIKSAAN YANG PERLU DITINJAU (RESPONSIF & BEBAS OVERFLOW)
  Widget _buildScreeningsNeedingReviewCard(PasienSkriningService service) {
    final berisikoList = service.semuaPasien.where((p) => p.berisiko).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AdminRadius.card),
        border: Border.all(color: AdminColors.border, width: 1.2),
        boxShadow: AdminShadows.subtle,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.assignment_late_rounded,
                    color: AdminColors.statusRed,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Perlu Ditinjau',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AdminColors.textDark,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AdminColors.statusRedBg,
                  borderRadius: BorderRadius.circular(AdminRadius.pill),
                  border: Border.all(color: AdminColors.statusRedBorder),
                ),
                child: Text(
                  '${berisikoList.length} Menunggu',
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: AdminColors.statusRed,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (berisikoList.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'Semua pemeriksaan berisiko sudah ditinjau.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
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
                  color: AdminColors.background,
                  borderRadius: BorderRadius.circular(AdminRadius.cardSmall),
                  border: Border.all(color: AdminColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Baris Pertama: Ikon, Nama Pasien, ID Badge, dan Tombol Tinjau
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: AdminColors.statusRedBg,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.warning_rounded,
                            color: AdminColors.statusRed,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  item.nama,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AdminColors.textDark,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEEEEEE),
                                  borderRadius: BorderRadius.circular(
                                    AdminRadius.pill,
                                  ),
                                ),
                                child: Text(
                                  item.id,
                                  style: GoogleFonts.poppins(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: AdminColors.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AdminColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AdminRadius.pill,
                              ),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    PetugasPasienDetailScreen(pasien: item),
                              ),
                            );
                          },
                          child: Text(
                            'Tinjau',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Baris Kedua: Estimasi Hasil AI & Tanggal Pemeriksaan
                    Padding(
                      padding: const EdgeInsets.only(left: 42),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: AdminColors.statusRedBg,
                              borderRadius: BorderRadius.circular(
                                AdminRadius.pill,
                              ),
                              border: Border.all(
                                color: AdminColors.statusRedBorder,
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              'Stadium Lanjut (Estimasi AI)',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AdminColors.statusRed,
                              ),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calendar_today_rounded,
                                size: 10.5,
                                color: AdminColors.textMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                item.tanggalFormatted,
                                style: GoogleFonts.poppins(
                                  fontSize: 10.5,
                                  color: AdminColors.textMuted,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  /// 7. AKTIVITAS TERBARU
  Widget _buildRecentActivitiesSection(PasienSkriningService service) {
    final activities = service.aktivitasTerbaru;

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
