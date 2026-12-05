import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/jadwal_kemo_model.dart';

/// Service pengingat otomatis berbasis Firestore (`users/{uid}/notifications`).
/// Setiap entri memakai ID dokumen tetap agar tidak tercatat ganda.
class ReminderNotificationService {
  static CollectionReference<Map<String, dynamic>> _ref(String uid) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('notifications');

  static Future<void> _buatSekali(
    String uid,
    String id,
    String type,
    String title,
    String message,
  ) async {
    if (uid.isEmpty || id.isEmpty) return;
    try {
      final docRef = _ref(uid).doc(id);
      final snap = await docRef.get();
      if (snap.exists) return;

      await docRef.set({
        'type': type,
        'title': title,
        'message': message,
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
      });
    } catch (_) {
      // Tidak throw agar tidak mengganggu UI atau alur utama
    }
  }

  /// Pengingat SADARI bulanan (ID: `sadari_YYYY-MM`)
  static Future<void> sadariBulanan(String uid) async {
    final now = DateTime.now();
    final ym = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    await _buatSekali(
      uid,
      'sadari_$ym',
      'sadari',
      'Waktunya SADARI bulan ini',
      'Yuk periksa payudara sendiri. Kalau kamu masih haid, lakukan di hari ke-7 sampai 10 sejak hari pertama haid.',
    );
  }

  /// Ajakan skrining ulang setiap kelipatan 14 hari sejak [acuan]
  static Future<void> ajakSkrining(String uid, DateTime acuan) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final acuanDate = DateTime(acuan.year, acuan.month, acuan.day);
    final periode = today.difference(acuanDate).inDays ~/ 14;
    if (periode < 1) return;

    final acuanStr =
        '${acuan.year}-${acuan.month.toString().padLeft(2, '0')}-${acuan.day.toString().padLeft(2, '0')}';
    await _buatSekali(
      uid,
      'skrining_${acuanStr}_p$periode',
      'skrining',
      'Yuk skrining lagi',
      'Sudah beberapa hari sejak skrining terakhirmu. Lakukan skrining sederhana untuk memantau kesehatan payudaramu.',
    );
  }

  /// Notifikasi artikel baru yang dipublikasikan (ID: `artikel_<artikelId>`)
  static Future<void> artikelBaru(
    String uid,
    String artikelId,
    String judul,
  ) async {
    if (artikelId.isEmpty || judul.trim().isEmpty) return;
    await _buatSekali(
      uid,
      'artikel_$artikelId',
      'artikel',
      'Artikel baru untukmu',
      judul.trim(),
    );
  }

  /// Entri notifikasi in-app untuk jadwal kemoterapi H-1 dan Hari-H
  /// (ID: `kemo_<idJadwal>_h1` dan `kemo_<idJadwal>_h0`).
  static Future<void> jadwalKemo(
    String uid,
    JadwalKemo jadwal, {
    required bool isHariH,
  }) async {
    if (uid.isEmpty || jadwal.id <= 0) return;
    final jam =
        '${jadwal.waktu.hour.toString().padLeft(2, '0')}:${jadwal.waktu.minute.toString().padLeft(2, '0')}';
    final lokasi =
        (jadwal.rumahSakit != null && jadwal.rumahSakit!.trim().isNotEmpty)
            ? ' di ${jadwal.rumahSakit!.trim()}'
            : '';

    final id = isHariH ? 'kemo_${jadwal.id}_h0' : 'kemo_${jadwal.id}_h1';
    final title = isHariH
        ? 'Jadwal Kemoterapi Hari Ini'
        : 'Pengingat Jadwal Kemoterapi Besok';
    final message = isHariH
        ? '${jadwal.tindakan} hari ini pukul $jam$lokasi.'
        : '${jadwal.tindakan} besok pukul $jam$lokasi.';

    await _buatSekali(uid, id, 'jadwal_kemo', title, message);
  }
}
