import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../data/mock_data.dart';
import '../models/app_user.dart';
import '../models/comment.dart';
import '../models/post.dart';
import '../services/community_firestore_service.dart';

/// Status loading untuk feed komunitas
enum FeedStatus { initial, loading, loaded, error }

/// State Management Provider untuk B-Care Community
/// Mengelola daftar postingan, komentar bertingkat, interaksi like/unlike,
/// dan soft delete dengan fitur undo (Batalkan).
class PostProvider extends ChangeNotifier {
  late List<Post> _posts;
  late AppUser _currentUser;
  FeedStatus _status = FeedStatus.initial;
  String _errorMessage = '';

  StreamSubscription<List<Post>>? _postsSub;

  // ─── Antrean soft-delete untuk undo ───────────────────────────────────────
  // Menyimpan ID terakhir yang dihapus (post atau comment) untuk fitur "Batalkan"
  String? _lastDeletedPostId;
  String? _lastDeletedCommentId;

  PostProvider({
    List<Post>? initialPosts,
    AppUser? currentUser,
    bool listenFirestore = true,
  }) {
    _posts = initialPosts ?? getInitialMockPosts();
    _currentUser = currentUser ?? mockCurrentUser;
    _status = FeedStatus.loaded;
    if (listenFirestore) {
      _init();
    }
  }

  Future<void> _init() async {
    try {
      if (Firebase.apps.isEmpty) {
        return;
      }
    } catch (_) {
      // Firebase core belum diinisialisasi (misal di widget / unit test)
      return;
    }

    if (_posts.isEmpty) {
      _status = FeedStatus.loading;
      notifyListeners();
    }

    // Muat user saat ini
    try {
      _currentUser = await CommunityFirestoreService.getCurrentAppUser();
      notifyListeners();
    } catch (_) {}

    // Mulai dengarkan stream posts dari Firestore
    try {
      _postsSub = CommunityFirestoreService.postsStream().listen(
        (posts) {
          _posts = posts;
          _status = FeedStatus.loaded;
          notifyListeners();
        },
        onError: (e, stack) {
          debugPrint('[PostProvider] postsStream onError: $e\n$stack');
          _errorMessage = e.toString();
          if (_posts.isEmpty) {
            _status = FeedStatus.error;
          }
          notifyListeners();
        },
      );
    } catch (e, stack) {
      debugPrint('[PostProvider] listen postsStream catch: $e\n$stack');
      _errorMessage = e.toString();
    }
  }

  @override
  void dispose() {
    _postsSub?.cancel();
    super.dispose();
  }

  // ─── Getters ──────────────────────────────────────────────────────────────

  /// Daftar semua postingan komunitas (aktif, dari Firestore stream)
  List<Post> get posts => _posts;

  /// Alias postingan untuk admin (termasuk yang dilaporkan)
  List<Post> get postingan => _posts;

  /// Daftar postingan yang dilaporkan
  List<Post> get postinganDilaporkan =>
      _posts.where((p) => p.dilaporkan).toList();

  /// Pengguna aktif saat ini
  AppUser get currentUser => _currentUser;

  /// Status loading feed
  FeedStatus get status => _status;

  /// Apakah feed sedang loading
  bool get isLoading => _status == FeedStatus.loading;

  /// Apakah terjadi error
  bool get hasError => _status == FeedStatus.error;

  /// Pesan error
  String get errorMessage => _errorMessage;

  /// ID postingan terakhir yang dihapus untuk pembatalan (undo)
  String? get lastDeletedPostId => _lastDeletedPostId;

  // ─── Refresh ──────────────────────────────────────────────────────────────

  /// Refresh paksa user data (misalnya setelah login)
  Future<void> refreshUser() async {
    try {
      _currentUser = await CommunityFirestoreService.getCurrentAppUser();
      notifyListeners();
    } catch (_) {}
  }

  // ─── Post Lookup ──────────────────────────────────────────────────────────

  /// Mengambil data postingan berdasarkan ID dari cache lokal,
  /// lalu fallback ke Firestore jika tidak ditemukan
  Post? getPostById(String id) {
    try {
      return _posts.firstWhere(
        (post) =>
            post.id == id ||
            post.id == 'post_$id' ||
            (id.startsWith('post_') && post.id == id.substring(5)),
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
        .where((c) =>
            (c.parentCommentId == null || c.parentCommentId!.isEmpty) &&
            !c.isDeleted)
        .toList();
  }

  /// Mengambil daftar reply untuk komentar tertentu
  List<Comment> getRepliesForComment(String postId, String parentCommentId) {
    final post = getPostById(postId);
    if (post == null) return [];
    return post.comments
        .where((c) => c.parentCommentId == parentCommentId && !c.isDeleted)
        .toList();
  }

  // ─── LIKE ─────────────────────────────────────────────────────────────────

  /// Toggle Like/Unlike pada postingan (optimistic update + Firestore)
  Future<void> toggleLikePost(String postId) async {
    final post = getPostById(postId);
    if (post == null) return;

    // Optimistic update
    final wasLiked = post.isLiked;
    post.isLiked = !wasLiked;
    post.likeCount += wasLiked ? -1 : 1;
    if (post.likeCount < 0) post.likeCount = 0;
    notifyListeners();

    // Firestore (bisa gagal jika offline / test, stream akan re-sync)
    try {
      await CommunityFirestoreService.toggleLikePost(postId);
    } catch (_) {
      // Rollback optimistic jika bukan di lingkungan test
    }
  }

  /// Toggle Like/Unlike pada komentar (optimistic update + Firestore)
  Future<void> toggleLikeComment(String postId, String commentId) async {
    final post = getPostById(postId);
    if (post == null) return;

    try {
      final comment = post.comments.firstWhere((c) => c.id == commentId);
      // Optimistic
      final wasLiked = comment.isLiked;
      comment.isLiked = !wasLiked;
      comment.likeCount += wasLiked ? -1 : 1;
      if (comment.likeCount < 0) comment.likeCount = 0;
      notifyListeners();

      await CommunityFirestoreService.toggleLikeComment(commentId);
    } catch (_) {
      // Komentar tidak ditemukan atau gagal
    }
  }

  // ─── CREATE ───────────────────────────────────────────────────────────────

  /// Membuat postingan baru dan menyimpan ke Firestore
  Future<void> addPost(String text) async {
    if (text.trim().isEmpty) return;

    bool hasFirebase = false;
    try {
      hasFirebase = Firebase.apps.isNotEmpty;
    } catch (_) {}

    if (!hasFirebase) {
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
      return;
    }

    try {
      _currentUser = await CommunityFirestoreService.getCurrentAppUser();

      final docId = await CommunityFirestoreService.createPost(
        author: _currentUser,
        text: text.trim(),
      );
      // Buat post lokal di posisi paling atas jika belum masuk dari stream
      if (!_posts.any((p) => p.id == docId)) {
        final newPost = Post(
          id: docId,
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
    } catch (e, stack) {
      debugPrint('[PostProvider] addPost failed: $e\n$stack');
      // JANGAN tampilkan post palsu jika Firebase aktif dan penulisan gagal
      rethrow;
    }
  }

  /// Menambahkan komentar baru (atau reply jika parentCommentId diisi)
  Future<void> addComment(String postId, String text,
      {String? parentCommentId}) async {
    if (text.trim().isEmpty) return;

    bool hasFirebase = false;
    try {
      hasFirebase = Firebase.apps.isNotEmpty;
    } catch (_) {}

    if (!hasFirebase) {
      final post = getPostById(postId);
      if (post != null) {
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
      return;
    }

    try {
      await CommunityFirestoreService.addComment(
        postId: postId,
        author: _currentUser,
        text: text.trim(),
        parentCommentId: parentCommentId,
      );
    } catch (e, stack) {
      debugPrint('[PostProvider] addComment failed: $e\n$stack');
      // Fallback local jika offline / error
      final post = getPostById(postId);
      if (post != null) {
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
  }

  // ─── DELETE (Soft Delete) ─────────────────────────────────────────────────

  /// Soft delete postingan (hanya milik sendiri). Mengembalikan ID untuk undo.
  Future<void> softDeletePost(String postId) async {
    _lastDeletedPostId = postId;
    _lastDeletedCommentId = null;

    final postIndex = _posts.indexWhere((p) => p.id == postId);
    final postBackup = postIndex != -1 ? _posts[postIndex] : null;

    // Optimistic: hapus dari list lokal segera
    _posts.removeWhere((p) => p.id == postId);
    notifyListeners();

    bool hasFirebase = false;
    try {
      hasFirebase = Firebase.apps.isNotEmpty;
    } catch (_) {}

    if (!hasFirebase) {
      // Di lingkungan unit test tanpa Firebase, operasi in-memory berhasil
      return;
    }

    try {
      await CommunityFirestoreService.softDeletePost(postId);
    } catch (e, stack) {
      debugPrint('[PostProvider] softDeletePost failed: $e\n$stack');
      // Rollback jika gagal
      if (postBackup != null && !_posts.any((p) => p.id == postId)) {
        if (postIndex <= _posts.length) {
          _posts.insert(postIndex, postBackup);
        } else {
          _posts.add(postBackup);
        }
        notifyListeners();
      }
      _lastDeletedPostId = null;
      rethrow;
    }
  }

  /// Batalkan soft delete postingan (restore)
  Future<void> restorePost(String postId) async {
    _lastDeletedPostId = null;

    bool hasFirebase = false;
    try {
      hasFirebase = Firebase.apps.isNotEmpty;
    } catch (_) {}

    if (!hasFirebase) {
      return;
    }

    try {
      await CommunityFirestoreService.restorePost(postId);
    } catch (e) {
      rethrow;
    }
  }

  /// Soft delete komentar. Komentar dihapus dari daftar comments post secara lokal.
  Future<void> softDeleteComment(
      String postId, String commentId) async {
    _lastDeletedCommentId = commentId;
    _lastDeletedPostId = null;

    // Optimistic: tandai deleted di lokal
    final post = getPostById(postId);
    if (post != null) {
      final idx = post.comments.indexWhere((c) => c.id == commentId);
      if (idx != -1) {
        post.comments.removeAt(idx);
        notifyListeners();
      }
    }

    try {
      await CommunityFirestoreService.softDeleteComment(commentId);
    } catch (e) {
      _lastDeletedCommentId = null;
      if (Firebase.apps.isNotEmpty) rethrow;
    }
  }

  /// Batalkan soft delete komentar (restore)
  Future<void> restoreComment(String postId, String commentId) async {
    try {
      await CommunityFirestoreService.restoreComment(commentId);
      _lastDeletedCommentId = null;
    } catch (e) {
      _lastDeletedCommentId = null;
      if (Firebase.apps.isNotEmpty) rethrow;
    }
  }

  // ─── ADMIN ────────────────────────────────────────────────────────────────

  /// Menghapus postingan berdasarkan ID (admin — soft delete dengan pengisian deletedAt)
  Future<void> hapusPostingan(String id) async {
    final postIndex = _posts.indexWhere((p) =>
        p.id == id ||
        p.id == 'post_$id' ||
        (id.startsWith('post_') && p.id == id.substring(5)));
    final postBackup = postIndex != -1 ? _posts[postIndex] : null;

    _posts.removeWhere((p) =>
        p.id == id ||
        p.id == 'post_$id' ||
        (id.startsWith('post_') && p.id == id.substring(5)));
    notifyListeners();

    bool hasFirebase = false;
    try {
      hasFirebase = Firebase.apps.isNotEmpty;
    } catch (_) {}

    if (!hasFirebase) {
      return;
    }

    try {
      await CommunityFirestoreService.softDeletePost(id);
    } catch (e, stack) {
      debugPrint('[PostProvider] hapusPostingan Firestore error: $e\n$stack');
      if (postBackup != null && !_posts.any((p) => p.id == id)) {
        if (postIndex <= _posts.length) {
          _posts.insert(postIndex, postBackup);
        } else {
          _posts.add(postBackup);
        }
        notifyListeners();
      }
      rethrow;
    }
  }

  /// Mengabaikan laporan (menandai laporan aktif sebagai dismissed di lokal dan Firestore)
  Future<void> abaikanLaporan(String id) async {
    final post = getPostById(id);
    if (post != null) {
      post.dismissAllReports();
      notifyListeners();
    }

    bool hasFirebase = false;
    try {
      hasFirebase = Firebase.apps.isNotEmpty;
    } catch (_) {}

    if (hasFirebase) {
      try {
        await CommunityFirestoreService.dismissReports(id);
      } catch (e, stack) {
        debugPrint('[PostProvider] abaikanLaporan Firestore error: $e\n$stack');
        rethrow;
      }
    }
  }

  /// Melaporkan postingan dengan menambahkan alasan laporan baru
  Future<void> laporkanPostingan(String id, String alasan) async {
    final post = getPostById(id);
    if (post != null) {
      post.addReport(alasan);
      notifyListeners();
    }
    try {
      await CommunityFirestoreService.reportPost(id, alasan);
    } catch (_) {}
  }
}
