import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:b_care/screens/beranda_screen.dart';
import 'package:b_care/screens/masuk_screen.dart';

void main() {
  testWidgets('BerandaScreen renders all required sections and items',
      (WidgetTester tester) async {
    // Set a phone-like viewport size
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: BerandaScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Header checks
    expect(find.text('Selamat datang'), findsOneWidget);
    expect(find.text('Carmenita Lestari'), findsOneWidget);
    expect(find.byIcon(Icons.notifications_rounded), findsOneWidget);

    // 2. Banner card checks
    expect(find.text('Hai! Sudah kenal kondisi\npayudaramu?'), findsOneWidget);
    expect(
      find.text(
        'Yuk, lakukan skrining sederhana dan dapatkan informasi kesehatan payudara yang sesuai dengan jawabanmu',
      ),
      findsOneWidget,
    );

    // 3. Grid Menu 6 items checks
    expect(find.text('Skrining'), findsWidgets); // Menu item & bottom nav
    expect(find.text('Faskes'), findsOneWidget);
    expect(find.text('SADARI'), findsOneWidget);
    expect(find.text('Edukasi'), findsOneWidget);
    expect(find.text('Komunitas'), findsOneWidget);
    expect(find.text('Jadwal Kemo'), findsOneWidget);

    // Test tap on menu item
    await tester.tap(find.text('Faskes'));
    await tester.pump();

    // 4. Riwayat Skrining checks
    expect(find.text('Riwayat Skrining'), findsOneWidget);
    expect(find.text('Belum ada riwayat skrining'), findsOneWidget);

    // 5. Scroll down to check Artikel & Forum
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();

    // 6. Artikel checks
    expect(find.text('Artikel'), findsOneWidget);
    expect(
      find.text('5 Tahap Stadium Kanker Payudara dan Pengobatannya'),
      findsOneWidget,
    );
    expect(
      find.text('Terlalu Lama Duduk Bisa Picu Kanker? Kok Bisa'),
      findsOneWidget,
    );
    expect(
      find.text('Terkena Kanker Payudara, Tingkat Stress Tinggi Bisa Jadi Pemicu'),
      findsOneWidget,
    );

    // 7. Forum B-Care checks
    expect(find.text('Forum B-Care'), findsOneWidget);
    expect(find.text('Sarah Gunawan'), findsOneWidget);

    // 8. Bottom Navigation Bar checks
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    // Tap Profil tab
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
  });

  testWidgets('MasukScreen shows validation when empty and allows entering credentials',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: MasukScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Validasi saat field kosong: tombol Masuk menampilkan validasi SnackBar
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Email dan kata sandi wajib diisi'), findsOneWidget);

    // 2. Form input dapat diisi dan tombol Masuk tetap aktif (pink)
    await tester.enterText(find.byType(TextField).at(0), 'carmenita@bcare.id');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.pump();

    final masukButtonFinder = find.widgetWithText(ElevatedButton, 'Masuk');
    expect(masukButtonFinder, findsOneWidget);
    expect(tester.widget<ElevatedButton>(masukButtonFinder).onPressed, isNotNull);
  });
}

