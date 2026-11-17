import 'package:b_care/admin/admin_beranda_screen.dart';
import 'package:b_care/data/pasien_skrining_data.dart';
import 'package:b_care/models/artikel_model.dart';
import 'package:b_care/models/skrining_model.dart';
import 'package:b_care/models/user_model.dart';
import 'package:b_care/providers/post_provider.dart';
import 'package:b_care/services/artikel_service.dart';
import 'package:b_care/services/pasien_skrining_service.dart';
import 'package:b_care/services/preference_service.dart';
import 'package:b_care/services/skrining_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSkriningRepository extends SkriningRepository {
  final List<SkriningPasien> data;
  _FakeSkriningRepository(this.data);

  @override
  Stream<List<SkriningPasien>> streamSemuaPasien() => Stream.value(data);
}

void main() {
  late ArtikelService artikelService;
  late PostProvider postProvider;
  late _FakeSkriningRepository fakeSkriningRepository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'bcare_is_logged_in': true,
      'bcare_user_role': 'admin',
      'bcare_user_email': 'admin12345@gmail.com',
    });
    await PreferenceService.instance.updateUser(
      const UserModel(
        firstName: 'Ayu',
        lastName: 'Rahma',
        email: 'admin12345@gmail.com',
        screeningHistoryCount: 0,
        latestBmi: 21.0,
        role: 'admin',
      ),
    );
    artikelService = ArtikelService();
    postProvider = PostProvider();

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
    fakeSkriningRepository = _FakeSkriningRepository(dummySkrining);
  });

  Widget buildTestWidget() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ArtikelService>.value(value: artikelService),
        ChangeNotifierProvider<PostProvider>.value(value: postProvider),
      ],
      child: MaterialApp(
        home: AdminBerandaScreen(repository: fakeSkriningRepository),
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

      // 2. Kartu Statistik Utama (dihitung dinamis dari bulan berjalan)
      expect(find.text('${PasienSkriningService.instance.countBulanIni}'), findsOneWidget);
      expect(find.text('Pasien Skrining Bulan Ini'), findsOneWidget);

      // 3. Dua Kartu Statistik Kecil (dinamis dari service)
      expect(find.text('${artikelService.jumlahDipublikasikan}'), findsOneWidget);
      expect(find.text('Artikel Edukasi Terbit'), findsOneWidget);

      expect(find.text('${postProvider.jumlahPostingan}'), findsOneWidget);
      expect(find.text('Postingan Komunitas'), findsOneWidget);

      // Pastikan tidak ada angka hardcode 32 atau 86 yang tampil
      expect(find.text('32'), findsNothing);
      expect(find.text('86'), findsNothing);
    });

    testWidgets('Kartu Statistik Kecil bereaksi saat data artikel & postingan berubah', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final initialArtikelCount = artikelService.jumlahDipublikasikan;
      final initialPostCount = postProvider.jumlahPostingan;

      expect(find.text('$initialArtikelCount'), findsOneWidget);
      expect(find.text('$initialPostCount'), findsOneWidget);

      // Tambah artikel dengan status Dipublikasikan -> angka bertambah
      artikelService.tambahArtikel(
        const ArtikelModel(
          id: 'test_artikel_1',
          gambar: 'assets/images/default.png',
          kategori: 'Edukasi',
          judul: 'Artikel Baru',
          tanggal: '10 Nov 2026',
          waktuBaca: '3 menit',
          isiKonten: 'Konten baru',
          penulis: 'Admin',
          status: 'Dipublikasikan',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('${initialArtikelCount + 1}'), findsOneWidget);

      // Ubah status jadi Draft -> angka berkurang
      artikelService.ubahStatus('test_artikel_1', 'Draft');
      await tester.pumpAndSettle();
      expect(find.text('$initialArtikelCount'), findsOneWidget);

      // Hapus postingan -> angka postingan berkurang
      final firstPostId = postProvider.daftarPostingan.first.id;
      await postProvider.hapusPostingan(firstPostId);
      await tester.pumpAndSettle();
      expect(find.text('${initialPostCount - 1}'), findsOneWidget);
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

      expect(find.textContaining('Hasil : Stadium Awal'), findsNWidgets(3));
      expect(find.textContaining('Hasil : Stadium Lanjut'), findsNWidgets(2));
    });

    testWidgets('Bottom Navigation Bar verification', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Beranda'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);
    });
  });
}
