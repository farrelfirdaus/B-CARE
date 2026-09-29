import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/jadwal_kemo_model.dart';
import '../utils/jadwal_kemo_helper.dart';

/// Kartu jadwal kemoterapi bersama untuk JadwalKemoScreen dan JadwalMendatangScreen.
/// Mengadopsi tata letak reference (rounded card, ikon jam, aksi edit/hapus)
/// dengan palet warna asli B-Care (pink/maroon).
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
    final String formattedDate = DateFormat('d MMMM yyyy', 'id_ID').format(jadwal.waktu);

    return Opacity(
      opacity: isPast ? 0.65 : 1.0,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isPast ? const Color(0xFFE8E8E8) : const Color(0xFFFFD4DC),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: isPast ? null : (onTap ?? onEdit),
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  // Ikon Jam Bulat Bernuansa Pink
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: isPast
                          ? const Color(0xFFF2F2F2)
                          : JadwalKemoColors.calendarCardBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.access_time_rounded,
                      color: isPast
                          ? JadwalKemoColors.textGrey
                          : JadwalKemoColors.primaryPink,
                      size: 24,
                    ),
                  ),

                  const SizedBox(width: 14),

                  // Informasi Jadwal: Waktu & Catatan/Status
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showDateHeader) ...[
                          Text(
                            formattedDate,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: JadwalKemoColors.primaryPink,
                            ),
                          ),
                          const SizedBox(height: 2),
                        ],
                        Row(
                          children: [
                            Text(
                              '$formattedTime $timezoneLabel',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isPast
                                    ? JadwalKemoColors.textGrey
                                    : JadwalKemoColors.textDark,
                                letterSpacing: 0.3,
                              ),
                            ),
                            if (isPast) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Sudah lewat',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: JadwalKemoColors.textGrey,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          jadwal.catatan != null && jadwal.catatan!.isNotEmpty
                              ? jadwal.catatan!
                              : 'Sesi Kemoterapi',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isPast
                                ? JadwalKemoColors.textGrey
                                : const Color(0xFF666666),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // Aksi Edit & Hapus (atau panah navigasi)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (onEdit != null)
                        IconButton(
                          onPressed: isPast ? null : onEdit,
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 20,
                            color: JadwalKemoColors.primaryPink,
                          ),
                          tooltip: 'Ubah Waktu',
                          splashRadius: 20,
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          padding: const EdgeInsets.all(8),
                        ),
                      if (onDelete != null)
                        IconButton(
                          onPressed: onDelete,
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: Color(0xFFE53935),
                          ),
                          tooltip: 'Hapus Jadwal',
                          splashRadius: 20,
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          padding: const EdgeInsets.all(8),
                        ),
                      if (onEdit == null && onDelete == null && onTap != null && !isPast)
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 22,
                          color: JadwalKemoColors.primaryPink,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
