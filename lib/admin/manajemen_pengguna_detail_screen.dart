import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/pasien_skrining_model.dart';
import '../services/admin_user_service.dart';
import '../services/skrining_statistik_service.dart';
import 'admin_constants.dart';
import 'admin_route_guard.dart';
import 'petugas_pasien_detail_screen.dart';

/// Halaman Detail Pengguna untuk Admin
class ManajemenPenggunaDetailScreen extends StatefulWidget {
  final AdminUserData user;

  const ManajemenPenggunaDetailScreen({
    super.key,
    required this.user,
  });

  @override
  State<ManajemenPenggunaDetailScreen> createState() =>
      _ManajemenPenggunaDetailScreenState();
}

class _ManajemenPenggunaDetailScreenState
    extends State<ManajemenPenggunaDetailScreen> {
  late AdminUserData _currentUser;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
  }

  /// Daftar skrining yang berkaitan dengan pengguna ini berdasarkan UID
  List<PasienSkriningModel> _getUserScreenings() {
    final all = SkriningStatistikService.instance.rawPasienList;
    final userScreenings =
        all.where((sp) => sp.uid == _currentUser.uid).toList()
          ..sort((a, b) => b.riwayat.tanggal.compareTo(a.riwayat.tanggal));

    return userScreenings.map((sp) {
      final r = sp.riwayat;

      // Ambil usia dari jawaban kuesioner no. 1 jika ada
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
        nama: r.nama.trim().isNotEmpty ? r.nama.trim() : _currentUser.fullName,
        tanggal: r.tanggal,
        berisiko: r.berisiko,
        usia: usia,
        beratBadan: r.beratBadan ?? 0.0,
        tinggiBadan: r.tinggiBadan ?? 0.0,
        imt: r.nilaiIMT ?? 0.0,
        jawaban: convertedJawaban,
      );
    }).toList();
  }

  Future<void> _handleToggleStatus() async {
    final isCurrentlyActive = _currentUser.isActive;

    if (isCurrentlyActive) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Nonaktifkan Akun',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: AdminColors.textDark,
              fontSize: 18,
            ),
          ),
          content: Text(
            'Nonaktifkan akun ${_currentUser.fullName}? Pengguna tidak akan bisa masuk sampai diaktifkan kembali.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AdminColors.textBody,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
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
                backgroundColor: const Color(0xFFBD4560),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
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

      if (confirmed != true || !mounted) return;
    }

    setState(() => _isProcessing = true);

    final success = await AdminUserService.instance
        .toggleUserStatus(_currentUser.uid, _currentUser.isActive);

    if (!mounted) return;

    setState(() {
      _isProcessing = false;
      if (success) {
        _currentUser = _currentUser.copyWith(isActive: !_currentUser.isActive);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (_currentUser.isActive
                  ? 'Akun ${_currentUser.fullName} berhasil diaktifkan'
                  : 'Akun ${_currentUser.fullName} dinonaktifkan')
              : 'Gagal memperbarui status akun',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: success
            ? (_currentUser.isActive ? AdminColors.statusGreen : const Color(0xFFBD4560))
            : AdminColors.statusRed,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userScreenings = _getUserScreenings();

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
            'Detail Pengguna',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AdminColors.textDark,
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. KARTU PROFIL UTAMA
              _buildProfileCard(),

              const SizedBox(height: 18),

              // 2. KARTU STATUS & AKSI AKUN
              _buildAccountStatusCard(),

              const SizedBox(height: 18),

              // 3. INFORMASI KONTAK & IDENTITAS
              _buildContactInfoCard(),

              const SizedBox(height: 18),

              // 4. RIWAYAT SKRINING PENGGUNA
              _buildScreeningHistoryCard(userScreenings),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  /// 1. KARTU PROFIL UTAMA
  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AdminRadius.card),
        border: Border.all(color: AdminColors.border, width: 1.2),
        boxShadow: AdminShadows.card,
      ),
      child: Column(
        children: [
          // Avatar Besar
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFEF0F2), Color(0xFFFFDDE4)],
                  ),
                  border: Border.all(color: AdminColors.primarySoft, width: 2.5),
                ),
                child: Center(
                  child: Text(
                    _currentUser.initials,
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AdminColors.primary,
                    ),
                  ),
                ),
              ),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentUser.isActive
                      ? AdminColors.statusGreen
                      : AdminColors.statusRed,
                  border: Border.all(color: Colors.white, width: 2.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Nama Lengkap
          Text(
            _currentUser.fullName,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AdminColors.textDark,
            ),
          ),
          const SizedBox(height: 4),

          // Email
          Text(
            _currentUser.email,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AdminColors.textMuted,
            ),
          ),
          const SizedBox(height: 12),

          // Badges: Role + Status
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: _currentUser.isAdmin
                      ? const Color(0xFFF3E5F5)
                      : const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(AdminRadius.pill),
                  border: Border.all(
                    color: _currentUser.isAdmin
                        ? const Color(0xFFCE93D8)
                        : const Color(0xFF90CAF9),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _currentUser.isAdmin
                          ? Icons.shield_rounded
                          : Icons.person_rounded,
                      size: 14,
                      color: _currentUser.isAdmin
                          ? AdminColors.statusPurple
                          : AdminColors.statusBlue,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _currentUser.isAdmin ? 'Administrator' : 'Pengguna Terdaftar',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: _currentUser.isAdmin
                            ? AdminColors.statusPurple
                            : AdminColors.statusBlue,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: _currentUser.isActive
                      ? AdminColors.statusGreenBg
                      : AdminColors.statusRedBg,
                  borderRadius: BorderRadius.circular(AdminRadius.pill),
                  border: Border.all(
                    color: _currentUser.isActive
                        ? AdminColors.statusGreenBorder
                        : AdminColors.statusRedBorder,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _currentUser.isActive
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      size: 14,
                      color: _currentUser.isActive
                          ? AdminColors.statusGreen
                          : AdminColors.statusRed,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _currentUser.isActive ? 'Akun Aktif' : 'Akun Nonaktif',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: _currentUser.isActive
                            ? AdminColors.statusGreen
                            : AdminColors.statusRed,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 2. KARTU STATUS & AKSI AKUN
  Widget _buildAccountStatusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _currentUser.isActive
            ? const Color(0xFFFAFDFA)
            : const Color(0xFFFDF8F8),
        borderRadius: BorderRadius.circular(AdminRadius.card),
        border: Border.all(
          color: _currentUser.isActive
              ? AdminColors.statusGreenBorder
              : AdminColors.statusRedBorder,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _currentUser.isActive
                    ? Icons.verified_user_rounded
                    : Icons.gpp_bad_rounded,
                color: _currentUser.isActive
                    ? AdminColors.statusGreen
                    : AdminColors.statusRed,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Kontrol Status Akun',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AdminColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _currentUser.isActive
                ? 'Akun ini sedang aktif dan memiliki akses penuh ke fitur skrining risiko AI, edukasi kesehatan, dan komunitas B-CARE.'
                : 'Akun ini dalam status nonaktif. Pengguna dibatasi dari melakukan skrining baru dan interaksi komunitas sampai admin mengaktifkannya kembali.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AdminColors.textBody,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: _isProcessing ? null : _handleToggleStatus,
              icon: _isProcessing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      _currentUser.isActive
                          ? Icons.block_rounded
                          : Icons.check_circle_outline_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
              label: Text(
                _currentUser.isActive ? 'Nonaktifkan Akun Pengguna' : 'Aktifkan Akun Pengguna',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _currentUser.isActive
                    ? AdminColors.statusRed
                    : AdminColors.statusGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AdminRadius.pill),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 3. INFORMASI KONTAK & IDENTITAS
  Widget _buildContactInfoCard() {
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
          Text(
            'Informasi Kontak & Akun',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AdminColors.textDark,
            ),
          ),
          const SizedBox(height: 14),
          _buildInfoRow(
            icon: Icons.phone_android_rounded,
            label: 'Nomor Telepon',
            value: _currentUser.phoneNumber.trim().isNotEmpty
                ? _currentUser.phoneNumber.trim()
                : '-',
          ),
          const Divider(color: AdminColors.borderLight, height: 18),
          _buildInfoRow(
            icon: Icons.calendar_today_rounded,
            label: 'Terdaftar Sejak',
            value: _currentUser.registeredAtFormatted,
          ),
          const Divider(color: AdminColors.borderLight, height: 18),
          _buildInfoRow(
            icon: Icons.monitor_weight_outlined,
            label: 'IMT Terakhir',
            value: _currentUser.latestBmi > 0
                ? '${_currentUser.latestBmi.toStringAsFixed(1)} (${_currentUser.latestBmiCategory ?? "Normal"})'
                : 'Belum ada data IMT',
          ),
          const Divider(color: AdminColors.borderLight, height: 18),
          _buildInfoRow(
            icon: Icons.fingerprint_rounded,
            label: 'ID Pengguna (UID)',
            value: _currentUser.uid,
            isCopyable: true,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    bool isCopyable = false,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AdminColors.tint,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AdminColors.primary, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AdminColors.textMuted,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AdminColors.textDark,
                ),
              ),
            ],
          ),
        ),
        if (isCopyable)
          IconButton(
            icon: const Icon(Icons.copy_rounded, size: 18, color: AdminColors.primary),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: value));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'ID pengguna disalin ke clipboard',
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                  duration: const Duration(seconds: 1),
                  backgroundColor: AdminColors.primary,
                ),
              );
            },
          ),
      ],
    );
  }

  /// 4. RIWAYAT SKRINING PENGGUNA
  Widget _buildScreeningHistoryCard(List<PasienSkriningModel> screenings) {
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
              Text(
                'Riwayat Skrining AI',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AdminColors.textDark,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AdminColors.tint,
                  borderRadius: BorderRadius.circular(AdminRadius.pill),
                ),
                child: Text(
                  '${screenings.length} Pemeriksaan',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: AdminColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (screenings.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: AdminColors.cardBgLight,
                borderRadius: BorderRadius.circular(AdminRadius.cardSmall),
                border: Border.all(color: AdminColors.borderLight),
              ),
              child: Center(
                child: Column(
                  children: [
                    const Icon(Icons.health_and_safety_outlined,
                        size: 36, color: AdminColors.textMuted),
                    const SizedBox(height: 6),
                    Text(
                      'Belum Ada Riwayat Skrining',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AdminColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Pengguna ini belum pernah menyelesaikan formulir skrining risiko kanker payudara.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: AdminColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              children: screenings.map((item) {
                return _buildScreeningItem(item);
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildScreeningItem(PasienSkriningModel item) {
    final statusColor = item.berisiko ? AdminColors.statusRed : AdminColors.statusGreen;
    final statusBg = item.berisiko ? AdminColors.statusRedBg : AdminColors.statusGreenBg;
    final statusText = item.berisiko ? 'Stadium Lanjut (Berisiko)' : 'Stadium Awal (Aman)';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AdminColors.background,
        borderRadius: BorderRadius.circular(AdminRadius.cardSmall),
        border: Border.all(color: AdminColors.border, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AdminRadius.cardSmall),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PetugasPasienDetailScreen(pasien: item),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: statusBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    item.berisiko ? Icons.warning_amber_rounded : Icons.check_circle_outline_rounded,
                    color: statusColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        statusText,
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tanggal: ${item.tanggalFormatted} • IMT: ${item.imtFormatted}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AdminColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AdminColors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

