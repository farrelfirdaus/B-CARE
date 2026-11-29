import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/jadwal_kemo_model.dart';
import 'auth_service.dart';
import 'calendar_kemo_service.dart';
import 'notifikasi_kemo_service.dart';
import 'preference_service.dart';

/// Hasil operasi penambahan / pengubahan jadwal
class OperasiJadwalResult {
  final bool sukses;
  final String pesan;
  final JadwalKemo? jadwal;
  final JadwalNotifikasiResult? notifikasiResult;
  final String? calendarEventId;

  const OperasiJadwalResult({
    required this.sukses,
    required this.pesan,
    this.jadwal,
    this.notifikasiResult,
    this.calendarEventId,
  });
}

/// Service ChangeNotifier untuk mengelola daftar jadwal kemoterapi,
/// sinkronisasi SharedPreferences, dan integrasi NotifikasiKemoService serta CalendarKemoService.
class JadwalKemoService extends ChangeNotifier {
  static const String _defaultStorageKey = 'bcare_jadwal_kemo_data';
  static JadwalKemoService? activeInstance;

  final NotifikasiKemoService _notifikasiService;
  final CalendarKemoService _calendarService;
  List<JadwalKemo> _daftarJadwal = [];
  bool _isLoading = true;

  late final Future<void> inisialisasiFuture;

  JadwalKemoService({
    NotifikasiKemoService? notifikasiService,
    CalendarKemoService? calendarService,
  })  : _notifikasiService = notifikasiService ?? NotifikasiKemoService(),
        _calendarService = calendarService ?? CalendarKemoService() {
    activeInstance = this;
    inisialisasiFuture = _muatDataDanJadwalkanUlang();
  }

  @override
  void dispose() {
    if (activeInstance == this) activeInstance = null;
    super.dispose();
  }

  /// Mengosongkan daftar jadwal di memori saat logout
  void bersihkanDataMemori() {
    _daftarJadwal = [];
    notifyListeners();
    debugPrint('[JadwalKemoService] Data jadwal di memori dibersihkan saat sesi berakhir');
  }

  /// Membatalkan seluruh notifikasi dan alarm jadwal kemo
  Future<void> batalkanSemuaNotifikasi() async {
    await _notifikasiService.batalkanSemua();
  }

  /// Daftar jadwal terurut menurut waktu (paling awal ke paling akhir)
  List<JadwalKemo> get daftarJadwal => List.unmodifiable(_daftarJadwal);

  bool get isLoading => _isLoading;

  /// Kunci penyimpanan lokal per-pengguna untuk isolasi akun
  Future<String> _getEffectiveStorageKey() async {
    final currentUid = AuthService.currentUserId;
    if (currentUid.isNotEmpty) {
      return 'bcare_jadwal_kemo_data_${currentUid.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}';
    }
    return _defaultStorageKey;
  }

  /// Memuat ulang data pengguna aktif (misal setelah login/logout)
  Future<void> reloadUserData() async {
    await _muatDataDanJadwalkanUlang();
  }

  /// Memuat data dari SharedPreferences dan menjadwalkan ulang notifikasi masa depan
  Future<void> _muatDataDanJadwalkanUlang() async {
    _isLoading = true;

    try {
      final activeUserId = AuthService.currentUserId;
      final activeSessionId = AuthService.currentSessionId;

      // Jika belum ada user yang login, batalkan alarm lama dan jangan muat jadwal akun sebelumnya
      if (!AuthService.isLoggedIn && activeUserId.isEmpty) {
        await _notifikasiService.batalkanSemua();
        _daftarJadwal = [];
        debugPrint(
            '[JadwalKemoService] Tidak ada sesi login aktif. Notifikasi dibatalkan dan memori dikosongkan.');
        return;
      }

      // Batalkan alarm dari sesi sebelumnya sebelum menjadwalkan ulang untuk sesi aktif ini
      await _notifikasiService.batalkanSemua();

      final prefs = await SharedPreferences.getInstance();
      final key = await _getEffectiveStorageKey();
      String? rawJson = prefs.getString(key);

      final List<JadwalKemo> loaded = [];
      if (rawJson != null && rawJson.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(rawJson) as List<dynamic>;
        loaded.addAll(
          decoded.map((item) => JadwalKemo.fromJson(item as Map<String, dynamic>)),
        );

        // Urutkan menurut waktu asc
        loaded.sort((a, b) => a.waktu.compareTo(b.waktu));
      }

      _daftarJadwal = loaded;

      // Jadwalkan ulang semua jadwal tersimpan yang masih di masa depan khusus untuk akun dan sesi ini
      final now = DateTime.now();
      int scheduledCount = 0;
      for (final jadwal in loaded) {
        if (jadwal.waktu.isAfter(now) &&
            jadwal.status != 'Dibatalkan' &&
            jadwal.status != 'Selesai' &&
            jadwal.pengingat != 'Tidak Ada') {
          await _notifikasiService.jadwalkanNotifikasi(
            jadwal,
            userId: activeUserId,
            sessionId: activeSessionId,
          );
          scheduledCount++;
        }
      }

      debugPrint(
          '[JadwalKemoService] Selesai memuat jadwal untuk user: "$activeUserId", session: "$activeSessionId" (Total: ${loaded.length}, Dijadwalkan: $scheduledCount)');
    } catch (e) {
      debugPrint('[JadwalKemoService] Gagal memuat data dari SharedPreferences: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Menyimpan daftar jadwal aktif ke SharedPreferences pengguna
  Future<void> _simpanKeStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = await _getEffectiveStorageKey();
      final listMap = _daftarJadwal.map((j) => j.toJson()).toList();
      await prefs.setString(key, jsonEncode(listMap));
    } catch (e) {
      debugPrint('[JadwalKemoService] Gagal menyimpan ke SharedPreferences: $e');
    }
  }

  /// Menghasilkan ID integer 32-bit unik yang belum dipakai
  int _generateUniqueId() {
    int idCandidate = (DateTime.now().millisecondsSinceEpoch ~/ 1000) % 200000000;
    while (_daftarJadwal.any((j) => j.id == idCandidate)) {
      idCandidate = (idCandidate + 1) % 200000000;
    }
    return idCandidate;
  }

  /// Menambahkan jadwal kemoterapi baru
  Future<OperasiJadwalResult> tambahJadwal(
    DateTime waktu, {
    String? tindakan,
    String? catatan,
    String? rumahSakit,
    String? alamatFaskes,
    String? kontakFaskes,
    String? status,
    String? pengingat,
  }) async {
    final now = DateTime.now();

    // 1. Validasi waktu lampau
    if (waktu.isBefore(now)) {
      return const OperasiJadwalResult(
        sukses: false,
        pesan: 'Waktu sudah lewat',
      );
    }

    // 2. Cegah jadwal ganda dengan tanggal dan jam yang persis sama
    final bool isDuplicate = _daftarJadwal.any((j) =>
        j.waktu.year == waktu.year &&
        j.waktu.month == waktu.month &&
        j.waktu.day == waktu.day &&
        j.waktu.hour == waktu.hour &&
        j.waktu.minute == waktu.minute);

    if (isDuplicate) {
      return const OperasiJadwalResult(
        sukses: false,
        pesan: 'Jadwal pada tanggal dan jam ini sudah pernah dibuat',
      );
    }

    final activeUserId = AuthService.currentUserId;
    final activeSessionId = AuthService.currentSessionId;

    final newJadwal = JadwalKemo(
      id: _generateUniqueId(),
      waktu: waktu,
      tindakan: (tindakan != null && tindakan.trim().isNotEmpty) ? tindakan.trim() : 'Sesi Kemoterapi',
      catatan: catatan,
      rumahSakit: rumahSakit,
      alamatFaskes: alamatFaskes,
      kontakFaskes: kontakFaskes,
      status: status ?? 'Akan datang',
      pengingat: pengingat ?? '30 Menit Sebelumnya',
      userId: activeUserId,
      sessionId: activeSessionId,
    );

    _daftarJadwal.add(newJadwal);
    _daftarJadwal.sort((a, b) => a.waktu.compareTo(b.waktu));
    await _simpanKeStorage();
    notifyListeners();

    // Jadwalkan notifikasi jika status tidak dibatalkan / selesai dan pengingat aktif
    JadwalNotifikasiResult? notifResult;
    if (newJadwal.status != 'Dibatalkan' && newJadwal.status != 'Selesai' && newJadwal.pengingat != 'Tidak Ada') {
      notifResult = await _notifikasiService.jadwalkanNotifikasi(
        newJadwal,
        userId: activeUserId,
        sessionId: activeSessionId,
      );
    }
    debugPrint(
        '[JadwalKemoService] Jadwal #${newJadwal.id} berhasil ditambahkan untuk user: "$activeUserId", session: "$activeSessionId"');

    // Sinkronisasi ke Kalender Perangkat (best-effort, tidak membatalkan jadwal jika gagal)
    String? createdEventId;
    try {
      createdEventId = await _calendarService.createEvent(
        waktu: newJadwal.waktu,
        catatan: '${newJadwal.tindakan}${newJadwal.rumahSakit != null ? ' di ${newJadwal.rumahSakit}' : ''}\n${newJadwal.catatan ?? ''}',
      );
      if (createdEventId != null) {
        final index = _daftarJadwal.indexWhere((j) => j.id == newJadwal.id);
        if (index != -1) {
          final updatedWithCal = _daftarJadwal[index].copyWith(calendarEventId: createdEventId);
          _daftarJadwal[index] = updatedWithCal;
          await _simpanKeStorage();
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('[JadwalKemoService] Calendar sync tambahJadwal gagal (diabaikan): $e');
    }

    final finalJadwal = _daftarJadwal.firstWhere(
      (j) => j.id == newJadwal.id,
      orElse: () => newJadwal,
    );

    return OperasiJadwalResult(
      sukses: true,
      pesan: notifResult?.pesan ?? 'Jadwal berhasil ditambahkan',
      jadwal: finalJadwal,
      notifikasiResult: notifResult,
      calendarEventId: createdEventId,
    );
  }

  /// Mengubah jadwal yang sudah ada
  Future<OperasiJadwalResult> ubahJadwal(
    int id,
    DateTime waktuBaru, {
    String? tindakanBaru,
    String? catatanBaru,
    String? rumahSakitBaru,
    String? alamatFaskesBaru,
    String? kontakFaskesBaru,
    String? statusBaru,
    String? pengingatBaru,
  }) async {
    final now = DateTime.now();
    if (waktuBaru.isBefore(now) && statusBaru != 'Selesai') {
      return const OperasiJadwalResult(
        sukses: false,
        pesan: 'Waktu sudah lewat',
      );
    }

    final index = _daftarJadwal.indexWhere((j) => j.id == id);
    if (index == -1) {
      return const OperasiJadwalResult(
        sukses: false,
        pesan: 'Jadwal tidak ditemukan',
      );
    }

    // Periksa duplikasi waktu dengan jadwal lain
    final bool isDuplicate = _daftarJadwal.any((j) =>
        j.id != id &&
        j.waktu.year == waktuBaru.year &&
        j.waktu.month == waktuBaru.month &&
        j.waktu.day == waktuBaru.day &&
        j.waktu.hour == waktuBaru.hour &&
        j.waktu.minute == waktuBaru.minute);

    if (isDuplicate) {
      return const OperasiJadwalResult(
        sukses: false,
        pesan: 'Jadwal lain sudah ada pada jam yang sama',
      );
    }

    // Batalkan notifikasi lama
    await _notifikasiService.batalkanNotifikasi(id);

    final oldCalendarEventId = _daftarJadwal[index].calendarEventId;

    final activeUserId = AuthService.currentUserId;
    final activeSessionId = AuthService.currentSessionId;

    final updatedJadwal = _daftarJadwal[index].copyWith(
      waktu: waktuBaru,
      tindakan: tindakanBaru ?? _daftarJadwal[index].tindakan,
      catatan: catatanBaru ?? _daftarJadwal[index].catatan,
      rumahSakit: rumahSakitBaru ?? _daftarJadwal[index].rumahSakit,
      alamatFaskes: alamatFaskesBaru ?? _daftarJadwal[index].alamatFaskes,
      kontakFaskes: kontakFaskesBaru ?? _daftarJadwal[index].kontakFaskes,
      status: statusBaru ?? _daftarJadwal[index].status,
      pengingat: pengingatBaru ?? _daftarJadwal[index].pengingat,
      userId: activeUserId,
      sessionId: activeSessionId,
    );

    _daftarJadwal[index] = updatedJadwal;
    _daftarJadwal.sort((a, b) => a.waktu.compareTo(b.waktu));
    await _simpanKeStorage();
    notifyListeners();

    // Jadwalkan notifikasi baru jika aktif
    JadwalNotifikasiResult? notifResult;
    if (updatedJadwal.status != 'Dibatalkan' && updatedJadwal.status != 'Selesai' && updatedJadwal.pengingat != 'Tidak Ada') {
      notifResult = await _notifikasiService.jadwalkanNotifikasi(
        updatedJadwal,
        userId: activeUserId,
        sessionId: activeSessionId,
      );
    }
    debugPrint(
        '[JadwalKemoService] Jadwal #$id berhasil diperbarui untuk user: "$activeUserId", session: "$activeSessionId"');

    // Sinkronisasi pembaruan ke Kalender Perangkat (best-effort)
    String? newEventId;
    try {
      newEventId = await _calendarService.updateEvent(
        calendarEventId: oldCalendarEventId,
        waktuBaru: updatedJadwal.waktu,
        catatanBaru: '${updatedJadwal.tindakan}${updatedJadwal.rumahSakit != null ? ' di ${updatedJadwal.rumahSakit}' : ''}\n${updatedJadwal.catatan ?? ''}',
      );
      if (newEventId != null && newEventId != oldCalendarEventId) {
        final curIdx = _daftarJadwal.indexWhere((j) => j.id == id);
        if (curIdx != -1) {
          final withNewId = _daftarJadwal[curIdx].copyWith(calendarEventId: newEventId);
          _daftarJadwal[curIdx] = withNewId;
          await _simpanKeStorage();
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('[JadwalKemoService] Calendar sync ubahJadwal gagal (diabaikan): $e');
    }

    final finalJadwal = _daftarJadwal.firstWhere(
      (j) => j.id == id,
      orElse: () => updatedJadwal,
    );

    return OperasiJadwalResult(
      sukses: true,
      pesan: notifResult?.pesan ?? 'Jadwal berhasil diperbarui',
      jadwal: finalJadwal,
      notifikasiResult: notifResult,
      calendarEventId: newEventId ?? oldCalendarEventId,
    );
  }

  /// Mengubah status jadwal (misal: Selesai, Dibatalkan, Akan datang)
  Future<bool> ubahStatusJadwal(int id, String statusBaru) async {
    final index = _daftarJadwal.indexWhere((j) => j.id == id);
    if (index == -1) return false;

    if (statusBaru == 'Dibatalkan' || statusBaru == 'Selesai') {
      await _notifikasiService.batalkanNotifikasi(id);
    } else {
      // Re-schedule jika kembali ke Akan datang
      if (_daftarJadwal[index].waktu.isAfter(DateTime.now())) {
        await _notifikasiService.jadwalkanNotifikasi(_daftarJadwal[index]);
      }
    }

    _daftarJadwal[index] = _daftarJadwal[index].copyWith(status: statusBaru);
    await _simpanKeStorage();
    notifyListeners();
    return true;
  }

  /// Menghapus jadwal dan membatalkan kedua notifikasinya serta event kalender
  Future<bool> hapusJadwal(int id) async {
    final index = _daftarJadwal.indexWhere((j) => j.id == id);
    if (index == -1) return false;

    final targetJadwal = _daftarJadwal[index];

    // Batalkan notifikasi
    await _notifikasiService.batalkanNotifikasi(id);
    debugPrint(
        '[JadwalKemoService] Menghapus jadwal #$id untuk user: "${AuthService.currentUserId}"');

    // Hapus event kalender jika ada (best-effort, diabaikan jika gagal)
    try {
      if (targetJadwal.calendarEventId != null) {
        await _calendarService.deleteEvent(targetJadwal.calendarEventId);
      }
    } catch (e) {
      debugPrint('[JadwalKemoService] Calendar sync hapusJadwal gagal (diabaikan): $e');
    }

    _daftarJadwal.removeAt(index);
    await _simpanKeStorage();
    notifyListeners();
    return true;
  }

  /// Mengambil daftar jadwal yang jatuh pada tanggal tertentu (tahun, bulan, hari yang sama)
  List<JadwalKemo> jadwalPadaTanggal(DateTime tanggal) {
    return _daftarJadwal.where((j) =>
        j.waktu.year == tanggal.year &&
        j.waktu.month == tanggal.month &&
        j.waktu.day == tanggal.day).toList()
      ..sort((a, b) => a.waktu.compareTo(b.waktu));
  }

  /// Mengecek apakah tanggal tertentu memiliki jadwal
  bool adaJadwalPadaTanggal(DateTime tanggal) {
    return _daftarJadwal.any((j) =>
        j.waktu.year == tanggal.year &&
        j.waktu.month == tanggal.month &&
        j.waktu.day == tanggal.day);
  }

  /// Mengambil jadwal berdasarkan ID
  JadwalKemo? getJadwalById(int id) {
    try {
      return _daftarJadwal.firstWhere((j) => j.id == id);
    } catch (_) {
      return null;
    }
  }
}
