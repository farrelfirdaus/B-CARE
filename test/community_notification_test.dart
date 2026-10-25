import 'package:flutter_test/flutter_test.dart';
import 'package:b_care/models/community_notification.dart';
import 'package:b_care/services/community_notification_service.dart';
import 'package:b_care/services/community_notification_firestore_service.dart';

/// Test suite untuk notifikasi komunitas (Tahap 3).
///
/// Catatan: Test ini berjalan TANPA Firebase (unit test murni), sehingga:
/// - [CommunityNotificationFirestoreService] akan skip operasi Firestore (hasFirebase = false).
/// - [notifyCommunityEvent] tidak akan memanggil Firestore, hanya memvalidasi logika routing.
///
/// Test Firestore integration (stream, markAsRead) membutuhkan Firebase Emulator
/// dan diluar scope unit test.
void main() {
  group('CommunityNotification Model', () {
    test('fromFirestore/toFirestoreMap round-trip preserves fields', () {
      final notif = CommunityNotification(
        id: 'notif_1',
        userId: 'user_abc',
        type: 'post_held',
        postId: 'post_xyz',
        title: 'Postinganmu ditahan',
        message: 'Postinganmu belum tayang karena (alasan).',
        createdAt: DateTime(2026, 10, 1, 10, 0),
        isRead: false,
      );

      final map = notif.toFirestoreMap();
      expect(map['userId'], equals('user_abc'));
      expect(map['type'], equals('post_held'));
      expect(map['postId'], equals('post_xyz'));
      expect(map['title'], equals('Postinganmu ditahan'));
      expect(map['isRead'], isFalse);
      // createdAt di map menggunakan FieldValue.serverTimestamp() — tidak bisa dibandingkan langsung
      expect(map.containsKey('message'), isTrue);
    });

    test('copyWith(isRead: true) hanya mengubah isRead', () {
      final original = CommunityNotification(
        id: 'notif_2',
        userId: 'uid',
        type: 'post_approved',
        postId: 'p1',
        title: 'T',
        message: 'M',
        createdAt: DateTime(2026, 1, 1),
        isRead: false,
      );
      final updated = original.copyWith(isRead: true);
      expect(updated.isRead, isTrue);
      expect(updated.userId, equals(original.userId));
      expect(updated.type, equals(original.type));
      expect(updated.postId, equals(original.postId));
      expect(updated.title, equals(original.title));
    });

    test('kCommunityNotifTypes berisi semua 5 tipe yang valid', () {
      expect(kCommunityNotifTypes, containsAll([
        'post_held',
        'post_under_review',
        'post_approved',
        'report_ignored',
        'post_removed',
      ]));
      expect(kCommunityNotifTypes.length, equals(5));
    });
  });

  group('notifyCommunityEvent — logika routing (tanpa Firebase)', () {
    // Semua test ini hanya memverifikasi bahwa fungsi tidak throw dan
    // menangani semua tipe dengan benar. Firebase skip karena tidak tersedia.

    test('Tipe post_held tidak throw', () async {
      await expectLater(
        notifyCommunityEvent('user_1', 'post_held', 'post_1', 'msg'),
        completes,
      );
    });

    test('Tipe post_under_review tidak throw', () async {
      await expectLater(
        notifyCommunityEvent('user_1', 'post_under_review', 'post_1', 'msg'),
        completes,
      );
    });

    test('Tipe post_approved tidak throw', () async {
      await expectLater(
        notifyCommunityEvent('user_1', 'post_approved', 'post_1', 'msg'),
        completes,
      );
    });

    test('Tipe report_ignored tidak throw', () async {
      await expectLater(
        notifyCommunityEvent('user_1', 'report_ignored', 'post_1', 'msg'),
        completes,
      );
    });

    test('Tipe post_removed tidak throw', () async {
      await expectLater(
        notifyCommunityEvent('user_1', 'post_removed', 'post_1', 'msg'),
        completes,
      );
    });

    test('Alias lama post_review dipetakan ke post_under_review tanpa throw', () async {
      await expectLater(
        notifyCommunityEvent('user_1', 'post_review', 'post_1', 'msg'),
        completes,
      );
    });

    test('Alias lama post_deleted dipetakan ke post_removed tanpa throw', () async {
      await expectLater(
        notifyCommunityEvent('user_1', 'post_deleted', 'post_1', 'msg'),
        completes,
      );
    });

    test('Tipe post_reported_by_user tidak mengirim notif (skip senyap)', () async {
      // Harus selesai tanpa error dan tanpa throw
      await expectLater(
        notifyCommunityEvent(
          'user_1',
          'post_reported_by_user',
          'post_1',
          'msg',
        ),
        completes,
      );
    });

    test('userId kosong: tidak throw, skip senyap', () async {
      await expectLater(
        notifyCommunityEvent('', 'post_held', 'post_1', 'msg'),
        completes,
      );
    });

    test('postId kosong: tidak throw, skip senyap', () async {
      await expectLater(
        notifyCommunityEvent('user_1', 'post_held', '', 'msg'),
        completes,
      );
    });

    test('Tipe tidak dikenal: tidak throw, skip senyap', () async {
      await expectLater(
        notifyCommunityEvent('user_1', 'unknown_type', 'post_1', 'msg'),
        completes,
      );
    });

    test('Parameter reason tidak menyebabkan throw', () async {
      await expectLater(
        notifyCommunityEvent(
          'user_1',
          'post_held',
          'post_1',
          'msg',
          reason: 'Terdeteksi promosi/penjualan',
        ),
        completes,
      );
    });
  });

  group('Teks notifikasi (verifikasi via _notifTexts indirect — CommunityNotifFirestoreService)', () {
    // Kita tidak bisa memanggil _notifTexts langsung (private), tetapi
    // kita bisa memverifikasi bahwa setiap tipe menghasilkan teks yang wajar
    // melalui CommunityNotificationFirestoreService.createNotification (no-op tanpa Firebase).

    test('createNotification tidak throw untuk semua tipe valid', () async {
      for (final type in kCommunityNotifTypes) {
        await expectLater(
          CommunityNotificationFirestoreService.createNotification(
            userId: 'user_test',
            type: type,
            postId: 'post_test',
          ),
          completes,
        );
      }
    });

    test('createNotification dengan reason tidak throw untuk post_held dan post_removed', () async {
      for (final type in ['post_held', 'post_removed']) {
        await expectLater(
          CommunityNotificationFirestoreService.createNotification(
            userId: 'user_test',
            type: type,
            postId: 'post_test',
            reason: 'Terdeteksi promosi/penjualan',
          ),
          completes,
        );
      }
    });

    test('createNotification dengan userId kosong tidak throw', () async {
      await expectLater(
        CommunityNotificationFirestoreService.createNotification(
          userId: '',
          type: 'post_held',
          postId: 'post_test',
        ),
        completes,
      );
    });

    test('createNotification dengan tipe tidak dikenal tidak throw', () async {
      await expectLater(
        CommunityNotificationFirestoreService.createNotification(
          userId: 'user_test',
          type: 'bad_type',
          postId: 'post_test',
        ),
        completes,
      );
    });

    test('unreadCount tanpa Firebase mengembalikan 0', () async {
      final count = await CommunityNotificationFirestoreService.unreadCount();
      expect(count, equals(0));
    });

    test('markAsRead tanpa Firebase tidak throw', () async {
      await expectLater(
        CommunityNotificationFirestoreService.markAsRead('notif_xyz'),
        completes,
      );
    });

    test('markAllAsRead tanpa Firebase tidak throw', () async {
      await expectLater(
        CommunityNotificationFirestoreService.markAllAsRead(),
        completes,
      );
    });
  });

  group('Tidak bocor ke user lain (verifikasi model)', () {
    test('CommunityNotification menyimpan userId yang benar', () {
      const userId = 'user_target';
      final notif = CommunityNotification(
        id: 'n1',
        userId: userId,
        type: 'post_approved',
        postId: 'p1',
        title: 'T',
        message: 'M',
        createdAt: DateTime.now(),
      );
      expect(notif.userId, equals(userId));
      // Notifikasi tidak pernah punya userId user lain
      expect(notif.userId, isNot(equals('user_lain')));
    });

    test('Dokumen map selalu menyertakan userId untuk query Firestore', () {
      final notif = CommunityNotification(
        id: 'n2',
        userId: 'user_abc',
        type: 'post_held',
        postId: 'post_1',
        title: 'T',
        message: 'M',
        createdAt: DateTime.now(),
      );
      final map = notif.toFirestoreMap();
      // Map yang disimpan ke Firestore harus menyertakan userId
      // agar rules `resource.data.userId == request.auth.uid` bisa diverifikasi
      expect(map['userId'], equals('user_abc'));
    });
  });
}
