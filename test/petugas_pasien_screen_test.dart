import 'package:b_care/data/pasien_skrining_data.dart';
import 'package:b_care/models/skrining_model.dart';
import 'package:b_care/screens/petugas_pasien_detail_screen.dart';
import 'package:b_care/screens/petugas_pasien_screen.dart';
import 'package:b_care/services/auth_session.dart';
import 'package:b_care/services/skrining_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSkriningRepository extends SkriningRepository {
  final List<SkriningPasien> data;
  _FakeSkriningRepository(this.data);

  @override
  Stream<List<SkriningPasien>> streamSemuaPasien() => Stream.value(data);
}

void main() {
  group('PasienSkriningModel & Data Dummy Test', () {
    test('Dummy data contains exactly 5 patients with date 03-02-2026', () {
      expect(pasienSkriningDummyList.length, 5);

      for (final p in pasienSkriningDummyList) {
        expect(p.tanggalFormatted, '03-02-2026');
        expect(p.jawaban.length, 12);
      }

      // Check specific patients and their risk statuses
      final carmenita = pasienSkriningDummyList[0];
      expect(carmenita.nama, 'Carmenita Lestari');
      expect(carmenita.berisiko, false);
      expect(carmenita.statusText, 'Tidak berisiko');
      for (int i = 2; i <= 10; i++) {
        expect(carmenita.jawaban[i], 'Tidak');
      }

      final dewi = pasienSkriningDummyList[1];
      expect(dewi.nama, 'Dewi Anggraeni');
      expect(dewi.berisiko, true);
      expect(dewi.statusText, 'Berisiko');
      // Has at least one 'Ya' in Q2-Q9
      final dewiHasYa = [2, 3, 4, 5, 6, 7, 8, 9].any((q) => dewi.jawaban[q] == 'Ya');
      expect(dewiHasYa, isTrue);

      final ratna = pasienSkriningDummyList[2];
      expect(ratna.nama, 'Ratna Sari');
      expect(ratna.berisiko, false);

      final yuni = pasienSkriningDummyList[3];
      expect(yuni.nama, 'Yuni Kartika');
      expect(yuni.berisiko, false);

      final siti = pasienSkriningDummyList[4];
      expect(siti.nama, 'Siti Rahma');
      expect(siti.berisiko, true);
      final sitiHasYa = [2, 3, 4, 5, 6, 7, 8, 9].any((q) => siti.jawaban[q] == 'Ya');
      expect(sitiHasYa, isTrue);
    });
  });

  group('PetugasPasienScreen Widget Tests', () {
    late _FakeSkriningRepository fakeRepository;

    setUp(() {
      final dummySkrining = pasienSkriningDummyList.map((p) {
        return SkriningPasien(
          uid: p.id,
          riwayat: SkriningRiwayat(
            id: p.id,
            nama: p.nama,
            tanggal: p.tanggal,
            berisiko: p.berisiko,
            jawaban: {
              ...p.jawaban,
              1: p.usia.toString(),
            },
            beratBadan: p.beratBadan,
            tinggiBadan: p.tinggiBadan,
            nilaiIMT: p.imt,
          ),
        );
      }).toList();
      fakeRepository = _FakeSkriningRepository(dummySkrining);
    });

    Widget createWidgetUnderTest() {
      return MaterialApp(
        home: PetugasPasienScreen(repository: fakeRepository),
      );
    }

    testWidgets('Displays pill app bar, search bar, chips, and initial list', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Check title in app bar
      expect(find.text('Riwayat Skrining'), findsOneWidget);

      // Check search bar hint
      expect(find.text('Cari nama pasien...'), findsOneWidget);

      // Check 3 filter chips
      expect(find.text('Semua'), findsOneWidget);
      expect(find.text('Stadium Awal'), findsOneWidget);
      expect(find.text('Stadium Lanjut'), findsWidgets);

      // Check initial patients displayed
      expect(find.text('Carmenita Lestari'), findsOneWidget);
      expect(find.text('Dewi Anggraeni'), findsOneWidget);
      expect(find.text('Ratna Sari'), findsOneWidget);
      expect(find.text('Yuni Kartika'), findsOneWidget);

      // Drag up to reveal Siti Rahma
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.text('Siti Rahma'), findsOneWidget);
    });

    testWidgets('Real-time search filtering works', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Enter search query
      await tester.enterText(find.byType(TextField), 'dewi');
      await tester.pumpAndSettle();

      expect(find.text('Dewi Anggraeni'), findsOneWidget);
      expect(find.text('Carmenita Lestari'), findsNothing);
      expect(find.text('Ratna Sari'), findsNothing);

      // Non-existent search
      await tester.enterText(find.byType(TextField), 'zzzzzz');
      await tester.pumpAndSettle();

      expect(find.text('Pasien tidak ditemukan'), findsOneWidget);
    });

    testWidgets('Chip filtering works and combines with search', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Tap 'Stadium Lanjut' chip
      await tester.tap(find.widgetWithText(InkWell, 'Stadium Lanjut').first);
      await tester.pumpAndSettle();

      // Stadium Lanjut should show Dewi and Siti
      expect(find.text('Dewi Anggraeni'), findsOneWidget);
      expect(find.text('Siti Rahma'), findsOneWidget);
      expect(find.text('Carmenita Lestari'), findsNothing);

      // Now search 'Siti' while 'Stadium Lanjut' is active
      await tester.enterText(find.byType(TextField), 'siti');
      await tester.pumpAndSettle();

      expect(find.text('Siti Rahma'), findsOneWidget);
      expect(find.text('Dewi Anggraeni'), findsNothing);

      // Tap 'Stadium Awal' chip with search 'siti' -> Empty
      await tester.tap(find.widgetWithText(InkWell, 'Stadium Awal'));
      await tester.pumpAndSettle();

      expect(find.text('Pasien tidak ditemukan'), findsOneWidget);
    });

    testWidgets('Navigation to PetugasPasienDetailScreen works', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Tap first "Lihat Detail" button
      final detailButtons = find.widgetWithText(ElevatedButton, 'Lihat Detail');
      expect(detailButtons, findsWidgets);

      await tester.tap(detailButtons.first);
      await tester.pumpAndSettle();

      // Check detail screen opened
      expect(find.text('Detail Skrining'), findsOneWidget);
      expect(find.text('Carmenita Lestari'), findsOneWidget);
      expect(find.textContaining('Informasi IMT'), findsOneWidget);
      expect(find.textContaining('Jawaban Kuesioner'), findsOneWidget);
      expect(find.text('Stadium Awal'), findsOneWidget);
    });
  });

  group('PetugasPasienDetailScreen Widget Tests', () {
    testWidgets('Displays correct content for Berisiko patient', (tester) async {
      final dewi = pasienSkriningDummyList[1]; // Dewi Anggraeni, Berisiko
      await tester.pumpWidget(
        MaterialApp(
          home: PetugasPasienDetailScreen(pasien: dewi),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dewi Anggraeni'), findsOneWidget);
      expect(find.text('Stadium Lanjut'), findsOneWidget);
      expect(
        find.text(
          'Segera periksakan diri ke dokter atau fasilitas kesehatan terdekat untuk pemeriksaan dan penanganan lebih lanjut. Tetap tenang dan jangan menunda, semakin cepat diperiksa, semakin besar peluang mendapatkan penanganan yang tepat.',
        ),
        findsOneWidget,
      );
      expect(find.text('42 Tahun'), findsWidgets);
      expect(find.text('68 kg'), findsOneWidget);
      expect(find.text('155 cm'), findsOneWidget);
    });
  });
}
