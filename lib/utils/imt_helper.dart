import 'package:flutter/material.dart';

/// Kategori Indeks Massa Tubuh (IMT / BMI)
enum ImtCategory {
  kurus,
  normal,
  berlebih,
  obesitas,
  obesitasMorbid,
}

/// Helper model untuk informasi lengkap kategori IMT
class ImtInfo {
  final ImtCategory category;
  final String label;
  final Color color;
  final String rangeText;
  final String titleMessage;
  final String descMessage;

  const ImtInfo({
    required this.category,
    required this.label,
    required this.color,
    required this.rangeText,
    required this.titleMessage,
    required this.descMessage,
  });

  /// Menentukan kategori dan informasi IMT berdasarkan nilai IMT
  static ImtInfo fromValue(double imt) {
    if (imt < 18.5) {
      return const ImtInfo(
        category: ImtCategory.kurus,
        label: 'Kurus',
        color: Color(0xFFF9A825), // Kuning / Amber
        rangeText: '< 18,5',
        titleMessage: 'IMT kamu berada dalam kategori kurus',
        descMessage:
            'Tingkatkan asupan nutrisi bergizi seimbang dan kalori sehat untuk mencapai berat badan ideal.',
      );
    } else if (imt < 25.0) {
      return const ImtInfo(
        category: ImtCategory.normal,
        label: 'Normal',
        color: Color(0xFF2E7D32), // Hijau
        rangeText: '18,5 - 24,9',
        titleMessage: 'IMT kamu berada dalam kategori normal',
        descMessage:
            'Pertahankan pola makan dan aktifitas fisik agar berat badan tetap ideal.',
      );
    } else if (imt < 30.0) {
      return const ImtInfo(
        category: ImtCategory.berlebih,
        label: 'Berlebih',
        color: Color(0xFFEF6C00), // Oranye
        rangeText: '25,0 - 29,9',
        titleMessage: 'IMT kamu berada dalam kategori berat badan berlebih',
        descMessage:
            'Perhatikan porsi asupan kalori harian dan perbanyak aktivitas fisik untuk menjaga berat badan.',
      );
    } else if (imt < 40.0) {
      return const ImtInfo(
        category: ImtCategory.obesitas,
        label: 'Obesitas',
        color: Color(0xFFBD4560), // Pink Tua / Dark Pink
        rangeText: '30,0 - 39,9',
        titleMessage: 'IMT kamu berada dalam kategori obesitas',
        descMessage:
            'Disarankan berkonsultasi dengan tenaga kesehatan atau ahli gizi untuk memulai pola hidup yang lebih teratur.',
      );
    } else {
      return const ImtInfo(
        category: ImtCategory.obesitasMorbid,
        label: 'Obesitas Morbid',
        color: Color(0xFF6E2A3A), // Merah Tua / Deep Maroon
        rangeText: '> 40,0',
        titleMessage: 'IMT kamu berada dalam kategori obesitas morbid',
        descMessage:
            'Sangat disarankan untuk segera berkonsultasi dengan dokter untuk pemeriksaan menyeluruh dan panduan kesehatan.',
      );
    }
  }

  /// Menghitung nilai IMT berdasarkan berat badan (kg) dan tinggi badan (cm)
  static double calculateImt({
    required double beratBadanKg,
    required double tinggiBadanCm,
  }) {
    if (tinggiBadanCm <= 0) return 0.0;
    final tinggiMeter = tinggiBadanCm / 100.0;
    return beratBadanKg / (tinggiMeter * tinggiMeter);
  }
}
