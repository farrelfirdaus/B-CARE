import 'package:device_calendar/device_calendar.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

export 'package:device_calendar/device_calendar.dart' show Calendar;

/// Service pembungkus untuk sinkronisasi jadwal ke kalender perangkat (Device Calendar).
/// Menggunakan plugin device_calendar untuk menulis event ke kalender lokal/Google Calendar.
class CalendarKemoService {
  static const String _prefKeySelectedCalendarId = 'bcare_selected_calendar_id';
  static const String _defaultTimezone = 'Asia/Jakarta';
  static const Duration durasiSesiKemo = Duration(hours: 2);

  final DeviceCalendarPlugin _calendarPlugin;

  CalendarKemoService({DeviceCalendarPlugin? calendarPlugin})
      : _calendarPlugin = calendarPlugin ?? DeviceCalendarPlugin();

  /// Meminta izin kalender (READ & WRITE).
  /// Mengembalikan true jika izin diberikan, false jika ditolak.
  Future<bool> requestPermissions() async {
    try {
      var permissionsGranted = await _calendarPlugin.hasPermissions();
      if (permissionsGranted.isSuccess && (permissionsGranted.data ?? false)) {
        return true;
      }
      final requestResult = await _calendarPlugin.requestPermissions();
      return requestResult.isSuccess && (requestResult.data ?? false);
    } catch (e) {
      debugPrint('[CalendarKemoService] Gagal meminta izin kalender: $e');
      return false;
    }
  }

  /// Mengecek apakah izin kalender sudah diaktifkan.
  Future<bool> hasPermissions() async {
    try {
      final res = await _calendarPlugin.hasPermissions();
      return res.isSuccess && (res.data ?? false);
    } catch (e) {
      debugPrint('[CalendarKemoService] Gagal mengecek izin: $e');
      return false;
    }
  }

  /// Mendapatkan daftar semua kalender yang writable (dapat ditulisi).
  Future<List<Calendar>> getWritableCalendars() async {
    try {
      final hasPerm = await requestPermissions();
      if (!hasPerm) return [];

      final calendarsResult = await _calendarPlugin.retrieveCalendars();
      if (calendarsResult.isSuccess && calendarsResult.data != null) {
        return calendarsResult.data!
            .where((cal) => cal.isReadOnly == false)
            .toList();
      }
    } catch (e) {
      debugPrint('[CalendarKemoService] Gagal mengambil kalender: $e');
    }
    return [];
  }

  /// Menyimpan ID kalender terpilih ke SharedPreferences.
  Future<void> setSelectedCalendarId(String calendarId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKeySelectedCalendarId, calendarId);
    } catch (e) {
      debugPrint('[CalendarKemoService] Gagal menyimpan kalender terpilih: $e');
    }
  }

  /// Mendapatkan ID kalender yang dipilih sebelumnya jika masih valid/ada.
  Future<String?> getSavedCalendarId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_prefKeySelectedCalendarId);
    } catch (e) {
      debugPrint('[CalendarKemoService] Gagal membaca kalender tersimpan: $e');
      return null;
    }
  }

  /// Mengecek apakah suatu kalender berjenis LOCAL (bukan Google / cloud-synced)
  static bool isLocalCalendar(Calendar cal) {
    final accType = (cal.accountType ?? '').toLowerCase();
    final accName = (cal.accountName ?? '').toLowerCase();
    final name = (cal.name ?? '').toLowerCase();

    // Akun Google atau layanan cloud sync lain BUKAN LOCAL
    if (accType.contains('google') ||
        accName.contains('@gmail.com') ||
        name.contains('@gmail.com') ||
        accType.contains('exchange') ||
        accType.contains('yahoo') ||
        accType.contains('outlook')) {
      return false;
    }

    // Identifikasi kalender lokal perangkat
    if (accType == 'local' ||
        accType == 'phone' ||
        accType == 'device' ||
        accType == 'com.android.calendar' ||
        accName == 'local' ||
        accName == 'phone' ||
        accName == 'device' ||
        accName.isEmpty) {
      return true;
    }

    return false;
  }

  /// Mengecek apakah hanya ada kalender akun Google/cloud-sync (tidak ada kalender LOCAL)
  Future<bool> hasOnlyGoogleCalendars() async {
    try {
      final calendars = await getWritableCalendars();
      if (calendars.isEmpty) return false;
      return calendars.every((cal) => !isLocalCalendar(cal));
    } catch (_) {
      return false;
    }
  }

  /// Menentukan ID target kalender secara otomatis:
  /// Persyaratan: HANYA menulis ke kalender berjenis LOCAL agar tidak ikut
  /// tersinkronisasi ke perangkat lain via akun Google.
  /// Jika hanya ada kalender akun Google, jangan menulis otomatis dan kembalikan null.
  Future<String?> getOrResolveTargetCalendarId({bool onlyLocal = true}) async {
    try {
      final writableCalendars = await getWritableCalendars();
      if (writableCalendars.isEmpty) return null;

      final savedId = await getSavedCalendarId();
      if (savedId != null) {
        final savedCal = writableCalendars.firstWhere(
          (cal) => cal.id == savedId,
          orElse: () => Calendar(),
        );
        if (savedCal.id != null) {
          if (!onlyLocal || isLocalCalendar(savedCal)) {
            return savedId;
          }
        }
      }

      // Cari kalender lokal perangkat
      Calendar? chosenLocal;
      for (final cal in writableCalendars) {
        if (isLocalCalendar(cal)) {
          chosenLocal = cal;
          break;
        }
      }

      if (chosenLocal != null && chosenLocal.id != null) {
        await setSelectedCalendarId(chosenLocal.id!);
        return chosenLocal.id;
      }

      // Jika hanya ada kalender akun Google (bukan LOCAL), jangan menulis otomatis
      if (onlyLocal) {
        debugPrint(
            '[CalendarKemoService] Hanya ditemukan kalender akun cloud/Google (bukan LOCAL). Penulisan otomatis kalender dibatalkan.');
        return null;
      }
    } catch (e) {
      debugPrint('[CalendarKemoService] Gagal meresolve kalender target: $e');
    }
    return null;
  }

  /// Membuat event baru di kalender perangkat.
  /// Parameter:
  /// - [waktu]: waktu mulai kemoterapi
  /// - [catatan]: catatan opsional
  /// Mengembalikan ID event baru, atau null jika gagal.
  Future<String?> createEvent({
    required DateTime waktu,
    String? catatan,
    String? calendarIdOverride,
  }) async {
    try {
      final targetCalendarId = calendarIdOverride ?? await getOrResolveTargetCalendarId();
      if (targetCalendarId == null) {
        debugPrint('[CalendarKemoService] Tidak ada kalender target yang tersedia.');
        return null;
      }

      final location = tz.getLocation(_defaultTimezone);
      final startTZ = tz.TZDateTime.from(waktu, location);
      final endTZ = startTZ.add(durasiSesiKemo);

      final event = Event(
        targetCalendarId,
        title: 'Kemoterapi',
        description: catatan != null && catatan.isNotEmpty
            ? 'Jadwal Kemoterapi B-Care\nCatatan: $catatan'
            : 'Jadwal Kemoterapi B-Care',
        start: startTZ,
        end: endTZ,
        // TIDAK menambahkan reminder kalender agar tidak terjadi double-alert dengan notifikasi aplikasi
        reminders: [],
      );

      final res = await _calendarPlugin.createOrUpdateEvent(event);
      if (res != null && res.isSuccess && res.data != null && res.data!.isNotEmpty) {
        debugPrint('[CalendarKemoService] Event kalender dibuat dengan ID: ${res.data}');
        return res.data;
      } else {
        debugPrint('[CalendarKemoService] createOrUpdateEvent gagal: ${res?.errors.map((e) => e.errorMessage).join(", ")}');
      }
    } catch (e) {
      debugPrint('[CalendarKemoService] Exception saat membuat event: $e');
    }
    return null;
  }

  /// Memperbarui event yang ada di kalender perangkat.
  /// Jika eventId null atau event sudah dihapus di kalender oleh pengguna,
  /// fungsi ini akan membuat event baru dan mengembalikan ID barunya.
  Future<String?> updateEvent({
    required String? calendarEventId,
    required DateTime waktuBaru,
    String? catatanBaru,
    String? calendarIdOverride,
  }) async {
    try {
      final targetCalendarId = calendarIdOverride ?? await getOrResolveTargetCalendarId();
      if (targetCalendarId == null) return null;

      // Jika belum memiliki ID event sebelumnya, langsung buat baru
      if (calendarEventId == null || calendarEventId.isEmpty) {
        return await createEvent(
          waktu: waktuBaru,
          catatan: catatanBaru,
          calendarIdOverride: targetCalendarId,
        );
      }

      // Periksa apakah event masih ada di kalender
      bool eventExists = false;
      try {
        final existing = await _calendarPlugin.retrieveEvents(
          targetCalendarId,
          RetrieveEventsParams(eventIds: [calendarEventId]),
        );
        if (existing.isSuccess && existing.data != null && existing.data!.isNotEmpty) {
          eventExists = existing.data!.any((e) => e.eventId == calendarEventId);
        }
      } catch (e) {
        debugPrint('[CalendarKemoService] Gagal memeriksa keberadaan event: $e');
      }

      if (!eventExists) {
        debugPrint('[CalendarKemoService] Event lama tidak ditemukan di kalender, membuat event baru.');
        return await createEvent(
          waktu: waktuBaru,
          catatan: catatanBaru,
          calendarIdOverride: targetCalendarId,
        );
      }

      final location = tz.getLocation(_defaultTimezone);
      final startTZ = tz.TZDateTime.from(waktuBaru, location);
      final endTZ = startTZ.add(durasiSesiKemo);

      final eventToUpdate = Event(
        targetCalendarId,
        eventId: calendarEventId,
        title: 'Kemoterapi',
        description: catatanBaru != null && catatanBaru.isNotEmpty
            ? 'Jadwal Kemoterapi B-Care\nCatatan: $catatanBaru'
            : 'Jadwal Kemoterapi B-Care',
        start: startTZ,
        end: endTZ,
        reminders: [],
      );

      final res = await _calendarPlugin.createOrUpdateEvent(eventToUpdate);
      if (res != null && res.isSuccess && res.data != null && res.data!.isNotEmpty) {
        debugPrint('[CalendarKemoService] Event kalender berhasil diperbarui: ${res.data}');
        return res.data;
      }
    } catch (e) {
      debugPrint('[CalendarKemoService] Exception saat update event: $e');
    }
    return null;
  }

  /// Menghapus event dari kalender perangkat.
  /// Jika eventId null atau sudah tidak ada, operasi diabaikan secara silent.
  Future<bool> deleteEvent(String? calendarEventId, {String? calendarIdOverride}) async {
    if (calendarEventId == null || calendarEventId.isEmpty) return true;

    try {
      final targetCalendarId = calendarIdOverride ?? await getOrResolveTargetCalendarId();
      if (targetCalendarId == null) return false;

      final res = await _calendarPlugin.deleteEvent(targetCalendarId, calendarEventId);
      final success = res.isSuccess && (res.data ?? false);
      debugPrint('[CalendarKemoService] Hapus event $calendarEventId: $success');
      return success;
    } catch (e) {
      debugPrint('[CalendarKemoService] Exception saat menghapus event (diabaikan): $e');
      return false;
    }
  }
}
