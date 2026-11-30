import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/jadwal_kemo_model.dart';
import '../services/calendar_kemo_service.dart';
import '../services/jadwal_kemo_service.dart';
import '../services/notifikasi_kemo_service.dart';
import '../utils/jadwal_kemo_helper.dart';
import '../widgets/schedule_card.dart';
import '../widgets/skrining_blob_background.dart';

/// Halaman Kalender dan Pengelolaan Jadwal Kemoterapi B-Care
/// Desain selaras dengan layar Masuk, Skrining, Artikel, dan Komunitas B-CARE.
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
  // Design tokens selaras dengan B-CARE
  static const Color _primary = Color(0xFFB5405E);
  static const Color _primarySoft = Color(0xFFF0708F);
  static const Color _tint = Color(0xFFFFE3EA);
  static const Color _textTitle = Color(0xFF3A3A3A);
  static const Color _textBody = Color(0xFF4A4A4A);
  static const Color _textMuted = Color(0xFF8A8A8A);
  static const Color _border = Color(0xFFF0D9DE);
  static const Color _cardBg = Colors.white;
  static const Color _inputBg = Color(0xFFFFF8FA);

  // Warna semantik
  static const Color _semanticRed = Color(0xFFD32F2F);
  static const Color _semanticGreen = Color(0xFF2E7D32);
  static const Color _semanticAmber = Color(0xFFF5A623);

  late DateTime _displayedMonth;
  late DateTime _selectedDate;

  // Mode tampilan: true = Kalender, false = Daftar Semua
  bool _isCalendarView = true;

  // Filter status pada mode daftar
  String _selectedStatusFilter = 'Semua';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = widget.initialDate ?? DateTime(now.year, now.month, now.day);
    _displayedMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);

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

  void _prevMonth() {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 1);
    });
  }

  /// Dialog Panduan & Informasi
  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: _tint,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.info_outline_rounded, color: _primary, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Informasi Jadwal',
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: _textTitle,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Kelola jadwal tindakan kemoterapi secara teratur agar pemeriksaan tidak terlewat.',
                style: GoogleFonts.poppins(fontSize: 13, color: _textBody, height: 1.45),
              ),
              const SizedBox(height: 14),
              _buildGuideItem(
                number: '1',
                title: 'Pengingat Otomatis',
                desc: 'Aplikasi mengirimkan notifikasi pengingat sebelum sesi kemoterapi dan alarm tepat waktu.',
              ),
              const SizedBox(height: 10),
              _buildGuideItem(
                number: '2',
                title: 'Sinkronisasi Kalender',
                desc: 'Tindakan dapat disinkronkan langsung ke Google Calendar atau kalender ponsel Anda.',
              ),
              const SizedBox(height: 10),
              _buildGuideItem(
                number: '3',
                title: 'Optimasi Baterai',
                desc: 'Buka pengaturan baterai B-Care dan pilih "Tidak Ada Pembatasan" agar alarm selalu tepat waktu.',
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _showCalendarPickerModal();
                  },
                  icon: const Icon(Icons.calendar_month_rounded, size: 16),
                  label: const Text('Pilih Kalender Sinkronisasi'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _primary,
                    side: const BorderSide(color: _primary),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
            ),
            child: Text(
              'Mengerti',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuideItem({
    required String number,
    required String title,
    required String desc,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: _tint,
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: _primary,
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
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: _textTitle,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                desc,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: _textMuted,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Cek & Minta Izin Kalender
  Future<bool> _ensureCalendarPermission() async {
    final calService = CalendarKemoService();
    final hasPerm = await calService.hasPermissions();
    if (hasPerm) return true;

    final granted = await calService.requestPermissions();
    if (!granted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Izin kalender belum aktif. Jadwal tetap tersimpan dengan alarm.'),
          backgroundColor: _primary,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Pengaturan',
            textColor: Colors.white,
            onPressed: () => Geolocator.openAppSettings(),
          ),
        ),
      );
    }
    return granted;
  }

  /// Modal Pilih Kalender Sinkronisasi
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
            backgroundColor: _primary,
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
          backgroundColor: _primary,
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
      backgroundColor: Colors.white,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(color: _tint, shape: BoxShape.circle),
                      child: const Icon(Icons.event_note_rounded, color: _primary, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Kalender Sinkronisasi',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _textTitle,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: _textMuted),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Jadwal kemoterapi akan disinkronkan otomatis ke kalender pilihan:',
                  style: GoogleFonts.poppins(fontSize: 12.5, color: _textMuted),
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: calendars.length,
                    separatorBuilder: (sepCtx, index) => const Divider(height: 1, color: Color(0xFFF5F5F5)),
                    itemBuilder: (context, index) {
                      final cal = calendars[index];
                      final isSelected = cal.id == savedId;
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isSelected ? _primary : _tint,
                          foregroundColor: isSelected ? Colors.white : _primary,
                          child: const Icon(Icons.calendar_today_rounded, size: 18),
                        ),
                        title: Text(
                          cal.name ?? 'Kalender',
                          style: GoogleFonts.poppins(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? _primary : _textTitle,
                          ),
                        ),
                        subtitle: Text(
                          cal.accountName ?? 'Akun lokal',
                          style: GoogleFonts.poppins(fontSize: 12, color: _textMuted),
                        ),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle_rounded, color: _primary)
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
                              backgroundColor: _primary,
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

  /// Cek & Minta Izin Notifikasi
  Future<bool> _ensurePermissions() async {
    final notifService = NotifikasiKemoService();

    final hasNotif = await notifService.checkNotificationPermission();
    if (!hasNotif) {
      final requested = await notifService.requestNotificationPermission();
      if (!requested) {
        if (!mounted) return false;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Izin notifikasi belum aktif. Alarm mungkin tidak berbunyi.'),
            backgroundColor: _semanticAmber,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }

    final hasExact = await notifService.canScheduleExactAlarms();
    if (!hasExact) {
      await notifService.requestExactAlarmsPermission();
    }

    await _ensureCalendarPermission();
    return true;
  }

  /// Formulir Tambah / Ubah Jadwal (Bottom Sheet Pill & Soft Pink)
  Future<void> _showFormJadwalModal({JadwalKemo? editJadwal}) async {
    await _ensurePermissions();
    if (!mounted) return;

    final isEdit = editJadwal != null;
    final now = DateTime.now();

    final tindakanCtrl = TextEditingController(
      text: editJadwal?.tindakan ?? 'Sesi Kemoterapi',
    );
    final faskesCtrl = TextEditingController(text: editJadwal?.rumahSakit ?? '');
    final alamatCtrl = TextEditingController(text: editJadwal?.alamatFaskes ?? '');
    final kontakCtrl = TextEditingController(text: editJadwal?.kontakFaskes ?? '');
    final catatanCtrl = TextEditingController(text: editJadwal?.catatan ?? '');

    DateTime formDate = editJadwal != null
        ? DateTime(editJadwal.waktu.year, editJadwal.waktu.month, editJadwal.waktu.day)
        : (_selectedDate.isBefore(DateTime(now.year, now.month, now.day))
            ? DateTime(now.year, now.month, now.day)
            : _selectedDate);

    TimeOfDay formTime = editJadwal != null
        ? TimeOfDay(hour: editJadwal.waktu.hour, minute: editJadwal.waktu.minute)
        : TimeOfDay(hour: now.hour, minute: now.minute);

    String formStatus = editJadwal?.status ?? 'Akan datang';
    String formPengingat = editJadwal?.pengingat ?? '30 Menit Sebelumnya';

    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            final formattedTimeStr =
                '${formTime.hour.toString().padLeft(2, '0')}:${formTime.minute.toString().padLeft(2, '0')}';

            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
                top: 20,
                left: 24,
                right: 24,
              ),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(modalCtx).size.height * 0.90,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Handle bar
                      Center(
                        child: Container(
                          width: 44,
                          height: 5,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0E0E0),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Header Form: Tombol tutup bulat `#F0708F` & Judul besar rata kiri
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              isEdit ? 'Ubah Jadwal' : 'Tambah Jadwal',
                              style: GoogleFonts.poppins(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: _primary,
                              ),
                            ),
                          ),
                          // Tombol tutup bulat `#F0708F`
                          InkWell(
                            onTap: () => Navigator.pop(modalCtx),
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                color: _primarySoft,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Atur waktu dan persiapan sesi kemoterapimu',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: _textMuted,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 1. Nama Tindakan
                      Text(
                        'Nama Tindakan / Sesi *',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _textTitle,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: tindakanCtrl,
                        style: GoogleFonts.poppins(fontSize: 13.5, color: _textTitle),
                        decoration: _buildInputDecoration(
                          hint: 'Contoh: Sesi Kemoterapi 1',
                          icon: Icons.medication_rounded,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama tindakan wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // 2. Baris Tanggal & Jam Pelaksanaan
                      Row(
                        children: [
                          // Tanggal
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tanggal *',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: _textTitle,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                InkWell(
                                  onTap: () async {
                                    final initialDate = formDate.isBefore(DateTime(now.year, now.month, now.day))
                                        ? DateTime(now.year, now.month, now.day)
                                        : formDate;
                                    final picked = await showDatePicker(
                                      context: modalCtx,
                                      initialDate: initialDate,
                                      firstDate: isEdit
                                          ? DateTime(2020)
                                          : DateTime(now.year, now.month, now.day),
                                      lastDate: DateTime(now.year + 5),
                                      builder: (ctx, child) {
                                        return Theme(
                                          data: Theme.of(ctx).copyWith(
                                            colorScheme: const ColorScheme.light(
                                              primary: _primary,
                                              onPrimary: Colors.white,
                                              onSurface: _textTitle,
                                            ),
                                          ),
                                          child: child!,
                                        );
                                      },
                                    );
                                    if (picked != null) {
                                      setModalState(() {
                                        formDate = picked;
                                      });
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(24),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                                    decoration: BoxDecoration(
                                      color: _inputBg,
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(color: _border),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.calendar_month_rounded, color: _primarySoft, size: 18),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            DateFormat('dd/MM/yyyy').format(formDate),
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: _textTitle,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Jam
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Jam *',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: _textTitle,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                InkWell(
                                  onTap: () async {
                                    final pickedTime = await showTimePicker(
                                      context: modalCtx,
                                      initialTime: formTime,
                                      helpText: 'PILIH JAM TINDAKAN',
                                      builder: (ctx, child) {
                                        return Theme(
                                          data: Theme.of(ctx).copyWith(
                                            colorScheme: const ColorScheme.light(
                                              primary: _primary,
                                              onPrimary: Colors.white,
                                              onSurface: _textTitle,
                                            ),
                                          ),
                                          child: child!,
                                        );
                                      },
                                    );
                                    if (pickedTime != null) {
                                      setModalState(() {
                                        formTime = pickedTime;
                                      });
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(24),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                                    decoration: BoxDecoration(
                                      color: _inputBg,
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(color: _border),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.access_time_rounded, color: _primarySoft, size: 18),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            formattedTimeStr,
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: _textTitle,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // 3. Nama Rumah Sakit / Faskes
                      Text(
                        'Nama Rumah Sakit / Faskes',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _textTitle,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: faskesCtrl,
                        style: GoogleFonts.poppins(fontSize: 13.5, color: _textTitle),
                        decoration: _buildInputDecoration(
                          hint: 'Contoh: RS Kanker Dharmais',
                          icon: Icons.local_hospital_rounded,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 4. Alamat & Kontak Faskes
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Alamat Faskes',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: _textTitle,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: alamatCtrl,
                                  style: GoogleFonts.poppins(fontSize: 12.5),
                                  decoration: _buildInputDecoration(
                                    hint: 'Jl. Letjen S. Parman',
                                    icon: Icons.location_on_rounded,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Kontak Faskes',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: _textTitle,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: kontakCtrl,
                                  keyboardType: TextInputType.phone,
                                  style: GoogleFonts.poppins(fontSize: 12.5),
                                  decoration: _buildInputDecoration(
                                    hint: '021-5681570',
                                    icon: Icons.phone_rounded,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // 5. Catatan / Persiapan
                      Text(
                        'Catatan / Persiapan',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _textTitle,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: catatanCtrl,
                        maxLines: 2,
                        style: GoogleFonts.poppins(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Contoh: Puasa mulai pk 00.00, bawa hasil lab',
                          hintStyle: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade400),
                          filled: true,
                          fillColor: _inputBg,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: _border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: _border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: _primarySoft, width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 6. Pengingat & Status
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pengingat',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: _textTitle,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                  decoration: BoxDecoration(
                                    color: _inputBg,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(color: _border),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: formPengingat,
                                      isExpanded: true,
                                      style: GoogleFonts.poppins(fontSize: 12.5, color: _textTitle),
                                      items: const [
                                        DropdownMenuItem(
                                          value: '30 Menit Sebelumnya',
                                          child: Text('30 Menit'),
                                        ),
                                        DropdownMenuItem(
                                          value: '3 Jam Sebelum Jadwal',
                                          child: Text('3 Jam'),
                                        ),
                                        DropdownMenuItem(
                                          value: '12 Jam Sebelum Jadwal',
                                          child: Text('12 Jam'),
                                        ),
                                        DropdownMenuItem(
                                          value: '1 Hari Sebelum Jadwal',
                                          child: Text('1 Hari'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'Tidak Ada',
                                          child: Text('Tidak Ada'),
                                        ),
                                      ],
                                      onChanged: (val) {
                                        if (val != null) {
                                          setModalState(() {
                                            formPengingat = val;
                                          });
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Status',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: _textTitle,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                  decoration: BoxDecoration(
                                    color: _inputBg,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(color: _border),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: formStatus,
                                      isExpanded: true,
                                      style: GoogleFonts.poppins(fontSize: 12.5, color: _textTitle),
                                      items: const [
                                        DropdownMenuItem(
                                          value: 'Akan datang',
                                          child: Text('Akan Datang'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'Hari ini',
                                          child: Text('Hari Ini'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'Selesai',
                                          child: Text('Selesai'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'Dibatalkan',
                                          child: Text('Dibatalkan'),
                                        ),
                                      ],
                                      onChanged: (val) {
                                        if (val != null) {
                                          setModalState(() {
                                            formStatus = val;
                                          });
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Tombol Simpan Pill
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;

                            final targetDateTime = DateTime(
                              formDate.year,
                              formDate.month,
                              formDate.day,
                              formTime.hour,
                              formTime.minute,
                            );

                            final openedAt = DateTime(now.year, now.month, now.day, now.hour, now.minute);

                            if (!isEdit && targetDateTime.isBefore(DateTime.now())) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Jadwal baru tidak boleh dibuat pada waktu yang sudah lewat.'),
                                  backgroundColor: _semanticRed,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              return;
                            }

                            final service = context.read<JadwalKemoService>();
                            Navigator.pop(modalCtx);

                            if (isEdit) {
                              final res = await service.ubahJadwal(
                                editJadwal.id,
                                targetDateTime,
                                docId: editJadwal.docId,
                                tindakanBaru: tindakanCtrl.text.trim(),
                                catatanBaru: catatanCtrl.text.trim().isNotEmpty
                                    ? catatanCtrl.text.trim()
                                    : null,
                                rumahSakitBaru: faskesCtrl.text.trim().isNotEmpty
                                    ? faskesCtrl.text.trim()
                                    : null,
                                alamatFaskesBaru: alamatCtrl.text.trim().isNotEmpty
                                    ? alamatCtrl.text.trim()
                                    : null,
                                kontakFaskesBaru: kontakCtrl.text.trim().isNotEmpty
                                    ? kontakCtrl.text.trim()
                                    : null,
                                statusBaru: formStatus,
                                pengingatBaru: formPengingat,
                              );
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(res.pesan),
                                    backgroundColor: res.sukses ? _primary : _semanticRed,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            } else {
                              final res = await service.tambahJadwal(
                                targetDateTime,
                                tindakan: tindakanCtrl.text.trim(),
                                catatan: catatanCtrl.text.trim().isNotEmpty
                                    ? catatanCtrl.text.trim()
                                    : null,
                                rumahSakit: faskesCtrl.text.trim().isNotEmpty
                                    ? faskesCtrl.text.trim()
                                    : null,
                                alamatFaskes: alamatCtrl.text.trim().isNotEmpty
                                    ? alamatCtrl.text.trim()
                                    : null,
                                kontakFaskes: kontakCtrl.text.trim().isNotEmpty
                                    ? kontakCtrl.text.trim()
                                    : null,
                                status: formStatus,
                                pengingat: formPengingat,
                              );
                              if (mounted) {
                                setState(() {
                                  _selectedDate = DateTime(
                                    targetDateTime.year,
                                    targetDateTime.month,
                                    targetDateTime.day,
                                  );
                                  _displayedMonth = DateTime(
                                    targetDateTime.year,
                                    targetDateTime.month,
                                    1,
                                  );
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(res.pesan),
                                    backgroundColor: res.sukses ? _primary : _semanticRed,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primary,
                            foregroundColor: Colors.white,
                            elevation: 3,
                            shadowColor: _primary.withValues(alpha: 0.35),
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            isEdit ? 'Simpan Perubahan' : 'Simpan Jadwal',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration _buildInputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(fontSize: 12.5, color: Colors.grey.shade400),
      prefixIcon: Icon(icon, color: _primarySoft, size: 19),
      filled: true,
      fillColor: _inputBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: _primarySoft, width: 1.5),
      ),
    );
  }

  /// Detail Jadwal Modal
  void _showDetailJadwalModal(JadwalKemo jadwal) {
    final formattedDate = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(jadwal.waktu);
    final formattedTime = DateFormat('HH:mm').format(jadwal.waktu);
    final timezoneLabel = JadwalKemoHelper.getTimezoneLabel();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      color: _tint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.access_time_rounded,
                      color: _primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          jadwal.tindakan,
                          style: GoogleFonts.poppins(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: _textTitle,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$formattedTime $timezoneLabel • $formattedDate',
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: _primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.pop(sheetCtx),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF5F5F5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded, color: _textMuted, size: 18),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, color: Color(0xFFF5F5F5)),
              const SizedBox(height: 16),

              if (jadwal.rumahSakit != null && jadwal.rumahSakit!.isNotEmpty) ...[
                _buildDetailRow(
                  icon: Icons.local_hospital_rounded,
                  label: 'Rumah Sakit / Faskes',
                  value: jadwal.rumahSakit!,
                ),
                const SizedBox(height: 12),
              ],

              if (jadwal.alamatFaskes != null && jadwal.alamatFaskes!.isNotEmpty) ...[
                _buildDetailRow(
                  icon: Icons.location_on_rounded,
                  label: 'Alamat Faskes',
                  value: jadwal.alamatFaskes!,
                ),
                const SizedBox(height: 12),
              ],

              if (jadwal.kontakFaskes != null && jadwal.kontakFaskes!.isNotEmpty) ...[
                _buildDetailRow(
                  icon: Icons.phone_rounded,
                  label: 'Kontak Faskes',
                  value: jadwal.kontakFaskes!,
                ),
                const SizedBox(height: 12),
              ],

              _buildDetailRow(
                icon: Icons.alarm_rounded,
                label: 'Pengaturan Pengingat',
                value: jadwal.pengingat,
              ),
              const SizedBox(height: 12),

              // Kontrol Pengingat Khusus Perangkat Ini
              Builder(builder: (bCtx) {
                final service = context.watch<JadwalKemoService>();
                final currentDeviceId = service.currentDeviceId;
                final bool isAktifDiHpIni = currentDeviceId.isNotEmpty &&
                    jadwal.pengingatDevices.contains(currentDeviceId);

                String reminderLabelStatus;
                Color reminderStatusColor;
                if (isAktifDiHpIni) {
                  reminderLabelStatus = 'Aktif di HP ini';
                  reminderStatusColor = _semanticGreen;
                } else if (jadwal.pengingatDevices.isNotEmpty) {
                  reminderLabelStatus = 'Aktif di HP lain';
                  reminderStatusColor = _semanticAmber;
                } else {
                  reminderLabelStatus = 'Mati';
                  reminderStatusColor = _textMuted;
                }

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8FA),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          color: _tint,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.notifications_active_rounded,
                          color: _primary,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bunyikan pengingat di HP ini',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _textTitle,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              reminderLabelStatus,
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: reminderStatusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: isAktifDiHpIni,
                        activeColor: _primary,
                        onChanged: (jadwal.docId == null || jadwal.docId!.isEmpty)
                            ? null
                            : (val) async {
                                await service.togglePengingatDiPerangkatIni(
                                  jadwal.docId!,
                                  val,
                                );
                                if (sheetCtx.mounted) {
                                  Navigator.pop(sheetCtx);
                                }
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(val
                                          ? 'Pengingat diaktifkan di HP ini'
                                          : 'Pengingat dimatikan di HP ini'),
                                      backgroundColor: _primary,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              },
                      ),
                    ],
                  ),
                );
              }),

              _buildDetailRow(
                icon: Icons.flag_rounded,
                label: 'Status Tindakan',
                value: jadwal.status,
              ),
              const SizedBox(height: 12),

              if (jadwal.catatan != null && jadwal.catatan!.isNotEmpty) ...[
                _buildDetailRow(
                  icon: Icons.note_alt_rounded,
                  label: 'Catatan Persiapan',
                  value: jadwal.catatan!,
                ),
                const SizedBox(height: 14),
              ],

              const SizedBox(height: 10),

              // Aksi Status Cepat
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final service = context.read<JadwalKemoService>();
                        final newStatus = jadwal.status == 'Selesai' ? 'Akan datang' : 'Selesai';
                        await service.ubahStatusJadwal(jadwal.id, newStatus, docId: jadwal.docId);
                        if (!sheetCtx.mounted) return;
                        Navigator.pop(sheetCtx);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Status diubah menjadi $newStatus'),
                              backgroundColor: _primary,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                      icon: Icon(
                        jadwal.status == 'Selesai' ? Icons.undo_rounded : Icons.check_circle_rounded,
                        size: 16,
                      ),
                      label: Text(jadwal.status == 'Selesai' ? 'Batal Selesai' : 'Tandai Selesai'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _semanticGreen,
                        side: const BorderSide(color: Color(0xFFC8E6C9)),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final service = context.read<JadwalKemoService>();
                        final newStatus = jadwal.status == 'Dibatalkan' ? 'Akan datang' : 'Dibatalkan';
                        await service.ubahStatusJadwal(jadwal.id, newStatus, docId: jadwal.docId);
                        if (!sheetCtx.mounted) return;
                        Navigator.pop(sheetCtx);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Status diubah menjadi $newStatus'),
                              backgroundColor: _semanticAmber,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                      icon: Icon(
                        jadwal.status == 'Dibatalkan' ? Icons.restore_rounded : Icons.cancel_rounded,
                        size: 16,
                      ),
                      label: Text(jadwal.status == 'Dibatalkan' ? 'Aktifkan' : 'Batalkan'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _semanticRed,
                        side: const BorderSide(color: Color(0xFFFFCDD2)),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Aksi Edit & Hapus
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetCtx);
                        _showFormJadwalModal(editJadwal: jadwal);
                      },
                      icon: const Icon(Icons.edit_rounded, size: 16),
                      label: const Text('Edit Jadwal'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      _handleHapusJadwal(jadwal);
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFDECEC),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(Icons.delete_outline_rounded, color: _semanticRed, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: _primarySoft),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: _textMuted,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _textTitle,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _handleHapusJadwal(JadwalKemo jadwal) async {
    await JadwalKemoHelper.handleHapusJadwal(context, jadwal);
  }

  @override
  Widget build(BuildContext context) {
    final jadwalService = context.watch<JadwalKemoService>();
    final jadwalHariIni = jadwalService.jadwalPadaTanggal(_selectedDate);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SkriningBlobBackground(
        variant: SkriningBlobVariant.opening,
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              // 1. Konten Scrollable Satu Halaman (Padding horizontal 24, padding bawah 110 agar tidak tertutup tombol)
              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 110),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Baris Atas: Tombol Back Bulat Solid `#F0708F` & 2 Tombol Bulat Putih Kanan (Daftar & Info)
                    _buildHeaderBar(),

                    const SizedBox(height: 18),

                    // Judul Besar Rata Kiri & Subjudul
                    Text(
                      'Jadwal Kemoterapi',
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: _primary,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pantau dan atur jadwal terapimu dengan tenang.',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: _textBody,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // KARTU RINGKASAN: Tiga kartu sejajar (Mendatang, Hari Ini, Selesai)
                    _buildSummaryCards(jadwalService),

                    const SizedBox(height: 20),

                    if (_isCalendarView) ...[
                      // NAVIGASI BULAN: Panah kiri/kanan tint & Teks Bulan
                      _buildMonthNavigationHeader(),

                      const SizedBox(height: 12),

                      // KALENDER CARD: radius 20, shadow rose, swipe horizontal
                      _buildCalendarCard(jadwalService),

                      const SizedBox(height: 24),

                      // DAFTAR JADWAL: Judul, link "Semua >", subjudul tanggal terpilih
                      _buildJadwalListSection(jadwalHariIni, jadwalService.isLoading),
                    ] else ...[
                      // MODE DAFTAR LENGKAP & FILTER
                      _buildListViewSection(jadwalService),
                    ],
                  ],
                ),
              ),

              // 2. Tombol "Tambah Jadwal" Pill Melayang di Bawah dengan Latar Gradien Putih Tipis
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(alpha: 0.90),
                        Colors.white,
                      ],
                      stops: const [0.0, 0.4, 1.0],
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: () => _showFormJadwalModal(),
                        icon: const Icon(Icons.add_rounded, size: 22),
                        label: Text(
                          'Tambah Jadwal',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.2,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primary,
                          foregroundColor: Colors.white,
                          elevation: 4,
                          shadowColor: _primary.withValues(alpha: 0.35),
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Header Bar: Tombol Back Bulat Solid `#F0708F` di Kiri, Tombol Daftar & Info di Kanan
  Widget _buildHeaderBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Tombol Back Bulat Solid `#F0708F` 40px (chevron putih)
        InkWell(
          onTap: () => Navigator.maybePop(context),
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

        // Dua Tombol Bulat 40px di Kanan: Daftar (ikon list) & Info (ikon i)
        Row(
          children: [
            // Tombol Daftar / Kalender Toggle
            InkWell(
              onTap: () {
                setState(() {
                  _isCalendarView = !_isCalendarView;
                });
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: _border, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: _primary.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    _isCalendarView ? Icons.format_list_bulleted_rounded : Icons.calendar_month_rounded,
                    color: _primary,
                    size: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),

            // Tombol Info
            InkWell(
              onTap: _showInfoDialog,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: _border, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: _primary.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.info_outline_rounded,
                    color: _primary,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Tiga Kartu Ringkasan Sejajar dengan Expanded & Jarak 12 (FittedBox)
  Widget _buildSummaryCards(JadwalKemoService service) {
    final now = DateTime.now();  
    final nowMinute = DateTime(now.year, now.month, now.day, now.hour, now.minute);
    final all = service.daftarJadwal;
    
    final upcomingCount = all
        .where((j) => j.waktu.isBefore(nowMinute) && j.status != 'Selesai' && j.status != 'Dibatalkan')
        .length;

    final todayCount = all
        .where((j) =>
            j.waktu.year == now.year &&
            j.waktu.month == now.month &&
            j.waktu.day == now.day &&
            j.status != 'Dibatalkan')
        .length;

    final finishedCount = all
        .where((j) => j.status == 'Selesai' || (j.waktu.isBefore(nowMinute) && j.status != 'Dibatalkan'))
        .length;

    return Row(
      children: [
        // 1. Mendatang (Pink)
        Expanded(
          child: _buildSummaryCardItem(
            title: 'Mendatang',
            count: upcomingCount,
            icon: Icons.event_note_rounded,
            bgColor: const Color(0xFFFFEEF2),
            borderColor: const Color(0xFFFFD4DC),
            iconColor: _primary,
          ),
        ),
        const SizedBox(width: 12),

        // 2. Hari Ini (Amber)
        Expanded(
          child: _buildSummaryCardItem(
            title: 'Hari Ini',
            count: todayCount,
            icon: Icons.today_rounded,
            bgColor: const Color(0xFFFFF3E0),
            borderColor: const Color(0xFFFFE0B2),
            iconColor: _semanticAmber,
          ),
        ),
        const SizedBox(width: 12),

        // 3. Selesai (Hijau)
        Expanded(
          child: _buildSummaryCardItem(
            title: 'Selesai',
            count: finishedCount,
            icon: Icons.check_circle_outline_rounded,
            bgColor: const Color(0xFFE8F5E9),
            borderColor: const Color(0xFFC8E6C9),
            iconColor: _semanticGreen,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCardItem({
    required String title,
    required int count,
    required IconData icon,
    required Color bgColor,
    required Color borderColor,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: iconColor.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$count',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: _textTitle,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Navigasi Bulan: Tombol bulat kecil berlatar tint `#FFE3EA` dengan ikon `#B5405E`
  Widget _buildMonthNavigationHeader() {
    final String monthYearStr = DateFormat('MMMM yyyy', 'id_ID').format(_displayedMonth);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: _prevMonth,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: _tint,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(Icons.chevron_left_rounded, size: 22, color: _primary),
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
          child: Text(
            monthYearStr,
            key: ValueKey<String>(monthYearStr),
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _textTitle,
            ),
          ),
        ),
        InkWell(
          onTap: _nextMonth,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: _tint,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(Icons.chevron_right_rounded, size: 22, color: _primary),
            ),
          ),
        ),
      ],
    );
  }

  /// Kalender Card: Card Putih Radius 20, Border `#F0D9DE`, Shadow Rose Lembut, Padding 14
  Widget _buildCalendarCard(JadwalKemoService service) {
    final firstDayOfMonth = DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    final daysInMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    final now = DateTime.now();

    final int startOffset = firstDayOfMonth.weekday - 1;
    final daysHeader = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity != null) {
          if (details.primaryVelocity! < -100) {
            _nextMonth();
          } else if (details.primaryVelocity! > 100) {
            _prevMonth();
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _border, width: 1),
          boxShadow: [
            BoxShadow(
              color: _primary.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            // Baris Nama Hari
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (colIndex) {
                final isSunday = colIndex == 6;
                return Expanded(
                  child: Center(
                    child: Text(
                      daysHeader[colIndex],
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSunday ? _semanticRed : _textBody,
                      ),
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 10),

            // Grid 6 Baris x 7 Kolom
            Column(
              children: List.generate(6, (rowIndex) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.5),
                  child: Row(
                    children: List.generate(7, (colIndex) {
                      final cellIndex = rowIndex * 7 + colIndex;
                      final dayNumber = cellIndex - startOffset + 1;
                      final bool isValidDay = dayNumber >= 1 && dayNumber <= daysInMonth;

                      final bool isSaturday = colIndex == 5;
                      final bool isSunday = colIndex == 6;

                      if (!isValidDay) {
                        return Expanded(
                          child: Container(
                            height: 38,
                            margin: const EdgeInsets.symmetric(horizontal: 2.0),
                          ),
                        );
                      }

                      final cellDate = DateTime(_displayedMonth.year, _displayedMonth.month, dayNumber);
                      final isSelected = cellDate.year == _selectedDate.year &&
                          cellDate.month == _selectedDate.month &&
                          cellDate.day == _selectedDate.day;

                      final isToday = cellDate.year == now.year &&
                          cellDate.month == now.month &&
                          cellDate.day == now.day;

                      final schedulesOnCell = service.jadwalPadaTanggal(cellDate);
                      final hasJadwal = schedulesOnCell.isNotEmpty;
                      final allCompleted = hasJadwal &&
                          schedulesOnCell.every((j) => j.status == 'Selesai');

                      // Warna teks
                      Color cellTextColor;
                      if (isSelected) {
                        cellTextColor = Colors.white;
                      } else if (isSunday) {
                        cellTextColor = _semanticRed;
                      } else if (isSaturday) {
                        cellTextColor = _textMuted;
                      } else {
                        cellTextColor = _textTitle;
                      }

                      return Expanded(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _selectedDate = cellDate;
                              });
                            },
                            borderRadius: BorderRadius.circular(12),
                            splashColor: _tint,
                            child: Container(
                              height: 38,
                              margin: const EdgeInsets.symmetric(horizontal: 2.0),
                              decoration: BoxDecoration(
                                color: isSelected ? _primary : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                border: isToday && !isSelected
                                    ? Border.all(color: _primary, width: 1.5)
                                    : null,
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: _primary.withValues(alpha: 0.35),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Text(
                                    '$dayNumber',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: isSelected || isToday
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                      color: cellTextColor,
                                    ),
                                  ),
                                  if (hasJadwal)
                                    Positioned(
                                      bottom: 4,
                                      child: Container(
                                        width: 5,
                                        height: 5,
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? Colors.white
                                              : (allCompleted ? _semanticGreen : _primarySoft),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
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
      ),
    );
  }

  /// Daftar Jadwal: Judul, Link "Semua >", Subjudul Tanggal & Chip "Hari Ini"
  Widget _buildJadwalListSection(List<JadwalKemo> jadwalList, bool isLoading) {
    final now = DateTime.now();
    final bool isSelectedToday = _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;
    final String formattedDate = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_selectedDate);
    final timezoneLabel = JadwalKemoHelper.getTimezoneLabel();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Baris Judul & Tautan "Semua >"
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Jadwal Kemoterapi',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _textTitle,
              ),
            ),
            InkWell(
              onTap: () {
                setState(() {
                  _isCalendarView = false;
                });
              },
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Semua',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _primary,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: _primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),

        // Subjudul Tanggal Terpilih & Chip "Hari Ini" (Wrapped agar bebas overflow)
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Text(
              formattedDate,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: _textMuted,
              ),
            ),
            if (isSelectedToday)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFE0B2), width: 1),
                ),
                child: Text(
                  'Hari Ini',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _semanticAmber,
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: 14),

        // AnimatedSwitcher saat berpindah tanggal / state
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: isLoading
              ? _buildSkeletonLoading()
              : (jadwalList.isEmpty
                  ? _buildEmptyState()
                  : Column(
                      key: ValueKey<String>('list_${_selectedDate.toIso8601String()}'),
                      children: jadwalList.map((jadwal) {
                        return ScheduleCard(
                          jadwal: jadwal,
                          timezoneLabel: timezoneLabel,
                          onTap: () => _showDetailJadwalModal(jadwal),
                          onEdit: () => _showFormJadwalModal(editJadwal: jadwal),
                          onDelete: () => _handleHapusJadwal(jadwal),
                        );
                      }).toList(),
                    )),
        ),
      ],
    );
  }

  /// Empty State Kartu Kalender dalam Lingkaran Tint
  Widget _buildEmptyState() {
    return Container(
      key: const ValueKey<String>('empty_state'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: _tint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.calendar_today_rounded,
              size: 26,
              color: _primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Belum ada jadwal pada tanggal ini',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              color: _textTitle,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Ketuk Tambah Jadwal untuk membuatnya.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              color: _textMuted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  /// Skeleton Loading
  Widget _buildSkeletonLoading() {
    return Column(
      key: const ValueKey<String>('skeleton_loading'),
      children: List.generate(2, (index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 84,
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFEEEEEE)),
          ),
        );
      }),
    );
  }

  /// Mode Tampilan Daftar Lengkap & Filter Status
  Widget _buildListViewSection(JadwalKemoService service) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final timezoneLabel = JadwalKemoHelper.getTimezoneLabel();

    var filtered = service.daftarJadwal;
    if (_selectedStatusFilter != 'Semua') {
      filtered = filtered.where((j) {
        if (_selectedStatusFilter == 'Hari ini') {
          return j.waktu.year == today.year &&
              j.waktu.month == today.month &&
              j.waktu.day == today.day;
        }
        return j.status == _selectedStatusFilter;
      }).toList();
    }

    final List<JadwalKemo> groupHariIni = [];
    final List<JadwalKemo> groupMingguIni = [];
    final List<JadwalKemo> groupBulanIni = [];
    final List<JadwalKemo> groupBerikutnya = [];

    final endOfWeek = today.add(Duration(days: 7 - today.weekday));
    final endOfMonth = DateTime(today.year, today.month + 1, 0);

    for (final j in filtered) {
      final date = DateTime(j.waktu.year, j.waktu.month, j.waktu.day);
      if (date.isAtSameMomentAs(today)) {
        groupHariIni.add(j);
      } else if (date.isAfter(today) &&
          (date.isBefore(endOfWeek) || date.isAtSameMomentAs(endOfWeek))) {
        groupMingguIni.add(j);
      } else if (date.isAfter(endOfWeek) &&
          (date.isBefore(endOfMonth) || date.isAtSameMomentAs(endOfMonth))) {
        groupBulanIni.add(j);
      } else {
        groupBerikutnya.add(j);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Daftar Semua Jadwal',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _textTitle,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _isCalendarView = true;
                });
              },
              icon: const Icon(Icons.calendar_month_rounded, size: 16),
              label: const Text('Kalender'),
              style: TextButton.styleFrom(
                foregroundColor: _primary,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // Filter status chip pill
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: ['Semua', 'Akan datang', 'Selesai', 'Dibatalkan'].map((filter) {
              final isSelected = _selectedStatusFilter == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: FilterChip(
                  label: Text(filter),
                  selected: isSelected,
                  onSelected: (val) {
                    setState(() {
                      _selectedStatusFilter = filter;
                    });
                  },
                  backgroundColor: Colors.white,
                  selectedColor: _tint,
                  labelStyle: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? _primary : _textMuted,
                  ),
                  side: BorderSide(
                    color: isSelected ? _primary : _border,
                  ),
                  shape: const StadiumBorder(),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 16),

        if (filtered.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _border),
            ),
            child: Column(
              children: [
                const Icon(Icons.search_off_rounded, size: 38, color: _primarySoft),
                const SizedBox(height: 10),
                Text(
                  'Tidak ada jadwal untuk filter ini',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _textTitle,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Coba ganti filter atau tambahkan jadwal baru.',
                  style: GoogleFonts.poppins(fontSize: 12, color: _textMuted),
                ),
              ],
            ),
          )
        else ...[
          if (groupHariIni.isNotEmpty)
            _buildGroupSection('Hari Ini', groupHariIni, timezoneLabel),
          if (groupMingguIni.isNotEmpty)
            _buildGroupSection('Minggu Ini', groupMingguIni, timezoneLabel),
          if (groupBulanIni.isNotEmpty)
            _buildGroupSection('Bulan Ini', groupBulanIni, timezoneLabel),
          if (groupBerikutnya.isNotEmpty)
            _buildGroupSection('Jadwal Lainnya', groupBerikutnya, timezoneLabel),
        ],
      ],
    );
  }

  Widget _buildGroupSection(
    String groupTitle,
    List<JadwalKemo> list,
    String timezoneLabel,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: _primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                groupTitle,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _textTitle,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
                decoration: BoxDecoration(
                  color: _tint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${list.length}',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...list.map((j) => ScheduleCard(
                jadwal: j,
                timezoneLabel: timezoneLabel,
                showDateHeader: true,
                onTap: () => _showDetailJadwalModal(j),
                onEdit: () => _showFormJadwalModal(editJadwal: j),
                onDelete: () => _handleHapusJadwal(j),
              )),
        ],
      ),
    );
  }
}
