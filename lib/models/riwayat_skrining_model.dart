import 'package:flutter/material.dart';

enum KategoriImt {
  kurang,
  normal,
  berlebih,
}

/// Model Data Riwayat Skrining Kesehatan & IMT
class RiwayatSkriningModel {
  final String id;
  final String tanggal;
  final String waktu;
  final double imt;
  final KategoriImt kategori;
  final String beratTinggi;
  final String tekananDarah;
  final String evaluasiSadari;
  final String saranMedis;

  const RiwayatSkriningModel({
    required this.id,
    required this.tanggal,
    required this.waktu,
    required this.imt,
    required this.kategori,
    required this.beratTinggi,
    required this.tekananDarah,
    required this.evaluasiSadari,
    required this.saranMedis,
  });

  String get labelKategori {
    switch (kategori) {
      case KategoriImt.normal:
        return 'Normal';
      case KategoriImt.berlebih:
        return 'Berlebih';
      case KategoriImt.kurang:
        return 'Kurang';
    }
  }

  Color get warnaBadgeBg {
    switch (kategori) {
      case KategoriImt.normal:
        return const Color(0xFFE8F5E9);
      case KategoriImt.berlebih:
        return const Color(0xFFFFF3E0);
      case KategoriImt.kurang:
        return const Color(0xFFE3F2FD);
    }
  }

  Color get warnaBadgeTeks {
    switch (kategori) {
      case KategoriImt.normal:
        return const Color(0xFF2E7D32);
      case KategoriImt.berlebih:
        return const Color(0xFFE65100);
      case KategoriImt.kurang:
        return const Color(0xFF1565C0);
    }
  }

  /// Data bawaan contoh untuk riwayat skrining
  static List<RiwayatSkriningModel> getDummyList() {
    return const [
      RiwayatSkriningModel(
        id: '12',
        tanggal: '18 September 2026',
        waktu: '10:30 WIB',
        imt: 21.5,
        kategori: KategoriImt.normal,
        beratTinggi: '55 kg / 160 cm',
        tekananDarah: '118/78 mmHg',
        evaluasiSadari: 'Normal (Tanpa Benjolan)',
        saranMedis:
            'Hasil IMT dan pemeriksaan fisik dalam kategori normal ideal. Pertahankan pola makan bergizi, hidrasi cukup, dan lakukan SADARI kembali bulan depan.',
      ),
      RiwayatSkriningModel(
        id: '11',
        tanggal: '14 Agustus 2026',
        waktu: '08:15 WIB',
        imt: 21.8,
        kategori: KategoriImt.normal,
        beratTinggi: '55.8 kg / 160 cm',
        tekananDarah: '120/80 mmHg',
        evaluasiSadari: 'Normal (Tanpa Keluhan)',
        saranMedis:
            'Kondisi jaringan sehat dan berat badan stabil. Lanjutkan olahraga teratur.',
      ),
      RiwayatSkriningModel(
        id: '10',
        tanggal: '02 Juli 2026',
        waktu: '14:00 WIB',
        imt: 25.3,
        kategori: KategoriImt.berlebih,
        beratTinggi: '64.8 kg / 160 cm',
        tekananDarah: '125/82 mmHg',
        evaluasiSadari: 'Normal (Konsultasi Faskes)',
        saranMedis:
            'IMT sedikit berada di atas ambang normal. Disarankan mengurangi asupan gula berlebih dan meningkatkan aktivitas fisik harian.',
      ),
      RiwayatSkriningModel(
        id: '9',
        tanggal: '15 Mei 2026',
        waktu: '09:45 WIB',
        imt: 22.1,
        kategori: KategoriImt.normal,
        beratTinggi: '56.5 kg / 160 cm',
        tekananDarah: '115/75 mmHg',
        evaluasiSadari: 'Normal',
        saranMedis:
            'Hasil skrining fisik baik dan tidak ditemukan tanda gejala mencurigakan.',
      ),
      RiwayatSkriningModel(
        id: '8',
        tanggal: '20 Maret 2026',
        waktu: '11:20 WIB',
        imt: 18.1,
        kategori: KategoriImt.kurang,
        beratTinggi: '46.3 kg / 160 cm',
        tekananDarah: '110/70 mmHg',
        evaluasiSadari: 'Normal',
        saranMedis:
            'IMT di bawah rentang normal. Tingkatkan konsumsi protein dan konsultasikan pola gizi seimbang.',
      ),
    ];
  }
}
