
import 'package:b_care/admin/admin_beranda_screen.dart';
import 'package:b_care/data/pasien_skrining_data.dart';
import 'package:b_care/models/artikel_model.dart';
import 'package:b_care/models/skrining_model.dart';
import 'package:b_care/models/user_model.dart';
import 'package:b_care/providers/post_provider.dart';
import 'package:b_care/services/artikel_service.dart';
import 'package:b_care/services/community_service.dart';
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
  Stream<List<SkriningPasien>> streamSemuaPasien() {
    return Stream.value(data);
  }
}

void main() {
  late ArtikelService artikelService;
  late CommunityService communityService;
  late PostProvider postProvider;
  late _FakeSkriningRepository fakeSkriningRepository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'bcare_is_logged_in': true,
      'bcare_user_role': 'admin',
      'bcare_user_email': 'admin12345@gmail.com',
      'bcare_user_first_name': 'Admin',
      'bcare_user_last_name': 'B-CARE',
    });

    await PreferenceService.instance.updateUser(
      const UserModel(
        firstName: 'Admin',
        lastName: 'B-CARE',
        email: 'admin12345@gmail.com',
        screeningHistoryCount: 0,
        latestBmi: 21.0,
        role: 'admin',
      ),
    );

    artikelService = ArtikelService();
    communityService = CommunityService();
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

    fakeSkriningRepository =
        _FakeSkriningRepository(dummySkrining);
  });

  Widget buildTestWidget() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ArtikelService>.value(
          value: artikelService,
        ),
        ChangeNotifierProvider<CommunityService>.value(
          value: communityService,
        ),
        ChangeNotifierProvider<PostProvider>.value(
          value: postProvider,
        ),
      ],
      child: MaterialApp(
        home: AdminBerandaScreen(
          repository: fakeSkriningRepository,
        ),
      ),
    );
  }

  group('AdminBerandaScreen Widget Tests', () {
    testWidgets(
      'Header Dashboard and Admin Identity Verification',
      (tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        // Verify Header
        expect(
          find.text('Selamat Datang di Dashboard Admin'),
          findsOneWidget,
        );
        expect(
          find.byIcon(Icons.notifications_outlined),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '4 Kartu Statistik Utama Verification',
      (tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        // Verify metric cards
        expect(find.text('Total Pengguna'), findsOneWidget);
        expect(find.text('Total Skrining'), findsOneWidget);
        expect(find.text('Perlu Ditinjau'), findsOneWidget);
        expect(find.text('Artikel Edukasi'), findsOneWidget);

        // Verify reactive article count
        final currentArticles =
            artikelService.jumlahDipublikasikan;
        expect(find.text('$currentArticles'), findsWidgets);

        // Tambah artikel
        artikelService.tambahArtikel(
          const ArtikelModel(
            id: 'art_test_99',
            judul: 'Deteksi Dini Mandiri',
            kategori: 'Edukasi',
            tanggal: '16 Nov 2026',
            status: 'Dipublikasikan',
            isiKonten: 'Konten pengujian',
            gambar: '',
            penulis: 'Admin',
            waktuBaca: '4 menit',
          ),
        );

        await tester.pumpAndSettle();
        expect(
          find.text('${currentArticles + 1}'),
          findsWidgets,
        );
      },
    );

    testWidgets(
      'Tren Skrining and Distribusi AI Verification',
      (tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        // Tren Skrining Section
        expect(find.text('Tren Skrining AI'), findsOneWidget);
        expect(find.text('Mgg'), findsOneWidget);
        expect(find.text('Bln'), findsOneWidget);
        expect(find.text('Thn'), findsOneWidget);

        // Distribusi Hasil Skrining AI Section
        expect(
          find.text('Distribusi Hasil Skrining AI'),
          findsOneWidget,
        );
        expect(find.text('Stadium Awal'), findsOneWidget);
        expect(find.text('Stadium Lanjut'), findsOneWidget);
      },
    );

    testWidgets(
      'Menu Akses Cepat 6 items verification',
      (tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        expect(find.text('Menu Akses Cepat'), findsOneWidget);

        expect(find.text('Manajemen\nPengguna'), findsOneWidget);
        expect(find.text('Data Pasien\nSkrining'), findsOneWidget);
        expect(find.text('Hasil\nSkrining AI'), findsOneWidget);
        expect(find.text('Manajemen\nEdukasi'), findsOneWidget);
        expect(find.text('Manajemen\nKomunitas'), findsOneWidget);
        expect(find.text('Laporan &\nStatistik'), findsOneWidget);
      },
    );

    testWidgets(
      'Perlu Ditinjau dan Aktivitas Terbaru Verification',
      (tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        expect(find.text('Perlu Ditinjau'), findsWidgets);
        expect(find.text('Aktivitas Terbaru'), findsOneWidget);
        expect(find.text('Lihat Semua'), findsOneWidget);
      },
    );

    testWidgets(
      'Bottom Navigation Bar verification',
      (tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        expect(find.text('Beranda'), findsOneWidget);
        expect(find.text('Profil'), findsOneWidget);
      },
    );
  });
}
