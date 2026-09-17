import 'package:flutter_test/flutter_test.dart';
import 'package:b_care/main.dart';
import 'package:b_care/screens/splash_screen.dart' hide MyApp;
import 'package:b_care/screens/onboarding_screen.dart';

void main() {
  testWidgets('SplashScreen animation and navigation smoke test',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(SplashScreen), findsOneWidget);

    // Let animation run across total duration (~6900ms)
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 7000));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
  });
}
