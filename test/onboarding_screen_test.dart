import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:b_care/screens/onboarding_screen.dart';
import 'package:b_care/screens/login_screen.dart';

void main() {
  Widget createTestWidget() {
    return const MaterialApp(
      home: OnboardingScreen(),
    );
  }

  testWidgets('OnboardingScreen initial state renders Page 1 correctly',
      (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());

    // Page 1 content
    expect(find.text('Selamat Datang di\nB-CARE'), findsOneWidget);
    expect(
      find.text(
        'Temanmu untuk lebih peduli pada kesehatan payudara. Kenali, periksa, dan peduli dengan langkah sederhana untuk mengenali perubahan pada payudaramu sejak dini.',
      ),
      findsOneWidget,
    );

    // "Lewati" button exists on page 1 at bottom-left
    expect(find.text('Lewati'), findsOneWidget);

    // Forward chevron exists, no backward chevron on page 1
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);
  });

  testWidgets('Next and Back buttons navigate through pages correctly',
      (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());

    // Tap next -> Page 2
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Yuk, Kenali\nPayudaramu'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    expect(find.text('Lewati'), findsNothing);

    // Tap previous -> Page 1
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang di\nB-CARE'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);
    expect(find.text('Lewati'), findsOneWidget);

    // Tap next -> Page 2
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();

    // Tap next -> Page 3
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Kenali Lebih Awal\ndengan AI'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);

    // Tap next -> Page 4 (Final page)
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Ada Benjolan atau\nPerubahan?'), findsOneWidget);
    expect(find.text('Mulai Periksa'), findsOneWidget);

    // On page 4, arrow buttons and "Lewati" button are gone
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
    expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);
    expect(find.text('Lewati'), findsNothing);
  });

  testWidgets('Pressing "Lewati" navigates directly to LoginScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());

    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('Pressing "Mulai Periksa" on last page navigates to LoginScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());

    // Navigate to page 4
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Mulai Periksa'), findsOneWidget);

    await tester.tap(find.text('Mulai Periksa'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
