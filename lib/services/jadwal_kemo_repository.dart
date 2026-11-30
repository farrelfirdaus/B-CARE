import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/jadwal_kemo_model.dart';

/// Repository untuk mengelola data jadwal kemoterapi di Cloud Firestore:
/// Path koleksi: `users/{uid}/jadwal_kemo/{docId}`
class JadwalKemoRepository {
  final FirebaseFirestore? _customFirestore;
  final FirebaseAuth? _customAuth;

  JadwalKemoRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _customFirestore = firestore,
        _customAuth = auth;

  FirebaseFirestore? get _firestore {
    if (_customFirestore != null) return _customFirestore;
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  FirebaseAuth? get _auth {
    if (_customAuth != null) return _customAuth;
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  /// Mengambil referensi sub-koleksi jadwal pengguna yang sedang login
  CollectionReference<Map<String, dynamic>>? _getCollection() {
    final firestore = _firestore;
    final auth = _auth;
    final uid = auth?.currentUser?.uid;
    if (firestore == null || uid == null || uid.isEmpty) return null;
    return firestore.collection('users').doc(uid).collection('jadwal_kemo');
  }

  /// Mendengarkan aliran data (stream) semua jadwal pengguna aktif
  Stream<List<JadwalKemo>> streamSemua() {
    final collection = _getCollection();
    if (collection == null) {
      return Stream.value(const []);
    }

    return collection
        .orderBy('waktu', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return JadwalKemo.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }

  /// Menambahkan jadwal kemoterapi baru ke Cloud Firestore.
  /// Sesuai aturan: Jika pengingat aktif, ID perangkat pembuat dimasukkan
  /// otomatis ke [pengingatDevices]. Perangkat lain TIDAK otomatis ikut.
  Future<String> tambah(
    JadwalKemo jadwal, {
    required String deviceId,
  }) async {
    final collection = _getCollection();
    if (collection == null) {
      throw StateError('Pengguna belum login di Firebase.');
    }

    final docRef = collection.doc();
    final deterministicId = docIdToNotificationId(docRef.id);

    final bool reminderActive =
        jadwal.pengingat != 'Tidak Ada' && deviceId.isNotEmpty;
    final List<String> initialDevices =
        reminderActive ? [deviceId] : const [];

    final activeUid = _auth?.currentUser?.uid;

    final dataToSave = {
      'id': deterministicId,
      'waktu': Timestamp.fromDate(jadwal.waktu),
      'tindakan': jadwal.tindakan,
      'catatan': jadwal.catatan,
      'rumahSakit': jadwal.rumahSakit,
      'alamatFaskes': jadwal.alamatFaskes,
      'kontakFaskes': jadwal.kontakFaskes,
      'status': jadwal.status,
      'pengingat': jadwal.pengingat,
      'calendarEventId': jadwal.calendarEventId,
      'userId': activeUid,
      'sessionId': jadwal.sessionId,
      'pengingatDevices': initialDevices,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await docRef.set(dataToSave);
    debugPrint('[JadwalKemoRepository] Dokumen jadwal berhasil dibuat: ${docRef.id}');
    return docRef.id;
  }

  /// Memperbarui jadwal dengan update() pada field yang berubah saja.
  /// Sesuai aturan wajib:
  /// - HANYA memperbarui field yang berubah dengan update().
  /// - JANGAN menulis ulang seluruh dokumen.
  /// - JANGAN menyertakan pengingatDevices di ubah() (hanya diubah via arrayUnion/arrayRemove).
  Future<void> ubah(
    String docId,
    Map<String, dynamic> dataYangBerubah,
  ) async {
    final collection = _getCollection();
    if (collection == null) {
      throw StateError('Pengguna belum login di Firebase.');
    }

    // Salin dan bersihkan agar pengingatDevices TIDAK ikut diubah di sini
    final cleanData = Map<String, dynamic>.from(dataYangBerubah);
    cleanData.remove('pengingatDevices');
    cleanData.remove('createdAt');
    cleanData['updatedAt'] = FieldValue.serverTimestamp();

    if (cleanData.isEmpty) return;

    await collection.doc(docId).update(cleanData);
    debugPrint('[JadwalKemoRepository] Dokumen jadwal berhasil diperbarui: $docId');
  }

  /// Mengaktifkan atau menonaktifkan pengingat di perangkat saat ini
  /// menggunakan FieldValue.arrayUnion / FieldValue.arrayRemove.
  Future<void> setPengingatDiPerangkatIni(
    String docId, {
    required bool aktif,
    required String deviceId,
  }) async {
    if (deviceId.isEmpty) return;
    final collection = _getCollection();
    if (collection == null) {
      throw StateError('Pengguna belum login di Firebase.');
    }

    final updatePayload = {
      'pengingatDevices': aktif
          ? FieldValue.arrayUnion([deviceId])
          : FieldValue.arrayRemove([deviceId]),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await collection.doc(docId).update(updatePayload);
    debugPrint(
        '[JadwalKemoRepository] Status pengingat perangkat diperbarui untuk doc: $docId (aktif: $aktif)');
  }

  /// Mengubah status jadwal (misal: 'Selesai', 'Akan datang', 'Dibatalkan')
  Future<void> ubahStatus(String docId, String statusBaru) async {
    final collection = _getCollection();
    if (collection == null) return;

    await collection.doc(docId).update({
      'status': statusBaru,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    debugPrint('[JadwalKemoRepository] Status jadwal diubah menjadi $statusBaru: $docId');
  }

  /// Menandai jadwal selesai atau kembali ke akan datang
  Future<void> tandaiSelesai(String docId, bool selesai) async {
    await ubahStatus(docId, selesai ? 'Selesai' : 'Akan datang');
  }

  /// Menghapus jadwal kemoterapi dari Cloud Firestore
  Future<void> hapus(String docId) async {
    final collection = _getCollection();
    if (collection == null) return;

    await collection.doc(docId).delete();
    debugPrint('[JadwalKemoRepository] Dokumen jadwal dihapus: $docId');
  }

  /// Memperbarui calendarEventId pada dokumen Firestore
  Future<void> updateCalendarEventId(String docId, String? calendarEventId) async {
    final collection = _getCollection();
    if (collection == null) return;

    await collection.doc(docId).update({
      'calendarEventId': calendarEventId,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Migrasi data lokal (SharedPreferences) ke Firestore sekali jalan (idempotent).
  /// Dijalankan saat pengguna pertama kali membuka fitur dengan Firestore kosong.
  Future<void> migrasiDataLokalJikaPerlu(
    List<JadwalKemo> localJadwals, {
    required String deviceId,
  }) async {
    if (localJadwals.isEmpty) return;

    final uid = _auth?.currentUser?.uid;
    if (uid == null || uid.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final migrationKey = 'bcare_jadwal_migrated_$uid';
    final alreadyMigrated = prefs.getBool(migrationKey) ?? false;
    if (alreadyMigrated) return;

    final collection = _getCollection();
    if (collection == null) return;

    final existingDocs = await collection.limit(1).get();
    if (existingDocs.docs.isNotEmpty) {
      // Sudah ada data di Firestore, tandai migrasi selesai tanpa duplikasi
      await prefs.setBool(migrationKey, true);
      return;
    }

    debugPrint('[JadwalKemoRepository] Memulai migrasi data lokal (${localJadwals.length} jadwal) ke Cloud Firestore...');
    for (final j in localJadwals) {
      try {
        await tambah(j, deviceId: deviceId);
      } catch (e) {
        debugPrint('[JadwalKemoRepository] Gagal migrasi item jadwal: $e');
      }
    }

    await prefs.setBool(migrationKey, true);
    debugPrint('[JadwalKemoRepository] Migrasi data lokal ke Cloud Firestore selesai.');
  }
}
