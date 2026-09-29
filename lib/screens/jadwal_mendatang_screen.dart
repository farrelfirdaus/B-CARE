import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/jadwal_kemo_model.dart';
import '../services/jadwal_kemo_service.dart';
import '../utils/jadwal_kemo_helper.dart';
import '../widgets/schedule_card.dart';

/// Halaman "Jadwal Mendatang" (Screen B)
/// Menampilkan daftar jadwal kemoterapi mendatang (hari ini dan masa depan),
/// dikelompokkan berdasarkan tanggal dengan header bahasa Indonesia.
class JadwalMendatangScreen extends StatelessWidget {
  const JadwalMendatangScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final jadwalService = context.watch<JadwalKemoService>();
    final now = DateTime.now();
    final timezoneLabel = JadwalKemoHelper.getTimezoneLabel();

    // Saring hanya jadwal hari ini dan yang akan datang (hide past schedules)
    final upcomingJadwal = jadwalService.daftarJadwal
        .where((j) => !j.waktu.isBefore(now))
        .toList()
      ..sort((a, b) => a.waktu.compareTo(b.waktu));

    // Kelompokkan jadwal berdasarkan tanggal
    final Map<DateTime, List<JadwalKemo>> groupedByDate = {};
    for (final jadwal in upcomingJadwal) {
      final dateKey = DateTime(jadwal.waktu.year, jadwal.waktu.month, jadwal.waktu.day);
      groupedByDate.putIfAbsent(dateKey, () => []).add(jadwal);
    }

    final String currentMonthStr = DateFormat('MMMM yyyy', 'id_ID').format(now);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header Gradient Melengkung Khas B-Care
          _buildCurvedHeader(context),

          // Konten Daftar Jadwal Mendatang
          Expanded(
            child: upcomingJadwal.isEmpty
                ? _buildEmptyState(context)
                : SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Label Bulan (Sesuai Reference Screen B)
                        _buildMonthLabelBanner(currentMonthStr, upcomingJadwal.length),

                        const SizedBox(height: 16),

                        // Judul Section "Jadwal Mendatang"
                        const Text(
                          'Jadwal Mendatang',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: JadwalKemoColors.textDark,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Grup Jadwal per Tanggal
                        ...groupedByDate.entries.map((entry) {
                          final dateKey = entry.key;
                          final listOnDate = entry.value;
                          final bool isToday = dateKey.year == now.year &&
                              dateKey.month == now.month &&
                              dateKey.day == now.day;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header Tanggal (contoh: "Sabtu, 4 Oktober")
                                _buildDateGroupHeader(dateKey, isToday),

                                const SizedBox(height: 8),

                                // Kartu-kartu Jadwal pada tanggal tersebut
                                ...listOnDate.map((jadwal) {
                                  return ScheduleCard(
                                    jadwal: jadwal,
                                    timezoneLabel: timezoneLabel,
                                    onTap: () => JadwalKemoHelper.handleEditJadwal(context, jadwal),
                                    onEdit: () => JadwalKemoHelper.handleEditJadwal(context, jadwal),
                                    onDelete: () => JadwalKemoHelper.handleHapusJadwal(context, jadwal),
                                  );
                                }),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// 1. AppBar Gradient Pink Melengkung dengan Back Button Bulat Putih
  Widget _buildCurvedHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            JadwalKemoColors.headerGradientStart,
            JadwalKemoColors.headerGradientEnd,
          ],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Row(
            children: [
              // Tombol Back Bulat Putih dengan Panah Pink
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.chevron_left_rounded,
                      color: JadwalKemoColors.maroonDark,
                      size: 28,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 14),

              // Judul Layar
              const Expanded(
                child: Text(
                  'Jadwal Mendatang',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Banner Label Bulan (Screen B reference: bulan label di atas daftar)
  Widget _buildMonthLabelBanner(String monthStr, int totalCount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: JadwalKemoColors.calendarCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFFD4DC),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                size: 20,
                color: JadwalKemoColors.primaryPink,
              ),
              const SizedBox(width: 8),
              Text(
                monthStr,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: JadwalKemoColors.textDark,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$totalCount Jadwal',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: JadwalKemoColors.primaryPink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Header Grup Tanggal (misal: "Sabtu, 4 Oktober")
  Widget _buildDateGroupHeader(DateTime dateKey, bool isToday) {
    final String formattedDate = DateFormat('EEEE, d MMMM', 'id_ID').format(dateKey);

    return Padding(
      padding: const EdgeInsets.only(left: 2, top: 4, bottom: 4),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: JadwalKemoColors.primaryPink,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formattedDate,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: JadwalKemoColors.textDark,
            ),
          ),
          if (isToday) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: JadwalKemoColors.calendarCardBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFFFFD4DC),
                  width: 1,
                ),
              ),
              child: const Text(
                'Hari Ini',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: JadwalKemoColors.primaryPink,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Tampilan jika tidak ada jadwal mendatang
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: JadwalKemoColors.calendarCardBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.event_note_rounded,
                size: 44,
                color: JadwalKemoColors.primaryPink,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Belum Ada Jadwal Mendatang',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: JadwalKemoColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Saat ini belum ada jadwal kemoterapi mendatang. Anda dapat menambahkan jadwal baru melalui kalender utama.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: JadwalKemoColors.textGrey,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: const Text('Kembali ke Kalender'),
              style: OutlinedButton.styleFrom(
                foregroundColor: JadwalKemoColors.primaryPink,
                side: const BorderSide(color: JadwalKemoColors.primaryPink),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
