import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:b_care/screens/login_screen.dart';
import 'package:b_care/screens/masuk_screen.dart';
import 'package:b_care/screens/daftar_screen.dart';

void main() {
  Widget createTestWidget(Widget child) {
    return MaterialApp(
      home: child,
    );
  }

  testWidgets('LoginScreen renders elements and navigates to MasukScreen and DaftarScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget(const LoginScreen()));

    // Verify Title & Description
    expect(find.text('Selamat Datang di B-Care'), findsOneWidget);
    expect(
      find.text(
        'Yuk daftar atau masuk ke akunmu untuk bisa melanjutkan ke aplikasi',
      ),
      findsOneWidget,
    );

    // Verify Buttons
    expect(find.widgetWithText(ElevatedButton, 'Masuk'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Daftar'), findsOneWidget);

    // Tap Masuk -> Navigates to MasukScreen
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();
    expect(find.byType(MasukScreen), findsOneWidget);

    // Tap Back Button in MasukScreen -> Pops back to LoginScreen
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    // Tap Daftar -> Navigates to DaftarScreen
    await tester.tap(find.widgetWithText(ElevatedButton, 'Daftar'));
    await tester.pumpAndSettle();
    expect(find.byType(DaftarScreen), findsOneWidget);

    // Tap Back Button in DaftarScreen -> Pops back to LoginScreen
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('MasukScreen validation and interaction tests',
      (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget(const MasukScreen()));

    expect(find.text('Masuk Akun'), findsOneWidget);
    expect(find.text('Isi Email'), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);

    // Tap Masuk with empty email -> shows warning SnackBar
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pump();
    expect(find.text('Silakan isi email terlebih dahulu'), findsOneWidget);

    // Fill email
    await tester.enterText(find.byType(TextField), 'test@bcare.id');
    await tester.pump();

    // Tap Masuk with valid email -> shows success SnackBar
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pump();
    expect(find.text('Login berhasil (contoh)'), findsOneWidget);

    // Tap Google button
    await tester.tap(find.widgetWithText(OutlinedButton, 'Google'));
    await tester.pump();
    expect(find.text('Masuk dengan Google (placeholder)'), findsOneWidget);
  });

  testWidgets('DaftarScreen validation tests',
      (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget(const DaftarScreen()));

    expect(find.text('Daftar Akun'), findsOneWidget);
    expect(find.text('Isi Nama Depan'), findsOneWidget);
    expect(find.text('Isi Nama Belakang'), findsOneWidget);
    expect(find.text('Isi Email'), findsOneWidget);

    // 1. Submit empty -> asks for Nama Depan
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pump();
    expect(find.text('Silakan isi Nama Depan'), findsOneWidget);

    // Fill Nama Depan
    await tester.enterText(find.byType(TextField).at(0), 'Siti');
    await tester.pump();

    // 2. Submit -> asks for Nama Belakang
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pump();
    expect(find.text('Silakan isi Nama Belakang'), findsOneWidget);

    // Fill Nama Belakang
    await tester.enterText(find.byType(TextField).at(1), 'Nurhaliza');
    await tester.pump();

    // 3. Submit -> asks for Email
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pump();
    expect(find.text('Silakan isi Email'), findsOneWidget);

    // Fill Email
    await tester.enterText(find.byType(TextField).at(2), 'siti@example.com');
    await tester.pump();

    // 4. Submit -> asks to agree to terms
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pump();
    expect(
      find.text('Harap setujui Syarat & Ketentuan dan Kebijakan Privasi'),
      findsOneWidget,
    );

    // Tap Checkbox
    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    // 5. Submit -> Success!
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pump();
    expect(find.text('Pendaftaran akun berhasil (contoh)'), findsOneWidget);
  });
}
