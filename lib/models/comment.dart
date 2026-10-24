import 'package:cloud_firestore/cloud_firestore.dart';
import 'app_user.dart';

/// Data Model untuk Komentar dan Balasan (Reply) di B-Care Community
class Comment {
  final String id;
  final String postId;
  final AppUser author;
  final String text;
  int likeCount;
  bool isLiked;
  final String? parentCommentId; // untuk reply bertingkat/nested
  final DateTime createdAt;
  final DateTime? deletedAt; // null = aktif; non-null = soft-deleted

  Comment({
    required this.id,
    required this.postId,
    required this.author,
    required this.text,
    this.likeCount = 0,
    this.isLiked = false,
    this.parentCommentId,
    DateTime? createdAt,
    this.deletedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Mengecek apakah komentar ini merupakan balasan (reply) terhadap komentar lain
  bool get isReply => parentCommentId != null && parentCommentId!.isNotEmpty;

  /// Apakah komentar sudah dihapus (soft delete)
  bool get isDeleted => deletedAt != null;

  /// Membuat Comment dari dokumen Firestore
  factory Comment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Comment(
      id: doc.id,
      postId: (data['postId'] as String?) ?? '',
      author: AppUser(
        id: (data['authorId'] as String?) ?? doc.id,
        name: (data['authorName'] as String?) ?? 'Pengguna',
        avatarUrl: (data['authorAvatarUrl'] as String?) ?? '',
      ),
      text: (data['text'] as String?) ?? '',
      likeCount: (data['likeCount'] as num?)?.toInt() ?? 0,
      isLiked: false, // ditentukan setelah query comment_likes
      parentCommentId: (data['parentCommentId'] as String?),
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      deletedAt: data['deletedAt'] is Timestamp
          ? (data['deletedAt'] as Timestamp).toDate()
          : null,
    );
  }

  /// Mengonversi Comment ke Map untuk disimpan ke Cloud Firestore
  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'authorId': author.id,
      'authorName': author.name,
      'authorAvatarUrl': author.avatarUrl,
      'text': text,
      'likeCount': likeCount,
      'parentCommentId': parentCommentId,
      'createdAt': Timestamp.fromDate(createdAt),
      'deletedAt': deletedAt != null ? Timestamp.fromDate(deletedAt!) : null,
    };
  }

  Comment copyWith({
    String? id,
    String? postId,
    AppUser? author,
    String? text,
    int? likeCount,
    bool? isLiked,
    String? parentCommentId,
    DateTime? createdAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return Comment(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      author: author ?? this.author,
      text: text ?? this.text,
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
      parentCommentId: parentCommentId ?? this.parentCommentId,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }
}
