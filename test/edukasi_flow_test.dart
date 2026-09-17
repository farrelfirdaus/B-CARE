import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:b_care/screens/edukasi_screen.dart';
import 'package:b_care/screens/tips_screen.dart';
import 'package:b_care/screens/gejala_screen.dart';
import 'package:b_care/screens/treatment_screen.dart';
import 'package:b_care/screens/treatment_detail_screen.dart';
import 'package:b_care/screens/stadium_screen.dart';
import 'package:b_care/screens/stadium_detail_screen.dart';
import 'package:b_care/screens/artikel_screen.dart';
import 'package:b_care/screens/artikel_detail_screen.dart';
import 'package:b_care/data/treatment_data.dart';
import 'package:b_care/data/artikel_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = const Size(1080, 5000);
    binding.platformDispatcher.views.first.devicePixelRatio = 1.0;
  });

  group('Edukasi Feature Tests', () {
    testWidgets('EdukasiScreen renders 5 menu items with EdukasiScaleMenuItem',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: EdukasiScreen(),
        ),
      );

      expect(find.text('Edukasi'), findsOneWidget);
      expect(find.text('Tips'), findsOneWidget);
      expect(find.text('Gejala'), findsOneWidget);
      expect(find.text('Treatment'), findsOneWidget);
      expect(find.text('Stadium'), findsOneWidget);
      expect(find.text('Artikel'), findsOneWidget);

      // Verify that all 5 items use EdukasiScaleMenuItem
      expect(find.byType(EdukasiScaleMenuItem), findsNWidgets(5));
    });

    testWidgets('TipsScreen renders 8 tips items', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: TipsScreen(),
        ),
      );

      expect(find.text('Edukasi'), findsOneWidget);
      expect(find.textContaining('Menjaga berat badan'), findsOneWidget);
      expect(find.textContaining('Mengonsumsi makanan'), findsOneWidget);
      expect(find.textContaining('Rajin berolahraga'), findsOneWidget);
      expect(find.textContaining('Berhenti merokok'), findsOneWidget);
      expect(find.textContaining('Membatasi minuman'), findsOneWidget);
      expect(find.textContaining('Menyusui bayi'), findsOneWidget);
      expect(find.textContaining('Membatasi terapi'), findsOneWidget);
      expect(find.textContaining('Menghindari paparan'), findsOneWidget);
    });

    testWidgets('GejalaScreen renders 4 gejala items',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: GejalaScreen(),
        ),
      );

      expect(find.text('Edukasi'), findsOneWidget);
      expect(find.textContaining('benjolan di area'), findsOneWidget);
      expect(find.textContaining('Perubahan warna kulit'), findsOneWidget);
      expect(find.textContaining('Keluar darah atau cairan'), findsOneWidget);
      expect(find.textContaining('perubahan ukuran'), findsOneWidget);
    });

    testWidgets('TreatmentScreen renders 5 treatment options',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: TreatmentScreen(),
        ),
      );

      expect(find.text('Edukasi'), findsOneWidget);
      expect(
          find.textContaining('Macam-macam pengobatan kanker'), findsOneWidget);
      expect(find.text('Operasi'), findsOneWidget);
      expect(find.text('Terapi obat'), findsOneWidget);
      expect(find.text('Radiologi'), findsOneWidget);
      expect(find.text('Kemoterapi'), findsOneWidget);
      expect(find.text('Terapi hormon'), findsOneWidget);
    });

    testWidgets('TreatmentDetailScreen displays treatment information',
        (WidgetTester tester) async {
      final item = treatmentList.first;
      await tester.pumpWidget(
        MaterialApp(
          home: TreatmentDetailScreen(treatment: item),
        ),
      );

      expect(find.text('Edukasi'), findsOneWidget);
      expect(find.text(item.fullTitle), findsOneWidget);
      expect(find.textContaining('Lumpektomi;'), findsOneWidget);
    });

    testWidgets('StadiumScreen renders 5 stages', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StadiumScreen(),
        ),
      );

      expect(find.text('Edukasi'), findsOneWidget);
      expect(find.text('STADIUM 0'), findsOneWidget);
      expect(find.text('STADIUM I'), findsOneWidget);
      expect(find.text('STADIUM II'), findsOneWidget);
      expect(find.text('STADIUM III'), findsOneWidget);
      expect(find.text('STADIUM IV'), findsOneWidget);
    });

    testWidgets('StadiumDetailScreen navigates between stages via arrows',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StadiumDetailScreen(initialIndex: 0),
        ),
      );

      expect(find.text('Kanker payudara stadium 0'), findsOneWidget);
      expect(
          find.text('STADIUM 0 (Kanker Non-Invasif / In Situ)'), findsOneWidget);

      // Back arrow should not be visible or disabled at stage 0
      expect(find.byIcon(Icons.arrow_back), findsNothing);
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);

      // Tap forward
      await tester.tap(find.byIcon(Icons.arrow_forward));
      await tester.pumpAndSettle();

      expect(find.text('Kanker payudara stadium I'), findsOneWidget);
      expect(find.text('STADIUM I (Kanker Invasif Tahap Awal)'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
    });

    testWidgets('ArtikelScreen renders header and articles',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ArtikelScreen(),
        ),
      );

      expect(find.text('Artikel'), findsWidgets);
      for (final article in artikelList) {
        expect(find.text(article.judul), findsOneWidget);
      }
    });

    testWidgets('ArtikelDetailScreen renders full article content and author',
        (WidgetTester tester) async {
      final article = artikelList.first;
      await tester.pumpWidget(
        MaterialApp(
          home: ArtikelDetailScreen(artikel: article),
        ),
      );

      expect(find.text('Artikel'), findsWidgets);
      expect(find.text(article.judul), findsOneWidget);
      expect(find.text(article.kategori), findsOneWidget);
      expect(find.text(article.tanggal), findsOneWidget);
      expect(find.text(article.waktuBaca), findsOneWidget);
      expect(find.text('Penulis: ${article.penulis}'), findsOneWidget);
      expect(
        find.text('Ditinjau secara medis oleh: ${article.ditinjauOleh}'),
        findsOneWidget,
      );
    });
  });
}
