import 'app_user.dart';
import 'comment.dart';

/// Data Model untuk Postingan Cerita & Dukungan di B-Care Community
class Post {
  final String id;
  final AppUser author;
  final String text;
  int likeCount;
  bool isLiked;
  final List<Comment> comments;
  final DateTime createdAt;

  Post({
    required this.id,
    required this.author,
    required this.text,
    this.likeCount = 0,
    this.isLiked = false,
    List<Comment>? comments,
    required this.createdAt,
  }) : comments = comments ?? [];

  /// Jumlah seluruh komentar (termasuk reply)
  int get commentCount => comments.length;
}
