import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:b_care/services/skrining_api_service.dart';
import 'package:b_care/services/skrining_service.dart';
import 'package:b_care/screens/skrining_screen.dart';
import 'package:b_care/screens/imt_screen.dart';
import 'package:b_care/screens/imt_hasil_screen.dart';
import 'package:b_care/screens/skrining_pertanyaan_screen.dart';
import 'package:b_care/screens/skrining_hasil_screen.dart';
import 'package:b_care/screens/skrining_riwayat_screen.dart';
import 'package:b_care/utils/imt_helper.dart';

class _FlowMockClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final body = jsonEncode({'hasil_kode': 0});
    return http.StreamedResponse(
      Stream.value(utf8.encode(body)),
      200,
      headers: {'content-type': 'application/json'},
    );
  }
}

void main() {
  setUpAll(() {
    SkriningApiService.defaultClient = _FlowMockClient();
  });

  tearDownAll(() {
    SkriningApiService.defaultClient = null;
  });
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

      // Q11 & Q12 selalu tampil
      expect(find.text('11/12'), findsOneWidget);
      await tester.tap(find.text('Salah satu payudara (unilateral)'));
      await tester.pump();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Lanjut'));
      await tester.pumpAndSettle();

      expect(find.text('12/12'), findsOneWidget);
      await tester.tap(find.text('≤ 2 cm'));
      await tester.pump();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan'));
      await tester.pumpAndSettle();

      expect(find.byType(SkriningHasilScreen), findsOneWidget);
      expect(find.text('Hasil Skrining Kanker Payudara'), findsOneWidget);
      expect(find.text('Stadium Awal'), findsOneWidget);
      expect(
        find.text(
          'Saat ini Anda memiliki tanda atau faktor risiko kanker payudara yang mengarah pada stadium awal.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Hasil ini merupakan skrining awal dan bukan diagnosis. Diagnosis pasti hanya dapat ditegakkan oleh tenaga kesehatan.',
        ),
        findsOneWidget,
      );

      // 2. Tap "Lihat Riwayat" -> opens SkriningRiwayatScreen
      await tester.tap(find.text('Lihat Riwayat'));
      await tester.pumpAndSettle();

      expect(find.byType(SkriningRiwayatScreen), findsOneWidget);
      expect(find.text('Riwayat Skrining'), findsOneWidget);
      // Latest item should be at the top
      expect(find.text('Hasil skrining : Stadium Awal'), findsWidgets);
    });

    testWidgets('SkriningHasilScreen renders Stadium Awal correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SkriningHasilScreen(
            berisiko: false,
            tanggal: DateTime(2026, 10, 17),
            nama: 'Carmenita Lestari',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hasil Skrining Kanker Payudara'), findsOneWidget);
      expect(find.text('Hasil Pelaksanaan\nSkrining Kesehatan'), findsOneWidget);
      expect(
        find.text(
          'Berdasarkan hasil pengisian pertanyaan skrining kesehatan yang telah Anda lakukan',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Saat ini Anda memiliki tanda atau faktor risiko kanker payudara yang mengarah pada stadium awal.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Segera lakukan pemeriksaan lanjutan ke fasilitas kesehatan terdekat agar dapat ditangani sedini mungkin. Tetap tenang, deteksi dini memberi peluang kesembuhan yang lebih baik. Tetaplah melakukan pemeriksaan payudara sendiri (SADARI) setiap bulan.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Hasil ini merupakan skrining awal dan bukan diagnosis. Diagnosis pasti hanya dapat ditegakkan oleh tenaga kesehatan.',
        ),
        findsOneWidget,
      );
      expect(find.text('Stadium Awal'), findsOneWidget);

      // Verify badge color is orange #F29F05
      final badgeContainer = tester.widget<Container>(
        find.ancestor(
          of: find.text('Stadium Awal'),
          matching: find.byType(Container),
        ).first,
      );
      final decoration = badgeContainer.decoration as BoxDecoration;
      expect(decoration.color, const Color(0xFFF29F05));
    });

    testWidgets('SkriningHasilScreen renders Stadium Lanjut correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SkriningHasilScreen(
            berisiko: true,
            tanggal: DateTime(2026, 10, 17),
            nama: 'Carmenita Lestari',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hasil Skrining Kanker Payudara'), findsOneWidget);
      expect(find.text('Hasil Pelaksanaan\nSkrining Kesehatan'), findsOneWidget);
      expect(
        find.text(
          'Berdasarkan hasil pengisian pertanyaan skrining kesehatan yang telah Anda lakukan',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Saat ini Anda memiliki tanda atau faktor risiko kanker payudara yang mengarah pada stadium lanjut.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Segera periksakan diri ke dokter atau fasilitas kesehatan terdekat untuk pemeriksaan dan penanganan lebih lanjut. Tetap tenang dan jangan menunda, semakin cepat diperiksa, semakin besar peluang mendapatkan penanganan yang tepat.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Hasil ini merupakan skrining awal dan bukan diagnosis. Diagnosis pasti hanya dapat ditegakkan oleh tenaga kesehatan.',
        ),
        findsOneWidget,
      );
      expect(find.text('Stadium Lanjut'), findsOneWidget);

      // Verify badge color is red #D93A3A
      final badgeContainer = tester.widget<Container>(
        find.ancestor(
          of: find.text('Stadium Lanjut'),
          matching: find.byType(Container),
        ).first,
      );
      final decoration = badgeContainer.decoration as BoxDecoration;
      expect(decoration.color, const Color(0xFFD93A3A));

      // Verify Scaffold has headerPink background #E4A0A0
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, const Color(0xFFE4A0A0));
    });

    testWidgets(
        'SkriningHeaderLayout structure has pink background and rounded white sheet',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SkriningHasilScreen(
            berisiko: false,
            tanggal: DateTime(2026, 10, 17),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, const Color(0xFFE4A0A0));

      // Verify header title "Skrining"
      expect(find.text('Skrining'), findsOneWidget);
    });
  });
}
