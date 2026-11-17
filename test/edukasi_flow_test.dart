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
import 'package:b_care/data/dummy_articles.dart';
import 'package:b_care/data/stadium_data.dart';
import 'package:b_care/widgets/artikel_common.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = const Size(
      1080,
      5000,
    );
    binding.platformDispatcher.views.first.devicePixelRatio = 1.0;
  });

  group('Edukasi Feature Tests', () {
    testWidgets(
      'EdukasiScreen renders 5 menu items with EdukasiScaleMenuItem',
      (WidgetTester tester) async {
        await tester.pumpWidget(const MaterialApp(home: EdukasiScreen()));

        expect(find.text('Edukasi'), findsOneWidget);
        expect(find.text('Tips'), findsOneWidget);
        expect(find.text('Gejala'), findsOneWidget);
        expect(find.text('Treatment'), findsOneWidget);
        expect(find.text('Stadium'), findsOneWidget);
        expect(find.text('Artikel'), findsOneWidget);

        // Verify that all 5 menu edukasi ditampilkan
        expect(find.text('Tips'), findsOneWidget);
        expect(find.text('Gejala'), findsOneWidget);
        expect(find.text('Treatment'), findsOneWidget);
        expect(find.text('Stadium'), findsOneWidget);
        expect(find.text('Artikel'), findsOneWidget);
      },
    );

    testWidgets('TipsScreen renders 8 tips items', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: TipsScreen()));

      expect(find.text('Tips Pencegahan'), findsOneWidget);

      expect(find.text('Menjaga Berat Badan Tetap Ideal'), findsOneWidget);
      expect(find.text('Mengonsumsi Makanan Sehat'), findsOneWidget);
      expect(find.text('Rajin Berolahraga'), findsOneWidget);
      expect(find.text('Berhenti Merokok'), findsOneWidget);
      expect(find.text('Membatasi Minuman Beralkohol'), findsOneWidget);
      expect(find.text('Menyusui Bayi Secara Teratur'), findsOneWidget);
      expect(find.text('Membatasi Terapi Hormon'), findsOneWidget);
      expect(
        find.text('Menghindari Paparan Radiasi yang Tidak Diperlukan'),
        findsOneWidget,
      );
    });

    testWidgets('GejalaScreen renders 4 gejala items', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: GejalaScreen()));

      expect(find.text('Gejala Kanker'), findsOneWidget);

      expect(
        find.text('Terdapat benjolan di area payudara sekitar ketiak.'),
        findsOneWidget,
      );

      expect(
        find.text(
          'Perubahan warna kulit pada area payudara (bentuk lesung, kerutan atau kerak).',
        ),
        findsOneWidget,
      );

      expect(
        find.text(
          'Keluar darah atau cairan tidak normal dari puting payudara.',
        ),
        findsOneWidget,
      );

      expect(
        find.text(
          'Terjadi perubahan ukuran atau bentuk yang signifikan pada payudara.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('TreatmentScreen renders 5 treatment options', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: TreatmentScreen()));

      expect(find.text('Pengobatan Kanker'), findsOneWidget);
      expect(
        find.textContaining('Macam-macam metode pengobatan medis'),
        findsOneWidget,
      );
      expect(find.text('Operasi/Pembedahan'), findsOneWidget);
      expect(find.text('Terapi obat'), findsOneWidget);
      expect(find.text('Radiologi'), findsOneWidget);
      expect(find.text('Kemoterapi'), findsOneWidget);
      expect(find.text('Terapi hormon'), findsOneWidget);
    });

    testWidgets('TreatmentDetailScreen displays treatment information', (
      WidgetTester tester,
    ) async {
      final item = treatmentList.first;
      await tester.pumpWidget(
        MaterialApp(home: TreatmentDetailScreen(treatment: item)),
      );

      expect(find.text('Pengobatan Kanker'), findsOneWidget);
      expect(find.text(item.fullTitle), findsOneWidget);
      expect(find.textContaining('Lumpektomi;'), findsOneWidget);
      expect(find.text('Mulai Skrining Sekarang'), findsOneWidget);
    });

    testWidgets('StadiumScreen renders 5 stages', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: StadiumScreen()));

      expect(find.text('Stadium Kanker'), findsOneWidget);
      expect(find.text('STADIUM 0'), findsOneWidget);
      expect(find.text('STADIUM I'), findsOneWidget);
      expect(find.text('STADIUM II'), findsOneWidget);
      expect(find.text('STADIUM III'), findsOneWidget);
      expect(find.text('STADIUM IV'), findsOneWidget);
    });

    testWidgets('StadiumDetailScreen navigates between stages via arrows', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: StadiumDetailScreen(initialIndex: 0)),
      );

      expect(find.text(stadiumList[0].headerTitle), findsOneWidget);
      expect(find.text(stadiumList[0].nameTitle), findsOneWidget);

      expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
      expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pumpAndSettle();

      expect(find.text(stadiumList[1].headerTitle), findsOneWidget);
      expect(find.text(stadiumList[1].nameTitle), findsOneWidget);

      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
    });

    testWidgets('ArtikelScreen renders header and articles', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: ArtikelScreen()));

      expect(find.text('Artikel Kesehatan'), findsOneWidget);
      expect(
        find.text(
          'Baca informasi terpercaya seputar kesehatan payudara dan deteksi dini.',
        ),
        findsOneWidget,
      );
      for (final article in dummyArticles) {
        expect(find.text(article.title), findsOneWidget);
      }
    });

    testWidgets('ArtikelDetailScreen renders full article content and author', (
      WidgetTester tester,
    ) async {
      final article = dummyArticles.first;
      await tester.pumpWidget(
        MaterialApp(home: ArtikelDetailScreen(article: article)),
      );

      expect(find.text('Artikel Lainnya'), findsOneWidget);
      expect(find.text(article.title), findsOneWidget);
      expect(find.text(article.category), findsOneWidget);
      expect(
        find.text(ArtikelDateFormatter.formatLongDate(article.publishedAt)),
        findsOneWidget,
      );
      expect(
        find.text(ArtikelDateFormatter.formatReadMinutes(article.readMinutes)),
        findsOneWidget,
      );
      expect(
        find.text(article.sections.first.paragraphs.first),
        findsOneWidget,
      );
      expect(find.text('Mulai Skrining Sekarang'), findsOneWidget);
    });
  });
}
