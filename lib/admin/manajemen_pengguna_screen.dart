import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/admin_user_service.dart';
import '../services/skrining_statistik_service.dart';
import '../services/user_service.dart';
import 'admin_constants.dart';
import 'admin_route_guard.dart';
import 'manajemen_pengguna_detail_screen.dart';

enum _UserFilterStatus { semua, aktif, nonaktif }

/// Layar Utama Manajemen Pengguna untuk Admin B-CARE
class ManajemenPenggunaScreen extends StatefulWidget {
  const ManajemenPenggunaScreen({super.key});

  @override
  State<ManajemenPenggunaScreen> createState() =>
      _ManajemenPenggunaScreenState();
}

class _ManajemenPenggunaScreenState extends State<ManajemenPenggunaScreen> {
  final TextEditingController _searchController = TextEditingController();
  _UserFilterStatus _selectedFilter = _UserFilterStatus.semua;

  @override
  void initState() {
    super.initState();
    UserService.instance.ensureListening();
    UserService.instance.addListener(_onUserDataChanged);
    AdminUserService.instance.addListener(_onUserDataChanged);
    _searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    UserService.instance.removeListener(_onUserDataChanged);
    AdminUserService.instance.removeListener(_onUserDataChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onUserDataChanged() {
    if (mounted) setState(() {});
  }

  String _jumlahSkriningText(String uid) {
    final statistik = SkriningStatistikService.instance;
    if (statistik.isLoading) return '-';
    final jumlah = statistik.rawPasienList.where((sp) => sp.uid == uid).length;
    return '${jumlah}x Skrining';
  }

  Future<void> _handleRefresh() async {
    await AdminUserService.instance.fetchUsers();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Data pengguna diperbarui',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: AdminColors.primary,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  List<UserAccount> _getFilteredUsers(UserService service) {
    final query = _searchController.text.trim().toLowerCase();
    final all = service.users;

    return all.where((user) {
      // Filter status
      if (_selectedFilter == _UserFilterStatus.aktif && !user.aktif) {
        return false;
      }
      if (_selectedFilter == _UserFilterStatus.nonaktif && user.aktif) {
        return false;
      }

      // Filter query pencarian
      if (query.isNotEmpty) {
        final matchesName = user.nama.toLowerCase().contains(query);
        final matchesEmail = user.email.toLowerCase().contains(query);
        final matchesPhone = user.noHp.replaceAll('-', '').contains(query.replaceAll('-', ''));
        return matchesName || matchesEmail || matchesPhone;
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    UserService userService;
    try {
      userService = Provider.of<UserService?>(context) ?? UserService.instance;
    } catch (_) {
      userService = UserService.instance;
    }
    final filteredUsers = _getFilteredUsers(userService);

    return AdminRouteGuard(
      child: Scaffold(
        backgroundColor: AdminColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          surfaceTintColor: Colors.transparent,
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(color: AdminColors.border, height: 1),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: AdminColors.primary, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'Manajemen Pengguna',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AdminColors.textDark,
            ),
          ),
        ),
        body: RefreshIndicator(
          color: AdminColors.primary,
          backgroundColor: Colors.white,
          onRefresh: _handleRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Deskripsi singkat
                Text(
                  'Kelola akun dan pantau aktivitas pengguna B-CARE secara terpusat.',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: AdminColors.textMuted,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 16),

                // 1. RINGKASAN PENGGUNA (3 KARTU SUMMARY)
                _buildSummaryRow(userService),

                const SizedBox(height: 20),

                // 2. INPUT PENCARIAN
                _buildSearchBar(),

                const SizedBox(height: 12),

                // 3. FILTER STATUS CHIPS
                _buildFilterChips(userService),

                const SizedBox(height: 16),

                // 4. DAFTAR PENGGUNA
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Daftar Pengguna',
                      style: GoogleFonts.poppins(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: AdminColors.textDark,
                      ),
                    ),
                    Text(
                      '${filteredUsers.length} Ditemukan',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AdminColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                if (filteredUsers.isEmpty)
                  _buildEmptyState()
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredUsers.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return _buildUserCard(filteredUsers[index]);
                    },
                  ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 1. TIGA KARTU RINGKASAN
  Widget _buildSummaryRow(UserService service) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricCard(
            title: 'Total',
            count: service.total,
            icon: Icons.people_alt_rounded,
            color: AdminColors.primary,
            bgColor: AdminColors.tint,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildMetricCard(
            title: 'Aktif',
            count: service.jumlahAktif,
            icon: Icons.check_circle_rounded,
            color: AdminColors.statusGreen,
            bgColor: AdminColors.statusGreenBg,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildMetricCard(
            title: 'Nonaktif',
            count: service.jumlahNonaktif,
            icon: Icons.cancel_rounded,
            color: AdminColors.statusRed,
            bgColor: AdminColors.statusRedBg,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AdminRadius.cardSmall),
        border: Border.all(color: AdminColors.border, width: 1.1),
        boxShadow: AdminShadows.subtle,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              Text(
                '$count',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AdminColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  /// 2. SEARCH BAR
  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AdminRadius.cardSmall),
        border: Border.all(color: AdminColors.border, width: 1.1),
        boxShadow: AdminShadows.subtle,
      ),
      child: TextField(
        controller: _searchController,
        style: GoogleFonts.poppins(fontSize: 13, color: AdminColors.textDark),
        decoration: InputDecoration(
          hintText: 'Cari nama, email, no HP...',
          hintStyle: GoogleFonts.poppins(
            fontSize: 13,
            color: AdminColors.textSubtle,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AdminColors.primary,
            size: 20,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded,
                      color: AdminColors.textMuted, size: 18),
                  onPressed: () => _searchController.clear(),
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  /// 3. FILTER STATUS CHIPS
  Widget _buildFilterChips(UserService service) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip(
            label: 'Semua',
            count: service.total,
            status: _UserFilterStatus.semua,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: 'Aktif',
            count: service.jumlahAktif,
            status: _UserFilterStatus.aktif,
            badgeColor: AdminColors.statusGreen,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: 'Nonaktif',
            count: service.jumlahNonaktif,
            status: _UserFilterStatus.nonaktif,
            badgeColor: AdminColors.statusRed,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required int count,
    required _UserFilterStatus status,
    Color? badgeColor,
  }) {
    final isSelected = _selectedFilter == status;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedFilter = status;
        });
      },
      borderRadius: BorderRadius.circular(AdminRadius.pill),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AdminColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(AdminRadius.pill),
          border: Border.all(
            color: isSelected ? AdminColors.primary : AdminColors.border,
            width: 1.1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? Colors.white : AdminColors.textDark,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.25)
                    : (badgeColor?.withValues(alpha: 0.15) ?? const Color(0xFFEEEEEE)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: isSelected
                      ? Colors.white
                      : (badgeColor ?? AdminColors.textDark),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 4. USER CARD
  Widget _buildUserCard(UserAccount user) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AdminRadius.cardSmall),
        border: Border.all(color: AdminColors.border, width: 1.1),
        boxShadow: AdminShadows.subtle,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AdminRadius.cardSmall),
          onTap: () => _showUserDetailBottomSheet(context, user),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar Inisial
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFEF0F2), Color(0xFFFFDDE4)],
                            ),
                            border: Border.all(
                                color: AdminColors.primarySoft, width: 1.5),
                          ),
                          child: Center(
                            child: Text(
                              user.initials,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AdminColors.primary,
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: user.aktif
                                ? const Color(0xFF2E7D32)
                                : const Color(0xFF9E9E9E),
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),

                    // Detail Pengguna
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  user.nama,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AdminColors.textDark,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (user.isAdmin)
                                Container(
                                  margin: const EdgeInsets.only(left: 4),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AdminColors.statusPurpleBg,
                                    borderRadius:
                                        BorderRadius.circular(AdminRadius.pill),
                                  ),
                                  child: Text(
                                    'Admin',
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: AdminColors.statusPurple,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user.email,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: AdminColors.textMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user.noHp.trim().isNotEmpty ? user.noHp.trim() : '-',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AdminColors.textSubtle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Status Pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: user.aktif
                            ? AdminColors.statusGreenBg
                            : const Color(0xFFFFF0F3),
                        borderRadius:
                            BorderRadius.circular(AdminRadius.pill),
                        border: Border.all(
                          color: user.aktif
                              ? AdminColors.statusGreenBorder
                              : const Color(0xFFF3CBD4),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        user.aktif ? 'Aktif' : 'Nonaktif',
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: user.aktif
                              ? AdminColors.statusGreen
                              : const Color(0xFFD32F2F),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(color: AdminColors.borderLight, height: 1),
                const SizedBox(height: 8),

                // Baris Info Footer: Terdaftar Sejak & Jumlah Skrining
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded,
                            size: 13, color: AdminColors.textMuted),
                        const SizedBox(width: 5),
                        Text(
                          'Terdaftar: ${user.tanggalDaftarFormatted}',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: AdminColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: AdminColors.tint,
                        borderRadius: BorderRadius.circular(AdminRadius.pill),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.medical_services_outlined,
                              size: 12, color: AdminColors.primary),
                          const SizedBox(width: 4),
                          ListenableBuilder(
                            listenable: SkriningStatistikService.instance,
                            builder: (context, _) => Text(
                              _jumlahSkriningText(user.id),
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: AdminColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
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

  /// BOTTOM SHEET DETAIL PENGGUNA DENGAN SWITCH STATUS
  void _showUserDetailBottomSheet(
      BuildContext context, UserAccount initialUser) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomSheetContext) {
        bool isUpdatingStatus = false;
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            final currentUser =
                UserService.instance.findById(initialUser.id) ?? initialUser;

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Detail Pengguna',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AdminColors.textDark,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 20),
                          onPressed: () =>
                              Navigator.of(bottomSheetContext).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildDetailItem(Icons.person_outline_rounded,
                        'Nama Lengkap', currentUser.nama),
                    const SizedBox(height: 8),
                    _buildDetailItem(
                        Icons.email_outlined, 'Email', currentUser.email),
                    const SizedBox(height: 8),
                    _buildDetailItem(
                        Icons.phone_outlined,
                        'No. Handphone',
                        currentUser.noHp.trim().isNotEmpty
                            ? currentUser.noHp.trim()
                            : '-'),
                    const SizedBox(height: 8),
                    _buildDetailItem(Icons.calendar_today_outlined,
                        'Tanggal Daftar', currentUser.tanggalDaftarFormatted),
                    const SizedBox(height: 8),
                    ListenableBuilder(
                      listenable: SkriningStatistikService.instance,
                      builder: (context, _) => _buildDetailItem(
                        Icons.medical_services_outlined,
                        'Jumlah Skrining',
                        _jumlahSkriningText(currentUser.id),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: AdminColors.border, height: 1),
                    const SizedBox(height: 14),

                    // Switch Akun aktif
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Akun aktif',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AdminColors.textDark,
                              ),
                            ),
                            Text(
                              currentUser.aktif
                                  ? 'Pengguna dapat masuk ke akun'
                                  : 'Pengguna tidak dapat masuk ke akun',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AdminColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        Switch(
                          value: currentUser.aktif,
                          activeThumbColor: const Color(0xFFBD4560),
                          onChanged: isUpdatingStatus
                              ? null
                              : (newValue) async {
                                  if (!newValue) {
                                    // Konfirmasi saat menonaktifkan
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (dialogCtx) => AlertDialog(
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        title: Text(
                                          'Nonaktifkan Akun',
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.bold,
                                            color: AdminColors.textDark,
                                          ),
                                        ),
                                        content: Text(
                                          'Nonaktifkan akun ${currentUser.nama}? Pengguna tidak akan bisa masuk sampai diaktifkan kembali.',
                                          style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            color: AdminColors.textBody,
                                          ),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(dialogCtx)
                                                    .pop(false),
                                            child: Text(
                                              'Batal',
                                              style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.w600,
                                                color: AdminColors.textMuted,
                                              ),
                                            ),
                                          ),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  const Color(0xFFBD4560),
                                              foregroundColor: Colors.white,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                            onPressed: () =>
                                                Navigator.of(dialogCtx)
                                                    .pop(true),
                                            child: Text(
                                              'Nonaktifkan',
                                              style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (confirm == true) {
                                      if (modalContext.mounted) {
                                        setModalState(
                                            () => isUpdatingStatus = true);
                                      }
                                      try {
                                        await UserService.instance
                                            .setAktif(currentUser.id, false);
                                        if (modalContext.mounted) {
                                          setModalState(
                                              () => isUpdatingStatus = false);
                                        }
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  'Akun ${currentUser.nama} dinonaktifkan'),
                                              duration:
                                                  const Duration(seconds: 2),
                                              backgroundColor:
                                                  const Color(0xFFBD4560),
                                            ),
                                          );
                                        }
                                      } catch (e) {
                                        if (modalContext.mounted) {
                                          setModalState(
                                              () => isUpdatingStatus = false);
                                        }
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  'Gagal menonaktifkan akun: $e'),
                                              duration:
                                                  const Duration(seconds: 3),
                                              backgroundColor:
                                                  AdminColors.statusRed,
                                            ),
                                          );
                                        }
                                      }
                                    }
                                  } else {
                                    // Mengaktifkan kembali tanpa konfirmasi
                                    if (modalContext.mounted) {
                                      setModalState(
                                          () => isUpdatingStatus = true);
                                    }
                                    try {
                                      await UserService.instance
                                          .setAktif(currentUser.id, true);
                                      if (modalContext.mounted) {
                                        setModalState(
                                            () => isUpdatingStatus = false);
                                      }
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                'Akun ${currentUser.nama} berhasil diaktifkan'),
                                            duration:
                                                const Duration(seconds: 2),
                                            backgroundColor:
                                                AdminColors.statusGreen,
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (modalContext.mounted) {
                                        setModalState(
                                            () => isUpdatingStatus = false);
                                      }
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                'Gagal mengaktifkan akun: $e'),
                                            duration:
                                                const Duration(seconds: 3),
                                            backgroundColor:
                                                AdminColors.statusRed,
                                          ),
                                        );
                                      }
                                    }
                                  }
                                },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Tombol Lihat Detail Lengkap
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AdminColors.primary,
                          side: const BorderSide(color: AdminColors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(bottomSheetContext).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ManajemenPenggunaDetailScreen(
                                user: AdminUserData.fromUserAccount(currentUser),
                              ),
                            ),
                          );
                        },
                        child: Text(
                          'Lihat Detail Lengkap',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AdminColors.textMuted),
        const SizedBox(width: 8),
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AdminColors.textMuted,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AdminColors.textDark,
            ),
          ),
        ),
      ],
    );
  }

  /// EMPTY STATE
  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AdminRadius.card),
        border: Border.all(color: AdminColors.border, width: 1.1),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.person_search_rounded,
            size: 48,
            color: AdminColors.textMuted,
          ),
          const SizedBox(height: 12),
          Text(
            'Tidak ada pengguna ditemukan',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AdminColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Coba ubah kata kunci pencarian atau sesuaikan filter status di atas.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AdminColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
