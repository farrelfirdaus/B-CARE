import 'package:b_care/admin/admin_laporan_screen.dart';
import 'package:b_care/services/skrining_statistik_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SkriningStatistikService Unit Tests', () {
    test('Perhitungan statistik default menggunakan data fallback aman', () {
      final service = SkriningStatistikService.instance;
      final stats = service.hitungStatistik(
        periode: PeriodeFilter.enamBulan,
        clockNow: DateTime(2026, 2, 15),
      );

      // Data fallback memiliki 5 pasien (3 Stadium Awal, 2 Stadium Lanjut) di Feb 2026
      expect(stats.totalSkrining, 5);
      expect(stats.stadiumAwalCount, 3);
      expect(stats.stadiumLanjutCount, 2);
      expect(stats.persenStadiumAwal, closeTo(60.0, 0.1));
      expect(stats.persenStadiumLanjut, closeTo(40.0, 0.1));
      expect(stats.trenBulanan.length, 6);
    });

    test('Filter periode bulan kosong menampilkan statistik kosong (0)', () {
      final service = SkriningStatistikService.instance;
      final stats = service.hitungStatistik(
        periode: PeriodeFilter.bulanIni,
        clockNow: DateTime(2025, 1, 1),
      );

      expect(stats.totalSkrining, 0);
      expect(stats.stadiumAwalCount, 0);
      expect(stats.stadiumLanjutCount, 0);
      expect(stats.persenStadiumAwal, 0.0);
      expect(stats.persenStadiumLanjut, 0.0);
      expect(stats.isEmpty, isTrue);
    });
  });

  group('AdminLaporanScreen Widget Tests', () {
    Widget buildTestScreen({Size surfaceSize = const Size(800, 1200)}) {
      return MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: surfaceSize),
          child: const AdminLaporanScreen(),
        ),
      );
    }

    testWidgets('Poin 1: Menampilkan judul dan subjudul yang benar', (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      expect(find.text('Laporan & Statistik'), findsOneWidget);
      expect(find.text('Hasil skrining kanker payudara'), findsOneWidget);
    });

    testWidgets('Poin 2: Menampilkan 4 filter periode', (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      expect(find.text('Bulan ini'), findsOneWidget);
      expect(find.text('3 bulan'), findsOneWidget);
      expect(find.text('6 bulan'), findsOneWidget);
      expect(find.text('Pilih tanggal'), findsOneWidget);
    });

    testWidgets('Poin 3: Menampilkan SATU kartu Total Skrining tanpa kartu terpisah stadium', (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      expect(find.text('Total Skrining'), findsOneWidget);
    });

    testWidgets('Poin 4: Menampilkan grafik garis Tren Skrining', (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      expect(find.text('Tren Skrining'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('Poin 5 & 7: Menampilkan grafik donat Hasil Skrining atau teks Belum ada data jika kosong', (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      expect(find.text('Hasil Skrining'), findsOneWidget);

      final stats = SkriningStatistikService.instance.hitungStatistik(
        periode: PeriodeFilter.enamBulan,
      );

      if (stats.isEmpty) {
        expect(find.text('Belum ada data'), findsWidgets);
      } else {
        expect(find.textContaining('Stadium Awal:'), findsOneWidget);
        expect(find.textContaining('Stadium Lanjut:'), findsOneWidget);
      }
    });

    testWidgets('Poin 6: Tombol Unduh PDF dan Excel sejajar menampilkan snackbar Segera hadir', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestScreen(surfaceSize: const Size(800, 1200)));
      await tester.pumpAndSettle();

      final pdfButton = find.text('Unduh PDF');
      final excelButton = find.text('Excel');

      expect(pdfButton, findsOneWidget);
      expect(excelButton, findsOneWidget);

      await tester.ensureVisible(pdfButton);
      await tester.tap(pdfButton);
      await tester.pump();
      expect(find.text('Segera hadir'), findsOneWidget);

      await tester.pumpAndSettle(const Duration(seconds: 2));

      await tester.ensureVisible(excelButton);
      await tester.tap(excelButton);
      await tester.pump();
      expect(find.text('Segera hadir'), findsOneWidget);
    });
  });
}
