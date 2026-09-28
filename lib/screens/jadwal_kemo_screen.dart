import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';
import '../models/jadwal_kemo_model.dart';
import '../services/calendar_kemo_service.dart';
import '../services/jadwal_kemo_service.dart';
import '../services/notifikasi_kemo_service.dart';

/// Halaman Kalender dan Pengelolaan Jadwal Kemoterapi B-Care
class JadwalKemoScreen extends StatefulWidget {
  final DateTime? initialDate;
  final int? initialJadwalId;

  const JadwalKemoScreen({
    super.key,
    this.initialDate,
    this.initialJadwalId,
  });

  @override
  State<JadwalKemoScreen> createState() => _JadwalKemoScreenState();
}

class _JadwalKemoScreenState extends State<JadwalKemoScreen> {
  // Palet warna tema B-Care
  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _maroonDark = Color(0xFFBD4560);
  static const Color _headerGradientStart = Color(0xFFE86980);
  static const Color _headerGradientEnd = Color(0xFFD9536B);
  static const Color _calendarCardBg = Color(0xFFFFEEF2);
  static const Color _weekendCellBg = Color(0xFFF7E2D6);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textGrey = Color(0xFF757575);

  late DateTime _displayedMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = widget.initialDate ?? DateTime(now.year, now.month, now.day);
    _displayedMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);

    // Jika dibuka dengan initialJadwalId, sesuaikan tanggal setelah data service tersedia
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialJadwalId != null) {
        final service = context.read<JadwalKemoService>();
        final j = service.getJadwalById(widget.initialJadwalId!);
        if (j != null && mounted) {
          setState(() {
            _selectedDate = DateTime(j.waktu.year, j.waktu.month, j.waktu.day);
            _displayedMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
          });
        }
      }
    });
  }

  /// Menghitung label zona waktu perangkat (+7 WIB, +8 WITA, +9 WIT, lainnya GMT±X)
  String _getTimezoneLabel() {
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

  /// Pindah ke bulan sebelumnya
  void _prevMonth() {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month - 1, 1);
    });
  }

  /// Pindah ke bulan berikutnya
  void _nextMonth() {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 1);
    });
  }

  /// Membuka dialog panduan optimasi baterai dan autostart
  void _showBatteryOptimizationGuide() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.alarm_on_rounded, color: _primaryPink, size: 26),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Agar Alarm Tidak Terlewat',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _textDark,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'Beberapa smartphone (seperti Xiaomi, Oppo, Vivo, Samsung, dan realme) dapat mematikan alarm latar belakang untuk menghemat baterai. Agar pengingat & alarm selalu berbunyi tepat waktu:',
                style: TextStyle(fontSize: 13.5, color: _textDark, height: 1.4),
              ),
              SizedBox(height: 12),
              _GuidePoint(
                number: '1',
                title: 'Matikan Penghemat Baterai untuk B-Care',
                desc: 'Buka Pengaturan HP > Aplikasi > B-Care > Penghemat Baterai > Pilih "Tidak Ada Pembatasan" (No Restrictions).',
              ),
              SizedBox(height: 8),
              _GuidePoint(
                number: '2',
                title: 'Izinkan Mulai Otomatis (Autostart)',
                desc: 'Buka Pengaturan HP > Aplikasi > B-Care > Aktifkan "Mulai Otomatis" (Autostart).',
              ),
              SizedBox(height: 8),
              _GuidePoint(
                number: '3',
                title: 'Kunci Aplikasi di Layar Terbuka',
                desc: 'Buka Recent Apps, tahan aplikasi B-Care lalu ketuk ikon gembok agar tidak tertutup saat membersihkan RAM.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: TextButton.styleFrom(foregroundColor: _primaryPink),
            child: const Text('Mengerti', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  /// Cek dan minta izin kalender perangkat
  Future<bool> _ensureCalendarPermission() async {
    final calService = CalendarKemoService();
    final hasPerm = await calService.hasPermissions();
    if (hasPerm) return true;

    final granted = await calService.requestPermissions();
    if (!granted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Izin kalender belum aktif. Jadwal tetap tersimpan dengan alarm.'),
          backgroundColor: Colors.blueGrey.shade800,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Pengaturan',
            textColor: Colors.amberAccent,
            onPressed: () => Geolocator.openAppSettings(),
          ),
        ),
      );
    }
    return granted;
  }

  /// Dialog pemilihan kalender perangkat (Google Calendar / kalender lainnya)
  Future<void> _showCalendarPickerModal() async {
    final calService = CalendarKemoService();
    final hasPerm = await calService.hasPermissions();
    if (!hasPerm) {
      final granted = await calService.requestPermissions();
      if (!granted) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Izin kalender diperlukan untuk memilih kalender sinkronisasi.'),
            backgroundColor: Colors.orange.shade800,
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'Pengaturan',
              textColor: Colors.white,
              onPressed: () => Geolocator.openAppSettings(),
            ),
          ),
        );
        return;
      }
    }

    final calendars = await calService.getWritableCalendars();
    final savedId = await calService.getSavedCalendarId();

    if (!mounted) return;

    if (calendars.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak ditemukan kalender yang dapat ditulisi di perangkat ini.'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.event_note_rounded, color: _primaryPink, size: 26),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Pilih Kalender Sinkronisasi',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: _textGrey),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Jadwal kemoterapi akan otomatis disinkronkan ke kalender ini (misalnya Google Calendar):',
                  style: TextStyle(fontSize: 13, color: _textGrey),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: calendars.length,
                    separatorBuilder: (sepCtx, index) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final cal = calendars[index];
                      final isSelected = cal.id == savedId;
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isSelected ? _primaryPink : Colors.grey.shade200,
                          foregroundColor: isSelected ? Colors.white : _textDark,
                          child: const Icon(Icons.calendar_today_rounded, size: 20),
                        ),
                        title: Text(
                          cal.name ?? 'Kalender',
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? _primaryPink : _textDark,
                          ),
                        ),
                        subtitle: Text(
                          cal.accountName ?? 'Akun lokal',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle_rounded, color: _primaryPink)
                            : null,
                        onTap: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          if (cal.id != null) {
                            await calService.setSelectedCalendarId(cal.id!);
                          }
                          if (!ctx.mounted) return;
                          Navigator.pop(ctx);
                          if (!mounted) return;
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text('Kalender aktif: ${cal.name}'),
                              backgroundColor: _maroonDark,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Cek dan minta izin notifikasi sebelum menambah jadwal
  Future<bool> _ensurePermissions() async {
    final notifService = NotifikasiKemoService();

    final hasNotif = await notifService.checkNotificationPermission();
    if (!hasNotif) {
      final requested = await notifService.requestNotificationPermission();
      if (!requested) {
        if (!mounted) return false;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Izin notifikasi belum diaktifkan. Alarm mungkin tidak berbunyi.'),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }

    final hasExact = await notifService.canScheduleExactAlarms();
    if (!hasExact) {
      await notifService.requestExactAlarmsPermission();
    }

    // Minta izin kalender secara non-blocking
    await _ensureCalendarPermission();

    return true;
  }

  /// Alur penambahan jadwal kemoterapi baru
  Future<void> _handleTambahJadwal() async {
    await _ensurePermissions();
    if (!mounted) return;

    // Tampilkan TimePicker bernuansa pink
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 7, minute: 0),
      helpText: 'PILIH WAKTU',
      cancelText: 'BATAL',
      confirmText: 'OKE',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _primaryPink,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: _textDark,
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              dialHandColor: _primaryPink,
              dialBackgroundColor: const Color(0xFFF4F4F6),
              hourMinuteColor: WidgetStateColor.resolveWith((states) =>
                  states.contains(WidgetState.selected)
                      ? _primaryPink
                      : const Color(0xFFEFEFF2)),
              hourMinuteTextColor: WidgetStateColor.resolveWith((states) =>
                  states.contains(WidgetState.selected)
                      ? Colors.white
                      : _textDark),
              entryModeIconColor: _primaryPink,
              helpTextStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: _primaryPink,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime == null || !mounted) return;

    final targetDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    final service = context.read<JadwalKemoService>();
    final result = await service.tambahJadwal(targetDateTime);

    if (!mounted) return;

    if (!result.sukses) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.pesan),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Tampilkan snackbar sukses
    final notif = result.notifikasiResult;
    String feedbackMsg = 'Jadwal tersimpan. Pengingat 30 menit sebelumnya dan alarm sudah diaktifkan.';
    Color snackbarColor = _maroonDark;

    if (notif != null && !notif.exactAlarmDigunakan) {
      feedbackMsg = 'Jadwal tersimpan. Izin exact alarm belum aktif, waktu alarm mungkin sedikit meleset.';
      snackbarColor = Colors.orange.shade800;
    } else if (notif != null && notif.pengingatDilewati) {
      feedbackMsg = 'Jadwal tersimpan. Karena waktu kurang dari 30 menit, hanya alarm tepat waktu yang diaktifkan.';
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(feedbackMsg),
        backgroundColor: snackbarColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );

    // Tampilkan panduan optimasi baterai sekali saat jadwal pertama dibuat
    final prefs = await SharedPreferences.getInstance();
    final bool guideShown = prefs.getBool('bcare_battery_guide_shown') ?? false;
    if (!guideShown && mounted) {
      await prefs.setBool('bcare_battery_guide_shown', true);
      _showBatteryOptimizationGuide();
    }
  }

  /// Mengedit waktu jadwal yang sudah ada
  Future<void> _handleEditJadwal(JadwalKemo jadwal) async {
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
              primary: _primaryPink,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: _textDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime == null || !mounted) return;

    final targetDateTime = DateTime(
      jadwal.waktu.year,
      jadwal.waktu.month,
      jadwal.waktu.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    final service = context.read<JadwalKemoService>();
    final result = await service.ubahJadwal(jadwal.id, targetDateTime);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.pesan),
        backgroundColor: result.sukses ? _maroonDark : Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Menghapus jadwal dengan dialog konfirmasi
  Future<void> _handleHapusJadwal(JadwalKemo jadwal) async {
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
            child: const Text('Batal', style: TextStyle(color: _textGrey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryPink,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final service = context.read<JadwalKemoService>();
      await service.hapusJadwal(jadwal.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Jadwal dan alarm berhasil dihapus'),
            backgroundColor: _maroonDark,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final jadwalService = context.watch<JadwalKemoService>();
    final jadwalHariIni = jadwalService.jadwalPadaTanggal(_selectedDate);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Wave lembut di background bawah
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 180,
            child: CustomPaint(
              painter: _BottomSoftWavePainter(),
            ),
          ),

          // Konten Utama
          Column(
            children: [
              // 1. Header Gradient Melengkung (AppBar kustom)
              _buildCurvedHeader(context),

              // 2. Body Panel Putih Melengkung
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Navigasi Bulan (September 2026)
                      _buildMonthNavigationHeader(),

                      const SizedBox(height: 12),

                      // Kartu Kalender 7 Kolom x 6 Baris
                      _buildCalendarCard(jadwalService),

                      const SizedBox(height: 20),

                      // List Kartu Jadwal pada Tanggal Terpilih
                      _buildJadwalListSection(jadwalHariIni),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Tombol "Tambah Jadwal" di Bagian Bawah
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _handleTambahJadwal,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _maroonDark,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: _maroonDark.withOpacity(0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Tambah Jadwal',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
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
          colors: [_headerGradientStart, _headerGradientEnd],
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
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.chevron_left_rounded,
                      color: _maroonDark,
                      size: 28,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 14),

              // Judul "Jadwal Kemoterapi" Putih Bold
              const Expanded(
                child: Text(
                  'Jadwal Kemoterapi',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),

              // Tombol Pilih Kalender Sinkronisasi
              IconButton(
                onPressed: _showCalendarPickerModal,
                icon: const Icon(Icons.calendar_month_rounded, color: Colors.white),
                tooltip: 'Pilih Kalender Sinkronisasi',
              ),

              // Tombol Bantuan Optimasi Baterai
              IconButton(
                onPressed: _showBatteryOptimizationGuide,
                icon: const Icon(Icons.info_outline_rounded, color: Colors.white),
                tooltip: 'Panduan Alarm',
              ),

              // Tombol Debug (Khusus kDebugMode) untuk tes notifikasi 10 detik
              if (kDebugMode)
                IconButton(
                  onPressed: () async {
                    final canExact = await NotifikasiKemoService().ujiCobaNotifikasi10Detik();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          canExact
                              ? 'Tes alarm 10 detik dimulai. Kunci layar atau tutup app!'
                              : 'Tes alarm dimulai (mode inexact).',
                        ),
                        backgroundColor: _primaryPink,
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 4),
                      ),
                    );
                  },
                  icon: const Icon(Icons.alarm_add_rounded, color: Colors.white),
                  tooltip: 'Tes Notifikasi (10 detik)',
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Header Navigasi Bulan dengan panah kiri/kanan
  Widget _buildMonthNavigationHeader() {
    final String monthYearStr = DateFormat('MMMM yyyy', 'id_ID').format(_displayedMonth);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: _prevMonth,
            icon: const Icon(Icons.chevron_left_rounded, size: 28, color: _textDark),
            tooltip: 'Bulan sebelumnya',
          ),
          Text(
            monthYearStr,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: _textDark,
            ),
          ),
          IconButton(
            onPressed: _nextMonth,
            icon: const Icon(Icons.chevron_right_rounded, size: 28, color: _textDark),
            tooltip: 'Bulan berikutnya',
          ),
        ],
      ),
    );
  }

  /// Kartu Kalender 7 Kolom x 6 Baris Sesuai Spesifikasi Desain & Instruksi Bug Fix
  Widget _buildCalendarCard(JadwalKemoService service) {
    final firstDayOfMonth = DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    final daysInMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;

    // Senin = 1, Minggu = 7.
    // Offset di grid: Senin di kolom 0, Minggu di kolom 6.
    final int startOffset = firstDayOfMonth.weekday - 1;

    // Header Hari: M, T, W, T, F, S, S (Senin sampai Minggu, Minggu merah)
    final daysHeader = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _calendarCardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Baris Hari
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (colIndex) {
              final isSunday = colIndex == 6;
              return Expanded(
                child: Center(
                  child: Text(
                    daysHeader[colIndex],
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isSunday ? const Color(0xFFE53935) : _textDark,
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 10),

          // Grid Kalender: 6 Baris x 7 Kolom = 42 Sel
          Column(
            children: List.generate(6, (rowIndex) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3.5),
                child: Row(
                  children: List.generate(7, (colIndex) {
                    final cellIndex = rowIndex * 7 + colIndex;
                    final dayNumber = cellIndex - startOffset + 1;
                    final bool isValidDay = dayNumber >= 1 && dayNumber <= daysInMonth;

                    final bool isWeekend = (colIndex == 5 || colIndex == 6); // Sabtu & Minggu

                    if (!isValidDay) {
                      // Sel di luar bulan ini tetap tampil sebagai pill kosong tanpa angka
                      return Expanded(
                        child: Container(
                          height: 38,
                          margin: const EdgeInsets.symmetric(horizontal: 2.5),
                          decoration: BoxDecoration(
                            color: isWeekend ? _weekendCellBg.withOpacity(0.5) : Colors.white.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    }

                    final cellDate = DateTime(_displayedMonth.year, _displayedMonth.month, dayNumber);
                    final isSelected = cellDate.year == _selectedDate.year &&
                        cellDate.month == _selectedDate.month &&
                        cellDate.day == _selectedDate.day;

                    final hasJadwal = service.adaJadwalPadaTanggal(cellDate);

                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedDate = cellDate;
                          });
                        },
                        child: Container(
                          height: 38,
                          margin: const EdgeInsets.symmetric(horizontal: 2.5),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? _primaryPink
                                : (isWeekend ? _weekendCellBg : Colors.white),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: _primaryPink.withOpacity(0.35),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                '$dayNumber',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                  color: isSelected ? Colors.white : _textDark,
                                ),
                              ),
                              if (hasJadwal)
                                Positioned(
                                  bottom: 4,
                                  child: Container(
                                    width: 4.5,
                                    height: 4.5,
                                    decoration: BoxDecoration(
                                      color: isSelected ? Colors.white : _maroonDark,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  /// Section Kartu Jadwal pada Tanggal Terpilih
  Widget _buildJadwalListSection(List<JadwalKemo> jadwalList) {
    if (jadwalList.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF0F0F0)),
        ),
        child: Column(
          children: const [
            Icon(Icons.event_available_rounded, size: 40, color: Color(0xFFCCCCCC)),
            SizedBox(height: 10),
            Text(
              'Belum ada jadwal pada tanggal ini',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: _textGrey,
              ),
            ),
          ],
        ),
      );
    }

    final timezoneLabel = _getTimezoneLabel();
    final now = DateTime.now();

    return Column(
      children: jadwalList.map((jadwal) {
        final bool isPast = jadwal.waktu.isBefore(now);
        final String formattedDate = DateFormat('d MMMM yyyy', 'id_ID').format(jadwal.waktu);
        final String formattedTime = DateFormat('HH:mm').format(jadwal.waktu);

        return Opacity(
          opacity: isPast ? 0.6 : 1.0,
          child: Container(
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isPast ? const Color(0xFFE0E0E0) : const Color(0xFFFFD4DC),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Label Tab Tanggal di Pojok Kiri Atas
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: const BoxDecoration(
                    color: _primaryPink,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      bottomRight: Radius.circular(14),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formattedDate,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      if (isPast) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Sudah lewat',
                            style: TextStyle(fontSize: 10, color: Colors.white),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Isi Kartu
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Jangan lupa, kemoterapi Pada :',
                            style: TextStyle(
                              fontSize: 13,
                              color: _textGrey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$formattedTime $timezoneLabel',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF333333),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),

                      // Tombol Aksi Edit & Hapus
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: isPast ? null : () => _handleEditJadwal(jadwal),
                            icon: const Icon(Icons.edit_outlined, size: 20, color: _primaryPink),
                            tooltip: 'Ubah Waktu',
                          ),
                          IconButton(
                            onPressed: () => _handleHapusJadwal(jadwal),
                            icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.red),
                            tooltip: 'Hapus Jadwal',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Item panduan poin-poin
class _GuidePoint extends StatelessWidget {
  final String number;
  final String title;
  final String desc;

  const _GuidePoint({
    required this.number,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFFFFEEF2),
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFFD9536B),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF222222),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF666666),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// CustomPainter untuk wave transparan lembut di bagian bawah
class _BottomSoftWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint1 = Paint()
      ..color = const Color(0xFFD9536B).withOpacity(0.04)
      ..style = PaintingStyle.fill;

    final path1 = Path()
      ..moveTo(0, h * 0.5)
      ..quadraticBezierTo(w * 0.35, h * 0.2, w * 0.7, h * 0.6)
      ..quadraticBezierTo(w * 0.85, h * 0.8, w, h * 0.65)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawPath(path1, paint1);

    final paint2 = Paint()
      ..color = const Color(0xFFBD4560).withOpacity(0.03)
      ..style = PaintingStyle.fill;

    final path2 = Path()
      ..moveTo(0, h * 0.7)
      ..quadraticBezierTo(w * 0.4, h * 0.85, w * 0.8, h * 0.45)
      ..quadraticBezierTo(w * 0.9, h * 0.35, w, h * 0.4)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
