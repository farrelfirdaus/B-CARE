import 'package:flutter/foundation.dart';

import 'community_notification_firestore_service.dart';

/// Tipe notifikasi yang valid (harus sinkron dengan firestore.rules dan model).
const _kValidTypes = {
  'post_held',
  'post_under_review',
  'post_approved',
  'report_ignored',
  'post_removed',
};

/// Peta tipe lama → tipe baru untuk menjaga kompatibilitas dengan pemanggil
/// yang masih menggunakan nama tipe lama (misalnya 'post_review', 'post_deleted').
const _kTypeAliases = <String, String>{
  'post_review': 'post_under_review',
  'post_deleted': 'post_removed',
  'post_reported_by_user': 'report_ignored', // tidak memicu notif ke penulis
};

/// Menyimpan notifikasi komunitas ke Firestore untuk penulis post.
///
/// Dipanggil dari [PostProvider] pada setiap peristiwa moderasi:
/// - post ditahan → type: 'post_held'
/// - post perlu tinjauan → type: 'post_under_review'
/// - admin menyetujui post held → type: 'post_approved'
/// - admin mengabaikan laporan → type: 'report_ignored'
/// - admin menghapus post → type: 'post_removed'
///
/// Parameter [message] bersifat legacy dan tidak digunakan lagi;
/// teks notifikasi diambil dari [CommunityNotificationFirestoreService].
/// [reason] adalah alasan tambahan yang disertakan dalam teks pesan jika ada.
///
/// Tidak akan throw — kegagalan hanya di-log dan tidak membatalkan aksi utama.
Future<void> notifyCommunityEvent(
  String userId,
  String type,
  String postId,
  String message, {
  String? reason,
}) async {
  // Resolusi alias tipe lama ke tipe baru
  final resolvedType = _kTypeAliases[type] ?? type;

  debugPrint(
    '[CommunityNotification] Event: type=$type→$resolvedType, '
    'userId=$userId, postId=$postId',
  );

  // Tipe 'post_reported_by_user' tidak mengirim notifikasi ke penulis
  if (type == 'post_reported_by_user') {
    debugPrint('[CommunityNotification] Tipe pelaporan user, tidak ada notif ke penulis');
    return;
  }

  if (!_kValidTypes.contains(resolvedType)) {
    debugPrint('[CommunityNotification] Tipe tidak dikenal: $resolvedType, skip');
    return;
  }

  if (userId.isEmpty || postId.isEmpty) {
    debugPrint('[CommunityNotification] userId atau postId kosong, skip');
    return;
  }

  await CommunityNotificationFirestoreService.createNotification(
    userId: userId,
    type: resolvedType,
    postId: postId,
    reason: reason,
  );
}
