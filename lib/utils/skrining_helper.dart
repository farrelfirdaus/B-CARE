import 'package:flutter/material.dart';

/// Enum status hasil skrining kanker payudara
enum SkriningStatus {
  stadiumAwal,
  stadiumLanjut,
}

/// Helper model & konstanta untuk informasi tampilan hasil skrining kanker payudara.
/// Menyimpan teks, label status, dan warna badge dalam satu tempat agar mudah dikelola.
class SkriningHasilInfo {
  final SkriningStatus status;
  final String label;
  final Color badgeColor;
  final Color textColor;
  final String pembuka;
  final String highlightText;
  final String anjuranText;
  final String disclaimerText;

  const SkriningHasilInfo({
    required this.status,
    required this.label,
    required this.badgeColor,
    this.textColor = Colors.white,
    required this.pembuka,
    required this.highlightText,
    required this.anjuranText,
    required this.disclaimerText,
  });

  // Konstanta warna sesuai panduan:
  // - Stadium Awal: oranye (#F29F05)
  // - Stadium Lanjut: merah (#D93A3A)
  static const Color orangeColor = Color(0xFFF29F05);
  static const Color redColor = Color(0xFFD93A3A);

  // Kalimat kecil disclaimer
  static const String disclaimer =
      'Hasil ini merupakan skrining awal dan bukan diagnosis. Diagnosis pasti hanya dapat ditegakkan oleh tenaga kesehatan.';

  // Paragraf pembuka
  static const String teksPembuka =
      'Berdasarkan hasil pengisian pertanyaan skrining kesehatan yang telah Anda lakukan';

  // Hasil "Stadium Awal" (pemetaan lama: "Tidak Berisiko")
  static const SkriningHasilInfo stadiumAwal = SkriningHasilInfo(
    status: SkriningStatus.stadiumAwal,
    label: 'Stadium Awal',
    badgeColor: orangeColor,
    textColor: Colors.white,
    pembuka: teksPembuka,
    highlightText:
        'Saat ini Anda memiliki tanda atau faktor risiko kanker payudara yang mengarah pada stadium awal.',
    anjuranText:
        'Segera lakukan pemeriksaan lanjutan ke fasilitas kesehatan terdekat agar dapat ditangani sedini mungkin. Tetap tenang, deteksi dini memberi peluang kesembuhan yang lebih baik. Tetaplah melakukan pemeriksaan payudara sendiri (SADARI) setiap bulan.',
    disclaimerText: disclaimer,
  );

  // Hasil "Stadium Lanjut" (pemetaan lama: "Berisiko")
  static const SkriningHasilInfo stadiumLanjut = SkriningHasilInfo(
    status: SkriningStatus.stadiumLanjut,
    label: 'Stadium Lanjut',
    badgeColor: redColor,
    textColor: Colors.white,
    pembuka: teksPembuka,
    highlightText:
        'Saat ini Anda memiliki tanda atau faktor risiko kanker payudara yang mengarah pada stadium lanjut.',
    anjuranText:
        'Segera periksakan diri ke dokter atau fasilitas kesehatan terdekat untuk pemeriksaan dan penanganan lebih lanjut. Tetap tenang dan jangan menunda, semakin cepat diperiksa, semakin besar peluang mendapatkan penanganan yang tepat.',
    disclaimerText: disclaimer,
  );

  /// Helper untuk mengambil info tampilan berdasarkan nilai boolean [berisiko].
  /// - `false`: Stadium Awal (pemetaan lama: Tidak Berisiko)
  /// - `true`: Stadium Lanjut (pemetaan lama: Berisiko)
  static SkriningHasilInfo fromBerisiko(bool berisiko) {
    return berisiko ? stadiumLanjut : stadiumAwal;
  }
}

/// Daftar teks 12 pertanyaan skrining kanker payudara bersama
const Map<int, String> kDaftarPertanyaanSkrining = {
  1: '1. Berapa usia Anda saat ini?',
  2: '2. Apakah Anda memiliki riwayat keluarga (ibu, saudara perempuan) yang pernah menderita kanker payudara?',
  3: '3. Apakah Anda pernah mengalami penyakit atau kelainan pada payudara sebelumnya?',
  4: '4. Apakah Anda pernah merasakan nyeri atau rasa tidak nyaman pada payudara?',
  5: '5. Apakah Anda pernah merasakan adanya benjolan pada payudara?',
  6: '6. Apakah Anda pernah merasakan adanya benjolan pada area ketiak?',
  7: '7. Apakah terdapat perubahan bentuk atau ukuran payudara secara tiba-tiba?',
  8: '8. Apakah terdapat cairan yang keluar dari puting (selain ASI), terutama cairan yang bercampur darah?',
  9: '9. Apakah terdapat perubahan pada puting, seperti tertarik ke dalam (retraksi)?',
  10: '10. Apakah terdapat luka atau perubahan tekstur kulit pada payudara seperti kulit jeruk (peau d\'orange)?',
  11: '11. Apakah terdapat kelainan pada payudara? Jika ya, pada sisi mana kelainan tersebut ditemukan?',
  12: '12. Apakah terdapat benjolan? Jika ya, seberapa besar ukuran benjolan yang Anda rasakan pada payudara?',
};

/// Mengambil teks pertanyaan skrining berdasarkan indeks 1-12
String getQuestionTextSkrining(int index) =>
    kDaftarPertanyaanSkrining[index] ?? '';

