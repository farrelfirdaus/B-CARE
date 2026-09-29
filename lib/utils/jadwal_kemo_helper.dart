import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/jadwal_kemo_model.dart';
import '../services/jadwal_kemo_service.dart';

/// Palet warna bersama untuk modul Jadwal Kemoterapi B-Care
class JadwalKemoColors {
  static const Color primaryPink = Color(0xFFD9536B);
  static const Color maroonDark = Color(0xFFBD4560);
  static const Color headerGradientStart = Color(0xFFE86980);
  static const Color headerGradientEnd = Color(0xFFD9536B);
  static const Color calendarCardBg = Color(0xFFFFEEF2);
  static const Color weekendCellBg = Color(0xFFF7E2D6);
  static const Color textDark = Color(0xFF222222);
  static const Color textGrey = Color(0xFF757575);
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
              primary: JadwalKemoColors.primaryPink,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: JadwalKemoColors.textDark,
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              dialHandColor: JadwalKemoColors.primaryPink,
              dialBackgroundColor: const Color(0xFFF4F4F6),
              hourMinuteColor: WidgetStateColor.resolveWith((states) =>
                  states.contains(WidgetState.selected)
                      ? JadwalKemoColors.primaryPink
                      : const Color(0xFFEFEFF2)),
              hourMinuteTextColor: WidgetStateColor.resolveWith((states) =>
                  states.contains(WidgetState.selected)
                      ? Colors.white
                      : JadwalKemoColors.textDark),
              entryModeIconColor: JadwalKemoColors.primaryPink,
              helpTextStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: JadwalKemoColors.primaryPink,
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
    final result = await service.ubahJadwal(jadwal.id, targetDateTime);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.pesan),
        backgroundColor: result.sukses ? JadwalKemoColors.maroonDark : Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Menghapus jadwal dengan dialog konfirmasi
  static Future<void> handleHapusJadwal(BuildContext context, JadwalKemo jadwal) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Hapus Jadwal?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(
          'Apakah Anda yakin ingin menghapus jadwal kemoterapi pukul ${DateFormat('HH:mm').format(jadwal.waktu)} ${DateFormat('d MMMM yyyy', 'id_ID').format(jadwal.waktu)}? Alarm dan pengingat akan dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal', style: TextStyle(color: JadwalKemoColors.textGrey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: JadwalKemoColors.primaryPink,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final service = context.read<JadwalKemoService>();
      await service.hapusJadwal(jadwal.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Jadwal dan alarm berhasil dihapus'),
            backgroundColor: JadwalKemoColors.maroonDark,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
