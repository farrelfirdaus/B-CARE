import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/jadwal_kemo_model.dart';

/// Kartu jadwal kemoterapi bersama untuk JadwalKemoScreen dan JadwalMendatangScreen.
/// Selaras dengan token B-CARE (radius 20, shadow rose, tombol aksi bulat 36px).
class ScheduleCard extends StatelessWidget {
  final JadwalKemo jadwal;
  final String timezoneLabel;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showDateHeader;

  const ScheduleCard({
    super.key,
    required this.jadwal,
    required this.timezoneLabel,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.showDateHeader = false,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final bool isPast = jadwal.waktu.isBefore(now);
    final String formattedTime = DateFormat('HH:mm').format(jadwal.waktu);
    final String formattedDate =
        DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(jadwal.waktu);

    // Tentukan status display
    String displayStatus = jadwal.status;
    if (displayStatus == 'Akan datang') {
      if (jadwal.waktu.year == now.year &&
          jadwal.waktu.month == now.month &&
          jadwal.waktu.day == now.day) {
        displayStatus = 'Hari ini';
      } else if (isPast) {
        displayStatus = 'Selesai';
      }
    }

    final bool isCompleted = displayStatus == 'Selesai';
    final bool isCancelled = displayStatus == 'Dibatalkan';
    final bool isDimmed = isCompleted || isCancelled;

    Color statusBgColor;
    Color statusTextColor;
    Color statusBorderColor;

    switch (displayStatus) {
      case 'Hari ini':
        statusBgColor = const Color(0xFFFFF3E0);
        statusTextColor = const Color(0xFFF5A623);
        statusBorderColor = const Color(0xFFFFE0B2);
        break;
      case 'Selesai':
        statusBgColor = const Color(0xFFE8F5E9);
        statusTextColor = const Color(0xFF2E7D32);
        statusBorderColor = const Color(0xFFC8E6C9);
        break;
      case 'Dibatalkan':
        statusBgColor = const Color(0xFFFDECEC);
        statusTextColor = const Color(0xFFD32F2F);
        statusBorderColor = const Color(0xFFFFCDD2);
        break;
      case 'Akan datang':
      default:
        statusBgColor = const Color(0xFFFFE3EA);
        statusTextColor = const Color(0xFFB5405E);
        statusBorderColor = const Color(0xFFF0D9DE);
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDimmed ? const Color(0xFFEFEFEF) : const Color(0xFFF0D9DE),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFB5405E).withValues(alpha: isDimmed ? 0.05 : 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showDateHeader) ...[
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        size: 13,
                        color: Color(0xFFB5405E),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        formattedDate,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFB5405E),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Divider(height: 1, color: Color(0xFFF5F5F5)),
                  const SizedBox(height: 10),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Lingkaran jam 48px
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? const Color(0xFFE8F5E9)
                            : (isCancelled
                                ? const Color(0xFFF5F5F5)
                                : const Color(0xFFFFE3EA)),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isCompleted
                            ? Icons.check_circle_rounded
                            : Icons.access_time_rounded,
                        color: isCompleted
                            ? const Color(0xFF2E7D32)
                            : (isCancelled
                                ? const Color(0xFF8A8A8A)
                                : const Color(0xFFB5405E)),
                        size: 24,
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Konten tengah: Judul, Waktu, Chip Status
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Judul sesi (Poppins Bold 15, maksimal 2 baris tidak terpotong)
                          Text(
                            jadwal.tindakan,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: isDimmed
                                  ? const Color(0xFF7A7A7A)
                                  : const Color(0xFF3A3A3A),
                              height: 1.25,
                            ),
                          ),

                          const SizedBox(height: 4),

                          // Waktu dengan ikon kecil
                          Row(
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                size: 13,
                                color: Color(0xFFB5405E),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '$formattedTime $timezoneLabel',
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFB5405E),
                                ),
                              ),
                              if (jadwal.rumahSakit != null &&
                                  jadwal.rumahSakit!.isNotEmpty) ...[
                                Text(
                                  ' • ',
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFF8A8A8A),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    jadwal.rumahSakit!,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF6A6A6A),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                          ),

                          const SizedBox(height: 6),

                          // Chip status di baris sendiri
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: statusBgColor,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: statusBorderColor,
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  displayStatus,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: statusTextColor,
                                  ),
                                ),
                              ),
                              if (jadwal.catatan != null &&
                                  jadwal.catatan!.trim().isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF9F9F9),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: const Color(0xFFEFEFEF),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.description_outlined,
                                        size: 11,
                                        color: Color(0xFF8A8A8A),
                                      ),
                                      const SizedBox(width: 4),
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(maxWidth: 130),
                                        child: Text(
                                          jadwal.catatan!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.poppins(
                                            fontSize: 10.5,
                                            color: const Color(0xFF6A6A6A),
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

                    const SizedBox(width: 8),

                    // Aksi kanan: dua tombol bulat 36px (ubah & hapus)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (onEdit != null)
                          SizedBox(
                            width: 44,
                            height: 44,
                            child: Center(
                              child: InkWell(
                                onTap: onEdit,
                                borderRadius: BorderRadius.circular(18),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFFE3EA),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.edit_rounded,
                                      size: 18,
                                      color: Color(0xFFB5405E),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (onDelete != null)
                          SizedBox(
                            width: 44,
                            height: 44,
                            child: Center(
                              child: InkWell(
                                onTap: onDelete,
                                borderRadius: BorderRadius.circular(18),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFDECEC),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                      color: Color(0xFFD32F2F),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (onEdit == null && onDelete == null)
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Icon(
                              Icons.chevron_right_rounded,
                              size: 22,
                              color: Color(0xFFB5405E),
                            ),
                          ),
                      ],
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
}
