import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:b_care/models/app_user.dart';
import 'package:b_care/models/post.dart';
import 'package:b_care/providers/post_provider.dart';
import 'package:b_care/screens/create_post_screen.dart';
import 'package:b_care/screens/home_feed_screen.dart';
import 'package:b_care/screens/post_detail_screen.dart';
import 'package:b_care/theme/app_theme.dart';

Widget createTestCommunityApp({required PostProvider postProvider, Widget? home}) {
  return ChangeNotifierProvider<PostProvider>.value(
    value: postProvider,
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: home ?? const HomeFeedScreen(),
    ),
  );
}

void main() {
  group('PostProvider Unit Tests', () {
    late PostProvider provider;

    setUp(() {
      provider = PostProvider();
    });

    test('Loads initial mock posts and currentUser', () {
      expect(provider.posts.length, greaterThanOrEqualTo(5));
      expect(provider.currentUser.name, 'Carmenita Lestari');
    });

    test('addPost prepends new post to list', () {
      final initialCount = provider.posts.length;
      provider.addPost('Semangat berjuang teman-teman! 🎗️');

      expect(provider.posts.length, initialCount + 1);
      expect(provider.posts.first.text, 'Semangat berjuang teman-teman! 🎗️');
      expect(provider.posts.first.author.name, 'Carmenita Lestari');
    });

    test('toggleLikePost toggles like status and updates likeCount', () {
      final post = provider.posts.first;
      final initialLikes = post.likeCount;
      final initialLiked = post.isLiked;

      provider.toggleLikePost(post.id);
      expect(post.isLiked, !initialLiked);
      expect(post.likeCount, initialLiked ? initialLikes - 1 : initialLikes + 1);

      provider.toggleLikePost(post.id);
      expect(post.isLiked, initialLiked);
      expect(post.likeCount, initialLikes);
    });

    test('addComment adds comment to post', () {
      final post = provider.posts.first;
      final initialCommentsCount = post.commentCount;

      provider.addComment(post.id, 'Terima kasih banyak atas inspirasinya! ❤️');

      expect(post.commentCount, initialCommentsCount + 1);
      expect(post.comments.last.text, 'Terima kasih banyak atas inspirasinya! ❤️');
      expect(post.comments.last.author.name, 'Carmenita Lestari');
    });

    test('Nested comment replies track parentCommentId properly', () {
      final post = provider.posts.first;
      final rootComments = provider.getRootComments(post.id);
      expect(rootComments, isNotEmpty);

      final parentId = rootComments.first.id;
      final initialReplies = provider.getRepliesForComment(post.id, parentId).length;

      provider.addComment(
        post.id,
        'Ini balasan untuk komentar induk',
        parentCommentId: parentId,
      );

      final newReplies = provider.getRepliesForComment(post.id, parentId);
      expect(newReplies.length, initialReplies + 1);
      expect(newReplies.last.isReply, isTrue);
      expect(newReplies.last.parentCommentId, parentId);
    });

    test('toggleLikeComment updates comment like status', () {
      final post = provider.posts.first;
      final comment = post.comments.first;
      final initialLikes = comment.likeCount;
      final initialLiked = comment.isLiked;

      provider.toggleLikeComment(post.id, comment.id);
      expect(comment.isLiked, !initialLiked);
      expect(comment.likeCount, initialLiked ? initialLikes - 1 : initialLikes + 1);
    });
  });

  group('Community Screens Widget Tests', () {
    testWidgets('HomeFeedScreen renders banner, post list, and FAB', (tester) async {
      final provider = PostProvider();

      await tester.pumpWidget(createTestCommunityApp(postProvider: provider));
      await tester.pumpAndSettle();

      // Verifikasi judul AppBar
      expect(find.text('B-Care Community'), findsWidgets);

      // Verifikasi banner sambutan
      expect(find.text('Selamat Datang di B-Care Community'), findsOneWidget);
      expect(
        find.text(
          'Temukan teman bercerita, saling menguatkan, dan tumbuh bersama komunitas yang peduli.',
        ),
        findsOneWidget,
      );

      // Verifikasi FloatingActionButton
      expect(find.byType(FloatingActionButton), findsOneWidget);

      // Verifikasi postingan pertama muncul
      expect(find.text(provider.posts.first.author.name), findsWidgets);
    });

    testWidgets('CreatePostScreen enables posting button only when text is entered', (tester) async {
      final provider = PostProvider();

      await tester.pumpWidget(
        createTestCommunityApp(
          postProvider: provider,
          home: const CreatePostScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Verifikasi header
      expect(find.text('Postingan Baru'), findsOneWidget);
      expect(find.text('Carmenita Lestari'), findsOneWidget);

      // Tombol posting awalnya disabled
      final postButtonFinder = find.widgetWithText(ElevatedButton, 'Posting');
      expect(postButtonFinder, findsOneWidget);
      ElevatedButton button = tester.widget(postButtonFinder);
      expect(button.onPressed, isNull);

      // Masukkan teks
      await tester.enterText(
        find.byType(TextField),
        'Hari ini saya merasa lebih bersyukur dan tenang 🌸',
      );
      await tester.pump();

      // Tombol posting sekarang enabled
      button = tester.widget(postButtonFinder);
      expect(button.onPressed, isNotNull);

      // Tap tombol posting
      await tester.tap(postButtonFinder);
      await tester.pumpAndSettle();

      // Verifikasi postingan masuk ke provider
      expect(
        provider.posts.first.text,
        'Hari ini saya merasa lebih bersyukur dan tenang 🌸',
      );
    });

    testWidgets('PostDetailScreen renders complete post, comments, and sends new comment', (tester) async {
      final provider = PostProvider();
      final post = provider.posts.first;

      await tester.pumpWidget(
        createTestCommunityApp(
          postProvider: provider,
          home: PostDetailScreen(postId: post.id),
        ),
      );
      await tester.pumpAndSettle();

      // Verifikasi jumlah komentar di section header
      expect(find.text('${post.commentCount} Komentar'), findsOneWidget);

      // Verifikasi tombol Balas ada
      expect(find.text('Balas'), findsWidgets);

      // Tulis komentar baru
      final inputFinder = find.widgetWithText(TextField, 'Tulis komentar...');
      expect(inputFinder, findsOneWidget);

      await tester.enterText(inputFinder, 'Semangat terus bunda! Sehat selalu ❤️');
      await tester.pump();

      // Tap kirim
      final sendButton = find.byTooltip('Kirim Komentar');
      expect(sendButton, findsOneWidget);
      await tester.tap(sendButton);
      await tester.pumpAndSettle();

      // Verifikasi teks komentar baru muncul di layar
      expect(find.text('Semangat terus bunda! Sehat selalu ❤️'), findsOneWidget);
    });
  });
}
