import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/admin_user_service.dart';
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
    AdminUserService.instance.addListener(_onUserDataChanged);
    _searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    AdminUserService.instance.removeListener(_onUserDataChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onUserDataChanged() {
    if (mounted) setState(() {});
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

  List<AdminUserData> _getFilteredUsers() {
    final query = _searchController.text.trim().toLowerCase();
    final all = AdminUserService.instance.users;

    return all.where((user) {
      // Filter status
      if (_selectedFilter == _UserFilterStatus.aktif && !user.isActive) {
        return false;
      }
      if (_selectedFilter == _UserFilterStatus.nonaktif && user.isActive) {
        return false;
      }

      // Filter query pencarian
      if (query.isNotEmpty) {
        final matchesName = user.fullName.toLowerCase().contains(query);
        final matchesEmail = user.email.toLowerCase().contains(query);
        final matchesPhone = user.phoneNumber.replaceAll('-', '').contains(query.replaceAll('-', ''));
        return matchesName || matchesEmail || matchesPhone;
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final userService = AdminUserService.instance;
    final filteredUsers = _getFilteredUsers();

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
  Widget _buildSummaryRow(AdminUserService service) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricCard(
            title: 'Total',
            count: service.totalUsers,
            icon: Icons.people_alt_rounded,
            color: AdminColors.primary,
            bgColor: AdminColors.tint,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildMetricCard(
            title: 'Aktif',
            count: service.activeUsers,
            icon: Icons.check_circle_rounded,
            color: AdminColors.statusGreen,
            bgColor: AdminColors.statusGreenBg,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildMetricCard(
            title: 'Nonaktif',
            count: service.inactiveUsers,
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
  Widget _buildFilterChips(AdminUserService service) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip(
            label: 'Semua',
            count: service.totalUsers,
            status: _UserFilterStatus.semua,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: 'Aktif',
            count: service.activeUsers,
            status: _UserFilterStatus.aktif,
            badgeColor: AdminColors.statusGreen,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: 'Nonaktif',
            count: service.inactiveUsers,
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
  Widget _buildUserCard(AdminUserData user) {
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
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ManajemenPenggunaDetailScreen(user: user),
              ),
            );
          },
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
                            color: user.isActive
                                ? AdminColors.statusGreen
                                : AdminColors.statusRed,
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
                                  user.fullName,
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
                            user.phoneNumber,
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
                        color: user.isActive
                            ? AdminColors.statusGreenBg
                            : AdminColors.statusRedBg,
                        borderRadius:
                            BorderRadius.circular(AdminRadius.pill),
                        border: Border.all(
                          color: user.isActive
                              ? AdminColors.statusGreenBorder
                              : AdminColors.statusRedBorder,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        user.isActive ? 'Aktif' : 'Nonaktif',
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: user.isActive
                              ? AdminColors.statusGreen
                              : AdminColors.statusRed,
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
                          'Terdaftar: ${user.registeredAtFormatted}',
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
                          Text(
                            '${user.screeningCount}x Skrining',
                            style: GoogleFonts.poppins(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: AdminColors.primary,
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
