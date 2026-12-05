import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../models/community_notification.dart';

/// Teks judul dan pesan per tipe notifikasi komunitas.
/// Mendukung placeholder <alasan> dan <reason> yang diganti saat runtime.
Map<String, Map<String, String>> _notifTexts(String? reason) => {
  'post_held': {
    'title': 'Postinganmu ditahan',
    'message':
        'Postinganmu belum tayang karena terdeteksi melanggar aturan komunitas'
        '${reason != null && reason.isNotEmpty ? ' ($reason)' : ''}.'
        ' Admin akan meninjaunya.',
  },
  'post_under_review': {
    'title': 'Postinganmu sedang ditinjau',
    'message': 'Postinganmu tayang dan sedang ditinjau admin.',
  },
  'post_approved': {
    'title': 'Postinganmu sudah tayang',
    'message': 'Admin sudah meninjau dan menayangkan postinganmu.',
  },
  'report_ignored': {
    'title': 'Postinganmu tetap tayang',
    'message':
        'Laporan pada postinganmu sudah ditinjau dan postinganmu tetap tayang.',
  },
  'post_removed': {
    'title': 'Postinganmu dihapus',
    'message':
        'Admin menghapus postinganmu'
        '${reason != null && reason.isNotEmpty ? ' karena $reason' : ''}.',
  },
};

/// Service untuk operasi CRUD notifikasi komunitas di Firestore
/// (koleksi `community_notifications`).
///
/// Notifikasi kemoterapi (lokal/terjadwal) TIDAK terpengaruh sama sekali.
class CommunityNotificationFirestoreService {
  static FirebaseFirestore get _db => FirebaseFirestore.instance;
  static FirebaseAuth get _auth => FirebaseAuth.instance;

  static const _collection = 'community_notifications';

  static bool get _hasFirebase {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static String get _currentUid {
    try {
      return _auth.currentUser?.uid ?? '';
    } catch (_) {
      return '';
    }
  }

  // ─── Membuat notifikasi ─────────────────────────────────────────────────

  /// Membuat notifikasi baru untuk [userId] dengan [type] dan [postId].
  /// Jika [reason] diisi, akan dimasukkan ke dalam teks pesan.
  /// No-op jika Firebase belum tersedia atau teks tidak dikenal.
  static Future<void> createNotification({
    required String userId,
    required String type,
    required String postId,
    String? reason,
  }) async {
    if (!_hasFirebase) {
      debugPrint('[CommunityNotif] Firebase tidak tersedia, skip create');
      return;
    }
    if (userId.isEmpty) {
      debugPrint('[CommunityNotif] userId kosong, skip create notif type=$type');
      return;
    }

    final texts = _notifTexts(reason)[type];
    if (texts == null) {
      debugPrint('[CommunityNotif] Tipe tidak dikenal: $type');
      return;
    }

    final notif = CommunityNotification(
      id: '', // akan diisi oleh Firestore
      userId: userId,
      type: type,
      postId: postId,
      title: texts['title']!,
      message: texts['message']!,
      createdAt: DateTime.now(), // placeholder; serverTimestamp dipakai di map
      isRead: false,
    );

    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .add(notif.toFirestoreMap());
      debugPrint(
        '[CommunityNotif] Notifikasi dibuat: type=$type userId=$userId postId=$postId',
      );
    } catch (e, stack) {
      debugPrint('[CommunityNotif] Gagal membuat notifikasi: $e\n$stack');
      // Tidak rethrow — kegagalan notifikasi tidak boleh membatalkan aksi utama
    }
  }

  // ─── Stream notifikasi ──────────────────────────────────────────────────

  /// Stream daftar notifikasi komunitas milik pengguna saat ini,
  /// urut terbaru dulu. Jika Firebase tidak tersedia, stream kosong.
  static Stream<List<CommunityNotification>> notificationsStream() {
    if (!_hasFirebase) return const Stream.empty();

    final uid = _currentUid;
    if (uid.isEmpty) return const Stream.empty();

    return _db
        .collection(_collection)
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => CommunityNotification.fromFirestore(doc))
              .toList(),
        )
        .handleError((e) {
          debugPrint('[CommunityNotif] stream error: $e');
          return <CommunityNotification>[];
        });
  }

  // ─── Tandai terbaca ─────────────────────────────────────────────────────

  /// Menandai notifikasi sebagai terbaca (isRead = true).
  static Future<void> markAsRead(String notifId) async {
    if (!_hasFirebase || notifId.isEmpty) return;
    try {
      await _db
          .collection(_collection)
          .doc(notifId)
          .update({'isRead': true});
    } catch (e) {
      debugPrint('[CommunityNotif] markAsRead error: $e');
    }
  }

  /// Menandai semua notifikasi milik pengguna saat ini sebagai terbaca.
  static Future<void> markAllAsRead() async {
    if (!_hasFirebase) return;
    final uid = _currentUid;
    if (uid.isEmpty) return;

    try {
      final snap = await _db
          .collection(_collection)
          .where('userId', isEqualTo: uid)
          .where('isRead', isEqualTo: false)
          .get();

      if (snap.docs.isEmpty) return;

      final batch = _db.batch();
      for (final doc in snap.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      debugPrint('[CommunityNotif] markAllAsRead error: $e');
    }
  }

  /// Menghitung jumlah notifikasi yang belum dibaca milik pengguna saat ini.
  static Future<int> unreadCount() async {
    if (!_hasFirebase) return 0;
    final uid = _currentUid;
    if (uid.isEmpty) return 0;
    try {
      final snap = await _db
          .collection(_collection)
          .where('userId', isEqualTo: uid)
          .where('isRead', isEqualTo: false)
          .get();
      return snap.docs.length;
    } catch (_) {
      return 0;
    }
  }
}
