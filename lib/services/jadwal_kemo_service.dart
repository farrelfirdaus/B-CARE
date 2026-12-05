import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/jadwal_kemo_model.dart';
import 'auth_service.dart';
import 'auth_session.dart';
import 'calendar_kemo_service.dart';
import 'device_id_service.dart';
import 'jadwal_kemo_repository.dart';
import 'notifikasi_kemo_service.dart';
import 'reminder_notification_service.dart';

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
/// sinkronisasi Cloud Firestore secara real-time, isolasi alarm per-perangkat,
/// dan integrasi NotifikasiKemoService serta CalendarKemoService.
class JadwalKemoService extends ChangeNotifier {
  static const String _defaultStorageKey = 'bcare_jadwal_kemo_data';
  static JadwalKemoService? activeInstance;

  final NotifikasiKemoService _notifikasiService;
  final CalendarKemoService _calendarService;
  final JadwalKemoRepository _repository;
  final FirebaseAuth? _customAuth;

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<List<JadwalKemo>>? _firestoreSubscription;

  List<JadwalKemo> _daftarJadwal = [];
  bool _isLoading = true;
  String _currentDeviceId = '';

  late final Future<void> inisialisasiFuture;

  JadwalKemoService({
    NotifikasiKemoService? notifikasiService,
    CalendarKemoService? calendarService,
    JadwalKemoRepository? repository,
    FirebaseAuth? auth,
  })  : _notifikasiService = notifikasiService ?? NotifikasiKemoService(),
        _calendarService = calendarService ?? CalendarKemoService(),
        _repository = repository ?? JadwalKemoRepository(),
        _customAuth = auth {
    activeInstance = this;
    inisialisasiFuture = _inisialisasiAuthListener();
  }

  FirebaseAuth? get _auth {
    if (_customAuth != null) return _customAuth;
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  /// Mengambil UID Firebase aktif atau ID pengguna dari AuthSession untuk pengujian.
  String get _activeUserId {
    final firebaseUser = _auth?.currentUser;

    if (firebaseUser != null && firebaseUser.uid.isNotEmpty) {
      return firebaseUser.uid;
    }

    return AuthSession.instance.userId ?? '';
  }

  /// Mengambil ID sesi pengguna aktif.
  String get _activeSessionId {
    return AuthSession.instance.sessionId ?? '';
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _firestoreSubscription?.cancel();
    if (activeInstance == this) activeInstance = null;
    super.dispose();
  }

  /// ID perangkat aktif saat ini untuk isolasi pengingat lokal
  String get currentDeviceId => _currentDeviceId;

  /// Daftar jadwal terurut menurut waktu (paling awal ke paling akhir)
  List<JadwalKemo> get daftarJadwal => List.unmodifiable(_daftarJadwal);

  bool get isLoading => _isLoading;

  /// Mengosongkan daftar jadwal di memori saat logout
  void bersihkanDataMemori() {
    _firestoreSubscription?.cancel();
    _firestoreSubscription = null;
    _daftarJadwal = [];
    notifyListeners();
    debugPrint('[JadwalKemoService] Data jadwal di memori dibersihkan saat sesi berakhir');
  }

  /// Membatalkan seluruh notifikasi dan alarm jadwal kemo di perangkat ini
  Future<void> batalkanSemuaNotifikasi() async {
    await _notifikasiService.batalkanSemua();
  }

  /// Mendengarkan perubahan status autentikasi Firebase
  /// Sesuai aturan: Jika akun berganti, hentikan pendengar Firestore,
  /// batalkan semua alarm di perangkat ini, dan buat pendengar baru untuk akun aktif.
  Future<void> _inisialisasiAuthListener() async {
    final auth = _auth;
    if (auth == null) {
      debugPrint('[JadwalKemoService] Auth tidak aktif atau Firebase belum diinisialisasi');
      _currentDeviceId = await DeviceIdService.getDeviceId();
      final currentUid = AuthService.currentUserId;
      if (currentUid.isNotEmpty) {
        await _muatDataDanDengarkanFirestore(currentUid);
      } else {
        _firestoreSubscription = _repository.streamSemua().listen((items) async {
        _daftarJadwal = List<JadwalKemo>.from(items);
        _isLoading = false;
          await _sinkronisasiAlarmPerangkatIni(items);
          notifyListeners();
        });
        _isLoading = false;
        notifyListeners();
      }
      return;
    }

    final completer = Completer<void>();
    bool isFirstEmit = true;

    _authSubscription = auth.authStateChanges().listen((user) async {
      debugPrint('[JadwalKemoService] Auth state changed (UID: ${user?.uid ?? "null"})');
      await _hentikanFirestoreListenerDanBatalkanAlarm();

      if (user != null && user.uid.isNotEmpty) {
        await _muatDataDanDengarkanFirestore(user.uid);
      } else {
        _daftarJadwal = [];
        _isLoading = false;
        notifyListeners();
      }

      if (isFirstEmit) {
        isFirstEmit = false;
        if (!completer.isCompleted) completer.complete();
      }
    }, onError: (_) {
      if (!completer.isCompleted) completer.complete();
    });

    return completer.future;
  }

  Future<void> _hentikanFirestoreListenerDanBatalkanAlarm() async {
    await _firestoreSubscription?.cancel();
    _firestoreSubscription = null;
    await _notifikasiService.batalkanSemua();
  }

  /// Kunci penyimpanan lokal per-pengguna untuk isolasi akun
  Future<String> _getEffectiveStorageKey() async {
    final currentUid = AuthService.currentUserId;
    if (currentUid.isNotEmpty) {
      return 'bcare_jadwal_kemo_data_${currentUid.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}';
    }
    return _defaultStorageKey;
  }

  /// Memuat data dan mendengarkan stream Cloud Firestore
  Future<void> _muatDataDanDengarkanFirestore(String uid) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentDeviceId = await DeviceIdService.getDeviceId();

      // 1. Muat cache lokal SharedPreferences terlebih dahulu agar UI responsif saat offline
      final prefs = await SharedPreferences.getInstance();
      final key = await _getEffectiveStorageKey();
      final rawJson = prefs.getString(key);
      if (rawJson != null && rawJson.isNotEmpty) {
        try {
          final List<dynamic> decoded = jsonDecode(rawJson) as List<dynamic>;
          _daftarJadwal = decoded
              .map((item) => JadwalKemo.fromJson(item as Map<String, dynamic>))
              .toList()
            ..sort((a, b) => a.waktu.compareTo(b.waktu));
        } catch (_) {}
      }

      // 2. Migrasi data lokal ke Firestore jika sebelumnya ada data lokal tapi Firestore belum terisi
      await _repository.migrasiDataLokalJikaPerlu(
        _daftarJadwal,
        deviceId: _currentDeviceId,
      );

      // 3. Pasang realtime snapshot listener ke koleksi users/{uid}/jadwal_kemo
      _firestoreSubscription = _repository.streamSemua().listen((items) async {
        _daftarJadwal = List<JadwalKemo>.from(items);
        _isLoading = false;

        // Sinkronisasi alarm: HANYA pasang alarm untuk jadwal yang mengaktifkan pengingat di HP ini
        await _sinkronisasiAlarmPerangkatIni(_daftarJadwal);

        // Perbarui cache lokal
        try {
          final listMap = items.map((j) => j.toJson()).toList();
          await prefs.setString(key, jsonEncode(listMap));
        } catch (_) {}

        notifyListeners();
      }, onError: (err) {
        debugPrint('[JadwalKemoService] Error stream Firestore: $err');
        _isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      debugPrint('[JadwalKemoService] Gagal inisialisasi Firestore: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Sinkronisasi alarm dan notifikasi lokal di perangkat saat ini.
  /// Menerapkan pure function shouldScheduleOnThisDevice.
  Future<void> _sinkronisasiAlarmPerangkatIni(List<JadwalKemo> items) async {
    final now = DateTime.now();
    final deviceId = _currentDeviceId.isNotEmpty
        ? _currentDeviceId
        : await DeviceIdService.getDeviceId();

    // Batalkan seluruh alarm sesi sebelumnya di perangkat ini
    await _notifikasiService.batalkanSemua();

    // Jadwalkan hanya yang memenuhi syarat di HP ini
    int scheduledCount = 0;
    for (final jadwal in items) {
      if (shouldScheduleOnThisDevice(jadwal, deviceId, now)) {
        await _notifikasiService.jadwalkanNotifikasi(
          jadwal,
          userId: _activeUserId,
          sessionId: _activeSessionId,
        );
        scheduledCount++;
      }
    }

    debugPrint(
        '[JadwalKemoService] Sinkronisasi alarm selesai (Total: ${items.length}, Dijadwalkan di HP ini: $scheduledCount)');

    unawaited(_sinkronisasiNotifikasiInApp(items));
  }

  /// Membuat entri notifikasi in-app (`users/{uid}/notifications`) untuk jadwal
  /// kemoterapi H-1 dan Hari-H tanpa menduplikasi notifikasi lokal.
  Future<void> _sinkronisasiNotifikasiInApp(List<JadwalKemo> items) async {
    try {
      final user = _auth?.currentUser;
      if (user == null || user.uid.isEmpty) return;

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      for (final jadwal in items) {
        if (jadwal.id <= 0 ||
            jadwal.status == 'Selesai' ||
            jadwal.status == 'Dibatalkan') {
          continue;
        }
        final jadwalDate = DateTime(
          jadwal.waktu.year,
          jadwal.waktu.month,
          jadwal.waktu.day,
        );
        final diffDays = jadwalDate.difference(today).inDays;
        if (diffDays == 1) {
          await ReminderNotificationService.jadwalKemo(
            user.uid,
            jadwal,
            isHariH: false,
          );
        } else if (diffDays == 0) {
          await ReminderNotificationService.jadwalKemo(
            user.uid,
            jadwal,
            isHariH: true,
          );
        }
      }
    } catch (_) {}
  }

  /// Memuat ulang data secara manual jika diperlukan
  Future<void> reloadUserData() async {
    final uid = AuthService.currentUserId;
    if (uid.isNotEmpty) {
      await _muatDataDanDengarkanFirestore(uid);
    }
  }

  /// Menambahkan jadwal kemoterapi baru ke Cloud Firestore.
  /// Pengingat perangkat saat ini otomatis diaktifkan jika pengingat tidak 'Tidak Ada'.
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

    final activeUserId = _activeUserId;
    final activeSessionId = _activeSessionId;
    final deviceId = _currentDeviceId.isNotEmpty
        ? _currentDeviceId
        : await DeviceIdService.getDeviceId();

    final tempJadwal = JadwalKemo(
      id: 0,
      waktu: waktu,
      tindakan: (tindakan != null && tindakan.trim().isNotEmpty)
          ? tindakan.trim()
          : 'Sesi Kemoterapi',
      catatan: catatan,
      rumahSakit: rumahSakit,
      alamatFaskes: alamatFaskes,
      kontakFaskes: kontakFaskes,
      status: status ?? 'Akan datang',
      pengingat: pengingat ?? '30 Menit Sebelumnya',
      userId: activeUserId,
      sessionId: activeSessionId,
    );

    String? createdDocId;
    try {
      createdDocId = await _repository.tambah(tempJadwal, deviceId: deviceId);
    } catch (e) {
      debugPrint('[JadwalKemoService] Gagal menambahkan jadwal ke Firestore: $e');
      return OperasiJadwalResult(
        sukses: false,
        pesan: 'Gagal menyimpan jadwal ke Firebase: $e',
      );
    }

    // Sinkronisasi ke Kalender Perangkat HANYA jika kalender berjenis LOCAL tersedia
    String? createdEventId;
    try {
      createdEventId = await _calendarService.createEvent(
        waktu: tempJadwal.waktu,
        catatan:
            '${tempJadwal.tindakan}${tempJadwal.rumahSakit != null ? ' di ${tempJadwal.rumahSakit}' : ''}\n${tempJadwal.catatan ?? ''}',
      );
      if (createdEventId != null) {
        await _repository.updateCalendarEventId(createdDocId, createdEventId);
      }
    } catch (e) {
      debugPrint('[JadwalKemoService] Calendar sync tambahJadwal diabaikan: $e');
    }

    final deterministicId = docIdToNotificationId(createdDocId);
    final finalJadwal = tempJadwal.copyWith(
      docId: createdDocId,
      id: deterministicId,
      calendarEventId: createdEventId,
      pengingatDevices: tempJadwal.pengingat != 'Tidak Ada' && deviceId.isNotEmpty
          ? [deviceId]
          : const [],
    );

    final existingIdx = _daftarJadwal.indexWhere(
      (j) => j.docId == createdDocId,
    );

    final updatedList = List<JadwalKemo>.from(_daftarJadwal);

    if (existingIdx == -1) {
      updatedList.add(finalJadwal);
    } else {
      updatedList[existingIdx] = finalJadwal;
    }

    updatedList.sort((a, b) => a.waktu.compareTo(b.waktu));

    _daftarJadwal = updatedList;
    notifyListeners();

    return OperasiJadwalResult(
      sukses: true,
      pesan: 'Jadwal berhasil ditambahkan',
      jadwal: finalJadwal,
      calendarEventId: createdEventId,
    );
  }

  /// Mengubah jadwal yang sudah ada dengan update() pada field yang berubah saja.
  /// Pengingat perangkat (pengingatDevices) JANGAN disertakan di sini.
  Future<OperasiJadwalResult> ubahJadwal(
    int id,
    DateTime waktuBaru, {
    String? docId,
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

    JadwalKemo? existing;
    if (docId != null && docId.isNotEmpty) {
      existing = _daftarJadwal.firstWhere(
        (j) => j.docId == docId,
        orElse: () => _daftarJadwal.firstWhere(
          (j) => j.id == id,
          orElse: () => throw StateError('Jadwal tidak ditemukan'),
        ),
      );
    } else {
      existing = _daftarJadwal.firstWhere(
        (j) => j.id == id,
        orElse: () => throw StateError('Jadwal tidak ditemukan'),
      );
    }

    final targetDocId = existing.docId ?? docId;
    if (targetDocId == null || targetDocId.isEmpty) {
      return const OperasiJadwalResult(
        sukses: false,
        pesan: 'Dokumen jadwal tidak memiliki ID Firestore yang valid',
      );
    }

    // Periksa duplikasi waktu dengan jadwal lain
    final bool isDuplicate = _daftarJadwal.any((j) =>
        (j.docId != targetDocId && j.id != id) &&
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

    // Siapkan Map hanya untuk field yang berubah
    final changedFields = <String, dynamic>{};
    if (existing.waktu != waktuBaru) {
      changedFields['waktu'] = Timestamp.fromDate(waktuBaru);
    }
    if (tindakanBaru != null && tindakanBaru != existing.tindakan) {
      changedFields['tindakan'] = tindakanBaru;
    }
    if (catatanBaru != existing.catatan) {
      changedFields['catatan'] = catatanBaru;
    }
    if (rumahSakitBaru != existing.rumahSakit) {
      changedFields['rumahSakit'] = rumahSakitBaru;
    }
    if (alamatFaskesBaru != existing.alamatFaskes) {
      changedFields['alamatFaskes'] = alamatFaskesBaru;
    }
    if (kontakFaskesBaru != existing.kontakFaskes) {
      changedFields['kontakFaskes'] = kontakFaskesBaru;
    }
    if (statusBaru != null && statusBaru != existing.status) {
      changedFields['status'] = statusBaru;
    }
    if (pengingatBaru != null && pengingatBaru != existing.pengingat) {
      changedFields['pengingat'] = pengingatBaru;
    }

    if (changedFields.isNotEmpty) {
      try {
        await _repository.ubah(targetDocId, changedFields);
      } catch (e) {
        debugPrint('[JadwalKemoService] Gagal mengubah jadwal di Firestore: $e');
        return OperasiJadwalResult(
          sukses: false,
          pesan: 'Gagal mengubah jadwal: $e',
        );
      }
    }

    // Update kalender jika ada event kalender dan kalender LOCAL digunakan
    if (existing.calendarEventId != null &&
        (changedFields.containsKey('waktu') ||
            changedFields.containsKey('catatan') ||
            changedFields.containsKey('tindakan'))) {
      try {
        final rsText = rumahSakitBaru ?? existing.rumahSakit;
        final rsPart = (rsText != null && rsText.isNotEmpty) ? ' di $rsText' : '';
        final newEventId = await _calendarService.updateEvent(
          calendarEventId: existing.calendarEventId,
          waktuBaru: waktuBaru,
          catatanBaru:
              '${tindakanBaru ?? existing.tindakan}$rsPart\n${catatanBaru ?? existing.catatan ?? ''}',
        );
        if (newEventId != null && newEventId != existing.calendarEventId) {
          await _repository.updateCalendarEventId(targetDocId, newEventId);
        }
      } catch (e) {
        debugPrint('[JadwalKemoService] Calendar sync ubahJadwal diabaikan: $e');
      }
    }

    final updatedJadwal = existing.copyWith(
      waktu: waktuBaru,
      tindakan: tindakanBaru ?? existing.tindakan,
      catatan: catatanBaru ?? existing.catatan,
      rumahSakit: rumahSakitBaru ?? existing.rumahSakit,
      alamatFaskes: alamatFaskesBaru ?? existing.alamatFaskes,
      kontakFaskes: kontakFaskesBaru ?? existing.kontakFaskes,
      status: statusBaru ?? existing.status,
      pengingat: pengingatBaru ?? existing.pengingat,
    );
    final curIdx = _daftarJadwal.indexWhere(
        (j) => (j.docId != null && j.docId == targetDocId) || j.id == id);
    if (curIdx != -1) {
      _daftarJadwal[curIdx] = updatedJadwal;
      _daftarJadwal.sort((a, b) => a.waktu.compareTo(b.waktu));
      notifyListeners();
    }

    final deviceId = _currentDeviceId.isNotEmpty
        ? _currentDeviceId
        : await DeviceIdService.getDeviceId();

    // Batalkan notifikasi lama
    await _notifikasiService.batalkanNotifikasi(id, docId: targetDocId);

    // Jadwalkan ulang jika pengingat aktif di perangkat ini
    JadwalNotifikasiResult? notifResult;
    if (shouldScheduleOnThisDevice(updatedJadwal, deviceId, now)) {
      notifResult = await _notifikasiService.jadwalkanNotifikasi(
        updatedJadwal,
        userId: AuthService.currentUserId,
        sessionId: AuthService.currentSessionId,
      );
    }

    return OperasiJadwalResult(
      sukses: true,
      pesan: notifResult?.pesan ?? 'Jadwal berhasil diperbarui',
      jadwal: updatedJadwal,
      notifikasiResult: notifResult,
    );
  }

  /// Mengaktifkan atau menonaktifkan pengingat di HP ini menggunakan FieldValue.arrayUnion / arrayRemove
  Future<void> togglePengingatDiPerangkatIni(String docId, bool aktif) async {
    final deviceId = _currentDeviceId.isNotEmpty
        ? _currentDeviceId
        : await DeviceIdService.getDeviceId();

    await _repository.setPengingatDiPerangkatIni(
      docId,
      aktif: aktif,
      deviceId: deviceId,
    );
  }

  /// Mengubah status jadwal (misal: Selesai, Dibatalkan, Akan datang)
  Future<bool> ubahStatusJadwal(int id, String statusBaru, {String? docId}) async {
    JadwalKemo? target;
    if (docId != null && docId.isNotEmpty) {
      target = _daftarJadwal.firstWhere(
        (j) => j.docId == docId,
        orElse: () => _daftarJadwal.firstWhere((j) => j.id == id),
      );
    } else {
      target = _daftarJadwal.firstWhere((j) => j.id == id);
    }

    final targetDocId = target.docId ?? docId;
    if (targetDocId == null || targetDocId.isEmpty) return false;

    final curIdx = _daftarJadwal.indexWhere(
        (j) => (j.docId != null && j.docId == targetDocId) || j.id == id);
    if (curIdx != -1) {
      _daftarJadwal[curIdx] =
          _daftarJadwal[curIdx].copyWith(status: statusBaru);
      notifyListeners();
    }

    await _repository.ubahStatus(targetDocId, statusBaru);
    return true;
  }

  /// Menghapus jadwal dari Firestore dan membatalkan notifikasi serta event kalender
  Future<bool> hapusJadwal(int id, {String? docId}) async {
    JadwalKemo? target;
    if (docId != null && docId.isNotEmpty) {
      target = _daftarJadwal.firstWhere(
        (j) => j.docId == docId,
        orElse: () => _daftarJadwal.firstWhere((j) => j.id == id),
      );
    } else {
      target = _daftarJadwal.firstWhere((j) => j.id == id);
    }

    final targetDocId = target.docId ?? docId;
    if (targetDocId == null || targetDocId.isEmpty) return false;

    // Batalkan notifikasi lokal berdasarkan ID jadwal yang ditemukan
    await _notifikasiService.batalkanNotifikasi(
      target.id,
      docId: targetDocId,
    );

    // Hapus event kalender jika ada
    if (target.calendarEventId != null) {
      try {
        await _calendarService.deleteEvent(target.calendarEventId);
      } catch (_) {}
    }

    _daftarJadwal.removeWhere(
        (j) => (j.docId != null && j.docId == targetDocId) || j.id == id);
    notifyListeners();

    await _repository.hapus(targetDocId);
    return true;
  }

  /// Mengambil daftar jadwal yang jatuh pada tanggal tertentu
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

  /// Mengambil jadwal berdasarkan ID integer
  JadwalKemo? getJadwalById(int id) {
    try {
      return _daftarJadwal.firstWhere((j) => j.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Mengambil jadwal berdasarkan ID dokumen Firestore
  JadwalKemo? getJadwalByDocId(String docId) {
    try {
      return _daftarJadwal.firstWhere((j) => j.docId == docId);
    } catch (_) {
      return null;
    }
  }
}
