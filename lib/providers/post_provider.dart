import 'package:flutter/foundation.dart';
import '../data/mock_data.dart';
import '../models/app_user.dart';
import '../models/comment.dart';
import '../models/post.dart';

/// State Management Provider untuk B-Care Community
/// Mengelola daftar postingan, komentar bertingkat, dan interaksi like/unlike
class PostProvider extends ChangeNotifier {
  late List<Post> _posts;
  late AppUser _currentUser;

  PostProvider({List<Post>? initialPosts, AppUser? currentUser}) {
    _posts = initialPosts ?? getInitialMockPosts();
    _currentUser = currentUser ?? mockCurrentUser;
  }

  /// Daftar semua postingan komunitas
  List<Post> get posts => _posts;

  /// Alias postingan untuk admin
  List<Post> get postingan => _posts;

  /// Daftar postingan yang dilaporkan
  List<Post> get postinganDilaporkan =>
      _posts.where((p) => p.dilaporkan).toList();

  /// Menghapus postingan berdasarkan ID
  void hapusPostingan(String id) {
    _posts.removeWhere((p) =>
        p.id == id ||
        p.id == 'post_$id' ||
        (id.startsWith('post_') && p.id == id.substring(5)));
    notifyListeners();
  }

  /// Mengabaikan laporan (mengosongkan alasanLaporan postingan)
  void abaikanLaporan(String id) {
    final post = getPostById(id);
    if (post != null) {
      post.alasanLaporan.clear();
      notifyListeners();
    }
  }

  /// Melaporkan postingan dengan menambahkan alasan ke alasanLaporan
  void laporkanPostingan(String id, String alasan) {
    final post = getPostById(id);
    if (post != null) {
      post.alasanLaporan.add(alasan);
      notifyListeners();
    }
  }

  /// Pengguna aktif saat ini
  AppUser get currentUser => _currentUser;

  /// Mengambil data postingan berdasarkan ID (mendukung id penuh atau angka misalnya '1' untuk 'post_1')
  Post? getPostById(String id) {
    try {
      return _posts.firstWhere(
        (post) => post.id == id || post.id == 'post_$id' || (id.startsWith('post_') && post.id == id.substring(5)),
      );
    } catch (_) {
      return null;
    }
  }

  /// Mengambil komentar utama (root comments) yang bukan merupakan reply
  List<Comment> getRootComments(String postId) {
    final post = getPostById(postId);
    if (post == null) return [];
    return post.comments
        .where((c) => c.parentCommentId == null || c.parentCommentId!.isEmpty)
        .toList();
  }

  /// Mengambil daftar reply untuk komentar tertentu
  List<Comment> getRepliesForComment(String postId, String parentCommentId) {
    final post = getPostById(postId);
    if (post == null) return [];
    return post.comments
        .where((c) => c.parentCommentId == parentCommentId)
        .toList();
  }

  /// Toggle Like/Unlike pada postingan
  void toggleLikePost(String postId) {
    final post = getPostById(postId);
    if (post == null) return;

    if (post.isLiked) {
      post.isLiked = false;
      post.likeCount = (post.likeCount > 0) ? post.likeCount - 1 : 0;
    } else {
      post.isLiked = true;
      post.likeCount += 1;
    }

    notifyListeners();
  }

  /// Toggle Like/Unlike pada komentar
  void toggleLikeComment(String postId, String commentId) {
    final post = getPostById(postId);
    if (post == null) return;

    try {
      final comment = post.comments.firstWhere((c) => c.id == commentId);
      if (comment.isLiked) {
        comment.isLiked = false;
        comment.likeCount = (comment.likeCount > 0) ? comment.likeCount - 1 : 0;
      } else {
        comment.isLiked = true;
        comment.likeCount += 1;
      }
      notifyListeners();
    } catch (_) {
      // Komentar tidak ditemukan
    }
  }

  /// Membuat postingan baru dan meletakkannya di posisi paling atas list
  void addPost(String text) {
    if (text.trim().isEmpty) return;

    final newPost = Post(
      id: 'post_${DateTime.now().millisecondsSinceEpoch}',
      author: _currentUser,
      text: text.trim(),
      likeCount: 0,
      isLiked: false,
      createdAt: DateTime.now(),
      comments: [],
    );

    _posts.insert(0, newPost);
    notifyListeners();
  }

  /// Menambahkan komentar baru (atau reply jika parentCommentId diisi)
  void addComment(String postId, String text, {String? parentCommentId}) {
    if (text.trim().isEmpty) return;

    final post = getPostById(postId);
    if (post == null) return;

    final newComment = Comment(
      id: 'comm_${DateTime.now().millisecondsSinceEpoch}',
      postId: postId,
      author: _currentUser,
      text: text.trim(),
      likeCount: 0,
      isLiked: false,
      parentCommentId: parentCommentId,
      createdAt: DateTime.now(),
    );

    post.comments.add(newComment);
    notifyListeners();
  }
}
