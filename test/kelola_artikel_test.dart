import 'package:b_care/data/artikel_data.dart';
import 'package:b_care/models/artikel_model.dart';
import 'package:b_care/screens/artikel_pratinjau_screen.dart';
import 'package:b_care/screens/artikel_screen.dart';
import 'package:b_care/screens/kelola_artikel_screen.dart';
import 'package:b_care/services/artikel_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  group('1. ArtikelModel & Data Dummy Tests', () {
    test('Model fields and copyWith work properly', () {
      const model = ArtikelModel(
        id: 'TEST-1',
        gambar: 'assets/images/sample.png',
        kategori: 'Ilmiah',
        judul: 'Judul Uji',
        tanggal: '01 Januari 2026',
        waktuBaca: '10.00 WIB',
        isiKonten: 'Konten uji coba',
        penulis: 'Penulis Uji',
        ditinjauOleh: 'Dokter Uji',
        status: 'Draft',
        gambarDariFile: false,
      );

      expect(model.id, 'TEST-1');
      expect(model.status, 'Draft');
      expect(model.gambarDariFile, false);

      final updated = model.copyWith(status: 'Dipublikasikan', gambarDariFile: true);
      expect(updated.id, 'TEST-1');
      expect(updated.status, 'Dipublikasikan');
      expect(updated.gambarDariFile, true);
    });

    test('Initial 6 articles have exact requested statuses', () {
      expect(artikelList.length, 6);
      expect(artikelList[0].status, 'Ditolak');
      expect(artikelList[1].status, 'Draft');
      expect(artikelList[2].status, 'Draft');
      expect(artikelList[3].status, 'Dipublikasikan');
      expect(artikelList[4].status, 'Dipublikasikan');
      expect(artikelList[5].status, 'Draft');
    });
  });

  group('2. ArtikelService Tests', () {
    test('Service operations (tambah, update, hapus, ubahStatus)', () {
      final service = ArtikelService();
      expect(service.daftarArtikel.length, 6);
      expect(service.artikelDipublikasikan.length, 2);

      // Tambah
      const baru = ArtikelModel(
        id: 'ART-NEW',
        gambar: 'assets/images/artikel_header.png',
        kategori: 'Kategori',
        judul: 'Artikel Baru',
        tanggal: '10 Oktober 2026',
        waktuBaca: '05.00 WIB',
        isiKonten: 'Isi baru',
        penulis: 'Admin',
        status: 'Draft',
      );
      service.tambahArtikel(baru);
      expect(service.daftarArtikel.length, 7);
      expect(service.findById('ART-NEW'), isNotNull);

      // Ubah Status
      service.ubahStatus('ART-NEW', 'Dipublikasikan');
      expect(service.findById('ART-NEW')!.status, 'Dipublikasikan');
      expect(service.artikelDipublikasikan.length, 3);

      // Update
      service.updateArtikel(baru.copyWith(judul: 'Judul Baru Diperbarui'));
      expect(service.findById('ART-NEW')!.judul, 'Judul Baru Diperbarui');

      // Hapus
      service.hapusArtikel('ART-NEW');
      expect(service.daftarArtikel.length, 6);
      expect(service.findById('ART-NEW'), isNull);
    });
  });

  group('3. KelolaArtikelScreen UI Tests', () {
    Widget createWidgetUnderTest({ArtikelService? service}) {
      return ChangeNotifierProvider<ArtikelService>(
        create: (_) => service ?? ArtikelService(),
        child: const MaterialApp(
          home: KelolaArtikelScreen(),
        ),
      );
    }

    testWidgets('Renders app bar, search bar, chips, and article cards', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('Kelola Artikel'), findsOneWidget);
      expect(find.text('Cari judul artikel....'), findsOneWidget);

      expect(find.text('Semua'), findsOneWidget);
      expect(find.text('Draft'), findsWidgets);
      expect(find.text('Dipublikasikan'), findsWidgets);
      expect(find.text('Ditolak'), findsWidgets);

      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('Filter search works real-time', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Search 'duduk'
      await tester.enterText(find.byType(TextField), 'duduk');
      await tester.pumpAndSettle();

      expect(find.text('Terlalu Lama Duduk Bisa Picu Kanker? Kok Bisa'), findsOneWidget);
      expect(find.text('5 Tahap Stadium Kanker Payudara dan Pengobatannya'), findsNothing);

      // Non-existent search
      await tester.enterText(find.byType(TextField), 'tidak_ada_judul_seperti_ini');
      await tester.pumpAndSettle();

      expect(find.text('Artikel tidak ditemukan'), findsOneWidget);
    });

    testWidgets('Filter chip works', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Tap 'Ditolak' chip (first InkWell containing 'Ditolak', the other is on the card)
      await tester.tap(find.widgetWithText(InkWell, 'Ditolak').first);
      await tester.pumpAndSettle();

      expect(find.text('5 Tahap Stadium Kanker Payudara dan Pengobatannya'), findsOneWidget);
      expect(find.text('Terlalu Lama Duduk Bisa Picu Kanker? Kok Bisa'), findsNothing);
    });

    testWidgets('Delete dialog and action works', (tester) async {
      final service = ArtikelService();
      await tester.pumpWidget(createWidgetUnderTest(service: service));
      await tester.pumpAndSettle();

      // Find first delete icon
      final deleteBtn = find.byIcon(Icons.delete_outline_rounded);
      expect(deleteBtn, findsWidgets);

      await tester.tap(deleteBtn.first);
      await tester.pumpAndSettle();

      expect(find.text('Hapus artikel ini?'), findsOneWidget);
      expect(find.text('Batal'), findsOneWidget);
      expect(find.text('Hapus'), findsOneWidget);

      // Tap 'Hapus'
      await tester.tap(find.widgetWithText(ElevatedButton, 'Hapus'));
      await tester.pumpAndSettle();

      expect(find.text('Artikel dihapus'), findsOneWidget);
      expect(service.daftarArtikel.length, 5);
    });
  });

  group('4. User Side ArtikelScreen Test', () {
    testWidgets('Displays only published articles from ArtikelService', (tester) async {
      final service = ArtikelService();
      await tester.pumpWidget(
        ChangeNotifierProvider<ArtikelService>.value(
          value: service,
          child: const MaterialApp(
            home: ArtikelScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initially only 2 published articles
      expect(find.text('Benarkah Kanker Payudara di Usia Muda Lebih Ganas? Ini Faktanya'), findsOneWidget);
      expect(find.text('Tak Bergejala Bukan Berarti Aman, Kenali Risiko Kanker pada Perempuan'), findsOneWidget);
      expect(find.text('5 Tahap Stadium Kanker Payudara dan Pengobatannya'), findsNothing);
      expect(find.text('Terlalu Lama Duduk Bisa Picu Kanker? Kok Bisa'), findsNothing);

      // Now publish another article
      service.ubahStatus('ART-002', 'Dipublikasikan');
      await tester.pumpAndSettle();

      expect(find.text('Terlalu Lama Duduk Bisa Picu Kanker? Kok Bisa'), findsOneWidget);
    });
  });

  group('5. ArtikelPratinjauScreen Tests', () {
    testWidgets('Shows Publikasikan button if Draft, hides if Dipublikasikan', (tester) async {
      final draft = artikelList[1]; // Draft
      final service = ArtikelService();

      await tester.pumpWidget(
        ChangeNotifierProvider<ArtikelService>.value(
          value: service,
          child: MaterialApp(
            home: ArtikelPratinjauScreen(artikel: draft),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pratinjau Artikel'), findsOneWidget);
      expect(find.text('Kembali'), findsOneWidget);
      expect(find.text('Publikasikan'), findsOneWidget);

      // Now test published article
      final published = artikelList[3]; // Dipublikasikan
      await tester.pumpWidget(
        ChangeNotifierProvider<ArtikelService>.value(
          value: service,
          child: MaterialApp(
            home: ArtikelPratinjauScreen(artikel: published),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kembali'), findsOneWidget);
      expect(find.text('Publikasikan'), findsNothing);
    });
  });
}
