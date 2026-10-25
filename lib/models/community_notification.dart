import 'package:cloud_firestore/cloud_firestore.dart';

/// Tipe-tipe notifikasi komunitas yang valid.
/// Harus sinkron dengan daftar di firestore.rules.
const kCommunityNotifTypes = [
  'post_held',
  'post_under_review',
  'post_approved',
  'report_ignored',
  'post_removed',
];

/// Model notifikasi komunitas yang disimpan di koleksi `community_notifications`.
class CommunityNotification {
  final String id;
  final String userId;
  final String type; // Salah satu dari kCommunityNotifTypes
  final String postId;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;

  const CommunityNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.postId,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
  });

  /// Membuat instance dari dokumen Firestore.
  factory CommunityNotification.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    DateTime createdAt;
    final raw = data['createdAt'];
    if (raw is Timestamp) {
      createdAt = raw.toDate();
    } else if (raw is DateTime) {
      createdAt = raw;
    } else {
      createdAt = DateTime.now();
    }

    return CommunityNotification(
      id: doc.id,
      userId: (data['userId'] as String?) ?? '',
      type: (data['type'] as String?) ?? '',
      postId: (data['postId'] as String?) ?? '',
      title: (data['title'] as String?) ?? '',
      message: (data['message'] as String?) ?? '',
      createdAt: createdAt,
      isRead: (data['isRead'] as bool?) ?? false,
    );
  }

  /// Membuat map untuk disimpan ke Firestore (saat create).
  Map<String, dynamic> toFirestoreMap() {
    return {
      'userId': userId,
      'type': type,
      'postId': postId,
      'title': title,
      'message': message,
      'createdAt': FieldValue.serverTimestamp(),
      'isRead': false,
    };
  }

  CommunityNotification copyWith({bool? isRead}) {
    return CommunityNotification(
      id: id,
      userId: userId,
      type: type,
      postId: postId,
      title: title,
      message: message,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
    );
  }
}
