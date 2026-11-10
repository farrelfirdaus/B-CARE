import 'package:flutter/foundation.dart';
import '../data/pasien_skrining_data.dart';
import '../models/pasien_skrining_model.dart';

/// Single source of truth untuk data skrining pasien di sisi Petugas (Admin).
///
/// Mengelola daftar riwayat skrining pasien, menyediakan daftar aktivitas terbaru
/// (5 item teratas diurutkan dari yang paling baru), dan menghitung statistik
/// skrining bulan berjalan.
class PasienSkriningService extends ChangeNotifier {
  static PasienSkriningService? _instance;
  static PasienSkriningService get instance =>
      _instance ??= PasienSkriningService._internal();

  final List<PasienSkriningModel> _data = [];

  PasienSkriningService._internal() {
    // Muat data awal dari pasienSkriningDummyList
    _data.addAll(pasienSkriningDummyList);
  }

  /// Seluruh data pasien skrining (tidak dapat diubah langsung dari luar)
  List<PasienSkriningModel> get semuaPasien => List.unmodifiable(_data);

  /// 5 aktivitas skrining terbaru yang diturunkan langsung dari data yang sama.
  /// Diurutkan dari tanggal terbaru ke terlama, dan dibersihkan dari duplikasi ID.
  List<PasienSkriningModel> get aktivitasTerbaru {
    final list = _data.toList()
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal));

    final seen = <String>{};
    final unique = list.where((item) => seen.add(item.id)).toList();

    return unique.take(5).toList();
  }

  /// Jumlah pasien skrining pada bulan berjalan (filter bulan dan tahun saat ini)
  int get countBulanIni {
    final now = DateTime.now();
    return _data.where((p) {
      return p.tanggal.year == now.year && p.tanggal.month == now.month;
    }).length;
  }

  /// Menambahkan riwayat skrining pasien baru ke single source of truth.
  /// Menempatkan data di urutan pertama dan memberi tahu semua listener (Beranda & Riwayat).
  void tambahPasien(PasienSkriningModel pasien) {
    _data.removeWhere((p) => p.id == pasien.id);
    _data.insert(0, pasien);

    // Pastikan referensi list legacy juga tersinkron
    if (!pasienSkriningDummyList.any((p) => p.id == pasien.id)) {
      pasienSkriningDummyList.insert(0, pasien);
    }

    notifyListeners();
  }

  /// Sinkronisasi ulang data saat pull-to-refresh
  Future<void> refresh() async {
    for (final p in pasienSkriningDummyList) {
      if (!_data.any((item) => item.id == p.id)) {
        _data.add(p);
      }
    }
    notifyListeners();
  }
}

/// Menghitung format waktu relatif dari tanggal skrining terhadap waktu saat ini.
///
/// Spesifikasi:
/// - `< 1 menit`  : "Baru saja"
/// - `< 60 menit` : "x Menit yang lalu"
/// - `< 24 jam`   : "x Jam yang lalu"
/// - `<= 7 hari`  : "x Hari yang lalu"
/// - `> 7 hari`   : Tanggal format dd-MM-yyyy (misal: "03-02-2026")
/// - `null/invalid` : "-"
String formatRelativeWaktuSkrining(DateTime? tanggal, {DateTime? clockNow}) {
  if (tanggal == null) return '-';

  final now = clockNow ?? DateTime.now();
  final diff = now.difference(tanggal);

  // Jika tanggal berada di masa depan karena sedikit perbedaan jam perangkat
  if (diff.isNegative) {
    return 'Baru saja';
  }

  if (diff.inSeconds < 60) {
    return 'Baru saja';
  } else if (diff.inMinutes < 60) {
    return '${diff.inMinutes} Menit yang lalu';
  } else if (diff.inHours < 24) {
    return '${diff.inHours} Jam yang lalu';
  } else if (diff.inDays <= 7) {
    return '${diff.inDays} Hari yang lalu';
  } else {
    // Lebih dari 7 hari: format dd-MM-yyyy
    final day = tanggal.day.toString().padLeft(2, '0');
    final month = tanggal.month.toString().padLeft(2, '0');
    final year = tanggal.year.toString();
    return '$day-$month-$year';
  }
}

