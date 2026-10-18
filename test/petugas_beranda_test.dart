import 'package:b_care/admin/admin_beranda_screen.dart';
import 'package:b_care/providers/post_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'bcare_is_logged_in': true,
      'bcare_user_role': 'admin',
      'bcare_user_email': 'admin12345@gmail.com',
    });
  });

  Widget buildTestWidget() {
    return ChangeNotifierProvider<PostProvider>(
      create: (_) => PostProvider(),
      child: const MaterialApp(
        home: AdminBerandaScreen(),
      ),
    );
  }

  group('PetugasBerandaScreen Widget Tests', () {
    testWidgets('Header and non-existent old elements verification', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // 1. Verify Header
      expect(find.text('Selamat datang di Dashboard Petugas'), findsOneWidget);
      expect(find.text('Ayu Rahma'), findsOneWidget);

      // Verify removed elements do NOT exist
      expect(find.text('Portal Petugas'), findsNothing);
      expect(find.text('Selamat bertugas,'), findsNothing);
      expect(find.text('Selamat bertugas, Petugas B-Care'), findsNothing);
      expect(find.text('Mode Admin'), findsNothing);
      expect(find.text('Aksi Cepat'), findsNothing);
      expect(find.text('Placeholder'), findsNothing);
    });

    testWidgets('Kartu Statistik Utama & Dua Kartu Statistik Kecil verification', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // 2. Kartu Statistik Utama
      expect(find.text('128'), findsOneWidget);
      expect(find.text('Pasien Skrining Bulan Ini'), findsOneWidget);

      // 3. Dua Kartu Statistik Kecil
      expect(find.text('32'), findsOneWidget);
      expect(find.text('Artikel Edukasi Terbit'), findsOneWidget);

      expect(find.text('86'), findsOneWidget);
      expect(find.text('Postingan Komunitas'), findsOneWidget);
    });

    testWidgets('Menu 3 item verification and scale effect', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // 4. Menu
      expect(find.text('Pasien Skrining'), findsOneWidget);
      expect(find.text('Tambah Edukasi'), findsOneWidget);
      expect(find.text('Komunitas'), findsOneWidget);

      // Verify AnimatedScale widgets
      expect(find.byType(AnimatedScale), findsWidgets);
    });

    testWidgets('Aktivitas Terbaru 5 cards verification', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // 5. Aktivitas Terbaru section title
      expect(find.text('Aktivitas Terbaru'), findsOneWidget);

      // 5 Activity items
      expect(find.text('Skrining baru - Carmenita Lestari'), findsOneWidget);
      expect(find.text('Skrining baru - Dewi Anggraeni'), findsOneWidget);
      expect(find.text('Skrining baru - Ratna Sari'), findsOneWidget);
      expect(find.text('Skrining baru - Yuni Kartika'), findsOneWidget);
      expect(find.text('Skrining baru - Siti Rahma'), findsOneWidget);

      expect(find.text('Hasil : Beresiko - 10 Menit yang lalu'), findsNWidgets(5));
    });

    testWidgets('Bottom Navigation Bar verification', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Beranda'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);
    });
  });
}
