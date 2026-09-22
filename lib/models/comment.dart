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

  Comment({
    required this.id,
    required this.postId,
    required this.author,
    required this.text,
    this.likeCount = 0,
    this.isLiked = false,
    this.parentCommentId,
    required this.createdAt,
  });

  /// Mengecek apakah komentar ini merupakan balasan (reply) terhadap komentar lain
  bool get isReply => parentCommentId != null && parentCommentId!.isNotEmpty;
}
