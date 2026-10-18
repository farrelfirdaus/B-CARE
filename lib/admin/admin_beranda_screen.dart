import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../screens/profil_screen.dart';
import '../services/preference_service.dart';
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
  static const Color _darkerPink = Color(0xFFC73E58);
  static const Color _activeNavPillColor = Color(0xFFE89BA8);
  static const Color _cardBorderColor = Color(0xFFF3CBD4);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textGrey = Color(0xFF757575);

  // Tab yang aktif: 0 = Beranda (Dashboard Petugas), 1 = Profil
  int _selectedNavIndex = 0;

  void _showPlaceholderNotice(String menuName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$menuName: Fitur admin akan segera tersedia.'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: _darkerPink,
        duration: const Duration(seconds: 2),
      ),
    );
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

  /// Konten Utama Dashboard Petugas
  Widget _buildAdminDashboardContent() {
    final double topPadding = MediaQuery.of(context).padding.top;
    final currentUser = PreferenceService.instance.currentUser;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header Pink Gradasi dengan Sapaan
          Stack(
            children: [
              Container(
                height: topPadding + 140,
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
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(50),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.admin_panel_settings_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Portal Petugas',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Selamat bertugas,',
                        style: GoogleFonts.poppins(
                          color: Colors.white.withAlpha(230),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        currentUser.fullName.isNotEmpty ? currentUser.fullName : 'Petugas B-Care',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Judul Halaman
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dashboard Petugas',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0F3),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _cardBorderColor),
                  ),
                  child: Text(
                    'Mode Admin',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _primaryPink,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 2. Tiga Kartu Statistik
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                _buildStatCard(
                  title: 'Pasien Skrining\nBulan Ini',
                  value: '128',
                  icon: Icons.assignment_ind_outlined,
                  color: const Color(0xFFBD4560),
                ),
                const SizedBox(width: 10),
                _buildStatCard(
                  title: 'Artikel Edukasi\nTerbit',
                  value: '14',
                  icon: Icons.menu_book_rounded,
                  color: const Color(0xFF8C3A4A),
                ),
                const SizedBox(width: 10),
                _buildStatCard(
                  title: 'Postingan\nKomunitas',
                  value: '45',
                  icon: Icons.forum_outlined,
                  color: const Color(0xFFB25C67),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 3. Tiga Menu Cepat (Quick Actions)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Text(
              'Aksi Cepat',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: _textDark,
              ),
            ),
          ),

          const SizedBox(height: 12),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                _buildQuickActionItem(
                  label: 'Pasien\nSkrining',
                  icon: Icons.people_outline_rounded,
                  onTap: () => _showPlaceholderNotice('Pasien Skrining'),
                ),
                const SizedBox(width: 12),
                _buildQuickActionItem(
                  label: 'Tambah\nEdukasi',
                  icon: Icons.post_add_rounded,
                  onTap: () => _showPlaceholderNotice('Tambah Edukasi'),
                ),
                const SizedBox(width: 12),
                _buildQuickActionItem(
                  label: 'Kelola\nKomunitas',
                  icon: Icons.forum_rounded,
                  onTap: () => _showPlaceholderNotice('Komunitas'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 4. Daftar Aktivitas Terbaru (Placeholder)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Aktivitas Terbaru',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                ),
                Text(
                  'Placeholder',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: _textGrey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF7F8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF0E4E6)),
              ),
              child: Column(
                children: [
                  _buildActivityRow(
                    icon: Icons.check_circle_outline_rounded,
                    title: 'Skrining Pasien Diselesaikan',
                    time: '15 menit yang lalu',
                    description: 'Pasien Carmenita L. menyelesaikan skrining mandiri.',
                  ),
                  const Divider(color: Color(0xFFEDEDED), height: 20),
                  _buildActivityRow(
                    icon: Icons.article_outlined,
                    title: 'Artikel Edukasi Diperbarui',
                    time: '2 jam yang lalu',
                    description: 'Materi edukasi stadium kanker telah ditinjau.',
                  ),
                  const Divider(color: Color(0xFFEDEDED), height: 20),
                  _buildActivityRow(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'Postingan Komunitas Baru',
                    time: 'Hari ini, 09:30',
                    description: 'Postingan baru membutuhkan peninjauan konten.',
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Banner Keterangan
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7EA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFDFA6)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFFB37400),
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Fitur admin akan segera tersedia secara lengkap pada tahap integrasi backend.',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: const Color(0xFF7A4E00),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 36),
        ],
      ),
    );
  }

  /// Kartu Statistik
  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8DDE1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _cardBorderColor),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Tombol Menu Cepat
  Widget _buildQuickActionItem({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF0E4E6)),
            ),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0F3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: _primaryPink,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: _textDark,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Baris item aktivitas
  Widget _buildActivityRow({
    required IconData icon,
    required String title,
    required String time,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFFCE4EC),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 18,
            color: _primaryPink,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _textDark,
                      ),
                    ),
                  ),
                  Text(
                    time,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      color: _textGrey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  color: _textGrey,
                ),
              ),
            ],
          ),
        ),
      ],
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
