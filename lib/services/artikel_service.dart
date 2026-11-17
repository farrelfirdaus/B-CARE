import 'package:flutter/foundation.dart';
import '../data/artikel_data.dart';
import '../models/artikel_model.dart';

/// Service state management untuk fitur Artikel (Edukasi & Kelola Artikel)
class ArtikelService extends ChangeNotifier {
  final List<ArtikelModel> _daftarArtikel = List<ArtikelModel>.from(artikelList);

  /// Semua daftar artikel (untuk admin / petugas)
  List<ArtikelModel> get daftarArtikel => List.unmodifiable(_daftarArtikel);

  /// Hanya artikel yang berstatus 'Dipublikasikan' (untuk sisi user)
  List<ArtikelModel> get artikelDipublikasikan =>
      _daftarArtikel.where((a) => a.status == 'Dipublikasikan').toList();

  /// Jumlah artikel dengan status 'Dipublikasikan'
  int get jumlahDipublikasikan =>
      daftarArtikel.where((a) => a.status == 'Dipublikasikan').length;

  /// Memuat ulang listener (bila dipicu oleh pull-to-refresh)
  Future<void> refresh() async {
    notifyListeners();
  }

  /// Menambah artikel baru ke daftar
  void tambahArtikel(ArtikelModel artikel) {
    _daftarArtikel.insert(0, artikel);
    notifyListeners();
  }

  /// Memperbarui artikel yang sudah ada
  void updateArtikel(ArtikelModel artikel) {
    final index = _daftarArtikel.indexWhere((a) => a.id == artikel.id);
    if (index != -1) {
      _daftarArtikel[index] = artikel;
      notifyListeners();
    }
  }

  /// Menghapus artikel berdasarkan ID
  void hapusArtikel(String id) {
    _daftarArtikel.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  /// Mengubah status artikel (Draft, Dipublikasikan, Ditolak)
  void ubahStatus(String id, String statusBaru) {
    final index = _daftarArtikel.indexWhere((a) => a.id == id);
    if (index != -1) {
      _daftarArtikel[index] = _daftarArtikel[index].copyWith(status: statusBaru);
      notifyListeners();
    }
  }

  /// Mencari artikel berdasarkan ID
  ArtikelModel? findById(String id) {
    try {
      return _daftarArtikel.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }
}
