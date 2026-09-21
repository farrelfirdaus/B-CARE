import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:b_care/services/skrining_service.dart';
import 'package:b_care/screens/skrining_screen.dart';
import 'package:b_care/screens/imt_screen.dart';
import 'package:b_care/screens/imt_hasil_screen.dart';
import 'package:b_care/screens/skrining_pertanyaan_screen.dart';
import 'package:b_care/screens/skrining_hasil_screen.dart';
import 'package:b_care/screens/skrining_riwayat_screen.dart';
import 'package:b_care/utils/imt_helper.dart';

void main() {
  group('IMT Helper & Logic Tests', () {
    test('calculateImt computes correct BMI value', () {
      // 60 kg, 165 cm -> 60 / (1.65 * 1.65) = 22.0385...
      final imt = ImtInfo.calculateImt(beratBadanKg: 60, tinggiBadanCm: 165);
      expect(imt, closeTo(22.038, 0.01));
    });

    test('ImtInfo.fromValue classifies all 5 categories correctly', () {
      final kurus = ImtInfo.fromValue(17.5);
      expect(kurus.category, ImtCategory.kurus);
      expect(kurus.label, 'Kurus');

      final normal = ImtInfo.fromValue(22.0);
      expect(normal.category, ImtCategory.normal);
      expect(normal.label, 'Normal');

      final berlebih = ImtInfo.fromValue(27.5);
      expect(berlebih.category, ImtCategory.berlebih);
      expect(berlebih.label, 'Berlebih');

      final obesitas = ImtInfo.fromValue(33.0);
      expect(obesitas.category, ImtCategory.obesitas);
      expect(obesitas.label, 'Obesitas');

      final morbid = ImtInfo.fromValue(42.0);
      expect(morbid.category, ImtCategory.obesitasMorbid);
      expect(morbid.label, 'Obesitas Morbid');
    });
  });

  group('Skrining Flow Widget Tests', () {
    testWidgets('SkriningScreen renders and dialog opens and closes on Tidak',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: SkriningScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Check title and description
      expect(find.text('Skrining Kanker Payudara'), findsOneWidget);
      expect(
        find.text(
          'Yuk lakukan skrining sesuai kondisi yang sebenar-benarnya. Lakukan skrining setiap bulan, setelah melakukan sadari.',
        ),
        findsOneWidget,
      );
      expect(find.text('Lanjut'), findsOneWidget);

      // Tap Lanjut -> shows Dialog
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();

      expect(
        find.text('Persetujuan Skrining Kanker Payudara'),
        findsOneWidget,
      );
      expect(find.text('Tidak'), findsOneWidget);
      expect(find.text('Setuju'), findsOneWidget);

      // Tap Tidak -> dialog closes
      await tester.tap(find.text('Tidak'));
      await tester.pumpAndSettle();

      expect(find.text('Persetujuan Skrining Kanker Payudara'), findsNothing);
    });

    testWidgets('Dialog Setuju navigates to ImtScreen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: SkriningScreen(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();

      // Tap Setuju
      await tester.tap(find.text('Setuju'));
      await tester.pumpAndSettle();

      // Should be on ImtScreen
      expect(find.byType(ImtScreen), findsOneWidget);
      expect(find.text('Masukkan Data'), findsOneWidget);
      expect(find.text('Hitung IMT'), findsOneWidget);
    });

    testWidgets(
        'ImtScreen calculates BMI and navigates to ImtHasilScreen with loading',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: ImtScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Enter weight and height
      final textFields = find.byType(TextField);
      expect(textFields, findsNWidgets(2));

      await tester.enterText(textFields.at(0), '60');
      await tester.enterText(textFields.at(1), '165');
      await tester.pump();

      // Tap Hitung IMT
      await tester.tap(find.text('Hitung IMT'));
      await tester.pump();

      // Verify loading state
      expect(find.text('Menghitung IMT...'), findsOneWidget);

      // Advance simulated timer 1.5s
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();

      // Should now be on ImtHasilScreen
      expect(find.byType(ImtHasilScreen), findsOneWidget);
      expect(find.text('IMT Kamu'), findsOneWidget);
      expect(find.text('22,0'), findsOneWidget);
      expect(find.text('Normal'), findsWidgets);
      expect(find.text('Lanjut Skrining'), findsOneWidget);
    });

    testWidgets('Full Questionnaire -> Hasil Skrining -> Riwayat Skrining flow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final skriningService = SkriningService();

      await tester.pumpWidget(
        ChangeNotifierProvider<SkriningService>.value(
          value: skriningService,
          child: const MaterialApp(
            home: ImtHasilScreen(
              beratBadan: 55,
              tinggiBadan: 160,
              imt: 21.48,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Tap "Lanjut Skrining" from ImtHasilScreen
      await tester.tap(find.text('Lanjut Skrining'));
      await tester.pumpAndSettle();

      // Should be on SkriningPertanyaanScreen
      expect(find.byType(SkriningPertanyaanScreen), findsOneWidget);
      expect(find.text('Informasi IMT'), findsOneWidget);
      expect(find.text('1/12'), findsOneWidget);

      // Q1: Enter age "28"
      await tester.enterText(find.byType(TextField), '28');
      await tester.pump();

      // Tap Lanjut
      await tester.tap(find.widgetWithText(ElevatedButton, 'Lanjut'));
      await tester.pumpAndSettle();

      // Q2 - Q10: Select "Tidak" on all
      for (int i = 2; i <= 10; i++) {
        expect(find.text('$i/12'), findsOneWidget);
        await tester.tap(find.text('Tidak'));
        await tester.pump();
        await tester.tap(find.widgetWithText(ElevatedButton, 'Lanjut'));
        await tester.pumpAndSettle();
      }

      // Since all were "Tidak", Q11 & Q12 should be skipped directly to SkriningHasilScreen!
      expect(find.byType(SkriningHasilScreen), findsOneWidget);
      expect(find.text('Hasil Skrining Kanker Payudara'), findsOneWidget);
      expect(find.text('Tidak Berisiko'), findsOneWidget);
      expect(
        find.text(
          'Saat ini Anda tidak memiliki tanda atau faktor risiko kanker payudara.',
        ),
        findsOneWidget,
      );

      // 2. Tap "Lihat Riwayat" -> opens SkriningRiwayatScreen
      await tester.tap(find.text('Lihat Riwayat'));
      await tester.pumpAndSettle();

      expect(find.byType(SkriningRiwayatScreen), findsOneWidget);
      expect(find.text('Riwayat Skrining'), findsOneWidget);
      // Latest item should be at the top
      expect(find.text('Hasil skrining : Tidak Berisiko'), findsWidgets);
    });
  });
}
