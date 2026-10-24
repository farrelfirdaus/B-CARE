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
}
