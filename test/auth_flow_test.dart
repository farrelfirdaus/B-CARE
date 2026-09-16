import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:b_care/screens/login_screen.dart';
import 'package:b_care/screens/masuk_screen.dart';
import 'package:b_care/screens/daftar_screen.dart';
import 'package:b_care/screens/beranda_screen.dart';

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
    expect(find.text('Isi Kata Sandi'), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);

    // 1. Uji tombol Masuk disabled saat field masih kosong
    final initialButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Masuk'),
    );
    expect(initialButton.onPressed, isNull);

    // 2. Uji dialog Pilih Akun Google
    await tester.tap(find.widgetWithText(OutlinedButton, 'Google'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih akun'), findsOneWidget);
    expect(find.text('Carmenita Lestari'), findsOneWidget);
    expect(find.text('Tambahkan akun lain'), findsOneWidget);

    // Tekan akun Carmenita -> dialog tutup dan SnackBar muncul
    await tester.tap(find.text('Carmenita Lestari'));
    await tester.pump();
    expect(find.text('Login dengan Google berhasil (contoh)'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));

    // 3. Isi email saja -> tombol masih disabled
    await tester.enterText(find.byType(TextField).at(0), 'test@bcare.id');
    await tester.pump();
    expect(
      tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Masuk')).onPressed,
      isNull,
    );

    // 4. Isi password -> tombol aktif
    await tester.enterText(find.byType(TextField).at(1), 'rahasia123');
    await tester.pump();
    expect(
      tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Masuk')).onPressed,
      isNotNull,
    );

    // 5. Tekan tombol Masuk -> navigasi ke Beranda
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();
    expect(find.byType(BerandaScreen), findsOneWidget);
  });

  testWidgets('DaftarScreen validation tests',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(createTestWidget(const DaftarScreen()));

    expect(find.text('Daftar Akun'), findsOneWidget);
    expect(find.text('Isi Nama Depan'), findsOneWidget);
    expect(find.text('Isi Nama Belakang'), findsOneWidget);
    expect(find.text('Isi Email'), findsOneWidget);

    // 1. Submit empty -> asks for Nama Depan
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pump();
    expect(find.text('Silakan isi Nama Depan'), findsOneWidget);
    await tester.pumpAndSettle();

    // Fill Nama Depan
    await tester.enterText(find.byType(TextField).at(0), 'Siti');
    await tester.pump();

    // 2. Submit -> asks for Nama Belakang
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pump();
    expect(find.text('Silakan isi Nama Belakang'), findsOneWidget);
    await tester.pumpAndSettle();

    // Fill Nama Belakang
    await tester.enterText(find.byType(TextField).at(1), 'Nurhaliza');
    await tester.pump();

    // 3. Submit -> asks for Email
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pump();
    expect(find.text('Silakan isi Email'), findsOneWidget);
    await tester.pumpAndSettle();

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
    await tester.pumpAndSettle();

    // Tap Checkbox
    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    // 5. Submit -> Success!
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pump();
    expect(find.text('Pendaftaran akun berhasil (contoh)'), findsOneWidget);
  });
}
