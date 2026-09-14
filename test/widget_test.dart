import 'package:flutter_test/flutter_test.dart';
import 'package:b_care/main.dart';
import 'package:b_care/screens/splash_screen.dart';
import 'package:b_care/screens/onboarding_screen.dart';

void main() {
  testWidgets('SplashScreen animation and navigation smoke test',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(SplashScreen), findsOneWidget);

    // Let animation run across the 3200ms duration
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 3300));
    // Settle 500ms navigation timer and route transition
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
  });
}
