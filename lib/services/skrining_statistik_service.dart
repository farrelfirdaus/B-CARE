import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/skrining_model.dart';
import 'pasien_skrining_service.dart';
import 'skrining_repository.dart';

/// Pilihan filter periode laporan skrining
enum PeriodeFilter {
  bulanIni,
  tigaBulan,
  enamBulan,
  custom,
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
  StreamSubscription<List<SkriningPasien>>? _subscription;
  List<SkriningDataModel> _items = [];
  bool _isLoading = true;
  String? _errorMessage;

  static const List<String> namaBulanSingkat = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];

  SkriningStatistikService._internal({SkriningRepository? repository})
      : _repository = repository ?? SkriningRepository() {
    _initStream();
    _listenLocalFallback();
  }

  @visibleForTesting
  SkriningStatistikService.withRepository(this._repository) {
    _initStream();
    _listenLocalFallback();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<SkriningDataModel> get semuaSkrining => List.unmodifiable(_items);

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
          } else {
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

  /// Sinkronisasi manual data Firestore & lokal (pull-to-refresh)
  Future<void> refresh() async {
    _syncFallbackData();
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
