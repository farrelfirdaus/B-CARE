import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/preference_service.dart';
import '../theme/app_colors.dart';

/// Halaman Pengaturan Notifikasi Aplikasi B-Care
class PengaturanNotifikasiScreen extends StatefulWidget {
  const PengaturanNotifikasiScreen({super.key});

  @override
  State<PengaturanNotifikasiScreen> createState() =>
      _PengaturanNotifikasiScreenState();
}

class _PengaturanNotifikasiScreenState extends State<PengaturanNotifikasiScreen> {
  late bool _notifEnabled;
  late bool _notifJadwal;
  late bool _notifHasil;
  late bool _notifAktivitas;

  static const Color _primaryPink = Color(0xFFBE4561);
  static const Color _lightPinkBg = Color(0xFFFBE0E5);
  static const Color _borderColor = Color(0xFFF4C6D0);

  @override
  void initState() {
    super.initState();
    _notifEnabled = PreferenceService.instance.notifEnabled;
    _notifJadwal = PreferenceService.instance.notifJadwal;
    _notifHasil = PreferenceService.instance.notifHasil;
    _notifAktivitas = PreferenceService.instance.notifAktivitas;
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
        ),
        backgroundColor: _primaryPink,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: _lightPinkBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chevron_left_rounded,
              color: _primaryPink,
              size: 24,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Pengaturan Notifikasi',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _primaryPink,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Master Switch Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _lightPinkBg.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _borderColor, width: 1.2),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _primaryPink.withValues(alpha: 0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      _notifEnabled
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_off_rounded,
                      color: _primaryPink,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Semua Notifikasi',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        Text(
                          'Aktifkan seluruh pemberitahuan',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _notifEnabled,
                    activeColor: _primaryPink,
                    activeTrackColor: _borderColor,
                    onChanged: (val) async {
                      setState(() {
                        _notifEnabled = val;
                      });
                      await PreferenceService.instance.setNotifEnabled(val);
                      _showFeedback(
                        val
                            ? 'Notifikasi aplikasi diaktifkan'
                            : 'Seluruh notifikasi aplikasi dinonaktifkan',
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Jenis Pemberitahuan',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: _primaryPink,
              ),
            ),
            const SizedBox(height: 12),

            // Card Kontainer Kategori Notifikasi
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _borderColor, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: _primaryPink.withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // 1. Pengingat Jadwal Skrining
                  _buildNotificationTile(
                    icon: Icons.calendar_today_rounded,
                    title: 'Pengingat Jadwal Skrining',
                    description:
                        'Pengingat rutin pemeriksaan payudara mandiri (SADARI) dan jadwal kemoterapi.',
                    value: _notifJadwal,
                    enabled: _notifEnabled,
                    onChanged: (val) async {
                      setState(() {
                        _notifJadwal = val;
                      });
                      await PreferenceService.instance.setNotifJadwal(val);
                      _showFeedback(
                        val
                            ? 'Pengingat skrining diaktifkan'
                            : 'Pengingat skrining dinonaktifkan',
                      );
                    },
                  ),
                  Divider(color: _lightPinkBg, height: 1, thickness: 1),

                  // 2. Notifikasi Hasil Skrining
                  _buildNotificationTile(
                    icon: Icons.assignment_turned_in_rounded,
                    title: 'Hasil Skrining Tersedia',
                    description:
                        'Pemberitahuan saat analisis tingkat risiko dan perhitungan IMT telah selesai.',
                    value: _notifHasil,
                    enabled: _notifEnabled,
                    onChanged: (val) async {
                      setState(() {
                        _notifHasil = val;
                      });
                      await PreferenceService.instance.setNotifHasil(val);
                      _showFeedback(
                        val
                            ? 'Notifikasi hasil skrining diaktifkan'
                            : 'Notifikasi hasil skrining dinonaktifkan',
                      );
                    },
                  ),
                  Divider(color: _lightPinkBg, height: 1, thickness: 1),

                  // 3. Aktivitas Terbaru Aplikasi
                  _buildNotificationTile(
                    icon: Icons.article_rounded,
                    title: 'Aktivitas Terbaru Aplikasi',
                    description:
                        'Informasi artikel edukasi terbaru, tips pencegahan kanker, dan komunitas.',
                    value: _notifAktivitas,
                    enabled: _notifEnabled,
                    onChanged: (val) async {
                      setState(() {
                        _notifAktivitas = val;
                      });
                      await PreferenceService.instance.setNotifAktivitas(val);
                      _showFeedback(
                        val
                            ? 'Pemberitahuan aktivitas diaktifkan'
                            : 'Pemberitahuan aktivitas dinonaktifkan',
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Petunjuk Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _lightPinkBg.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: _primaryPink,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Pengaturan notifikasi disimpan secara otomatis di perangkat dan berlaku saat aplikasi dijalankan.',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.black87,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationTile({
    required IconData icon,
    required String title,
    required String description,
    required bool value,
    required bool enabled,
    required ValueChanged<bool> onChanged,
  }) {
    final effectiveValue = enabled && value;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _lightPinkBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: enabled ? _primaryPink : Colors.grey,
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
                    color: enabled ? Colors.black87 : Colors.grey,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: enabled ? Colors.black54 : Colors.grey,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Switch(
            value: effectiveValue,
            activeColor: _primaryPink,
            activeTrackColor: _borderColor,
            onChanged: enabled ? onChanged : null,
          ),
        ],
      ),
    );
  }
}

