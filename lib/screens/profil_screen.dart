import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/user_model.dart';
import '../services/preference_service.dart';
import '../widgets/profile_header.dart';
import 'edit_profil_screen.dart';
import 'riwayat_skrining_screen.dart';
import 'notifikasi_screen.dart';
import 'privasi_keamanan_screen.dart';
import 'bantuan_screen.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

/// Halaman Utama Profil Saya B-Care (Layar A)
class ProfilScreen extends StatefulWidget {
  /// Callback jika screen ini berada di dalam tab parent (BerandaScreen)
  final void Function(int index)? onTabSelected;
  final bool showBottomNav;

  const ProfilScreen({
    super.key,
    this.onTabSelected,
    this.showBottomNav = false,
  });

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  late UserModel _user;

  @override
  void initState() {
    super.initState();
    _user = PreferenceService.instance.currentUser;
    _syncUserData();

    // Cek tampilan modal notifikasi otomatis sekali saat pertama kali masuk
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndShowNotificationPrompt();
    });
  }

  Future<void> _syncUserData() async {
    await PreferenceService.instance.syncUserDataFromFirestore();
    if (mounted) {
      setState(() {
        _user = PreferenceService.instance.currentUser;
      });
    }
  }

  String _extractInitials(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return 'P';
    final parts = clean.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (clean.length >= 2) {
      return clean.substring(0, 2).toUpperCase();
    }
    return clean[0].toUpperCase();
  }

  void _checkAndShowNotificationPrompt() {
    if (!PreferenceService.instance.hasShownNotifPrompt) {
      PreferenceService.instance.setShownNotifPrompt(true);
      _showNotificationDialog();
    }
  }

  /// 6. Modal "Izinkan Notifikasi"
  void _showNotificationDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          backgroundColor: AppColors.bodyWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Ilustrasi Lonceng Notifikasi
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.lightPinkCard.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.notifications_active_rounded,
                      size: 48,
                      color: AppColors.accentPink,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Judul "Izinkan Notifikasi"
                const Text(
                  'Izinkan Notifikasi',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryMaroonDark,
                  ),
                ),
                const SizedBox(height: 8),

                // Deskripsi Singkat
                const Text(
                  'Aktifkan notifikasi untuk pengingat jadwal skrining dan tips kesehatan terkini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.black54,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 22),

                // Row 2 Tombol Sejajar: Tidak & Iya
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          PreferenceService.instance.setNotifJadwal(false);
                          Navigator.pop(ctx);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.accentPink,
                          side: const BorderSide(
                            color: AppColors.accentPink,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'Tidak',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          PreferenceService.instance.setNotifJadwal(true);
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Notifikasi B-Care diaktifkan'),
                              backgroundColor: AppColors.accentPink,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentPink,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'Iya',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 6. Modal Konfirmasi Keluar (Logout)
  void _showLogoutConfirmDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          backgroundColor: AppColors.bodyWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon Keluar
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.dangerRed.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.logout_rounded,
                      size: 34,
                      color: AppColors.dangerRed,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Teks "Apakah anda yakin ingin keluar?"
                const Text(
                  'Apakah anda yakin ingin keluar?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 22),

                // Row 2 Tombol: Tidak & Iya
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textMaroon,
                          side: const BorderSide(
                            color: AppColors.textMaroon,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'Tidak',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          await AuthService.logout();
                          if (!mounted) return;
                          // Navigasi ke Welcome Screen (LoginScreen) dan bersihkan seluruh stack
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentPink,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'Iya',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bodyWhite,
      bottomNavigationBar: widget.showBottomNav ? _buildStandaloneBottomNav() : null,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // 1 & 2. Header Gradasi dengan Avatar Overlap
            _buildHeaderWithAvatarOverlap(),

            // 3 & 4. Nama & Email User
            const SizedBox(height: 10),
            Text(
              (_user.fullName.isNotEmpty &&
                      _user.fullName.toLowerCase() != 'carmenita lestari' &&
                      _user.fullName.toLowerCase() != 'user')
                  ? _user.fullName
                  : AuthService.activeUserName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              _user.email.isNotEmpty
                  ? _user.email
                  : (FirebaseAuth.instance.currentUser?.email ?? ''),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 20),

            // 5. Row dengan 2 Expanded Card Statistik (Hanya untuk User)
            if (!_user.isAdmin) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildStatisticCards(),
              ),
              const SizedBox(height: 22),
            ],

            // 6. List Menu Vertikal
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildMenuList(),
            ),

            const SizedBox(height: 28),

            // 7. Tombol "Keluar" (Full Width, Outlined Pill)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: _showLogoutConfirmDialog,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.dangerRed,
                    side: const BorderSide(
                      color: AppColors.dangerRed,
                      width: 1.6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Keluar',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  /// 1 & 2. Header dengan Avatar Lingkaran Overlap menimpa bagian bawah header
  Widget _buildHeaderWithAvatarOverlap() {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        // Header Gradasi Marun
        Padding(
          padding: const EdgeInsets.only(bottom: 40),
          child: ProfileHeader(
            title: 'Profil Saya',
            onBack: () {
              if (widget.onTabSelected != null) {
                widget.onTabSelected!(0); // Balik ke tab Beranda
              } else {
                Navigator.maybePop(context);
              }
            },
          ),
        ),

        // Avatar "CL" Overlap menimpa bagian bawah header
        Positioned(
          bottom: 0,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: 3.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.paleAvatarBg,
              child: Text(
                _extractInitials(
                  (_user.fullName.isNotEmpty &&
                          _user.fullName.toLowerCase() != 'carmenita lestari' &&
                          _user.fullName.toLowerCase() != 'user')
                      ? _user.fullName
                      : AuthService.activeUserName,
                ),
                style: const TextStyle(
                  color: AppColors.textMaroon,
                  fontWeight: FontWeight.bold,
                  fontSize: 26,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 5. Row 2 Card Statistik (Riwayat Skrining & IMT Terakhir)
  Widget _buildStatisticCards() {
    return Row(
      children: [
        // Card Kiri: Riwayat Skrining
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RiwayatSkriningScreen(),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.lightPinkCard,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Text(
                    '${_user.screeningHistoryCount}',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textMaroon,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Riwayat Skrining',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        // Card Kanan: IMT Terakhir
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RiwayatSkriningScreen(),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.lightPinkCard,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Text(
                    _user.latestBmi.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textMaroon,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'IMT Terakhir',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 6. List Menu Vertikal 5 Item
  Widget _buildMenuList() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bodyWhite,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          // 1. Edit Profil
          _buildMenuItem(
            icon: Icons.person_outline_rounded,
            title: 'Edit Profil',
            onTap: () async {
              final updatedUser = await Navigator.push<UserModel>(
                context,
                MaterialPageRoute(
                  builder: (_) => EditProfilScreen(user: _user),
                ),
              );
              if (updatedUser != null) {
                setState(() {
                  _user = updatedUser;
                });
              }
            },
          ),
          if (!_user.isAdmin) ...[
            const Divider(color: AppColors.dividerGrey, height: 1, thickness: 1),
            // 2. Riwayat Skrining (Khusus User)
            _buildMenuItem(
              icon: Icons.history_rounded,
              title: 'Riwayat Skrining',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RiwayatSkriningScreen(),
                  ),
                );
              },
            ),
          ],
          const Divider(color: AppColors.dividerGrey, height: 1, thickness: 1),

          // 3. Notifikasi
          _buildMenuItem(
            icon: Icons.notifications_none_rounded,
            title: 'Notifikasi',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotifikasiScreen(),
                ),
              );
            },
          ),
          const Divider(color: AppColors.dividerGrey, height: 1, thickness: 1),

          // 4. Privasi dan Keamanan
          _buildMenuItem(
            icon: Icons.lock_outline_rounded,
            title: 'Privasi dan Keamanan',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PrivasiKeamananScreen(),
                ),
              );
            },
          ),
          const Divider(color: AppColors.dividerGrey, height: 1, thickness: 1),

          // 5. Bantuan
          _buildMenuItem(
            icon: Icons.help_outline_rounded,
            title: 'Bantuan',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const BantuanScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Helper untuk tiap item menu di Profil
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
        child: Row(
          children: [
            // Icon Outline Warna textMaroon
            Icon(
              icon,
              color: AppColors.textMaroon,
              size: 24,
            ),
            const SizedBox(width: 16),

            // Teks Label di Tengah
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),

            // Chevron Abu-abu di Kanan
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.grey,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  /// Standalone Bottom Navigation Bar jika dibuka secara independen
  Widget _buildStandaloneBottomNav() {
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
            color: AppColors.dividerGrey,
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
              isActive: false,
            ),
            _buildNavItem(
              index: 1,
              label: 'Skrining',
              icon: Icons.edit_note_rounded,
              isActive: false,
            ),
            _buildNavItem(
              index: 2,
              label: 'Profil',
              icon: Icons.person_rounded,
              isActive: true,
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
    required bool isActive,
  }) {
    return InkWell(
      onTap: () {
        if (widget.onTabSelected != null) {
          widget.onTabSelected!(index);
        } else if (index != 2) {
          Navigator.maybePop(context);
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppColors.paleAvatarBg : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isActive ? AppColors.textMaroon : Colors.grey,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                color: isActive ? AppColors.textMaroon : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
