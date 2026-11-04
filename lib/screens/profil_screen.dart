import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/preference_service.dart';
import '../widgets/pink_blob_background.dart';
import 'bantuan_screen.dart';
import 'edit_profil_screen.dart';
import 'kebijakan_privasi_screen.dart';
import 'login_screen.dart';
import 'pengaturan_notifikasi_screen.dart';
import 'privasi_keamanan_screen.dart';
import 'syarat_ketentuan_screen.dart';

/// Halaman Profil Pengguna B-CARE dengan Desain Feminin & Modern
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
  // Palet Warna Khas B-CARE
  static const Color _primaryPink = Color(0xFFBE4561); // Pink Tua
  static const Color _lightPinkBg = Color(0xFFFBE0E5); // Pink Muda Lembut
  static const Color _borderColor = Color(0xFFF4C6D0); // Border Pink Tipis
  static const Color _iconCircleBg = Color(0xFFFDE8EC); // Lingkaran Ikon Pink
  static const Color _textGrey = Color(0xFF6E6E6E);

  late UserModel _user;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _user = PreferenceService.instance.currentUser;
    // Dengarkan pembaruan data pengguna secara reaktif
    PreferenceService.instance.userNotifier.addListener(_onUserUpdated);
    // Muat ulang data dari akun yang sedang login
    _syncUserData();
  }

  @override
  void dispose() {
    PreferenceService.instance.userNotifier.removeListener(_onUserUpdated);
    super.dispose();
  }

  Future<void> _syncUserData() async {
    await PreferenceService.instance.syncUserDataFromFirestore();
    _onUserUpdated();
  }

  void _onUserUpdated() {
    if (mounted) {
      setState(() {
        _user = PreferenceService.instance.currentUser;
      });
    }
  }

  /// Nama yang ditampilkan: selalu dari akun yang sedang login,
  /// jika tidak tersedia tampilkan teks netral (bukan nama akun lain)
  String get _displayName {
    final name = _user.fullName.trim();
    final lower = name.toLowerCase();
    if (name.isNotEmpty && lower != 'carmenita lestari' && lower != 'user') {
      return name;
    }
    final session = AuthService.activeUserName.trim();
    if (session.isNotEmpty && session.toLowerCase() != 'carmenita lestari') {
      return session;
    }
    return 'Pengguna';
  }

  // ─── FOTO PROFIL: PICK DARI GALERI & HAPUS ─────────────────────────────────

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Foto Profil',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _primaryPink,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: _lightPinkBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.photo_library_rounded,
                      color: _primaryPink,
                      size: 22,
                    ),
                  ),
                  title: Text(
                    'Pilih dari Galeri HP',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    'Pilih foto baru dari galeri perangkat',
                    style: GoogleFonts.poppins(fontSize: 11.5, color: _textGrey),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickImageFromGallery();
                  },
                ),
                if (_user.photoUrl != null && _user.photoUrl!.isNotEmpty) ...[
                  const Divider(color: _lightPinkBg, height: 1),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.redAccent,
                        size: 22,
                      ),
                    ),
                    title: Text(
                      'Hapus Foto Profil',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.redAccent,
                      ),
                    ),
                    subtitle: Text(
                      'Kembalikan avatar ke inisial nama',
                      style: GoogleFonts.poppins(fontSize: 11.5, color: _textGrey),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _deletePhoto();
                    },
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image != null) {
        final path = image.path;
        await PreferenceService.instance.updatePhoto(path);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Foto profil berhasil diperbarui',
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
            ),
            backgroundColor: _primaryPink,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(milliseconds: 1600),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memilih foto: $e',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _deletePhoto() async {
    await PreferenceService.instance.deletePhoto();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Foto profil telah dihapus',
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
        ),
        backgroundColor: _primaryPink,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1600),
      ),
    );
  }

  // ─── MODAL KONFIRMASI LOGOUT ───────────────────────────────────────────────

  void _showLogoutDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Ikon Logout Melingkar
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: _lightPinkBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.logout_rounded,
                      size: 34,
                      color: _primaryPink,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Judul
                Text(
                  'Konfirmasi Keluar',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),

                // Pesan
                Text(
                  'Apakah Anda yakin ingin keluar dari akun B-CARE?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: Colors.black54,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 24),

                // 2 Tombol: Batal & Keluar
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _primaryPink,
                          side: const BorderSide(
                            color: _borderColor,
                            width: 1.4,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          'Batal',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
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
                          // Navigasi ke Welcome/Login Screen dan bersihkan seluruh backstack
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryPink,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          'Keluar',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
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

  // ─── BUILD UTAMA ───────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final screenWidth = mediaQuery.size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar:
          widget.showBottomNav ? _buildStandaloneBottomNav() : null,
      body: Stack(
        children: [
          // 1. Gelombang Dekorasi Atas (Soft Pink Wave)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: buildSoftBlobWidget(
              width: screenWidth,
              height: screenHeight * 0.16,
              painter: const AuthTopBlobPainter(),
            ),
          ),

          // 2. Gelombang Dekorasi Bawah (Soft Pink Wave)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: buildSoftBlobWidget(
              width: screenWidth,
              height: screenHeight * 0.18,
              painter: const AuthBottomBlobPainter(),
            ),
          ),

          // 3. Konten Utama Scrollable
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 12),

                  // Header Judul "Profil Saya"
                  _buildHeaderTitle(),

                  const SizedBox(height: 18),

                  // Foto Profil dengan Border Melingkar, Tombol Kamera, & Ikon Hati
                  _buildProfileAvatarSection(),

                  const SizedBox(height: 12),

                  // Nama Pengguna
                  Text(
                    _displayName,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _primaryPink,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Card 1: Informasi Akun
                  _buildAccountInfoCard(),

                  const SizedBox(height: 20),

                  // Card 2: Pengaturan Akun
                  _buildAccountSettingsCard(),

                  const SizedBox(height: 28),

                  // Tombol Keluar Akun (Besar, Pink Tua)
                  _buildLogoutButton(),

                  const SizedBox(height: 36),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── WIDGET: HEADER JUDUL ──────────────────────────────────────────────────

  Widget _buildHeaderTitle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Tombol Kembali (jika ada callback atau dapat di-pop)
        if (widget.onTabSelected != null || Navigator.canPop(context))
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: _lightPinkBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chevron_left_rounded,
                color: _primaryPink,
                size: 24,
              ),
            ),
            onPressed: () {
              if (widget.onTabSelected != null) {
                widget.onTabSelected!(0); // Balik ke tab Beranda
              } else {
                Navigator.maybePop(context);
              }
            },
          )
        else
          const SizedBox(width: 40),

        // Judul Besar "Profil Saya"
        Text(
          'Profil Saya',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: _primaryPink,
            letterSpacing: 0.3,
          ),
        ),

        // Spacer seimbang di sisi kanan
        const SizedBox(width: 40),
      ],
    );
  }

  // ─── WIDGET: FOTO PROFIL SECTION ───────────────────────────────────────────

  Widget _buildProfileAvatarSection() {
    final photo = _user.photoUrl?.trim() ?? '';
    ImageProvider? imageProvider;

    if (photo.isNotEmpty) {
      if (photo.startsWith('assets/')) {
        imageProvider = AssetImage(photo);
      } else if (photo.startsWith('http://') || photo.startsWith('https://')) {
        imageProvider = NetworkImage(photo);
      } else {
        final file = File(photo);
        if (file.existsSync()) {
          imageProvider = FileImage(file);
        }
      }
    }

    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Lingkaran Foto Besar dengan Border Pink Muda
          Container(
            padding: const EdgeInsets.all(4.5), // Jarak border ke foto
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: _borderColor,
                width: 3.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: _primaryPink.withValues(alpha: 0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 54,
              backgroundColor: _lightPinkBg,
              backgroundImage: imageProvider,
              child: imageProvider == null
                  ? Text(
                      _user.initials,
                      style: GoogleFonts.poppins(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: _primaryPink,
                      ),
                    )
                  : null,
            ),
          ),

          // Elemen Dekoratif Hati di Sisi Kiri Atas Avatar
          Positioned(
            top: -2,
            left: -4,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: _borderColor, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: _primaryPink.withValues(alpha: 0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: _primaryPink,
                size: 16,
              ),
            ),
          ),

          // Tombol Kamera / Edit Foto di Sisi Kanan Bawah
          Positioned(
            bottom: 2,
            right: 0,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _showPhotoOptions,
                customBorder: const CircleBorder(),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _primaryPink,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: _primaryPink.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── WIDGET: CARD INFORMASI AKUN ───────────────────────────────────────────

  Widget _buildAccountInfoCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris Judul Card & Tombol Edit
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Informasi Akun',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _primaryPink,
                  ),
                ),
                InkWell(
                  onTap: () async {
                    final updatedUser = await Navigator.push<UserModel>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditProfilScreen(user: _user),
                      ),
                    );
                    if (updatedUser != null && mounted) {
                      setState(() {
                        _user = updatedUser;
                      });
                    }
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _lightPinkBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.edit_outlined,
                          size: 14,
                          color: _primaryPink,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Edit',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _primaryPink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Baris 1: Nama Pengguna
            _buildInfoRow(
              icon: Icons.person_outline_rounded,
              label: 'Nama Lengkap',
              value: _user.fullName.isNotEmpty
                  ? _user.fullName
                  : 'Belum diisi',
            ),

            Divider(color: _lightPinkBg, height: 18, thickness: 1),

            // Baris 2: Email Pengguna
            _buildInfoRow(
              icon: Icons.mail_outline_rounded,
              label: 'Email',
              value: _user.email.isNotEmpty
                  ? _user.email
                  : 'Belum diisi',
            ),

            Divider(color: _lightPinkBg, height: 18, thickness: 1),

            // Baris 3: Nomor Handphone
            _buildInfoRow(
              icon: Icons.phone_outlined,
              label: 'Nomor Handphone',
              value: _user.phoneNumber.isNotEmpty
                  ? _user.phoneNumber
                  : 'Belum diisi',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: _iconCircleBg,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: _primaryPink,
            size: 20,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: _textGrey,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── WIDGET: CARD PENGATURAN AKUN ──────────────────────────────────────────

  Widget _buildAccountSettingsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pengaturan Akun',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: _primaryPink,
              ),
            ),
            const SizedBox(height: 12),

            // Item A: Notifikasi
            _buildSettingsItem(
              icon: Icons.notifications_none_rounded,
              title: 'Notifikasi',
              subtitle: 'Kelola pemberitahuan aplikasi',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PengaturanNotifikasiScreen(),
                  ),
                );
              },
            ),

            Divider(color: _lightPinkBg, height: 16, thickness: 1),

            // Item B: Privasi dan Keamanan
            _buildSettingsItem(
              icon: Icons.lock_outline_rounded,
              title: 'Privasi dan Keamanan',
              subtitle: 'Atur keamanan akun Anda',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PrivasiKeamananScreen(),
                  ),
                );
              },
            ),

            Divider(color: _lightPinkBg, height: 16, thickness: 1),

            // Item C: Syarat & Ketentuan
            _buildSettingsItem(
              icon: Icons.description_outlined,
              title: 'Syarat & Ketentuan',
              subtitle: 'Ketentuan dan panduan penggunaan aplikasi',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SyaratKetentuanScreen(),
                  ),
                );
              },
            ),

            Divider(color: _lightPinkBg, height: 16, thickness: 1),

            // Item D: Kebijakan Privasi
            _buildSettingsItem(
              icon: Icons.shield_outlined,
              title: 'Kebijakan Privasi',
              subtitle: 'Kenali pengelolaan dan perlindungan data Anda',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const KebijakanPrivasiScreen(),
                  ),
                );
              },
            ),

            Divider(color: _lightPinkBg, height: 16, thickness: 1),

            // Item E: Bantuan
            _buildSettingsItem(
              icon: Icons.help_outline_rounded,
              title: 'Bantuan',
              subtitle: 'Temukan bantuan dan solusi',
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
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: _iconCircleBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: _primaryPink,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: _textGrey,
                    ),
                  ),
                ],
              ),
            ),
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

  // ─── WIDGET: TOMBOL KELUAR AKUN ───────────────────────────────────────────

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _showLogoutDialog,
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryPink,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: _primaryPink.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        child: Text(
          'Keluar Akun',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }

  // ─── WIDGET: STANDALONE BOTTOM NAV ─────────────────────────────────────────

  Widget _buildStandaloneBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
        border: const Border(
          top: BorderSide(
            color: _borderColor,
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
          color: isActive ? _lightPinkBg : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isActive ? _primaryPink : Colors.grey,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                color: isActive ? _primaryPink : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
