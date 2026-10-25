import 'package:cloud_firestore/cloud_firestore.dart';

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
  final double? beratBadan;
  final double? tinggiBadan;
  final double? nilaiIMT;

  const SkriningRiwayat({
    required this.id,
    this.nama = 'Carmenita Lestari',
    required this.tanggal,
    required this.berisiko,
    this.jawaban = const {},
    this.beratBadan,
    this.tinggiBadan,
    this.nilaiIMT,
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

  /// String berat badan (tampil '-' bila null)
  String get beratBadanFormatted =>
      beratBadan != null ? '${beratBadan!.toStringAsFixed(1)} kg' : '-';

  /// String tinggi badan (tampil '-' bila null)
  String get tinggiBadanFormatted =>
      tinggiBadan != null ? '${tinggiBadan!.toStringAsFixed(1)} cm' : '-';

  /// String nilai IMT (tampil '-' bila null)
  String get nilaiIMTFormatted =>
      nilaiIMT != null ? nilaiIMT!.toStringAsFixed(1) : '-';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'tanggal': tanggal.toIso8601String(),
      'berisiko': berisiko,
      'jawaban': jawaban.map((k, v) => MapEntry(k.toString(), v)),
      'beratBadan': beratBadan,
      'tinggiBadan': tinggiBadan,
      'nilaiIMT': nilaiIMT,
    };
  }

  factory SkriningRiwayat.fromMap(Map<String, dynamic> map) {
    return SkriningRiwayat(
      id: map['id']?.toString() ?? '',
      nama: map['nama']?.toString() ?? 'Carmenita Lestari',
      tanggal: map['tanggal'] != null
          ? DateTime.tryParse(map['tanggal'].toString()) ?? DateTime.now()
          : DateTime.now(),
      berisiko: map['berisiko'] == true,
      jawaban: (map['jawaban'] as Map?)?.map(
            (k, v) => MapEntry(int.tryParse(k.toString()) ?? 0, v),
          ) ??
          const {},
      beratBadan: map['beratBadan'] != null
          ? (map['beratBadan'] as num).toDouble()
          : null,
      tinggiBadan: map['tinggiBadan'] != null
          ? (map['tinggiBadan'] as num).toDouble()
          : null,
      nilaiIMT: map['nilaiIMT'] != null
          ? (map['nilaiIMT'] as num).toDouble()
          : null,
    );
  }

  /// Konversi ke format penyimpanan Cloud Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'nama': nama,
      'tanggal': Timestamp.fromDate(tanggal),
      'hasil_kode': berisiko ? 1 : 0,
      'hasil': berisiko ? 'Stadium Lanjut' : 'Stadium Awal',
      'jawaban':
          jawaban.map((k, v) => MapEntry(k.toString(), v?.toString() ?? '')),
      'berat_badan': beratBadan,
      'tinggi_badan': tinggiBadan,
      'nilai_imt': nilaiIMT,
      'dibuat_pada': FieldValue.serverTimestamp(),
    };
  }

  /// Membuat instance SkriningRiwayat dari dokumen atau data Firestore
  /// Tahan terhadap field yang tidak ada atau null
  factory SkriningRiwayat.fromFirestore(
    dynamic dataOrDoc, [
    String? fallbackId,
  ]) {
    Map<String, dynamic> data;
    String docId = fallbackId ?? '';

    if (dataOrDoc is DocumentSnapshot) {
      docId = dataOrDoc.id;
      final raw = dataOrDoc.data();
      data = (raw is Map<String, dynamic>)
          ? raw
          : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    } else if (dataOrDoc is Map<String, dynamic>) {
      data = dataOrDoc;
      if (docId.isEmpty) {
        docId = data['id']?.toString() ?? '';
      }
    } else if (dataOrDoc is Map) {
      data = Map<String, dynamic>.from(dataOrDoc);
      if (docId.isEmpty) {
        docId = data['id']?.toString() ?? '';
      }
    } else {
      data = <String, dynamic>{};
    }

    DateTime parsedTanggal;
    final tglRaw = data['tanggal'];
    if (tglRaw is Timestamp) {
      parsedTanggal = tglRaw.toDate();
    } else if (tglRaw is DateTime) {
      parsedTanggal = tglRaw;
    } else if (tglRaw != null) {
      parsedTanggal = DateTime.tryParse(tglRaw.toString()) ?? DateTime.now();
    } else {
      parsedTanggal = DateTime.now();
    }

    bool isBerisiko = false;
    if (data.containsKey('hasil_kode')) {
      final code = data['hasil_kode'];
      isBerisiko = (code == 1 || code == '1');
    } else if (data.containsKey('hasil')) {
      isBerisiko = (data['hasil'] == 'Stadium Lanjut');
    } else if (data.containsKey('berisiko')) {
      isBerisiko = (data['berisiko'] == true);
    }

    final jawabanRaw = data['jawaban'];
    Map<int, dynamic> parsedJawaban = {};
    if (jawabanRaw is Map) {
      jawabanRaw.forEach((k, v) {
        final parsedKey = int.tryParse(k.toString());
        if (parsedKey != null) {
          parsedJawaban[parsedKey] = v;
        }
      });
    }

    final num? bb = data['berat_badan'] as num? ?? data['beratBadan'] as num?;
    final num? tb = data['tinggi_badan'] as num? ?? data['tinggiBadan'] as num?;
    final num? imt = data['nilai_imt'] as num? ?? data['nilaiIMT'] as num?;

    return SkriningRiwayat(
      id: docId.isNotEmpty ? docId : (data['id']?.toString() ?? ''),
      nama: data['nama']?.toString() ?? 'Carmenita Lestari',
      tanggal: parsedTanggal,
      berisiko: isBerisiko,
      jawaban: parsedJawaban,
      beratBadan: bb?.toDouble(),
      tinggiBadan: tb?.toDouble(),
      nilaiIMT: imt?.toDouble(),
    );
  }
}
