import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/jadwal_kemo_model.dart';
import '../services/jadwal_kemo_service.dart';

/// Palet warna bersama untuk modul Jadwal Kemoterapi B-Care
class JadwalKemoColors {
  static const Color primaryPink = Color(0xFFB5405E);
  static const Color maroonDark = Color(0xFFB5405E);
  static const Color headerGradientStart = Color(0xFFF0708F);
  static const Color headerGradientEnd = Color(0xFFB5405E);
  static const Color calendarCardBg = Color(0xFFFFE3EA);
  static const Color weekendCellBg = Color(0xFFFDECEC);
  static const Color textDark = Color(0xFF3A3A3A);
  static const Color textGrey = Color(0xFF8A8A8A);
}

/// Helper bersama untuk operasi Jadwal Kemoterapi
class JadwalKemoHelper {
  /// Menghitung label zona waktu perangkat (+7 WIB, +8 WITA, +9 WIT, lainnya GMT±X)
  static String getTimezoneLabel() {
    final offset = DateTime.now().timeZoneOffset;
    final inHours = offset.inHours;
    if (inHours == 7 && offset.inMinutes % 60 == 0) return 'WIB';
    if (inHours == 8 && offset.inMinutes % 60 == 0) return 'WITA';
    if (inHours == 9 && offset.inMinutes % 60 == 0) return 'WIT';

    final sign = offset.isNegative ? '-' : '+';
    final h = inHours.abs().toString();
    final m = offset.inMinutes.abs() % 60;
    if (m == 0) {
      return 'GMT$sign$h';
    }
    return 'GMT$sign$h:${m.toString().padLeft(2, '0')}';
  }

  /// Mengedit waktu jadwal yang sudah ada (dipakai bersama oleh Screen A dan Screen B)
  static Future<void> handleEditJadwal(BuildContext context, JadwalKemo jadwal) async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: jadwal.waktu.hour, minute: jadwal.waktu.minute),
      helpText: 'UBAH WAKTU KEMO',
      cancelText: 'BATAL',
      confirmText: 'SIMPAN',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFB5405E),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF3A3A3A),
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              dialHandColor: const Color(0xFFB5405E),
              dialBackgroundColor: const Color(0xFFFFF8FA),
              hourMinuteColor: WidgetStateColor.resolveWith((states) =>
                  states.contains(WidgetState.selected)
                      ? const Color(0xFFB5405E)
                      : const Color(0xFFFFE3EA)),
              hourMinuteTextColor: WidgetStateColor.resolveWith((states) =>
                  states.contains(WidgetState.selected)
                      ? Colors.white
                      : const Color(0xFF3A3A3A)),
              entryModeIconColor: const Color(0xFFB5405E),
              helpTextStyle: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFB5405E),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime == null || !context.mounted) return;

    final targetDateTime = DateTime(
      jadwal.waktu.year,
      jadwal.waktu.month,
      jadwal.waktu.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    final service = context.read<JadwalKemoService>();
    final result = await service.ubahJadwal(
      jadwal.id,
      targetDateTime,
      docId: jadwal.docId,
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.pesan),
        backgroundColor: result.sukses ? const Color(0xFFB5405E) : const Color(0xFFD32F2F),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Menghapus jadwal dengan dialog konfirmasi bergaya radius 20, tombol pill, tombol hapus merah
  static Future<void> handleHapusJadwal(BuildContext context, JadwalKemo jadwal) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Hapus Jadwal?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 17, color: const Color(0xFF3A3A3A)),
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus jadwal "${jadwal.tindakan}" pukul ${DateFormat('HH:mm').format(jadwal.waktu)} ${DateFormat('d MMMM yyyy', 'id_ID').format(jadwal.waktu)}? Alarm dan pengingat akan dibatalkan.',
          style: GoogleFonts.poppins(fontSize: 13.5, color: const Color(0xFF4A4A4A), height: 1.45),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF8A8A8A),
              side: const BorderSide(color: Color(0xFFF0D9DE)),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
            child: Text('Batal', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: Text('Hapus', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final service = context.read<JadwalKemoService>();
      await service.hapusJadwal(jadwal.id, docId: jadwal.docId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Jadwal dan alarm berhasil dihapus'),
            backgroundColor: Color(0xFFB5405E),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
