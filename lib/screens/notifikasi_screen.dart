import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../services/preference_service.dart';
import '../widgets/profile_header.dart';

/// Halaman Pengaturan Notifikasi B-Care (Layar D)
class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  late bool _jadwal;
  late bool _hasil;
  late bool _tips;
  late bool _promo;

  @override
  void initState() {
    super.initState();
    final prefs = PreferenceService.instance;
    _jadwal = prefs.notifJadwal;
    _hasil = prefs.notifHasil;
    _tips = prefs.notifTips;
    _promo = prefs.notifPromo;
  }

  void _updateJadwal(bool val) {
    setState(() => _jadwal = val);
    PreferenceService.instance.setNotifJadwal(val);
    _showToast('Pengingat Jadwal Skrining ${val ? "diaktifkan" : "dinonaktifkan"}');
  }

  void _updateHasil(bool val) {
    setState(() => _hasil = val);
    PreferenceService.instance.setNotifHasil(val);
    _showToast('Hasil Skrining Baru ${val ? "diaktifkan" : "dinonaktifkan"}');
  }

  void _updateTips(bool val) {
    setState(() => _tips = val);
    PreferenceService.instance.setNotifTips(val);
    _showToast('Tips Kesehatan ${val ? "diaktifkan" : "dinonaktifkan"}');
  }

  void _updatePromo(bool val) {
    setState(() => _promo = val);
    PreferenceService.instance.setNotifPromo(val);
    _showToast('Promo & Info Aplikasi ${val ? "diaktifkan" : "dinonaktifkan"}');
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.accentPink,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1200),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bodyWhite,
      body: Column(
        children: [
          // Header Gradasi Reusable
          ProfileHeader(
            title: 'Notifikasi',
            onBack: () => Navigator.pop(context),
          ),

          // List Pengaturan Notifikasi dengan Switch
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // 1. Pengingat Jadwal Skrining
                _buildNotifItem(
                  icon: Icons.calendar_today_rounded,
                  title: 'Pengingat Jadwal Skrining',
                  subtitle: 'Pengingat pemeriksaan SADARI dan IMT bulanan',
                  value: _jadwal,
                  onChanged: _updateJadwal,
                ),
                const Divider(color: AppColors.dividerGrey, height: 1),

                // 2. Hasil Skrining Baru
                _buildNotifItem(
                  icon: Icons.fact_check_outlined,
                  title: 'Hasil Skrining Baru',
                  subtitle: 'Pemberitahuan saat evaluasi risiko IMT selesai',
                  value: _hasil,
                  onChanged: _updateHasil,
                ),
                const Divider(color: AppColors.dividerGrey, height: 1),

                // 3. Tips Kesehatan
                _buildNotifItem(
                  icon: Icons.lightbulb_outline_rounded,
                  title: 'Tips Kesehatan',
                  subtitle: 'Artikel pencegahan dini dan gaya hidup sehat',
                  value: _tips,
                  onChanged: _updateTips,
                ),
                const Divider(color: AppColors.dividerGrey, height: 1),

                // 4. Promo & Info Aplikasi
                _buildNotifItem(
                  icon: Icons.campaign_outlined,
                  title: 'Promo & Info Aplikasi',
                  subtitle: 'Info fitur baru dan kegiatan edukasi faskes',
                  value: _promo,
                  onChanged: _updatePromo,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotifItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          // Icon Outline textMaroon
          Icon(
            icon,
            color: AppColors.textMaroon,
            size: 24,
          ),
          const SizedBox(width: 16),

          // Teks Judul & Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),

          // Trailing Switch dengan activeColor accentPink
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.accentPink,
            activeTrackColor: AppColors.lightPinkCard,
          ),
        ],
      ),
    );
  }
}
