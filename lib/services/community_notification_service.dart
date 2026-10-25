import 'package:flutter/foundation.dart';

/// Event notifikasi komunitas untuk Tahap 2 (no-op stub dengan logging debug).
/// Sistem notifikasi nyata dikerjakan terpisah pada Tahap 3 tanpa mengubah
/// sistem notifikasi yang sudah ada pada aplikasi.
void notifyCommunityEvent(
  String userId,
  String type,
  String postId,
  String message,
) {
  debugPrint(
    '[CommunityNotification] Event: type=$type, userId=$userId, postId=$postId, message=$message',
  );
}
