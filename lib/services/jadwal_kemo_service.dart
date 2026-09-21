import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/jadwal_kemo_model.dart';
import 'notifikasi_kemo_service.dart';

/// Hasil operasi penambahan / pengubahan jadwal
class OperasiJadwalResult {
  final bool sukses;
  final String pesan;
  final JadwalKemo? jadwal;
  final JadwalNotifikasiResult? notifikasiResult;

  const OperasiJadwalResult({
    required this.sukses,
    required this.pesan,
    this.jadwal,
    this.notifikasiResult,
  });
}

/// Service ChangeNotifier untuk mengelola daftar jadwal kemoterapi,
/// sinkronisasi SharedPreferences, dan integrasi NotifikasiKemoService.
class JadwalKemoService extends ChangeNotifier {
  static const String _storageKey = 'bcare_jadwal_kemo_data';

  final NotifikasiKemoService _notifikasiService;
  List<JadwalKemo> _daftarJadwal = [];
  bool _isLoading = true;

  late final Future<void> inisialisasiFuture;

  JadwalKemoService({NotifikasiKemoService? notifikasiService})
      : _notifikasiService = notifikasiService ?? NotifikasiKemoService() {
    inisialisasiFuture = _muatDataDanJadwalkanUlang();
  }

  /// Daftar jadwal terurut menurut waktu (paling awal ke paling akhir)
  List<JadwalKemo> get daftarJadwal => List.unmodifiable(_daftarJadwal);

  bool get isLoading => _isLoading;

  /// Memuat data dari SharedPreferences dan menjadwalkan ulang notifikasi masa depan
  Future<void> _muatDataDanJadwalkanUlang() async {
    _isLoading = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? rawJson = prefs.getString(_storageKey);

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

      // Jadwalkan ulang semua jadwal tersimpan yang masih di masa depan
      final now = DateTime.now();
      for (final jadwal in loaded) {
        if (jadwal.waktu.isAfter(now)) {
          await _notifikasiService.jadwalkanNotifikasi(jadwal);
        }
      }
    } catch (e) {
      debugPrint('[JadwalKemoService] Gagal memuat data dari SharedPreferences: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Menyimpan daftar jadwal aktif ke SharedPreferences
  Future<void> _simpanKeStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final listMap = _daftarJadwal.map((j) => j.toJson()).toList();
      await prefs.setString(_storageKey, jsonEncode(listMap));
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
    String? catatan,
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

    final newJadwal = JadwalKemo(
      id: _generateUniqueId(),
      waktu: waktu,
      catatan: catatan,
    );

    _daftarJadwal.add(newJadwal);
    _daftarJadwal.sort((a, b) => a.waktu.compareTo(b.waktu));
    await _simpanKeStorage();
    notifyListeners();

    // Jadwalkan notifikasi
    final notifResult = await _notifikasiService.jadwalkanNotifikasi(newJadwal);

    return OperasiJadwalResult(
      sukses: true,
      pesan: notifResult.pesan ?? 'Jadwal berhasil ditambahkan',
      jadwal: newJadwal,
      notifikasiResult: notifResult,
    );
  }

  /// Mengubah jadwal yang sudah ada
  Future<OperasiJadwalResult> ubahJadwal(
    int id,
    DateTime waktuBaru, {
    String? catatanBaru,
  }) async {
    final now = DateTime.now();
    if (waktuBaru.isBefore(now)) {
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

    final updatedJadwal = _daftarJadwal[index].copyWith(
      waktu: waktuBaru,
      catatan: catatanBaru,
    );

    _daftarJadwal[index] = updatedJadwal;
    _daftarJadwal.sort((a, b) => a.waktu.compareTo(b.waktu));
    await _simpanKeStorage();
    notifyListeners();

    // Jadwalkan notifikasi baru
    final notifResult = await _notifikasiService.jadwalkanNotifikasi(updatedJadwal);

    return OperasiJadwalResult(
      sukses: true,
      pesan: notifResult.pesan ?? 'Jadwal berhasil diperbarui',
      jadwal: updatedJadwal,
      notifikasiResult: notifResult,
    );
  }

  /// Menghapus jadwal dan membatalkan kedua notifikasinya
  Future<bool> hapusJadwal(int id) async {
    final index = _daftarJadwal.indexWhere((j) => j.id == id);
    if (index == -1) return false;

    // Batalkan notifikasi
    await _notifikasiService.batalkanNotifikasi(id);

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
