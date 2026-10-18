import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:b_care/screens/skrining_pertanyaan_screen.dart';
import 'package:b_care/screens/skrining_hasil_screen.dart';
import 'package:b_care/services/skrining_service.dart';

import 'package:b_care/services/skrining_api_service.dart';

class FakeSkriningApiService extends SkriningApiService {
  final int returnCode;
  FakeSkriningApiService([this.returnCode = 1]);

  @override
  Future<int> prediksi(Map<String, dynamic> data) async {
    return returnCode;
  }
}

void main() {
  group('Skrining 12 Pertanyaan Redesign Tests', () {
    testWidgets('Renders all 12 questions with SkriningScaffold, validates inputs, and verifies Q11 and Q12 storage',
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
          child: MaterialApp(
            home: SkriningPertanyaanScreen(
              beratBadan: 50,
              tinggiBadan: 160,
              nilaiIMT: 19.53,
              apiService: FakeSkriningApiService(1),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Q1: Header "Skrining", Progress "1/12", "Informasi IMT", "Skrining Kanker Payudara"
      expect(find.text('Skrining'), findsOneWidget);
      expect(find.text('1/12'), findsOneWidget);
      expect(find.text('Informasi IMT'), findsOneWidget);
      expect(find.text('Tinggi Badan'), findsOneWidget);
      expect(find.text('160 cm'), findsOneWidget);
      expect(find.text('Berat Badan'), findsOneWidget);
      expect(find.text('50 kg'), findsOneWidget);
      expect(find.text('Indeks Masa Tubuh'), findsOneWidget);
      expect(find.text('19,5'), findsOneWidget);
      expect(find.text('Keterangan'), findsOneWidget);
      expect(find.text('Normal'), findsOneWidget);
      expect(find.text('Skrining Kanker Payudara'), findsOneWidget);

      // Button initially disabled outline "Lanjut"
      expect(find.widgetWithText(OutlinedButton, 'Lanjut'), findsOneWidget);

      // Invalid age (e.g. 0 or 150)
      await tester.enterText(find.byType(TextField), '0');
      await tester.pump();
      expect(find.widgetWithText(OutlinedButton, 'Lanjut'), findsOneWidget);

      // Valid age 30 -> button becomes active ElevatedButton "Lanjut"
      await tester.enterText(find.byType(TextField), '30');
      await tester.pump();
      expect(find.widgetWithText(ElevatedButton, 'Lanjut'), findsOneWidget);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Lanjut'));
      await tester.pumpAndSettle();

      // Q2 to Q10: Select "Ya" on Q5 so Q11 and Q12 are reached
      for (int q = 2; q <= 10; q++) {
        expect(find.text('$q/12'), findsOneWidget);
        // Verify IMT is NOT shown on questions 2-10
        expect(find.text('Informasi IMT'), findsNothing);

        // Before selection, button is OutlinedButton "Lanjut"
        expect(find.widgetWithText(OutlinedButton, 'Lanjut'), findsOneWidget);

        if (q == 5) {
          await tester.tap(find.text('Ya'));
        } else {
          await tester.tap(find.text('Tidak'));
        }
        await tester.pump();

        // After selection, button is ElevatedButton "Lanjut"
        expect(find.widgetWithText(ElevatedButton, 'Lanjut'), findsOneWidget);
        await tester.tap(find.widgetWithText(ElevatedButton, 'Lanjut'));
        await tester.pumpAndSettle();
      }

      // Q11: "11/12", Kelainan pada payudara (unilateral/bilateral)
      expect(find.text('11/12'), findsOneWidget);
      expect(
        find.text(
          '11. Apakah terdapat kelainan pada payudara? Jika ya, pada sisi mana kelainan tersebut ditemukan?',
        ),
        findsOneWidget,
      );
      expect(find.text('Salah satu payudara (unilateral)'), findsOneWidget);
      expect(find.text('Kedua payudara (bilateral)'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Lanjut'), findsOneWidget);

      // Select "Kedua payudara (bilateral)"
      await tester.tap(find.text('Kedua payudara (bilateral)'));
      await tester.pump();
      expect(find.widgetWithText(ElevatedButton, 'Lanjut'), findsOneWidget);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Lanjut'));
      await tester.pumpAndSettle();

      // Q12: "12/12", Benjolan (ukuran)
      expect(find.text('12/12'), findsOneWidget);
      expect(
        find.text(
          '12. Apakah terdapat benjolan? Jika ya, seberapa besar ukuran benjolan yang Anda rasakan pada payudara?',
        ),
        findsOneWidget,
      );
      expect(find.text('≤ 2 cm'), findsOneWidget);
      expect(find.text('> 2 cm ≤ 5 cm'), findsOneWidget);
      expect(find.text('> 5 cm'), findsOneWidget);

      // On Q12 before answer: OutlinedButton "Lanjut"
      expect(find.widgetWithText(OutlinedButton, 'Lanjut'), findsOneWidget);

      // Select "> 2 cm ≤ 5 cm"
      await tester.tap(find.text('> 2 cm ≤ 5 cm'));
      await tester.pump();

      // On Q12 after answer: ElevatedButton "Simpan" with green style
      expect(find.widgetWithText(ElevatedButton, 'Simpan'), findsOneWidget);

      // Tap "Simpan" -> navigates to SkriningHasilScreen
      await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan'));
      await tester.pumpAndSettle();

      expect(find.byType(SkriningHasilScreen), findsOneWidget);

      // Verify the saved answers for Q11 and Q12 in skriningService
      final riwayat = skriningService.daftarRiwayat.first;
      expect(riwayat.jawaban[1], '30');
      expect(riwayat.jawaban[5], 'Ya');
      expect(riwayat.jawaban[11], 'Bilateral');
      expect(riwayat.jawaban[12], '2-5');
      expect(riwayat.berisiko, isTrue);
    });
  });
}
