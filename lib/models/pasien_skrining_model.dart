import 'package:intl/intl.dart';

/// Model data pasien untuk Riwayat Skrining di sisi Petugas (Admin)
class PasienSkriningModel {
  final String id;
  final String nama;
  final DateTime tanggal;
  final bool berisiko;
  final int usia;
  final double beratBadan;
  final double tinggiBadan;
  final double imt;
  final Map<int, String> jawaban; // Kunci = nomor pertanyaan 1-12, nilai = jawaban

  const PasienSkriningModel({
    required this.id,
    required this.nama,
    required this.tanggal,
    required this.berisiko,
    required this.usia,
    required this.beratBadan,
    required this.tinggiBadan,
    required this.imt,
    required this.jawaban,
  });

  /// Format tanggal skrining dd-MM-yyyy (misal: 03-02-2026)
  String get tanggalFormatted => DateFormat('dd-MM-yyyy').format(tanggal);

  /// Label status skrining
  String get statusText => berisiko ? 'Berisiko' : 'Tidak berisiko';

  /// Format berat badan tanpa desimal jika bulat (misal: 52 kg)
  String get beratFormatted => beratBadan % 1 == 0
      ? '${beratBadan.toInt()} kg'
      : '${beratBadan.toStringAsFixed(1)} kg';

  /// Format tinggi badan tanpa desimal jika bulat (misal: 160 cm)
  String get tinggiFormatted => tinggiBadan % 1 == 0
      ? '${tinggiBadan.toInt()} cm'
      : '${tinggiBadan.toStringAsFixed(1)} cm';

  /// Format IMT 1 desimal
  String get imtFormatted => imt.toStringAsFixed(1).replaceAll('.', ',');
}
