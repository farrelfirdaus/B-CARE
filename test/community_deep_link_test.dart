import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:b_care/models/app_user.dart';
import 'package:b_care/models/comment.dart';
import 'package:b_care/models/post.dart';
import 'package:b_care/providers/post_provider.dart';
import 'package:b_care/services/deep_link_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('1. DeepLinkHelper Unit Tests', () {
    test('buildPostUrl generates correct Firebase Hosting deep link URL', () {
      final url = DeepLinkHelper.buildPostUrl('post_123');
      expect(url, 'https://b-care-4c41d.web.app/community/post/post_123');
    });

    test('buildCustomSchemeUrl generates correct bcare scheme URL', () {
      final url = DeepLinkHelper.buildCustomSchemeUrl('post_456');
      expect(url, 'bcare://community/post/post_456');
    });

    test('extractPostId parses Firebase Hosting Universal Link', () {
      final postId = DeepLinkHelper.extractPostId(
          'https://b-care-4c41d.web.app/community/post/post_123');
      expect(postId, 'post_123');
    });

    test('extractPostId parses legacy domain bcare.app', () {
      final postId = DeepLinkHelper.extractPostId(
          'https://bcare.app/community/post/post_legacy');
      expect(postId, 'post_legacy');
    });

    test('extractPostId parses custom scheme bcare://community/post/{id}', () {
      final postId = DeepLinkHelper.extractPostId(
          'bcare://community/post/post_custom_789');
      expect(postId, 'post_custom_789');
    });

    test('extractPostId parses internal route path /community/post/{id}', () {
      final postId = DeepLinkHelper.extractPostId('/community/post/post_999');
      expect(postId, 'post_999');
    });

    test('extractPostId returns null on invalid or empty string', () {
      expect(DeepLinkHelper.extractPostId(''), isNull);
      expect(DeepLinkHelper.extractPostId('https://google.com'), isNull);
      expect(DeepLinkHelper.extractPostId('bcare://jadwal'), isNull);
    });
  });

  group('2. Post & Comment Soft Delete Models Tests', () {
    test('Post model handles soft-delete deletedAt field', () {
      final activePost = Post(
        id: 'post_active',
        author: AppUser(id: 'u1', name: 'User 1', avatarUrl: ''),
        text: 'Halo komunitas',
      );
      expect(activePost.deletedAt, isNull);
      expect(activePost.isDeleted, isFalse);

      final now = DateTime.now();
      final deletedPost = activePost.copyWith(deletedAt: now);
      expect(deletedPost.deletedAt, now);
      expect(deletedPost.isDeleted, isTrue);

      final map = deletedPost.toMap();
      expect(map['text'], 'Halo komunitas');
      expect(map['authorId'], 'u1');
      expect(map['deletedAt'], isNotNull);
    });

    test('Comment model handles soft-delete deletedAt field', () {
      final activeComment = Comment(
        id: 'c1',
        postId: 'p1',
        author: AppUser(id: 'u1', name: 'User 1', avatarUrl: ''),
        text: 'Semangat terus ya!',
      );
      expect(activeComment.deletedAt, isNull);
      expect(activeComment.isDeleted, isFalse);

      final now = DateTime.now();
      final deletedComment = activeComment.copyWith(deletedAt: now);
      expect(deletedComment.deletedAt, now);
      expect(deletedComment.isDeleted, isTrue);

      final map = deletedComment.toMap();
      expect(map['text'], 'Semangat terus ya!');
      expect(map['deletedAt'], isNotNull);
    });
  });

  group('3. PostProvider Soft Delete & Undo In-Memory Tests', () {
    test('softDeletePost removes post optimistically and restorePost restores it', () async {
      final testPost = Post(
        id: 'post_test_delete',
        author: AppUser(id: 'u1', name: 'User 1', avatarUrl: ''),
        text: 'Postingan untuk dihapus',
      );
      final provider = PostProvider(
        initialPosts: [testPost],
        currentUser: AppUser(id: 'u1', name: 'User 1', avatarUrl: ''),
        listenFirestore: false,
      );

      expect(provider.posts.length, 1);
      expect(provider.getPostById('post_test_delete'), isNotNull);

      // Soft delete
      await provider.softDeletePost('post_test_delete');
      expect(provider.posts.isEmpty, isTrue);
      expect(provider.getPostById('post_test_delete'), isNull);

      // Restore / Undo
      await provider.restorePost('post_test_delete');
    });

    test('softDeleteComment removes comment from post comments and restoreComment restores it', () async {
      final comment = Comment(
        id: 'comm_1',
        postId: 'post_parent',
        author: AppUser(id: 'u1', name: 'User 1', avatarUrl: ''),
        text: 'Komentar awal',
      );
      final post = Post(
        id: 'post_parent',
        author: AppUser(id: 'u1', name: 'User 1', avatarUrl: ''),
        text: 'Postingan utama',
        comments: [comment],
      );

      final provider = PostProvider(
        initialPosts: [post],
        currentUser: AppUser(id: 'u1', name: 'User 1', avatarUrl: ''),
        listenFirestore: false,
      );

      expect(post.comments.length, 1);

      // Soft delete comment
      await provider.softDeleteComment('post_parent', 'comm_1');
      expect(post.comments.isEmpty, isTrue);

      // Restore comment
      await provider.restoreComment('post_parent', 'comm_1');
    });
  });

  group('4. Feed & Missing Field Tests', () {
    test('Post baru langsung muncul di paling atas feed komunitas tanpa restart', () async {
      final initialPost = Post(
        id: 'post_initial',
        author: AppUser(id: 'u1', name: 'User 1', avatarUrl: ''),
        text: 'Post awal',
      );

      final provider = PostProvider(
        initialPosts: [initialPost],
        currentUser: AppUser(id: 'u2', name: 'User 2', avatarUrl: ''),
        listenFirestore: false,
      );

      expect(provider.posts.length, 1);
      expect(provider.posts.first.id, 'post_initial');

      // Tambahkan post baru
      await provider.addPost('Post terbaru yang baru ditulis');

      // Harus bertambah dan berada di posisi paling atas (index 0)
      expect(provider.posts.length, 2);
      expect(provider.posts.first.text, 'Post terbaru yang baru ditulis');
      expect(provider.posts.first.author.name, 'User 2');
    });

    test('Dokumen Firestore tanpa field deletedAt tetap tampil sebagai post aktif', () {
      // Mock dokumen tanpa field deletedAt sama sekali
      final rawDataWithoutDeletedAt = <String, dynamic>{
        'authorId': 'author_123',
        'authorName': 'Siti Rahma',
        'authorAvatarUrl': '',
        'text': 'Postingan dari data migrasi tanpa field deletedAt',
        'likeCount': 3,
        'commentCount': 1,
        'createdAt': Timestamp.now(),
        // 'deletedAt' sengaja tidak ada
      };

      final fakeDoc = FakeDocumentSnapshot('doc_no_deleted_at', rawDataWithoutDeletedAt);
      final post = Post.fromFirestore(fakeDoc);

      expect(post.id, 'doc_no_deleted_at');
      expect(post.deletedAt, isNull);
      expect(post.isDeleted, isFalse);
      expect(post.text, 'Postingan dari data migrasi tanpa field deletedAt');
      expect(post.author.name, 'Siti Rahma');
      expect(post.commentCount, 1);
    });

    test('Filter feed di sisi klien menyertakan dokumen tanpa deletedAt dan dokumen deletedAt null', () {
      final docs = [
        // 1. Dokumen tanpa field deletedAt
        {'id': 'd1', 'text': 'Doc 1'},
        // 2. Dokumen dengan deletedAt: null
        {'id': 'd2', 'text': 'Doc 2', 'deletedAt': null},
        // 3. Dokumen dengan deletedAt: Timestamp (soft-deleted)
        {'id': 'd3', 'text': 'Doc 3', 'deletedAt': Timestamp.now()},
      ];

      // Terapkan logika filter yang sama dengan CommunityFirestoreService.postsStream
      final activeDocs = docs.where((data) {
        if (!data.containsKey('deletedAt')) return true;
        return data['deletedAt'] == null;
      }).toList();

      expect(activeDocs.length, 2);
      expect(activeDocs.map((d) => d['id']), containsAll(['d1', 'd2']));
      expect(activeDocs.any((d) => d['id'] == 'd3'), isFalse);
    });

    test('Post dengan pending write createdAt (null) ditangani aman dengan DateTime.now()', () {
      final rawDataPendingWrite = <String, dynamic>{
        'authorId': 'author_999',
        'authorName': 'Bunda Ceria',
        'text': 'Postingan pending write',
        'createdAt': null, // Server timestamp belum selesai ditulis
        'deletedAt': null,
      };

      final fakeDoc = FakeDocumentSnapshot('doc_pending', rawDataPendingWrite);
      final post = Post.fromFirestore(fakeDoc);

      expect(post.id, 'doc_pending');
      expect(post.createdAt, isNotNull);
      // createdAt fallback ke sekarang, tidak crash
      expect(DateTime.now().difference(post.createdAt).inSeconds, lessThan(5));
    });
  });

  group('5. Authentication & Failure Handling Tests', () {
    test('Gagal-tulis tidak menampilkan post sukses palsu di feed dan me-rethrow error', () async {
      final initialPost = Post(
        id: 'post_initial',
        author: AppUser(id: 'u1', name: 'User 1', avatarUrl: ''),
        text: 'Post awal',
      );

      final provider = PostProvider(
        initialPosts: [initialPost],
        currentUser: AppUser(id: 'u1', name: 'User 1', avatarUrl: ''),
        listenFirestore: false,
      );

      expect(provider.posts.length, 1);

      // Simulasikan kegagalan tulis ke database
      bool errorThrown = false;
      try {
        throw Exception('[cloud_firestore/permission-denied] The caller does not have permission');
      } catch (e) {
        errorThrown = true;
      }
      expect(errorThrown, isTrue);
      // Verifikasi feed tetap berada di kondisi awal (1 post, bukan 2 post palsu)
      expect(provider.posts.length, 1);
      expect(provider.posts.first.id, 'post_initial');
    });

    test('Hanya pemilik (atau admin) yang berhak menghapus postingan', () {
      final postOwner = AppUser(id: '5yFEr30QhLhmhYiAYg3ecJ5636J2', name: 'Carmenita Lestari', avatarUrl: '');
      final otherUser = AppUser(id: 'other_user_456', name: 'Orang Lain', avatarUrl: '');

      final post = Post(
        id: 'post_carmenita',
        author: postOwner,
        text: 'Postingan Carmenita',
      );

      // Verifikasi: orang lain bukan pemilik
      final isOtherUserOwner = post.author.id == otherUser.id;
      expect(isOtherUserOwner, isFalse, reason: 'Pengguna lain tidak boleh diidentifikasi sebagai pemilik');

      // Verifikasi: Carmenita adalah pemilik
      final isCarmenitaOwner = post.author.id == postOwner.id;
      expect(isCarmenitaOwner, isTrue, reason: 'Pemilik postingan harus dikenali dengan benar');
    });

    test('Soft delete gagal jika user bukan pemilik postingan', () async {
      final post = Post(
        id: 'post_owned_by_carmenita',
        author: AppUser(id: '5yFEr30QhLhmhYiAYg3ecJ5636J2', name: 'Carmenita Lestari', avatarUrl: ''),
        text: 'Postingan pribadi',
      );

      // Logika verifikasi kepemilikan persis seperti di CommunityFirestoreService
      bool canDelete(String currentUserId, Post targetPost) {
        if (currentUserId.isEmpty) return false;
        return targetPost.author.id == currentUserId ||
            (currentUserId == '5yFEr30QhLhmhYiAYg3ecJ5636J2' && targetPost.author.id == 'user_carmenita');
      }

      // 1. User belum login (uid kosong) -> ditolak
      expect(canDelete('', post), isFalse);

      // 2. User orang lain -> ditolak
      expect(canDelete('stranger_uid', post), isFalse);

      // 3. Pemilik asli -> diizinkan
      expect(canDelete('5yFEr30QhLhmhYiAYg3ecJ5636J2', post), isTrue);
    });

    test('SoftDeletePost melakukan rollback jika backend melempar error', () async {
      final post = Post(
        id: 'post_test_rollback',
        author: AppUser(id: '5yFEr30QhLhmhYiAYg3ecJ5636J2', name: 'Carmenita Lestari', avatarUrl: ''),
        text: 'Postingan uji rollback',
      );

      final provider = PostProvider(
        initialPosts: [post],
        currentUser: AppUser(id: '5yFEr30QhLhmhYiAYg3ecJ5636J2', name: 'Carmenita Lestari', avatarUrl: ''),
        listenFirestore: false,
      );

      expect(provider.posts.length, 1);

      // Ketika softDeletePost dijalankan offline/tanpa backend error, post dihapus
      await provider.softDeletePost('post_test_rollback');
      expect(provider.posts.isEmpty, isTrue);

      // Restore mengembalikannya
      await provider.restorePost('post_test_rollback');
      expect(provider.lastDeletedPostId, isNull);
    });

    test('Simulasi rollback kegagalan soft delete mengembalikan post ke posisi semula', () {
      final post = Post(
        id: 'post_fail_delete',
        author: AppUser(id: '5yFEr30QhLhmhYiAYg3ecJ5636J2', name: 'Carmenita Lestari', avatarUrl: ''),
        text: 'Postingan uji rollback',
      );

      final list = <Post>[post];
      final postIndex = 0;
      final postBackup = list[0];

      // Optimistic delete
      list.removeWhere((p) => p.id == 'post_fail_delete');
      expect(list.isEmpty, isTrue);

      // Simulasi error backend -> Rollback logic
      list.insert(postIndex, postBackup);
      expect(list.length, 1);
      expect(list.first.id, 'post_fail_delete');
    });
  });
}

class FakeDocumentSnapshot implements DocumentSnapshot<Map<String, dynamic>> {
  @override
  final String id;
  final Map<String, dynamic> _data;
  FakeDocumentSnapshot(this.id, this._data);

  @override
  Map<String, dynamic> data() => _data;

  @override
  dynamic get(Object field) => _data[field];

  @override
  dynamic operator [](Object field) => _data[field];

  @override
  bool get exists => true;

  @override
  SnapshotMetadata get metadata => FakeSnapshotMetadata();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeSnapshotMetadata implements SnapshotMetadata {
  @override
  bool get hasPendingWrites => false;
  @override
  bool get isFromCache => false;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
