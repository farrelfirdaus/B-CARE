import 'package:flutter/foundation.dart';
import '../models/skrining_model.dart';

/// Service state management untuk riwayat skrining
class SkriningService extends ChangeNotifier {
  final List<SkriningRiwayat> _daftarRiwayat = [
    SkriningRiwayat(
      id: 'SKR-003',
      nama: 'Carmenita Lestari',
      tanggal: DateTime(2025, 7, 10, 14, 30),
      berisiko: false,
    ),
    SkriningRiwayat(
      id: 'SKR-002',
      nama: 'Carmenita Lestari',
      tanggal: DateTime(2025, 6, 12, 10, 15),
      berisiko: false,
    ),
    SkriningRiwayat(
      id: 'SKR-001',
      nama: 'Carmenita Lestari',
      tanggal: DateTime(2025, 5, 15, 9, 45),
      berisiko: false,
    ),
  ];

  /// Mengambil salinan daftar riwayat skrining
  List<SkriningRiwayat> get daftarRiwayat => List.unmodifiable(_daftarRiwayat);

  /// Menambahkan riwayat baru di posisi paling atas dan memberi tahu listener
  void tambahRiwayat(SkriningRiwayat riwayat) {
    _daftarRiwayat.insert(0, riwayat);
    notifyListeners();
  }
}
