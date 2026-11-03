import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:b_care/screens/masuk_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Uji Tombol Google dan Tambahkan Akun Lain pada MasukScreen', () {
    testWidgets('1. Tombol Google menampilkan pemilih akun (dialog)',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const MaterialApp(home: MasukScreen()));
      await tester.pumpAndSettle();

      // Cari tombol Google
      final googleButton = find.widgetWithText(OutlinedButton, 'Google');
      expect(googleButton, findsOneWidget);

      // Tekan tombol Google
      await tester.tap(googleButton);
      await tester.pumpAndSettle();

      // Verifikasi dialog pemilih akun Google muncul
      expect(find.text('Pilih akun'), findsOneWidget);
      expect(find.text('untuk melanjutkan ke B-Care'), findsOneWidget);
      expect(find.text('Tambahkan akun lain'), findsOneWidget);
    });

    testWidgets('2. Tombol Tambahkan Akun Lain dapat ditekan dan menutup dialog',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const MaterialApp(home: MasukScreen()));
      await tester.pumpAndSettle();

      // Buka dialog Google
      await tester.tap(find.widgetWithText(OutlinedButton, 'Google'));
      await tester.pumpAndSettle();

      // Verifikasi tombol Tambahkan Akun Lain ada
      final addOtherAccountButton = find.text('Tambahkan akun lain');
      expect(addOtherAccountButton, findsOneWidget);

      // Tekan tombol Tambahkan Akun Lain
      await tester.tap(addOtherAccountButton);
      await tester.pumpAndSettle();

      // Dialog tertutup saat alur Google selesai
      expect(find.text('Pilih akun'), findsNothing);
    });
  });
}
