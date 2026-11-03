import 'package:flutter/foundation.dart';
import '../models/skrining_model.dart';

/// Service state management untuk riwayat skrining
class SkriningService extends ChangeNotifier {
  static SkriningService? _instance;
  static SkriningService get instance => _instance ??= SkriningService._internal();

  final List<SkriningRiwayat> _daftarRiwayat = [];

  SkriningService() {
    _instance = this;
  }

  SkriningService._internal();

  /// Mengambil salinan daftar riwayat skrining
  List<SkriningRiwayat> get daftarRiwayat => List.unmodifiable(_daftarRiwayat);

  /// Menambahkan riwayat baru di posisi paling atas dan memberi tahu listener
  void tambahRiwayat(SkriningRiwayat riwayat) {
    _daftarRiwayat.insert(0, riwayat);
    notifyListeners();
  }

  /// Menghapus seluruh riwayat skrining di memori saat logout atau ganti akun
  void clear() {
    _daftarRiwayat.clear();
    notifyListeners();
  }
}
