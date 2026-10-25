import 'package:b_care/models/community_report.dart';
import 'package:b_care/models/post_model.dart';
import 'package:b_care/screens/kelola_komunitas_screen.dart';
import 'package:b_care/screens/laporan_detail_screen.dart';
import 'package:b_care/services/community_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  group('1. PostModel Unit Tests', () {
    test('Default PostModel has empty alasanLaporan and dilaporkan is false', () {
      final post = PostModel(
        id: 'test_1',
        namaPengguna: 'carmenitalestari',
        isiCerita: 'Ini cerita uji coba',
      );

      expect(post.alasanLaporan, isEmpty);
      expect(post.dilaporkan, isFalse);
      expect(post.jumlahLaporan, 0);
      expect(post.namaPengguna, 'carmenitalestari');
      expect(post.isiCerita, 'Ini cerita uji coba');
    });

    test('PostModel with alasanLaporan has dilaporkan = true and correct jumlahLaporan', () {
      final post = PostModel(
        id: 'test_2',
        namaPengguna: 'carmenitalestari',
        isiCerita: 'Cerita dilaporkan',
        alasanLaporan: [
          'Berpotensi menyesatkan terkait saran medis',
          'Berpotensi menyesatkan terkait saran medis',
        ],
      );

      expect(post.alasanLaporan.length, 2);
      expect(post.dilaporkan, isTrue);
      expect(post.jumlahLaporan, 2);
    });

    test('PostModel copyWith handles alasanLaporan properly', () {
      final post = PostModel(
        id: 'test_3',
        namaPengguna: 'carmenitalestari',
        isiCerita: 'Cerita uji coba',
      );

      final reported = post.copyWith(alasanLaporan: ['Alasan 1']);
      expect(reported.dilaporkan, isTrue);
      expect(reported.alasanLaporan.length, 1);
    });
  });

  /// Helper: buat CommunityService dengan 2 laporan pending untuk post_carmenita_1
  CommunityService _makeServiceWithReports() {
    return CommunityService(
      initialReports: [
        CommunityReport(
          id: 'rep_1',
          postId: 'post_carmenita_1',
          source: 'user',
          reportedBy: 'user_test',
          category: 'medis',
          reason: 'Berpotensi menyesatkan terkait saran medis',
          severity: 'review',
        ),
        CommunityReport(
          id: 'rep_2',
          postId: 'post_carmenita_1',
          source: 'user',
          reportedBy: 'user_test2',
          category: 'medis',
          reason: 'Berpotensi menyesatkan terkait saran medis',
          severity: 'review',
        ),
      ],
      listenFirestore: false,
    );
  }

  group('2. CommunityService Unit Tests & Data Dummy', () {
    test('Initial CommunityService contains 4 carmenitalestari dummy posts with 2 reported', () {
      final service = _makeServiceWithReports();

      final carmenitaPosts = service.posts
          .where((p) => p.namaPengguna == 'carmenitalestari')
          .toList();
      expect(carmenitaPosts.length, greaterThanOrEqualTo(4));

      const expectedStory =
          'Awalnya aku takut banget buat SADARI sendiri, apalagi periksa ke dokter. Tapi makin ditunda, makin cemas. Akhirnya aku beranikan diri, dan berhasil melakukan SADARI dengan tenang. Ternyata tidak semenakutkan yang dibayangkan.';

      for (final p in carmenitaPosts.take(4)) {
        expect(p.isiCerita, expectedStory);
      }

      final reportedPosts = service.postinganDilaporkan;
      // Laporan kini datang dari _pendingReports (community_reports), bukan dari post.alasanLaporan
      expect(reportedPosts.length, greaterThanOrEqualTo(1));
      expect(reportedPosts.any((p) => p.id == 'post_carmenita_1'), isTrue);

      final reportReasons = service.getReportReasonsForPost(reportedPosts.first);
      expect(reportReasons, contains('Berpotensi menyesatkan terkait saran medis'));
    });

    test('hapusPostingan removes the post and notifies listeners', () {
      final service = CommunityService();
      final initialCount = service.posts.length;
      final postToDelete = service.posts.first;

      bool notified = false;
      service.addListener(() => notified = true);

      service.hapusPostingan(postToDelete.id);

      expect(notified, isTrue);
      expect(service.posts.length, initialCount - 1);
      expect(service.getPostById(postToDelete.id), isNull);
    });

    test('abaikanLaporan clears reports and notifies listeners', () {
      final service = _makeServiceWithReports();
      final reportedPost = service.postinganDilaporkan.first;
      expect(service.postinganDilaporkan.isNotEmpty, isTrue);

      bool notified = false;
      service.addListener(() => notified = true);

      service.abaikanLaporan(reportedPost.id);

      expect(notified, isTrue);
      // Semua laporan pending untuk post ini harus sudah dihapus dari _pendingReports
      expect(service.postinganDilaporkan.contains(reportedPost), isFalse);
      // Post masih ada di daftar semua postingan
      expect(service.posts.any((p) => p.id == reportedPost.id), isTrue);
    });

    test('laporkanPostingan adds a reason to alasanLaporan and notifies listeners', () {
      final service = CommunityService();
      final nonReported = service.posts.firstWhere((p) => !p.dilaporkan);

      bool notified = false;
      service.addListener(() => notified = true);

      service.laporkanPostingan(nonReported.id, 'Informasi tidak akurat');

      expect(notified, isTrue);
      expect(nonReported.dilaporkan, isTrue);
      expect(nonReported.alasanLaporan.contains('Informasi tidak akurat'), isTrue);
      expect(service.postinganDilaporkan.contains(nonReported), isTrue);
    });
  });

  group('3. KelolaKomunitasScreen Widget Tests', () {
    testWidgets('Renders AppBar, tabs, and stat card correctly', (tester) async {
      final service = CommunityService();

      await tester.pumpWidget(
        ChangeNotifierProvider<CommunityService>.value(
          value: service,
          child: const MaterialApp(
            home: KelolaKomunitasScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check AppBar
      expect(find.text('Kelola Komunitas'), findsOneWidget);

      // Check Tabs
      expect(find.text('Semua'), findsOneWidget);
      expect(find.text('Dilaporkan'), findsOneWidget);

      // Check Stat card in Semua tab
      expect(find.text('Total Postingan'), findsOneWidget);
      expect(find.text('${service.posts.length}'), findsOneWidget);

      // Check Section header
      expect(find.text('Postingan'), findsOneWidget);

      // Check Buttons in cards
      expect(find.text('Lihat'), findsWidgets);
      expect(find.text('Hapus'), findsWidgets);
    });

    testWidgets('Switching to Dilaporkan tab shows reported badges and filter', (tester) async {
      final service = CommunityService();
      final reportedCount = service.postinganDilaporkan.length;

      await tester.pumpWidget(
        ChangeNotifierProvider<CommunityService>.value(
          value: service,
          child: const MaterialApp(
            home: KelolaKomunitasScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap "Dilaporkan" tab
      await tester.tap(find.text('Dilaporkan'));
      await tester.pumpAndSettle();

      // Stat card should NOT be shown in Dilaporkan tab
      expect(find.text('Total Postingan'), findsNothing);

      // Tab header text
      expect(find.text('Dilaporkan'), findsOneWidget);
      // Headings "Dilaporkan N kali" above cards
      expect(find.textContaining('Dilaporkan '), findsNWidgets(reportedCount));
      // "Alasan laporan" boxes inside cards
      expect(find.text('Alasan laporan'), findsNWidgets(reportedCount));
      // Action buttons
      expect(find.text('Abaikan Laporan'), findsNWidgets(reportedCount));
      expect(find.text('Hapus Postingan'), findsNWidgets(reportedCount));
    });

    testWidgets('Hapus confirmation dialog and deletion flow', (tester) async {
      final service = CommunityService();
      final initialCount = service.posts.length;

      await tester.pumpWidget(
        ChangeNotifierProvider<CommunityService>.value(
          value: service,
          child: const MaterialApp(
            home: KelolaKomunitasScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap first "Hapus" button in Semua tab
      await tester.tap(find.text('Hapus').first);
      await tester.pumpAndSettle();

      // Dialog appears with title "Hapus postingan?"
      expect(find.text('Hapus postingan?'), findsOneWidget);
      expect(find.textContaining('akan dihapus dan tidak tampil lagi di komunitas.'), findsOneWidget);
      expect(find.text('Batal'), findsOneWidget);

      // Tap "Batal"
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(service.posts.length, initialCount);

      // Tap "Hapus" again and confirm
      await tester.tap(find.text('Hapus').first);
      await tester.pumpAndSettle();

      // Tap dialog confirm "Hapus"
      final dialogHapus = find.descendant(
        of: find.byType(Dialog),
        matching: find.text('Hapus'),
      );
      await tester.tap(dialogHapus);
      await tester.pumpAndSettle();

      expect(service.posts.length, initialCount - 1);
      expect(find.text('Postingan berhasil dihapus'), findsOneWidget);
    });

    testWidgets('Empty state appears when Dilaporkan tab has no posts', (tester) async {
      final service = CommunityService();
      // Clear all reports
      for (final post in List<PostModel>.from(service.postinganDilaporkan)) {
        service.abaikanLaporan(post.id);
      }

      await tester.pumpWidget(
        ChangeNotifierProvider<CommunityService>.value(
          value: service,
          child: const MaterialApp(
            home: KelolaKomunitasScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap "Dilaporkan" tab
      await tester.tap(find.text('Dilaporkan'));
      await tester.pumpAndSettle();

      expect(find.text('Belum ada laporan'), findsOneWidget);
    });
  });

  group('4. LaporanDetailScreen Widget Tests', () {
    testWidgets('Renders report details, reasons, and actions correctly', (tester) async {
      final service = _makeServiceWithReports();
      final reportedPost = service.postinganDilaporkan.first;

      await tester.pumpWidget(
        ChangeNotifierProvider<CommunityService>.value(
          value: service,
          child: MaterialApp(
            home: LaporanDetailScreen(post: reportedPost),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check AppBar
      expect(find.text('Detail Postingan'), findsOneWidget);

      // Check "Dilaporkan X kali"
      expect(find.text('Dilaporkan ${reportedPost.jumlahLaporan} kali'), findsOneWidget);

      // Check author and story
      expect(find.text(reportedPost.namaPengguna), findsOneWidget);
      expect(find.text(reportedPost.isiCerita), findsOneWidget);

      // Check reasons
      expect(find.text('Alasan laporan'), findsNWidgets(reportedPost.jumlahLaporan));
      for (final reason in reportedPost.alasanLaporan) {
        expect(find.text(reason), findsWidgets);
      }

      // Check buttons
      expect(find.text('Abaikan Laporan'), findsOneWidget);
      expect(find.text('Hapus Postingan'), findsOneWidget);
    });

    testWidgets('Abaikan Laporan button clears reports and shows SnackBar', (tester) async {
      final service = _makeServiceWithReports();
      final reportedPost = service.postinganDilaporkan.first;

      await tester.pumpWidget(
        ChangeNotifierProvider<CommunityService>.value(
          value: service,
          child: MaterialApp(
            home: LaporanDetailScreen(post: reportedPost),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Abaikan Laporan'));
      await tester.pumpAndSettle();

      // Dialog appears with title "Abaikan laporan?"
      expect(find.text('Abaikan laporan?'), findsOneWidget);
      expect(
        find.text(
          'Postingan tetap tampil di komunitas dan laporan ditandai selesai.',
        ),
        findsOneWidget,
      );

      // Confirm in dialog
      final dialogAbaikan = find.descendant(
        of: find.byType(Dialog),
        matching: find.text('Abaikan'),
      );
      await tester.tap(dialogAbaikan);
      await tester.pumpAndSettle();

      expect(reportedPost.alasanLaporan, isEmpty);
      expect(reportedPost.dilaporkan, isFalse);
      expect(find.text('Laporan berhasil diabaikan'), findsOneWidget);
    });
  });
}
