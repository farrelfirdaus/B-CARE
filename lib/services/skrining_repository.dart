import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/skrining_model.dart';

/// Repository untuk mengelola persistensi dan sinkronisasi data skrining ke Firebase Firestore
class SkriningRepository {
  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _auth;

  SkriningRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? (Firebase.apps.isNotEmpty ? FirebaseFirestore.instance : null),
        _auth = auth ?? (Firebase.apps.isNotEmpty ? FirebaseAuth.instance : null);

  /// Mengambil UID pengguna aktif atau melakukan login anonim bila belum login
  Future<String?> _resolveUserId() async {
    if (_auth == null) return null;
    final user = _auth.currentUser;
    if (user != null) {
      return user.uid;
    }

    try {
      final userCredential = await _auth.signInAnonymously();
      final anonUid = userCredential.user?.uid;
      debugPrint('[SkriningRepository] Berhasil login anonim dengan UID: $anonUid');
      return anonUid;
    } catch (e) {
      debugPrint(
        '[SkriningRepository] signInAnonymously gagal ($e). '
        'Pastikan provider Anonymous telah diaktifkan di Firebase Console Authentication. '
        'Hasil skrining tetap tersimpan di penyimpanan lokal aplikasi.',
      );
      return null;
    }
  }

  /// Menyimpan hasil skrining ke subkoleksi Firestore: users/{uid}/skrining/{riwayat.id}
  Future<void> simpan(SkriningRiwayat riwayat) async {
    if (_firestore == null) return;
    try {
      final uid = await _resolveUserId();
      if (uid == null || uid.isEmpty) {
        debugPrint(
          '[SkriningRepository] Lewati simpan ke Firestore karena UID tidak tersedia.',
        );
        return;
      }

      await _firestore
          .collection('users')
          .doc(uid)
          .collection('skrining')
          .doc(riwayat.id)
          .set(riwayat.toFirestore(), SetOptions(merge: true));

      debugPrint(
        '[SkriningRepository] Berhasil menyimpan skrining ${riwayat.id} ke users/$uid/skrining',
      );
    } catch (e) {
      debugPrint('[SkriningRepository] Gagal menyimpan skrining ke Firestore: $e');
      rethrow;
    }
  }

  /// Stream daftar riwayat skrining terbaru dengan batasan limit dokumen
  /// Diurutkan berdasarkan tanggal terbaru (satu field tunggal tanpa indeks komposit)
  Stream<List<SkriningRiwayat>> streamTerbaru(int limit) {
    if (_auth == null || _firestore == null) {
      return Stream.value(<SkriningRiwayat>[]);
    }
    final currentUid = _auth.currentUser?.uid;
    if (currentUid != null && currentUid.isNotEmpty) {
      return _firestore
          .collection('users')
          .doc(currentUid)
          .collection('skrining')
          .orderBy('tanggal', descending: true)
          .limit(limit)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => SkriningRiwayat.fromFirestore(doc))
              .toList());
    }

    return _auth.authStateChanges().asyncExpand((user) {
      if (user == null) {
        return Stream.value(<SkriningRiwayat>[]);
      }
      return _firestore
          .collection('users')
          .doc(user.uid)
          .collection('skrining')
          .orderBy('tanggal', descending: true)
          .limit(limit)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => SkriningRiwayat.fromFirestore(doc))
              .toList());
    });
  }

  /// Stream seluruh daftar riwayat skrining dari dokumen terbaru
  /// Diurutkan berdasarkan tanggal terbaru (satu field tunggal tanpa indeks komposit)
  Stream<List<SkriningRiwayat>> streamSemua() {
    if (_auth == null || _firestore == null) {
      return Stream.value(<SkriningRiwayat>[]);
    }
    final currentUid = _auth.currentUser?.uid;
    if (currentUid != null && currentUid.isNotEmpty) {
      return _firestore
          .collection('users')
          .doc(currentUid)
          .collection('skrining')
          .orderBy('tanggal', descending: true)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => SkriningRiwayat.fromFirestore(doc))
              .toList());
    }

    return _auth.authStateChanges().asyncExpand((user) {
      if (user == null) {
        return Stream.value(<SkriningRiwayat>[]);
      }
      return _firestore
          .collection('users')
          .doc(user.uid)
          .collection('skrining')
          .orderBy('tanggal', descending: true)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => SkriningRiwayat.fromFirestore(doc))
              .toList());
    });
  }

  /// Stream seluruh skrining dari semua pengguna (collectionGroup 'skrining') untuk Admin/Petugas.
  /// Menggunakan collectionGroup TANPA orderBy dan TANPA where (supaya tidak memerlukan indeks komposit).
  /// Data diurutkan di sisi aplikasi dari tanggal terbaru.
  Stream<List<SkriningPasien>> streamSemuaPasien() {
    final firestore = _firestore ??
        (Firebase.apps.isNotEmpty ? FirebaseFirestore.instance : null);
    if (firestore == null) {
      return Stream.value(<SkriningPasien>[]);
    }

    try {
      return firestore
          .collectionGroup('skrining')
          .snapshots()
          .transform(
            StreamTransformer<QuerySnapshot<Map<String, dynamic>>,
                List<SkriningPasien>>.fromHandlers(
              handleData: (snapshot, sink) {
                try {
                  final list = snapshot.docs.map((doc) {
                    final uid = doc.reference.parent.parent?.id ?? '';
                    final riwayat = SkriningRiwayat.fromFirestore(doc);
                    return SkriningPasien(uid: uid, riwayat: riwayat);
                  }).toList();

                  // Urutkan di sisi aplikasi dari tanggal terbaru
                  list.sort(
                      (a, b) => b.riwayat.tanggal.compareTo(a.riwayat.tanggal));
                  sink.add(list);
                } catch (e) {
                  debugPrint(
                      '[SkriningRepository] Error memproses snapshot skrining: $e');
                  sink.addError(
                    'Tidak dapat memuat data skrining. Pastikan akun Anda memiliki izin petugas.',
                  );
                }
              },
              handleError: (error, stackTrace, sink) {
                debugPrint(
                    '[SkriningRepository] streamSemuaPasien error: $error');
                sink.addError(
                  'Tidak dapat memuat data skrining. Pastikan akun Anda memiliki izin petugas.',
                );
              },
            ),
          );
    } catch (e) {
      debugPrint('[SkriningRepository] Gagal membuat streamSemuaPasien: $e');
      return Stream.error(
        'Tidak dapat memuat data skrining. Pastikan akun Anda memiliki izin petugas.',
      );
    }
  }
}

/// Model pembungkus data skrining beserta UID pengguna pemiliknya (untuk kebutuhan Admin/Petugas)
class SkriningPasien {
  final String uid;
  final SkriningRiwayat riwayat;

  const SkriningPasien({
    required this.uid,
    required this.riwayat,
  });
}
