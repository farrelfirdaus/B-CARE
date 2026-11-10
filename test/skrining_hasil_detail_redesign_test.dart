import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:b_care/models/skrining_model.dart';
import 'package:b_care/screens/skrining_hasil_screen.dart';
import 'package:b_care/screens/petugas_pasien_detail_screen.dart';
import 'package:b_care/utils/skrining_helper.dart';

void main() {
  group('SkriningHasilScreen Redesign Tests', () {
    for (final width in [320.0, 411.0]) {
      testWidgets('Renders properly without overflow at width $width dp (Stadium Awal)',
          (tester) async {
        tester.view.physicalSize = Size(width * 2, 800 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          MaterialApp(
            home: SkriningHasilScreen(
              berisiko: false,
              tanggal: DateTime(2026, 11, 10),
              nama: 'Safira Test',
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Check no overflow errors
        expect(tester.takeException(), isNull);

        // Check 2-line title
        expect(find.text('Hasil Pelaksanaan\nSkrining Kesehatan'), findsOneWidget);
        final titleText = tester.widget<Text>(find.text('Hasil Pelaksanaan\nSkrining Kesehatan'));
        expect(titleText.textAlign, TextAlign.center);
        expect(titleText.style?.fontWeight, FontWeight.bold);
        expect(titleText.style?.fontSize, 17);

        // Check pembuka & anjuran
        final pembukaText = tester.widget<Text>(find.text(SkriningHasilInfo.stadiumAwal.pembuka));
        expect(pembukaText.textAlign, TextAlign.justify);
        expect(pembukaText.style?.fontSize, 14);

        final anjuranText = tester.widget<Text>(find.text(SkriningHasilInfo.stadiumAwal.anjuranText));
        expect(anjuranText.textAlign, TextAlign.justify);
        expect(anjuranText.style?.fontSize, 14);

        // Check highlight text
        final highlight = tester.widget<Text>(find.text(SkriningHasilInfo.stadiumAwal.highlightText));
        expect(highlight.textAlign, TextAlign.left);
        expect(highlight.style?.fontWeight, FontWeight.bold);
        expect(highlight.style?.fontStyle, FontStyle.italic);
        expect(highlight.style?.fontSize, 14);
        expect(highlight.style?.color, SkriningHasilInfo.orangeColor);
      });

      testWidgets('Renders properly without overflow at width $width dp (Stadium Lanjut)',
          (tester) async {
        tester.view.physicalSize = Size(width * 2, 800 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          MaterialApp(
            home: SkriningHasilScreen(
              berisiko: true,
              tanggal: DateTime(2026, 11, 10),
              nama: 'Safira Test',
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        // Check 2-line title
        expect(find.text('Hasil Pelaksanaan\nSkrining Kesehatan'), findsOneWidget);

        // Check highlight text color is red
        final highlight = tester.widget<Text>(find.text(SkriningHasilInfo.stadiumLanjut.highlightText));
        expect(highlight.style?.color, SkriningHasilInfo.redColor);
      });
    }
  });

  group('PetugasPasienDetailScreen Profil Card Redesign Tests', () {
    for (final width in [320.0, 411.0]) {
      testWidgets('Renders anjuran text in profile card without overflow at width $width dp (Stadium Awal)',
          (tester) async {
        tester.view.physicalSize = Size(width * 2, 800 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final riwayatAwal = SkriningRiwayat(
          id: 'TEST-001',
          nama: 'Carmenita Lestari',
          tanggal: DateTime(2026, 11, 10),
          berisiko: false,
          jawaban: {1: '30 Tahun'},
          beratBadan: 55,
          tinggiBadan: 160,
          nilaiIMT: 21.5,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: PetugasPasienDetailScreen(riwayat: riwayatAwal),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        // Check anjuran text is displayed
        final anjuranFinder = find.text(SkriningHasilInfo.stadiumAwal.anjuranText);
        expect(anjuranFinder, findsOneWidget);

        final textWidget = tester.widget<Text>(anjuranFinder);
        expect(textWidget.textAlign, TextAlign.justify);
        expect(textWidget.style?.fontSize, 13.5);

        // Highlight text and "Stadium ..." should NOT be in the anjuran section
        expect(find.text(SkriningHasilInfo.stadiumAwal.highlightText), findsNothing);
      });

      testWidgets('Renders anjuran text in profile card without overflow at width $width dp (Stadium Lanjut)',
          (tester) async {
        tester.view.physicalSize = Size(width * 2, 800 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final riwayatLanjut = SkriningRiwayat(
          id: 'TEST-002',
          nama: 'Dewi Anggraeni',
          tanggal: DateTime(2026, 11, 10),
          berisiko: true,
          jawaban: {1: '42 Tahun'},
          beratBadan: 68,
          tinggiBadan: 155,
          nilaiIMT: 28.3,
        );

        FlutterError.onError = (details) {
          FlutterError.presentError(details);
        };
        await tester.pumpWidget(
          MaterialApp(
            home: PetugasPasienDetailScreen(riwayat: riwayatLanjut),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        // Check anjuran text is displayed
        final anjuranFinder = find.text(SkriningHasilInfo.stadiumLanjut.anjuranText);
        expect(anjuranFinder, findsOneWidget);

        final textWidget = tester.widget<Text>(anjuranFinder);
        expect(textWidget.textAlign, TextAlign.justify);
        expect(textWidget.style?.fontSize, 13.5);

        // Highlight text should NOT be in the anjuran section
        expect(find.text(SkriningHasilInfo.stadiumLanjut.highlightText), findsNothing);
      });
    }
  });
}
