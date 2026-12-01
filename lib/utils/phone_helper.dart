/// Helper validasi, normalisasi, dan ekstraksi nomor handphone Indonesia
class PhoneHelper {
  PhoneHelper._();

  /// Mengambil nomor handphone pertama yang tidak kosong dari Map Firestore.
  /// Memeriksa key: noHp, phoneNumber, phone, nomorHandphone.
  static String extractFromMap(Map<String, dynamic> data) {
    const keys = ['noHp', 'phoneNumber', 'phone', 'nomorHandphone'];
    for (final key in keys) {
      final raw = data[key];
      if (raw != null) {
        final str = raw.toString().trim();
        if (str.isNotEmpty) {
          return str;
        }
      }
    }
    return '';
  }

  /// Menghapus spasi dan tanda hubung untuk normalisasi sebelum disimpan.
  static String normalize(String input) {
    return input.trim().replaceAll(RegExp(r'[\s-]'), '');
  }

  /// Validasi nomor handphone format Indonesia (08..., +628..., atau 628...).
  /// Mengembalikan pesan error jika tidak valid, atau null jika valid.
  static String? validateIndonesianPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nomor handphone tidak boleh kosong';
    }

    final clean = normalize(value);

    // Tolak huruf atau karakter ilegal selain angka dan opsional '+' di awal
    if (!RegExp(r'^\+?\d+$').hasMatch(clean)) {
      return 'Nomor handphone hanya boleh berisi angka';
    }

    if (clean.startsWith('08')) {
      if (clean.length < 10 || clean.length > 14) {
        return 'Nomor handphone harus 10-14 digit';
      }
      return null;
    }

    if (clean.startsWith('+628') || clean.startsWith('628')) {
      final digits = clean.startsWith('+') ? clean.substring(1) : clean;
      if (digits.length < 11 || digits.length > 15) {
        return 'Nomor handphone tidak valid (contoh: +6281234567890)';
      }
      return null;
    }

    return 'Nomor handphone harus diawali 08 atau +62';
  }
}
