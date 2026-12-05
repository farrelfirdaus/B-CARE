import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import '../admin/role_service.dart';
import '../models/app_user.dart';
import '../models/comment.dart';
import '../models/community_report.dart';
import '../models/post.dart';
import 'auth_service.dart';
import 'preference_service.dart';

/// Service layer untuk semua operasi Cloud Firestore pada B-Care Community.
/// Menyediakan CRUD Firestore, real-time streams, per-user likes, dan soft delete.
class CommunityFirestoreService {
  static FirebaseFirestore get _db => FirebaseFirestore.instance;
  static FirebaseAuth get _auth => FirebaseAuth.instance;

  // ─── Koleksi ──────────────────────────────────────────────────────────────
  static const _posts = 'community_posts';
  static const _comments = 'community_comments';
  static const _postLikes = 'post_likes';
  static const _commentLikes = 'comment_likes';
  static const _reports = 'community_reports';

  // ─── Getter user saat ini ─────────────────────────────────────────────────
  static User? get currentFirebaseUser {
    try {
      if (Firebase.apps.isEmpty) return null;
      return _auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  static String get currentUserId {
    try {
      if (Firebase.apps.isEmpty) return '';
      return _auth.currentUser?.uid ?? '';
    } catch (_) {
      return '';
    }
  }

  /// Membuat AppUser dari data profil akun yang sedang login (mengikuti akun aktif)
  static Future<AppUser> getCurrentAppUser() async {
    // Pastikan Firebase Auth sudah terhubung jika Firebase tersedia
    if (Firebase.apps.isNotEmpty && _auth.currentUser == null) {
      await RoleService.instance.ensureAuthenticatedUser();
    }

    final prefUser = PreferenceService.instance.currentUser;
    final fbUser = currentFirebaseUser;
    final uid = fbUser?.uid ?? 'guest';

    // Nama: prioritas dari UserModel / Firebase Auth / AuthService
    String name = prefUser.fullName.trim();
    if (name.isEmpty ||
        name.toLowerCase() == 'carmenita lestari' ||
        name.toLowerCase() == 'user') {
      final fbDisplayName = fbUser?.displayName?.trim() ?? '';
      if (fbDisplayName.isNotEmpty &&
          fbDisplayName.toLowerCase() != 'carmenita') {
        name = fbDisplayName;
      } else {
        name = AuthService.activeUserName;
      }
    }

    // AvatarUrl: sinkron dengan PreferenceService.currentUser.photoUrl
    final rawPhoto = prefUser.photoUrl?.trim() ??
        (fbUser?.photoURL?.trim() ?? '');
    final avatarUrl =
        (rawPhoto.isNotEmpty && !rawPhoto.contains('carmenita_lestari'))
            ? rawPhoto
            : '';

    return AppUser(
      id: uid,
      name: name,
      avatarUrl: avatarUrl,
    );
  }

  /// Memperbarui avatar pengguna pada seluruh postingan miliknya di komunitas
  static Future<void> updateUserAvatarInCommunity(
      String uid, String avatarUrl) async {
    try {
      final postsQuery = await _db
          .collection(_posts)
          .where('authorId', isEqualTo: uid)
          .get();
      if (postsQuery.docs.isEmpty) return;

      final batch = _db.batch();
      for (final doc in postsQuery.docs) {
        batch.update(doc.reference, {'authorAvatarUrl': avatarUrl});
      }
      await batch.commit();
    } catch (e) {
      debugPrint('[Community] Gagal update avatar postingan pengguna: $e');
    }
  }

  // ─── POSTS ────────────────────────────────────────────────────────────────

  static const int maxPostImageBytes = 5 * 1024 * 1024;

  /// Menghasilkan ID dokumen baru untuk koleksi `community_posts`
  static String newPostId() => _db.collection(_posts).doc().id;

  /// Mengunggah foto lampiran postingan ke `community_posts/{uid}/{postId}.jpg`
  static Future<String> uploadPostImage({
    required String uid,
    required String postId,
    required Uint8List bytes,
  }) async {
    if (uid.isEmpty || uid == 'guest') {
      throw Exception('Silakan login terlebih dahulu untuk mengunggah foto.');
    }
    if (bytes.length > maxPostImageBytes) {
      throw Exception('Ukuran foto melebihi batas 5 MB.');
    }
    final ref = FirebaseStorage.instance
        .ref()
        .child('community_posts/$uid/$postId.jpg');
    final snapshot = await ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return snapshot.ref.getDownloadURL();
  }

  /// Menghapus file foto postingan di Firebase Storage secara best-effort.
  /// Tidak melempar error jika file sudah tidak ada atau akses ditolak.
  static Future<void> deletePostImageBestEffort({
    String? imageUrl,
    String? authorId,
    String? postId,
  }) async {
    try {
      if (Firebase.apps.isEmpty) return;
      if (imageUrl != null && imageUrl.trim().isNotEmpty) {
        await FirebaseStorage.instance.refFromURL(imageUrl.trim()).delete();
        return;
      }
      if (authorId != null &&
          authorId.isNotEmpty &&
          postId != null &&
          postId.isNotEmpty) {
        await FirebaseStorage.instance
            .ref()
            .child('community_posts/$authorId/$postId.jpg')
            .delete();
      }
    } catch (e) {
      debugPrint('[CommunityFirestoreService] deletePostImageBestEffort ignored: $e');
    }
  }

  /// Stream daftar post aktif, urut terbaru dulu (tanpa deleted)
  /// Mengambil semua dokumen dan memfilter deletedAt di sisi klien agar dokumen tanpa field
  /// deletedAt tetap terambil serta dokumen dengan pending serverTimestamp langsung tampil di atas.
  static Stream<List<Post>> postsStream() {
    return _db
        .collection(_posts)
        .snapshots(includeMetadataChanges: true)
        .asyncMap((snapshot) async {
      final uid = currentUserId;
      // Filter dokumen aktif: tanpa field deletedAt atau deletedAt == null
      final activeDocs = snapshot.docs.where((doc) {
        final data = doc.data();
        if (!data.containsKey('deletedAt')) return true;
        return data['deletedAt'] == null;
      }).toList();

      final futures = activeDocs.map((doc) async {
        final post = Post.fromFirestore(doc);
        if (uid.isNotEmpty) {
          try {
            final likeDoc =
                await _db.collection(_postLikes).doc('${doc.id}_$uid').get();
            post.isLiked = likeDoc.exists;
          } catch (e) {
            debugPrint('[CommunityFirestoreService] like error: $e');
          }
        }
        return post;
      });

      final posts = await Future.wait(futures);
      // Urutkan postingan terbaru di atas secara aman di sisi klien
      posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return posts;
    });
  }

  /// Ambil satu post berdasarkan ID (termasuk yang dihapus untuk audit)
  static Future<Post?> getPostById(String postId) async {
    try {
      if (Firebase.apps.isEmpty) return null;
      final doc = await _db.collection(_posts).doc(postId).get();
      if (!doc.exists) return null;
      final post = Post.fromFirestore(doc);
      final uid = currentUserId;
      if (uid.isNotEmpty) {
        try {
          final likeDoc =
              await _db.collection(_postLikes).doc('${postId}_$uid').get();
          post.isLiked = likeDoc.exists;
        } catch (_) {}
      }
      return post;
    } catch (_) {
      return null;
    }
  }

  /// Membuat postingan baru
  static Future<String> createPost({
    required AppUser author,
    required String text,
    String moderationStatus = 'visible',
    String? postId,
    String? imageUrl,
  }) async {
    final docRef = (postId != null && postId.isNotEmpty)
        ? _db.collection(_posts).doc(postId)
        : _db.collection(_posts).doc();
    await docRef.set({
      'authorId': author.id,
      'authorName': author.name,
      'authorAvatarUrl': author.avatarUrl,
      'text': text.trim(),
      if (imageUrl != null && imageUrl.isNotEmpty) 'imageUrl': imageUrl,
      'likeCount': 0,
      'commentCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'deletedAt': null,
      'moderationStatus': moderationStatus,
      'reports': [],
    });
    return docRef.id;
  }

  /// Soft delete post (oleh pemilik atau admin)
  static Future<void> softDeletePost(String postId) async {
    var uid = currentUserId;
    if (uid.isEmpty && Firebase.apps.isNotEmpty) {
      final user = await RoleService.instance.ensureAuthenticatedUser();
      uid = user?.uid ?? '';
    }
    if (uid.isEmpty) throw Exception('Tidak terautentikasi');

    final doc = await _db.collection(_posts).doc(postId).get();
    if (!doc.exists) throw Exception('Post tidak ditemukan');

    final data = doc.data()!;
    final authorId = data['authorId'];
    final isAdmin = await RoleService.instance.isAdmin();
    final isAllowed = isAdmin || authorId == uid;
    if (!isAllowed) {
      throw Exception('Tidak diizinkan: bukan milik Anda dan bukan admin');
    }

    await _db.collection(_posts).doc(postId).update({
      'deletedAt': Timestamp.fromDate(DateTime.now()),
    });

    // Hapus file foto di Storage secara best-effort jika postingan memiliki imageUrl
    final imageUrl = data['imageUrl'] as String?;
    if (imageUrl != null && imageUrl.trim().isNotEmpty) {
      await deletePostImageBestEffort(
        imageUrl: imageUrl,
        authorId: authorId is String ? authorId : null,
        postId: postId,
      );
    }

    // Cascade soft-delete seluruh komentar aktif pada postingan ini
    try {
      final commentsQuery = await _db
          .collection(_comments)
          .where('postId', isEqualTo: postId)
          .where('deletedAt', isNull: true)
          .get();
      if (commentsQuery.docs.isNotEmpty) {
        final commentBatch = _db.batch();
        final now = Timestamp.fromDate(DateTime.now());
        for (final cDoc in commentsQuery.docs) {
          commentBatch.update(cDoc.reference, {'deletedAt': now});
        }
        await commentBatch.commit();
      }
    } catch (e) {
      debugPrint('[CommunityFirestoreService] cascade soft-delete comments error: $e');
    }

    // Tandai seluruh laporan aktif pada postingan ini menjadi 'removed'
    try {
      await resolveReportsForPost(postId, status: 'removed');
    } catch (e) {
      debugPrint('[CommunityFirestoreService] resolveReportsForPost error: $e');
    }
  }

  /// Batalkan soft delete post (restore)
  static Future<void> restorePost(String postId) async {
    var uid = currentUserId;
    if (uid.isEmpty && Firebase.apps.isNotEmpty) {
      final user = await RoleService.instance.ensureAuthenticatedUser();
      uid = user?.uid ?? '';
    }
    if (uid.isEmpty) throw Exception('Tidak terautentikasi');

    final doc = await _db.collection(_posts).doc(postId).get();
    if (!doc.exists) throw Exception('Post tidak ditemukan');

    final data = doc.data()!;
    final authorId = data['authorId'];
    final isAllowed = authorId == uid;
    if (!isAllowed) {
      throw Exception('Tidak diizinkan: bukan milik Anda');
    }

    await _db.collection(_posts).doc(postId).update({'deletedAt': null});
  }

  /// Toggle like/unlike pada post (per user, tidak bisa like dua kali)
  static Future<void> toggleLikePost(String postId) async {
    final uid = currentUserId;
    if (uid.isEmpty) return;

    final likeDocId = '${postId}_$uid';
    final likeRef = _db.collection(_postLikes).doc(likeDocId);
    final postRef = _db.collection(_posts).doc(postId);

    await _db.runTransaction((tx) async {
      final likeDoc = await tx.get(likeRef);
      if (likeDoc.exists) {
        // Unlike
        tx.delete(likeRef);
        tx.update(postRef, {'likeCount': FieldValue.increment(-1)});
      } else {
        // Like
        tx.set(likeRef, {
          'postId': postId,
          'userId': uid,
          'createdAt': Timestamp.fromDate(DateTime.now()),
        });
        tx.update(postRef, {'likeCount': FieldValue.increment(1)});
      }
    });
  }

  /// Laporkan postingan (legacy post document embed)
  static Future<void> reportPost(String postId, String reason) async {
    final uid = currentUserId;
    await _db.collection(_posts).doc(postId).update({
      'reports': FieldValue.arrayUnion([
        {
          'reason': reason,
          'createdAt': Timestamp.fromDate(DateTime.now()),
          'isDismissed': false,
          'reportedBy': uid,
        }
      ]),
    });
  }

  /// Membuat laporan moderasi di koleksi `community_reports`
  /// Mencegah user melapor lebih dari 1 kali per post via docId: ${postId}_${reportedBy}
  static Future<void> createReport({
    required String postId,
    required String source, // "auto" atau "user"
    required String reportedBy, // uid atau "system"
    required String category,
    required String reason,
    required String severity, // "blocked" atau "review"
  }) async {
    final docId = source == 'user'
        ? '${postId}_$reportedBy'
        : '${postId}_auto';
    final ref = _db.collection(_reports).doc(docId);
    if (source == 'user') {
      final existing = await ref.get();
      if (existing.exists) {
        throw Exception('Anda sudah pernah melaporkan postingan ini.');
      }
    }

    await ref.set({
      'postId': postId,
      'source': source,
      'reportedBy': reportedBy,
      'category': category,
      'reason': reason,
      'severity': severity,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'resolvedAt': null,
      'resolvedBy': null,
    });
  }

  /// Stream laporan berstatus "pending" dari `community_reports`
  static Stream<List<CommunityReport>> pendingReportsStream() {
    return _db
        .collection(_reports)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => CommunityReport.fromFirestore(doc))
            .toList());
  }

  /// Menyelesaikan laporan pada post tertentu (status 'ignored' atau 'removed')
  static Future<void> resolveReportsForPost(
    String postId, {
    required String status,
  }) async {
    final uid = currentUserId;
    final query = await _db
        .collection(_reports)
        .where('postId', isEqualTo: postId)
        .where('status', isEqualTo: 'pending')
        .get();

    if (query.docs.isEmpty) return;

    final batch = _db.batch();
    for (final doc in query.docs) {
      batch.update(doc.reference, {
        'status': status,
        'resolvedAt': FieldValue.serverTimestamp(),
        'resolvedBy': uid.isNotEmpty ? uid : 'admin',
      });
    }
    await batch.commit();
  }

  /// Mengubah status post "held" menjadi "visible" (disetujui admin)
  static Future<void> approveHeldPost(String postId) async {
    await _db.collection(_posts).doc(postId).update({
      'moderationStatus': 'visible',
    });
  }

  /// Tandai semua laporan pada post sebagai diabaikan (isDismissed = true)
  /// Khusus post "held", tindakan ini sekaligus menyetujui penayangan post (moderationStatus = "visible")
  static Future<void> dismissReports(String postId) async {
    final doc = await _db.collection(_posts).doc(postId).get();
    if (doc.exists) {
      final data = doc.data()!;
      final updates = <String, dynamic>{};
      if (data['moderationStatus'] == 'held') {
        updates['moderationStatus'] = 'visible';
      }
      final reports = (data['reports'] as List<dynamic>?) ?? [];
      final updated = reports.map((r) {
        if (r is Map<String, dynamic>) {
          final m = Map<String, dynamic>.from(r);
          m['isDismissed'] = true;
          return m;
        }
        return r;
      }).toList();
      updates['reports'] = updated;
      await _db.collection(_posts).doc(postId).update(updates);
    }

    // Update status di community_reports menjadi 'ignored'
    try {
      await resolveReportsForPost(postId, status: 'ignored');
    } catch (e) {
      debugPrint('[CommunityFirestoreService] dismiss community_reports error: $e');
    }
  }

  // ─── COMMENTS ─────────────────────────────────────────────────────────────

  /// Stream komentar aktif untuk satu post, urut terlama dulu
  static Stream<List<Comment>> commentsStream(String postId) {
    return _db
        .collection(_comments)
        .where('postId', isEqualTo: postId)
        .where('deletedAt', isNull: true)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .asyncMap((snapshot) async {
      final uid = currentUserId;
      final futures = snapshot.docs.map((doc) async {
        final comment = Comment.fromFirestore(doc);
        if (uid.isNotEmpty) {
          final likeDoc = await _db
              .collection(_commentLikes)
              .doc('${doc.id}_$uid')
              .get();
          comment.isLiked = likeDoc.exists;
        }
        return comment;
      });
      return Future.wait(futures);
    });
  }

  /// Menambahkan komentar atau reply baru
  static Future<String> addComment({
    required String postId,
    required AppUser author,
    required String text,
    String? parentCommentId,
  }) async {
    final docRef = _db.collection(_comments).doc();
    final now = DateTime.now();

    final batch = _db.batch();
    batch.set(docRef, {
      'postId': postId,
      'authorId': author.id,
      'authorName': author.name,
      'authorAvatarUrl': author.avatarUrl,
      'text': text.trim(),
      'likeCount': 0,
      'parentCommentId': parentCommentId,
      'createdAt': Timestamp.fromDate(now),
      'deletedAt': null,
    });
    // Increment commentCount pada post
    batch.update(_db.collection(_posts).doc(postId), {
      'commentCount': FieldValue.increment(1),
    });
    await batch.commit();

    return docRef.id;
  }

  /// Soft delete komentar (oleh pemilik atau admin)
  static Future<void> softDeleteComment(String commentId) async {
    final uid = currentUserId;
    if (uid.isEmpty) throw Exception('Tidak terautentikasi');

    final doc = await _db.collection(_comments).doc(commentId).get();
    if (!doc.exists) throw Exception('Komentar tidak ditemukan');

    final data = doc.data()!;
    final isAdmin = await RoleService.instance.isAdmin();
    if (data['authorId'] != uid && !isAdmin) {
      throw Exception('Tidak diizinkan: bukan milik Anda dan bukan admin');
    }

    final batch = _db.batch();
    batch.update(_db.collection(_comments).doc(commentId), {
      'deletedAt': Timestamp.fromDate(DateTime.now()),
    });
    // Decrement commentCount pada post
    final postId = data['postId'] as String? ?? '';
    if (postId.isNotEmpty) {
      batch.update(_db.collection(_posts).doc(postId), {
        'commentCount': FieldValue.increment(-1),
      });
    }
    await batch.commit();
  }

  /// Batalkan soft delete komentar (restore)
  static Future<void> restoreComment(String commentId) async {
    final uid = currentUserId;
    if (uid.isEmpty) throw Exception('Tidak terautentikasi');

    final doc = await _db.collection(_comments).doc(commentId).get();
    if (!doc.exists) throw Exception('Komentar tidak ditemukan');

    final data = doc.data()!;
    if (data['authorId'] != uid) {
      throw Exception('Tidak diizinkan: bukan milik Anda');
    }

    final batch = _db.batch();
    batch.update(_db.collection(_comments).doc(commentId), {
      'deletedAt': null,
    });
    // Increment commentCount kembali
    final postId = data['postId'] as String? ?? '';
    if (postId.isNotEmpty) {
      batch.update(_db.collection(_posts).doc(postId), {
        'commentCount': FieldValue.increment(1),
      });
    }
    await batch.commit();
  }

  /// Toggle like/unlike pada komentar (per user)
  static Future<void> toggleLikeComment(String commentId) async {
    final uid = currentUserId;
    if (uid.isEmpty) return;

    final likeDocId = '${commentId}_$uid';
    final likeRef = _db.collection(_commentLikes).doc(likeDocId);
    final commentRef = _db.collection(_comments).doc(commentId);

    await _db.runTransaction((tx) async {
      final likeDoc = await tx.get(likeRef);
      if (likeDoc.exists) {
        tx.delete(likeRef);
        tx.update(commentRef, {'likeCount': FieldValue.increment(-1)});
      } else {
        tx.set(likeRef, {
          'commentId': commentId,
          'userId': uid,
          'createdAt': Timestamp.fromDate(DateTime.now()),
        });
        tx.update(commentRef, {'likeCount': FieldValue.increment(1)});
      }
    });
  }

  // ─── SEED DATA ────────────────────────────────────────────────────────────

  /// Cek apakah Firestore sudah memiliki data komunitas
  static Future<bool> hasExistingData() async {
    final snap = await _db
        .collection(_posts)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  /// Seed mock data ke Firestore (jalankan sekali saat pertama install)
  static Future<void> seedMockData(List<Map<String, dynamic>> posts,
      List<Map<String, dynamic>> comments) async {
    final batch = _db.batch();

    for (final post in posts) {
      final ref = _db.collection(_posts).doc(post['id'] as String);
      batch.set(ref, post..remove('id'));
    }
    for (final comment in comments) {
      final ref = _db.collection(_comments).doc(comment['id'] as String);
      batch.set(ref, comment..remove('id'));
    }

    await batch.commit();
  }
}
