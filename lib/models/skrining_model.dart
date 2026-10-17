/// Model untuk menyimpan kumpulan jawaban kuesioner skrining
class SkriningJawaban {
  final Map<int, dynamic> _jawaban;

  SkriningJawaban([Map<int, dynamic>? initial])
      : _jawaban = initial != null ? Map<int, dynamic>.from(initial) : {};

  /// Mengambil jawaban untuk nomor pertanyaan tertentu
  dynamic getJawaban(int nomorPertanyaan) => _jawaban[nomorPertanyaan];

  /// Menyimpan jawaban untuk nomor pertanyaan tertentu
  void setJawaban(int nomorPertanyaan, dynamic jawaban) {
    _jawaban[nomorPertanyaan] = jawaban;
  }

  /// Mengecek apakah nomor pertanyaan sudah dijawab
  bool hasJawaban(int nomorPertanyaan) {
    final val = _jawaban[nomorPertanyaan];
    if (val == null) return false;
    if (val is String) return val.trim().isNotEmpty;
    return true;
  }

  /// Salinan map seluruh jawaban
  Map<int, dynamic> toMap() => Map<int, dynamic>.from(_jawaban);
}

/// Model untuk entitas riwayat hasil skrining
class SkriningRiwayat {
  final String id;
  final String nama;
  final DateTime tanggal;
  final bool berisiko;
  final Map<int, dynamic> jawaban;

  const SkriningRiwayat({
    required this.id,
    this.nama = 'Carmenita Lestari',
    required this.tanggal,
    required this.berisiko,
    this.jawaban = const {},
  });

  /// Status keterangan teks ('Stadium Lanjut' atau 'Stadium Awal')
  String get statusText => berisiko ? 'Stadium Lanjut' : 'Stadium Awal';

  /// Format tanggal singkat dd-MM-yyyy
  String get tanggalFormatted {
    final day = tanggal.day.toString().padLeft(2, '0');
    final month = tanggal.month.toString().padLeft(2, '0');
    final year = tanggal.year.toString();
    return '$day-$month-$year';
  }
}
