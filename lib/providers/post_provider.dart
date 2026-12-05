import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../data/mock_data.dart';
import '../models/app_user.dart';
import '../models/comment.dart';
import '../models/community_report.dart';
import '../models/post.dart';
import '../services/community_firestore_service.dart';
import '../services/community_notification_service.dart';
import '../services/moderation_rules.dart';

/// Status loading untuk feed komunitas
enum FeedStatus { initial, loading, loaded, error }

/// State Management Provider untuk B-Care Community
/// Mengelola daftar postingan, komentar bertingkat, interaksi like/unlike,
/// moderasi otomatis, pelaporan user, dan soft delete dengan fitur undo (Batalkan).
class PostProvider extends ChangeNotifier {
  late List<Post> _posts;
  late AppUser _currentUser;
  List<CommunityReport> _pendingReports = [];
  FeedStatus _status = FeedStatus.initial;
  String _errorMessage = '';

  StreamSubscription<List<Post>>? _postsSub;
  StreamSubscription<List<CommunityReport>>? _reportsSub;

  // ─── Antrean soft-delete untuk undo ───────────────────────────────────────
  // Menyimpan ID terakhir yang dihapus (post atau comment) untuk fitur "Batalkan"
  String? _lastDeletedPostId;
  String? _lastDeletedCommentId;

  PostProvider({
    List<Post>? initialPosts,
    AppUser? currentUser,
    List<CommunityReport>? initialReports,
    bool listenFirestore = true,
  }) {
    _posts = initialPosts ?? getInitialMockPosts();
    _currentUser = currentUser ?? mockCurrentUser;
    _pendingReports = initialReports ?? [];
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

    // Mulai dengarkan stream laporan pending dari Firestore
    try {
      _reportsSub = CommunityFirestoreService.pendingReportsStream().listen(
        (reports) {
          _pendingReports = reports;
          notifyListeners();
        },
        onError: (e) {
          debugPrint('[PostProvider] pendingReportsStream onError: $e');
        },
      );
    } catch (e) {
      debugPrint('[PostProvider] listen pendingReportsStream error: $e');
    }
  }

  @override
  void dispose() {
    _postsSub?.cancel();
    _reportsSub?.cancel();
    super.dispose();
  }

  // ─── Getters ──────────────────────────────────────────────────────────────

  /// Daftar semua postingan komunitas (aktif, dari Firestore stream)
  List<Post> get posts => _posts;

  /// Alias postingan untuk admin (termasuk yang dilaporkan)
  List<Post> get postingan => _posts;

  /// Daftar postingan komunitas yang aktif (tidak terhapus)
  List<Post> get daftarPostingan =>
      _posts.where((p) => !p.isDeleted).toList();

  /// Jumlah seluruh postingan di CommunityService
  int get jumlahPostingan => daftarPostingan.length;

  /// Daftar laporan pending dari koleksi community_reports
  List<CommunityReport> get pendingReports => _pendingReports;

  /// Mendapatkan daftar laporan pending untuk postingan tertentu
  List<CommunityReport> getReportsForPost(String postId) {
    return _pendingReports.where((r) => r.postId == postId).toList();
  }

  /// Total laporan pending untuk postingan tertentu
  int getReportCountForPost(Post post) {
    final reports = getReportsForPost(post.id);
    return reports.length;
  }

  /// Daftar teks alasan laporan pending untuk postingan tertentu
  List<String> getReportReasonsForPost(Post post) {
    final reports = getReportsForPost(post.id);
    return reports.map((r) => r.reason).toList();
  }

  /// Daftar postingan yang dilaporkan (hanya bersumber asli dari community_reports berstatus pending)
  List<Post> get postinganDilaporkan {
    if (_pendingReports.isEmpty) return [];
    final reportedIds = _pendingReports.map((r) => r.postId).toSet();
    return _posts.where((p) => reportedIds.contains(p.id) && !p.isDeleted).toList();
  }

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

  /// Memuat ulang komunitas (bila dipicu oleh pull-to-refresh)
  Future<void> refresh() async {
    await refreshUser();
    notifyListeners();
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

  /// Membuat postingan baru dan memeriksa moderasi konten otomatis
  Future<ModerationResult> addPost(String text, {XFile? imageFile}) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return ModerationResult.safe;

    Uint8List? imageBytes;
    if (imageFile != null) {
      imageBytes = await imageFile.readAsBytes();
      if (imageBytes.length > CommunityFirestoreService.maxPostImageBytes) {
        throw Exception('Ukuran foto maksimal 5 MB.');
      }
    }

    final modResult = ModerationRules.checkContent(cleanText);
    final isBlocked = modResult.isBlocked;
    final modStatus = isBlocked ? 'held' : 'visible';

    bool hasFirebase = false;
    try {
      hasFirebase = Firebase.apps.isNotEmpty;
    } catch (_) {}

    if (!hasFirebase) {
      final newPost = Post(
        id: 'post_${DateTime.now().millisecondsSinceEpoch}',
        author: _currentUser,
        text: cleanText,
        imageUrl: imageFile?.path,
        likeCount: 0,
        isLiked: false,
        createdAt: DateTime.now(),
        moderationStatus: modStatus,
        comments: [],
      );
      _posts.insert(0, newPost);
      if (modResult.isFlagged) {
        final report = CommunityReport(
          id: '${newPost.id}_auto',
          postId: newPost.id,
          source: 'auto',
          reportedBy: 'system',
          category: modResult.category ?? 'lainnya',
          reason: modResult.reason ?? 'Moderasi otomatis',
          severity: modResult.severity ?? 'review',
        );
        _pendingReports.add(report);
        newPost.addReport(modResult.reason ?? 'Moderasi otomatis');
        await notifyCommunityEvent(
          _currentUser.id,
          isBlocked ? 'post_held' : 'post_under_review',
          newPost.id,
          isBlocked
              ? 'Postingan ditahan menunggu tinjauan admin'
              : 'Postingan sedang ditinjau admin',
          reason: modResult.reason,
        );
      }
      notifyListeners();
      return modResult;
    }

    String? uploadedImageUrl;
    String? docId;
    String? uploadUid;
    try {
      _currentUser = await CommunityFirestoreService.getCurrentAppUser();
      docId = CommunityFirestoreService.newPostId();
      uploadUid = CommunityFirestoreService.currentUserId.isNotEmpty
          ? CommunityFirestoreService.currentUserId
          : _currentUser.id;

      if (imageBytes != null) {
        uploadedImageUrl = await CommunityFirestoreService.uploadPostImage(
          uid: uploadUid,
          postId: docId,
          bytes: imageBytes,
        );
      }

      await CommunityFirestoreService.createPost(
        author: _currentUser,
        text: cleanText,
        moderationStatus: modStatus,
        postId: docId,
        imageUrl: uploadedImageUrl,
      );

      // Buat laporan otomatis jika terdeteksi oleh aturan moderasi
      if (modResult.isFlagged) {
        try {
          await CommunityFirestoreService.createReport(
            postId: docId,
            source: 'auto',
            reportedBy: 'system',
            category: modResult.category ?? 'lainnya',
            reason: modResult.reason ?? 'Moderasi otomatis',
            severity: modResult.severity ?? 'review',
          );
        } catch (e) {
          debugPrint('[PostProvider] auto report creation error: $e');
        }

        await notifyCommunityEvent(
          _currentUser.id,
          isBlocked ? 'post_held' : 'post_under_review',
          docId,
          isBlocked
              ? 'Postingan ditahan menunggu tinjauan admin'
              : 'Postingan sedang ditinjau admin',
          reason: modResult.reason,
        );
      }

      // Buat post lokal di posisi paling atas jika belum masuk dari stream
      if (!_posts.any((p) => p.id == docId)) {
        final newPost = Post(
          id: docId,
          author: _currentUser,
          text: cleanText,
          imageUrl: uploadedImageUrl,
          likeCount: 0,
          isLiked: false,
          createdAt: DateTime.now(),
          moderationStatus: modStatus,
          comments: [],
        );
        if (modResult.isFlagged) {
          newPost.addReport(modResult.reason ?? 'Moderasi otomatis');
        }
        _posts.insert(0, newPost);
        notifyListeners();
      }

      return modResult;
    } catch (e, stack) {
      if (uploadedImageUrl != null && docId != null) {
        await CommunityFirestoreService.deletePostImageBestEffort(
          imageUrl: uploadedImageUrl,
          authorId: uploadUid,
          postId: docId,
        );
      }
      debugPrint('[PostProvider] addPost failed: $e\n$stack');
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
    final authorId = postBackup?.author.id ?? '';

    _posts.removeWhere((p) =>
        p.id == id ||
        p.id == 'post_$id' ||
        (id.startsWith('post_') && p.id == id.substring(5)));
    _pendingReports.removeWhere((r) => r.postId == id);
    notifyListeners();

    // Trigger notifikasi komunitas
    await notifyCommunityEvent(
      authorId,
      'post_removed',
      id,
      'Postingan dihapus oleh admin',
    );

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
  /// Khusus post "held", ini berarti admin menyetujui penayangan post (moderationStatus = "visible")
  Future<void> abaikanLaporan(String id) async {
    final post = getPostById(id);
    final wasHeld = post?.isHeld ?? false;
    final authorId = post?.author.id ?? '';

    if (post != null) {
      if (wasHeld) {
        final idx = _posts.indexOf(post);
        if (idx != -1) {
          _posts[idx] = post.copyWith(moderationStatus: 'visible');
        }
      }
      post.dismissAllReports();
      _pendingReports.removeWhere((r) => r.postId == id);
      notifyListeners();
    }

    if (wasHeld) {
      await notifyCommunityEvent(
        authorId,
        'post_approved',
        id,
        'Postingan disetujui dan kini tayang di komunitas',
      );
    } else {
      await notifyCommunityEvent(
        authorId,
        'report_ignored',
        id,
        'Laporan pada postingan diabaikan',
      );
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

  /// Melaporkan postingan dengan menambahkan alasan laporan baru (legacy compatibility)
  Future<void> laporkanPostingan(String id, String alasan) async {
    final post = getPostById(id);
    if (post != null) {
      post.addReport(alasan);
      _pendingReports.add(CommunityReport(
        id: '${id}_${_currentUser.id}',
        postId: id,
        source: 'user',
        reportedBy: _currentUser.id,
        category: 'lainnya',
        reason: alasan,
        severity: 'review',
      ));
      notifyListeners();
    }
    try {
      await CommunityFirestoreService.reportPost(id, alasan);
    } catch (_) {}
  }

  /// Melaporkan postingan oleh pengguna (Tahap 2 alur moderasi)
  /// Mencegah pelaporan berulang per user per post
  Future<void> reportPostAsUser({
    required String postId,
    required String category,
    required String reason,
  }) async {
    bool hasFirebase = false;
    try {
      hasFirebase = Firebase.apps.isNotEmpty;
    } catch (_) {}

    String uid = _currentUser.id;
    if (hasFirebase) {
      var authUid = CommunityFirestoreService.currentUserId;
      if (authUid.isEmpty) {
        _currentUser = await CommunityFirestoreService.getCurrentAppUser();
        authUid = CommunityFirestoreService.currentUserId;
      }
      if (authUid.isEmpty) {
        throw Exception('Silakan login terlebih dahulu untuk melaporkan postingan.');
      }
      uid = authUid;
    }

    final post = getPostById(postId);
    PostReport? addedPostReport;
    CommunityReport? addedPendingReport;
    if (post != null) {
      addedPostReport = PostReport(reason: reason);
      post.reports.add(addedPostReport);
      addedPendingReport = CommunityReport(
        id: '${postId}_$uid',
        postId: postId,
        source: 'user',
        reportedBy: uid,
        category: category,
        reason: reason,
        severity: 'review',
      );
      _pendingReports.add(addedPendingReport);
      notifyListeners();
    }

    await notifyCommunityEvent(
      post?.author.id ?? '',
      'post_reported_by_user',
      postId,
      'Postingan dilaporkan oleh pengguna',
    );

    if (hasFirebase) {
      try {
        await CommunityFirestoreService.createReport(
          postId: postId,
          source: 'user',
          reportedBy: uid,
          category: category,
          reason: reason,
          severity: 'review',
        );
      } catch (e) {
        if (post != null && addedPostReport != null) {
          post.reports.remove(addedPostReport);
        }
        if (addedPendingReport != null) {
          _pendingReports.remove(addedPendingReport);
        }
        notifyListeners();
        rethrow;
      }
    }
  }
}
