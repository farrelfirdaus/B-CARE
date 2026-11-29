import 'package:b_care/models/app_user.dart';
import 'package:b_care/widgets/app_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppAvatar Widget Tests', () {
    testWidgets('Renders initials without assertion error when avatarUrl is empty', (tester) async {
      final user = AppUser(
        id: 'u1',
        name: 'Carmenita Lestari',
        avatarUrl: '',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppAvatar(user: user, radius: 20),
          ),
        ),
      );

      // Verify CircleAvatar rendered
      final circleAvatarFinder = find.byType(CircleAvatar);
      expect(circleAvatarFinder, findsOneWidget);

      final CircleAvatar circleAvatar = tester.widget(circleAvatarFinder);
      expect(circleAvatar.backgroundImage, isNull);
      expect(circleAvatar.onBackgroundImageError, isNull);

      // Verify initials "CL" are displayed
      expect(find.text('CL'), findsOneWidget);
    });

    testWidgets('Renders single initial for single name without error', (tester) async {
      final user = AppUser(
        id: 'u2',
        name: 'Budi',
        avatarUrl: '',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppAvatar(user: user, radius: 18),
          ),
        ),
      );

      expect(find.text('B'), findsOneWidget);
    });

    testWidgets('Passes backgroundImage and onBackgroundImageError when avatarUrl is not empty', (tester) async {
      final user = AppUser(
        id: 'u3',
        name: 'Siti Rahma',
        avatarUrl: 'https://example.com/avatar.jpg',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppAvatar(user: user, radius: 20),
          ),
        ),
      );

      final circleAvatarFinder = find.byType(CircleAvatar);
      expect(circleAvatarFinder, findsOneWidget);

      final CircleAvatar circleAvatar = tester.widget(circleAvatarFinder);
      expect(circleAvatar.backgroundImage, isNotNull);
      expect(circleAvatar.onBackgroundImageError, isNotNull);
    });

    testWidgets('Renders initials LI for Louis Ingshot and L for Louis', (tester) async {
      final user1 = AppUser(
        id: 'u4',
        name: 'Louis Ingshot',
        avatarUrl: '',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppAvatar(user: user1, radius: 20),
          ),
        ),
      );

      expect(find.text('LI'), findsOneWidget);

      final user2 = AppUser(
        id: 'u5',
        name: 'Louis',
        avatarUrl: '',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppAvatar(user: user2, radius: 20),
          ),
        ),
      );

      expect(find.text('L'), findsOneWidget);
    });
  });
}
