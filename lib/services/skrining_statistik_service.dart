import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../models/skrining_model.dart';
import '../models/user_model.dart';
import 'pasien_skrining_service.dart';
import 'skrining_repository.dart';

/// Pilihan filter periode laporan skrining
enum PeriodeFilter {
  bulanIni,
  tigaBulan,
  enamBulan,
  custom,
}

/// Model representasi data skrining pasien untuk laporan dan ekspor tabel
class LaporanKasusModel {
  final String id;
  final String uid;
  final String nama;
  final int? usia;
  final String jenisKelamin;
  final String alamat;
  final String noHp;
  final DateTime tanggalSkrining;
  final bool berisiko; // true: Lanjut, false: Awal

  const LaporanKasusModel({
    required this.id,
    required this.uid,
    required this.nama,
    this.usia,
    required this.jenisKelamin,
    required this.alamat,
    required this.noHp,
    required this.tanggalSkrining,
    required this.berisiko,
  });

  String get hasilLabel => berisiko ? 'Lanjut' : 'Awal';
  String get usiaDisplay => usia != null ? '$usia' : '-';
  String get jenisKelaminDisplay =>
      jenisKelamin.trim().isNotEmpty ? jenisKelamin.trim() : '-';
  String get alamatDisplay =>
      alamat.trim().isNotEmpty ? alamat.trim() : '-';
  String get noHpDisplay =>
      noHp.trim().isNotEmpty ? noHp.trim() : '-';
  String get namaDisplay =>
      nama.trim().isNotEmpty ? nama.trim() : '-';
}

/// Item data bulanan untuk grafik tren
class BulananTrenItem {
  final String label; // contoh: 'Jun', 'Jul', 'Agu'
  final int count;
  final int year;
  final int month;

  const BulananTrenItem({
    required this.label,
    required this.count,
    required this.year,
    required this.month,
  });
}

/// Item data mingguan untuk rincian tren per minggu pada bulan tertentu
class MingguanTrenItem {
  final String label; // contoh: 'M1', 'M2', 'M3', 'M4', 'M5'
  final int mingguKe; // 1 s.d. 5
  final int count;
  final int startDay;
  final int endDay;

  const MingguanTrenItem({
    required this.label,
    required this.mingguKe,
    required this.count,
    required this.startDay,
    required this.endDay,
  });
}

/// Hasil kalkulasi tren mingguan untuk suatu bulan tertentu
class SkriningMingguanResult {
  final int year;
  final int month;
  final String namaBulan;
  final int totalBulan;
  final List<MingguanTrenItem> trenMingguan;

  const SkriningMingguanResult({
    required this.year,
    required this.month,
    required this.namaBulan,
    required this.totalBulan,
    required this.trenMingguan,
  });

  bool get isEmpty => totalBulan == 0;
}

/// Hasil kalkulasi statistik skrining untuk periode tertentu
class SkriningStatistikResult {
  final int totalSkrining;
  final int stadiumAwalCount;
  final int stadiumLanjutCount;
  final double persenStadiumAwal;
  final double persenStadiumLanjut;
  final List<BulananTrenItem> trenBulanan;
  final DateTime startDate;
  final DateTime endDate;
  final String periodeLabel;

  const SkriningStatistikResult({
    required this.totalSkrining,
    required this.stadiumAwalCount,
    required this.stadiumLanjutCount,
    required this.persenStadiumAwal,
    required this.persenStadiumLanjut,
    required this.trenBulanan,
    required this.startDate,
    required this.endDate,
    required this.periodeLabel,
  });

  bool get isEmpty => totalSkrining == 0;
}

/// Model data representasi satu entitas skrining internal untuk statistik
class SkriningDataModel {
  final String id;
  final String nama;
  final DateTime tanggal;
  final bool berisiko; // true: Stadium Lanjut, false: Stadium Awal

  const SkriningDataModel({
    required this.id,
    required this.nama,
    required this.tanggal,
    required this.berisiko,
  });
}

/// Single source of truth untuk statistik skrining kanker payudara
/// Menghubungkan data realtime Firestore (collectionGroup 'skrining') dan menyediakan
/// perhitungan terpadu untuk beranda admin dan layar laporan.
class SkriningStatistikService extends ChangeNotifier {
  static SkriningStatistikService? _instance;
  static SkriningStatistikService get instance =>
      _instance ??= SkriningStatistikService._internal();

  final SkriningRepository _repository;
  final FirebaseFirestore? _firestore;
  StreamSubscription<List<SkriningPasien>>? _subscription;
  List<SkriningPasien> _rawPasienList = [];
  final Map<String, UserModel> _userCache = {};
  final Set<String> _pendingUserUids = {};
  List<SkriningDataModel> _items = [];
  bool _isLoading = true;
  String? _errorMessage;

  static const List<String> namaBulanLengkap = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  static const List<String> namaBulanSingkat = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];

  SkriningStatistikService._internal({
    SkriningRepository? repository,
    FirebaseFirestore? firestore,
  })  : _repository = repository ?? SkriningRepository(),
        _firestore = firestore ??
            (Firebase.apps.isNotEmpty ? FirebaseFirestore.instance : null) {
    _initStream();
    _listenLocalFallback();
  }

  @visibleForTesting
  SkriningStatistikService.withRepository(
    this._repository, {
    FirebaseFirestore? firestore,
  }) : _firestore = firestore {
    _initStream();
    _listenLocalFallback();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<SkriningDataModel> get semuaSkrining => List.unmodifiable(_items);

  /// Seluruh data riwayat skrining pasien dari Firestore beserta UID pengguna
  List<SkriningPasien> get rawPasienList =>
      List.unmodifiable(_rawPasienList);

  /// Total seluruh skrining yang tersimpan di Firestore / sistem
  int get totalSkriningKeseluruhan => _items.length;

  /// Total seluruh skrining dengan hasil Stadium Awal (Aman)
  int get totalStadiumAwalKeseluruhan =>
      _items.where((p) => !p.berisiko).length;

  /// Total seluruh skrining dengan hasil Stadium Lanjut (Risiko)
  int get totalStadiumLanjutKeseluruhan =>
      _items.where((p) => p.berisiko).length;

  void _initStream() {
    try {
      if (Firebase.apps.isEmpty) {
        _syncFallbackData();
        _isLoading = false;
        notifyListeners();
        return;
      }

      _subscription = _repository.streamSemuaPasien().listen(
        (data) {
          if (data.isNotEmpty) {
            _rawPasienList = List<SkriningPasien>.from(data);
            final seenIds = <String>{};
            final list = <SkriningDataModel>[];

            for (final sp in data) {
              if (seenIds.add(sp.riwayat.id)) {
                list.add(SkriningDataModel(
                  id: sp.riwayat.id,
                  nama: sp.riwayat.nama,
                  tanggal: sp.riwayat.tanggal,
                  berisiko: sp.riwayat.berisiko,
                ));
              }
            }
            _items = list;
            _fetchUsersForPasienList(_rawPasienList);
          } else {
            _rawPasienList = [];
            _syncFallbackData();
          }
          _isLoading = false;
          _errorMessage = null;
          notifyListeners();
        },
        onError: (err) {
          debugPrint('[SkriningStatistikService] Stream Firestore error: $err');
          _syncFallbackData();
          _isLoading = false;
          _errorMessage = err.toString();
          notifyListeners();
        },
      );
    } catch (e) {
      debugPrint('[SkriningStatistikService] Gagal inisialisasi stream: $e');
      _syncFallbackData();
      _isLoading = false;
      notifyListeners();
    }
  }

  void _listenLocalFallback() {
    PasienSkriningService.instance.addListener(() {
      if (_items.isEmpty || Firebase.apps.isEmpty) {
        _syncFallbackData();
        notifyListeners();
      }
    });
  }

  void _syncFallbackData() {
    // Jika data Firestore (_rawPasienList) sudah terisi atau aplikasi terhubung ke Firebase dengan items ada,
    // jangan pernah menimpa _items dengan data lokal fallback kosong!
    if (_rawPasienList.isNotEmpty || (_items.isNotEmpty && Firebase.apps.isNotEmpty)) {
      return;
    }

    final fallback = PasienSkriningService.instance.semuaPasien;
    final seenIds = <String>{};
    final list = <SkriningDataModel>[];

    for (final p in fallback) {
      if (seenIds.add(p.id)) {
        list.add(SkriningDataModel(
          id: p.id,
          nama: p.nama,
          tanggal: p.tanggal,
          berisiko: p.berisiko,
        ));
      }
    }
    _items = list;
  }

  /// Menghitung statistik lengkap untuk periode tertentu
  SkriningStatistikResult hitungStatistik({
    required PeriodeFilter periode,
    DateTimeRange? customRange,
    DateTime? clockNow,
  }) {
    final now = clockNow ?? DateTime.now();
    DateTime start;
    DateTime end;
    String labelPeriode;
    List<DateTime> bulanList = [];

    switch (periode) {
      case PeriodeFilter.bulanIni:
        start = DateTime(now.year, now.month, 1, 0, 0, 0);
        end = DateTime(now.year, now.month + 1, 0, 23, 59, 59, 999);
        labelPeriode = 'Bulan ini (${namaBulanSingkat[now.month - 1]} ${now.year})';
        bulanList = [DateTime(now.year, now.month, 1)];
        break;

      case PeriodeFilter.tigaBulan:
        start = DateTime(now.year, now.month - 2, 1, 0, 0, 0);
        end = DateTime(now.year, now.month + 1, 0, 23, 59, 59, 999);
        labelPeriode = '3 bulan terakhir';
        bulanList = List.generate(3, (i) {
          final offset = 2 - i;
          return DateTime(now.year, now.month - offset, 1);
        });
        break;

      case PeriodeFilter.enamBulan:
        start = DateTime(now.year, now.month - 5, 1, 0, 0, 0);
        end = DateTime(now.year, now.month + 1, 0, 23, 59, 59, 999);
        labelPeriode = '6 bulan terakhir';
        bulanList = List.generate(6, (i) {
          final offset = 5 - i;
          return DateTime(now.year, now.month - offset, 1);
        });
        break;

      case PeriodeFilter.custom:
        if (customRange != null) {
          start = DateTime(
            customRange.start.year,
            customRange.start.month,
            customRange.start.day,
            0,
            0,
            0,
          );
          end = DateTime(
            customRange.end.year,
            customRange.end.month,
            customRange.end.day,
            23,
            59,
            59,
            999,
          );
          labelPeriode =
              '${customRange.start.day} ${namaBulanSingkat[customRange.start.month - 1]} - ${customRange.end.day} ${namaBulanSingkat[customRange.end.month - 1]} ${customRange.end.year}';
        } else {
          start = DateTime(now.year, now.month, 1, 0, 0, 0);
          end = DateTime(now.year, now.month + 1, 0, 23, 59, 59, 999);
          labelPeriode = 'Bulan ini';
        }

        // Tentukan daftar bulan unik di dalam rentang tanggal custom
        bulanList = [];
        var currMonth = DateTime(start.year, start.month, 1);
        final endMonth = DateTime(end.year, end.month, 1);
        while (!currMonth.isAfter(endMonth)) {
          bulanList.add(currMonth);
          currMonth = DateTime(currMonth.year, currMonth.month + 1, 1);
        }
        break;
    }

    // Filter dokumen skrining sesuai rentang tanggal (inklusif)
    final filtered = _items.where((item) {
      return !item.tanggal.isBefore(start) && !item.tanggal.isAfter(end);
    }).toList();

    final total = filtered.length;
    final awalCount = filtered.where((p) => !p.berisiko).length;
    final lanjutCount = filtered.where((p) => p.berisiko).length;

    final double persenAwal = total > 0 ? (awalCount / total) * 100 : 0.0;
    final double persenLanjut = total > 0 ? (lanjutCount / total) * 100 : 0.0;

    // Hitung tren per bulan
    final List<BulananTrenItem> trenList = bulanList.map((m) {
      final count = filtered.where((p) {
        return p.tanggal.year == m.year && p.tanggal.month == m.month;
      }).length;
      return BulananTrenItem(
        label: namaBulanSingkat[m.month - 1],
        count: count,
        year: m.year,
        month: m.month,
      );
    }).toList();

    return SkriningStatistikResult(
      totalSkrining: total,
      stadiumAwalCount: awalCount,
      stadiumLanjutCount: lanjutCount,
      persenStadiumAwal: persenAwal,
      persenStadiumLanjut: persenLanjut,
      trenBulanan: trenList,
      startDate: start,
      endDate: end,
      periodeLabel: labelPeriode,
    );
  }

  /// Menghitung statistik rincian skrining per minggu untuk suatu bulan & tahun tertentu.
  ///
  /// Pembagian minggu sesuai ketentuan:
  /// - Minggu 1: tanggal 1 - 7
  /// - Minggu 2: tanggal 8 - 14
  /// - Minggu 3: tanggal 15 - 21
  /// - Minggu 4: tanggal 22 - 28
  /// - Minggu 5: tanggal 29 sampai akhir bulan (hanya jika hari dalam bulan >= 29)
  ///
  /// Menggunakan tanggal skrining dalam zona waktu lokal dan realtime dari Cloud Firestore.
  /// Total skrining semua minggu pada satu bulan dijamin sama dengan angka total bulan itu.
  SkriningMingguanResult hitungTrenMingguan({
    required int year,
    required int month,
  }) {
    // Tentukan jumlah hari dalam bulan tersebut
    final lastDayOfMonth = DateTime(year, month + 1, 0).day;
    final bulanLabel = '${namaBulanLengkap[month - 1]} $year';

    // Filter skrining yang terjadi pada tahun dan bulan ini
    final skriningBulanIni = _items.where((item) {
      final tglLokal = item.tanggal.toLocal();
      return tglLokal.year == year && tglLokal.month == month;
    }).toList();

    final List<MingguanTrenItem> mingguanList = [];

    // Minggu 1: tanggal 1 - 7
    final m1Count = skriningBulanIni.where((p) {
      final d = p.tanggal.toLocal().day;
      return d >= 1 && d <= 7;
    }).length;
    mingguanList.add(MingguanTrenItem(
      label: 'M1',
      mingguKe: 1,
      count: m1Count,
      startDay: 1,
      endDay: 7,
    ));

    // Minggu 2: tanggal 8 - 14
    final m2Count = skriningBulanIni.where((p) {
      final d = p.tanggal.toLocal().day;
      return d >= 8 && d <= 14;
    }).length;
    mingguanList.add(MingguanTrenItem(
      label: 'M2',
      mingguKe: 2,
      count: m2Count,
      startDay: 8,
      endDay: 14,
    ));

    // Minggu 3: tanggal 15 - 21
    final m3Count = skriningBulanIni.where((p) {
      final d = p.tanggal.toLocal().day;
      return d >= 15 && d <= 21;
    }).length;
    mingguanList.add(MingguanTrenItem(
      label: 'M3',
      mingguKe: 3,
      count: m3Count,
      startDay: 15,
      endDay: 21,
    ));

    // Minggu 4: tanggal 22 - 28
    final m4Count = skriningBulanIni.where((p) {
      final d = p.tanggal.toLocal().day;
      return d >= 22 && d <= 28;
    }).length;
    mingguanList.add(MingguanTrenItem(
      label: 'M4',
      mingguKe: 4,
      count: m4Count,
      startDay: 22,
      endDay: 28,
    ));

    // Minggu 5: tanggal 29 sampai akhir bulan (hanya jika hari >= 29)
    if (lastDayOfMonth >= 29) {
      final m5Count = skriningBulanIni.where((p) {
        final d = p.tanggal.toLocal().day;
        return d >= 29 && d <= lastDayOfMonth;
      }).length;
      mingguanList.add(MingguanTrenItem(
        label: 'M5',
        mingguKe: 5,
        count: m5Count,
        startDay: 29,
        endDay: lastDayOfMonth,
      ));
    }

    return SkriningMingguanResult(
      year: year,
      month: month,
      namaBulan: bulanLabel,
      totalBulan: skriningBulanIni.length,
      trenMingguan: mingguanList,
    );
  }

  Future<void> _fetchUsersForPasienList(List<SkriningPasien> list) async {
    final firestore = _firestore ??
        (Firebase.apps.isNotEmpty ? FirebaseFirestore.instance : null);
    if (firestore == null) return;

    final uidsToFetch = <String>{};
    for (final sp in list) {
      final uid = sp.uid.trim();
      if (uid.isNotEmpty &&
          !_userCache.containsKey(uid) &&
          !_pendingUserUids.contains(uid)) {
        uidsToFetch.add(uid);
      }
    }

    if (uidsToFetch.isEmpty) return;

    _pendingUserUids.addAll(uidsToFetch);

    bool hasNewData = false;
    for (final uid in uidsToFetch) {
      try {
        final doc = await firestore.collection('users').doc(uid).get();
        if (doc.exists && doc.data() != null) {
          _userCache[uid] = UserModel.fromFirestore(doc.data()!);
          hasNewData = true;
        }
      } catch (e) {
        debugPrint(
          '[SkriningStatistikService] Gagal memuat profil user ($uid): $e. '
          'Jika ini permission-denied, periksa aturan keamanan Firestore untuk admin.',
        );
      } finally {
        _pendingUserUids.remove(uid);
      }
    }

    if (hasNewData) {
      notifyListeners();
    }
  }

  /// Menghitung usia pasien dalam tahun berdasarkan tanggalLahir
  /// Mengembalikan null jika tanggalLahir null atau tidak valid
  static int? hitungUsia(DateTime? tanggalLahir, {DateTime? clockNow}) {
    if (tanggalLahir == null) return null;
    final now = clockNow ?? DateTime.now();
    int age = now.year - tanggalLahir.year;
    if (now.month < tanggalLahir.month ||
        (now.month == tanggalLahir.month && now.day < tanggalLahir.day)) {
      age--;
    }
    return age >= 0 ? age : null;
  }

  /// Mengambil SEMUA kasus skrining pasien untuk periode terpilih,
  /// diurutkan dari yang terbaru (tanggalSkrining descending).
  /// Menggabungkan data skrining Firestore dengan data profil pengguna di users/{uid}.
  List<LaporanKasusModel> getKasusUntukPeriode({
    required PeriodeFilter periode,
    DateTimeRange? customRange,
    DateTime? clockNow,
  }) {
    final now = clockNow ?? DateTime.now();
    DateTime start;
    DateTime end;

    switch (periode) {
      case PeriodeFilter.bulanIni:
        start = DateTime(now.year, now.month, 1, 0, 0, 0);
        end = DateTime(now.year, now.month + 1, 0, 23, 59, 59, 999);
        break;
      case PeriodeFilter.tigaBulan:
        start = DateTime(now.year, now.month - 2, 1, 0, 0, 0);
        end = DateTime(now.year, now.month + 1, 0, 23, 59, 59, 999);
        break;
      case PeriodeFilter.enamBulan:
        start = DateTime(now.year, now.month - 5, 1, 0, 0, 0);
        end = DateTime(now.year, now.month + 1, 0, 23, 59, 59, 999);
        break;
      case PeriodeFilter.custom:
        if (customRange != null) {
          start = DateTime(
            customRange.start.year,
            customRange.start.month,
            customRange.start.day,
            0,
            0,
            0,
          );
          end = DateTime(
            customRange.end.year,
            customRange.end.month,
            customRange.end.day,
            23,
            59,
            59,
            999,
          );
        } else {
          start = DateTime(now.year, now.month, 1, 0, 0, 0);
          end = DateTime(now.year, now.month + 1, 0, 23, 59, 59, 999);
        }
        break;
    }

    final result = <LaporanKasusModel>[];
    final seenIds = <String>{};

    for (final sp in _rawPasienList) {
      final riwayat = sp.riwayat;
      if (!seenIds.add(riwayat.id)) continue;

      if (riwayat.tanggal.isBefore(start) || riwayat.tanggal.isAfter(end)) {
        continue;
      }

      final user = _userCache[sp.uid];
      final String namaFinal = (user != null && user.fullName.isNotEmpty)
          ? user.fullName
          : (riwayat.nama.trim().isNotEmpty ? riwayat.nama.trim() : '-');

      final int? usiaFinal = hitungUsia(user?.tanggalLahir, clockNow: now);
      final String jkFinal = user?.jenisKelamin?.trim() ?? '';
      final String alamatFinal = user?.alamat?.trim() ?? '';
      final String noHpFinal = user?.phoneNumber.trim() ?? '';

      result.add(LaporanKasusModel(
        id: riwayat.id,
        uid: sp.uid,
        nama: namaFinal,
        usia: usiaFinal,
        jenisKelamin: jkFinal,
        alamat: alamatFinal,
        noHp: noHpFinal,
        tanggalSkrining: riwayat.tanggal,
        berisiko: riwayat.berisiko,
      ));
    }

    // Urutkan dari tanggal terbaru
    result.sort((a, b) => b.tanggalSkrining.compareTo(a.tanggalSkrining));
    return result;
  }

  /// Mengambil data kasus untuk unduh laporan (PDF / Excel) secara terpisah
  /// dengan pembacaan langsung tanpa merusak atau mereset state/stream/cache layar.
  Future<List<LaporanKasusModel>> fetchKasusSekaliJalan({
    required PeriodeFilter periode,
    DateTimeRange? customRange,
    DateTime? clockNow,
  }) async {
    final now = clockNow ?? DateTime.now();

    // Jika data in-memory sudah tersedia, pastikan profil pengguna termuat
    if (_rawPasienList.isNotEmpty) {
      await _fetchUsersForPasienList(_rawPasienList);
      return getKasusUntukPeriode(
        periode: periode,
        customRange: customRange,
        clockNow: now,
      );
    }

    // Jika _rawPasienList kosong (misal baru pertama dibuka), lakukan pembacaan Firestore sekali jalan (get)
    final firestore = _firestore ??
        (Firebase.apps.isNotEmpty ? FirebaseFirestore.instance : null);

    if (firestore != null) {
      try {
        final snapshot = await firestore.collectionGroup('skrining').get();
        final rawList = snapshot.docs.map((doc) {
          final uid = doc.reference.parent.parent?.id ?? '';
          final riwayat = SkriningRiwayat.fromFirestore(doc);
          return SkriningPasien(uid: uid, riwayat: riwayat);
        }).toList();

        rawList.sort((a, b) => b.riwayat.tanggal.compareTo(a.riwayat.tanggal));

        // Sinkronkan ke cache internal agar layar juga mendapatkan data
        _rawPasienList = rawList;
        final seenIds = <String>{};
        final list = <SkriningDataModel>[];
        for (final sp in rawList) {
          if (seenIds.add(sp.riwayat.id)) {
            list.add(SkriningDataModel(
              id: sp.riwayat.id,
              nama: sp.riwayat.nama,
              tanggal: sp.riwayat.tanggal,
              berisiko: sp.riwayat.berisiko,
            ));
          }
        }
        _items = list;
        _isLoading = false;

        await _fetchUsersForPasienList(rawList);
        notifyListeners();

        return getKasusUntukPeriode(
          periode: periode,
          customRange: customRange,
          clockNow: now,
        );
      } catch (e) {
        debugPrint('[SkriningStatistikService] fetchKasusSekaliJalan Firestore error: $e');
      }
    }

    // Fallback bila Firestore tidak dapat diakses
    return getKasusUntukPeriode(
      periode: periode,
      customRange: customRange,
      clockNow: now,
    );
  }

  /// Sinkronisasi manual data Firestore & lokal (pull-to-refresh)
  Future<void> refresh() async {
    if (_rawPasienList.isNotEmpty) {
      await _fetchUsersForPasienList(_rawPasienList);
    } else {
      _syncFallbackData();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
