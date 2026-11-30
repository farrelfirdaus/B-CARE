import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/jadwal_kemo_model.dart';
import '../services/jadwal_kemo_service.dart';
import '../utils/jadwal_kemo_helper.dart';
import '../widgets/schedule_card.dart';
import '../widgets/skrining_blob_background.dart';

/// Halaman "Jadwal Mendatang" (Screen B)
/// Menampilkan daftar jadwal kemoterapi mendatang (hari ini dan masa depan),
/// dikelompokkan berdasarkan tanggal dengan desain selaras B-CARE.
class JadwalMendatangScreen extends StatelessWidget {
  const JadwalMendatangScreen({super.key});

  static const Color _primary = Color(0xFFB5405E);
  static const Color _primarySoft = Color(0xFFF0708F);
  static const Color _tint = Color(0xFFFFE3EA);
  static const Color _border = Color(0xFFF0D9DE);
  static const Color _textTitle = Color(0xFF3A3A3A);
  static const Color _textMuted = Color(0xFF8A8A8A);

  @override
  Widget build(BuildContext context) {
    final jadwalService = context.watch<JadwalKemoService>();
    final now = DateTime.now();
    final nowMinute = DateTime(now.year, now.month, now.day, now.hour, now.minute);
    final timezoneLabel = JadwalKemoHelper.getTimezoneLabel();

    // Saring hanya jadwal hari ini dan yang akan datang
    final upcomingJadwal = jadwalService.daftarJadwal
        .where((j) => !j.waktu.isBefore(nowMinute))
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
      body: SkriningBlobBackground(
        variant: SkriningBlobVariant.opening,
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header bar: Tombol Back Bulat Solid `#F0708F` & Judul
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _primarySoft,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: _primary.withValues(alpha: 0.20),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.chevron_left_rounded,
                            size: 26,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'Jadwal Mendatang',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _primary,
                      ),
                    ),
                  ],
                ),
              ),

              // Konten Daftar
              Expanded(
                child: upcomingJadwal.isEmpty
                    ? _buildEmptyState(context)
                    : SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Label Banner Bulan
                            _buildMonthLabelBanner(currentMonthStr, upcomingJadwal.length),

                            const SizedBox(height: 18),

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
                                    _buildDateGroupHeader(dateKey, isToday),
                                    const SizedBox(height: 8),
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
        ),
      ),
    );
  }

  Widget _buildMonthLabelBanner(String monthStr, int totalCount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _tint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                size: 20,
                color: _primary,
              ),
              const SizedBox(width: 8),
              Text(
                monthStr,
                style: GoogleFonts.poppins(
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  color: _textTitle,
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
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: _primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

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
              color: _primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formattedDate,
            style: GoogleFonts.poppins(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              color: _textTitle,
            ),
          ),
          if (isToday) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFFE0B2), width: 1),
              ),
              child: Text(
                'Hari Ini',
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFF5A623),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: _tint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.event_note_rounded,
                size: 36,
                color: _primary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Belum Ada Jadwal Mendatang',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: _textTitle,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Saat ini belum ada jadwal kemoterapi mendatang. Anda dapat menambahkan jadwal baru melalui kalender utama.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: _textMuted,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: const Text('Kembali ke Kalender'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
