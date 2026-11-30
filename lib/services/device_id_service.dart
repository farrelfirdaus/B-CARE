import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

/// Layanan penghasil dan penyimpan ID perangkat unik persisten.
/// ID ini disimpan di SharedPreferences dan TIDAK dihapus saat logout,
/// agar preferensi alarm per-perangkat tetap konsisten.
class DeviceIdService {
  static const String _prefKey = 'bcare_device_id';
  static String? _cachedDeviceId;

  /// Mengambil ID perangkat yang sedang berjalan.
  /// Jika belum ada, membuat UUID v4 baru (128-bit Random.secure) dan menyimpannya.
  static Future<String> getDeviceId() async {
    if (_cachedDeviceId != null && _cachedDeviceId!.isNotEmpty) {
      return _cachedDeviceId!;
    }

    final prefs = await SharedPreferences.getInstance();
    String? deviceId = prefs.getString(_prefKey);

    if (deviceId == null || deviceId.isEmpty) {
      deviceId = _generateUuidV4();
      await prefs.setString(_prefKey, deviceId);
    }

    _cachedDeviceId = deviceId;
    return deviceId;
  }

  /// Membuat UUID v4 standar (128-bit) menggunakan Random.secure()
  static String _generateUuidV4() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));

    // Versi 4 (bits 12-15 menjadi 0100)
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    // Varian RFC 4122 (bits 6-7 menjadi 10)
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20, 32)}';
  }
}
