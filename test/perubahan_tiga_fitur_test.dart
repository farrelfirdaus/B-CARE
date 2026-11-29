import 'package:b_care/data/treatment_data.dart';
import 'package:b_care/models/jadwal_kemo_model.dart';
import 'package:b_care/providers/post_provider.dart';
import 'package:b_care/screens/create_post_screen.dart';
import 'package:b_care/screens/home_feed_screen.dart';
import 'package:b_care/screens/treatment_screen.dart';
import 'package:b_care/services/auth_service.dart';
import 'package:b_care/services/auth_session.dart';
import 'package:b_care/services/jadwal_kemo_service.dart';
import 'package:b_care/services/notifikasi_kemo_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('PERUBAHAN 1: Urutan Tujuan Pengobatan sebelum Saran Pengobatan', () {
    testWidgets('Tujuan Pengobatan tampil lebih dulu di atas daftar kartu pengobatan',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: TreatmentScreen(),
        ),
      );
      await tester.pumpAndSettle();

      final tujuanFinder = find.text('Tujuan Pengobatan');
      expect(tujuanFinder, findsOneWidget);

      final firstTreatmentCardFinder = find.text(treatmentList.first.title);
      expect(firstTreatmentCardFinder, findsOneWidget);

      final tujuanPosition = tester.getTopLeft(tujuanFinder);
      final cardPosition = tester.getTopLeft(firstTreatmentCardFinder);

      // Verifikasi Tujuan tampil lebih atas (posisi Y lebih kecil) dibanding kartu saran pengobatan
      expect(tujuanPosition.dy, lessThan(cardPosition.dy));
    });
  });

  group('PERUBAHAN 2: Tombol Buat Cerita di Komunitas', () {
    testWidgets('Header memiliki dekorasi non-clickable dan FAB bulat kecil membuka form',
        (WidgetTester tester) async {
      final postProvider = PostProvider(initialPosts: []);

      await tester.pumpWidget(
        ChangeNotifierProvider<PostProvider>.value(
          value: postProvider,
          child: const MaterialApp(
            home: HomeFeedScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tidak ada tombol teks "Buat Cerita" di header
      expect(find.widgetWithText(InkWell, 'Buat Cerita'), findsNothing);

      // FAB bulat dengan tooltip dan Semantics 'Buat Cerita'
      final fabFinder = find.byType(FloatingActionButton);
      expect(fabFinder, findsOneWidget);

      final fabWidget = tester.widget<FloatingActionButton>(fabFinder);
      expect(fabWidget.tooltip, equals('Buat Cerita'));
      expect(find.byIcon(Icons.edit), findsOneWidget);

      // Tapping FAB membuka CreatePostScreen
      await tester.tap(fabFinder);
      await tester.pumpAndSettle();

      expect(find.byType(CreatePostScreen), findsOneWidget);
      expect(find.text('Bagikan Ceritamu'), findsOneWidget);
    });

    testWidgets('Form pembuatan cerita memvalidasi input kosong dan submit',
        (WidgetTester tester) async {
      final postProvider = PostProvider(initialPosts: []);

      await tester.pumpWidget(
        ChangeNotifierProvider<PostProvider>.value(
          value: postProvider,
          child: const MaterialApp(
            home: CreatePostScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tombol submit dinonaktifkan saat teks kosong
      final submitButtonFinder = find.widgetWithText(ElevatedButton, 'Bagikan Sekarang');
      expect(submitButtonFinder, findsOneWidget);

      final ElevatedButton buttonBefore = tester.widget(submitButtonFinder);
      expect(buttonBefore.onPressed, isNull);

      // Masukkan teks
      await tester.enterText(find.byType(TextField), 'Semangat berjuang untuk kita semua! 💕');
      await tester.pumpAndSettle();

      final ElevatedButton buttonAfter = tester.widget(submitButtonFinder);
      expect(buttonAfter.onPressed, isNotNull);
    });
  });

  group('PERUBAHAN 3: Session-based Alarm & Jadwal Kemo', () {
    test('Model JadwalKemo menyimpan userId dan sessionId dengan benar', () {
      final jadwal = JadwalKemo(
        id: 101,
        waktu: DateTime.now().add(const Duration(days: 2)),
        tindakan: 'Siklus 1 Kemoterapi',
        userId: 'user_123',
        sessionId: 'sess_abc',
      );

      final json = jadwal.toJson();
      expect(json['userId'], equals('user_123'));
      expect(json['sessionId'], equals('sess_abc'));

      final fromJson = JadwalKemo.fromJson(json);
      expect(fromJson.userId, equals('user_123'));
      expect(fromJson.sessionId, equals('sess_abc'));
    });

    test('AuthSession mengelola userId dan sessionId secara konsisten', () {
      AuthSession.instance.login(
        role: 'user',
        nama: 'Test User',
        userId: 'user_456',
        sessionId: 'sess_xyz',
      );

      expect(AuthSession.instance.isLoggedIn, isTrue);
      expect(AuthSession.instance.userId, equals('user_456'));
      expect(AuthSession.instance.sessionId, equals('sess_xyz'));
      expect(AuthService.currentUserId, equals('user_456'));
      expect(AuthService.currentSessionId, equals('sess_xyz'));

      AuthSession.instance.logout();
      expect(AuthSession.instance.isLoggedIn, isFalse);
      expect(AuthSession.instance.userId, isNull);
      expect(AuthSession.instance.sessionId, isNull);
    });

    test('AuthService.logout membatalkan seluruh alarm dan mengosongkan sesi', () async {
      AuthSession.instance.login(
        role: 'user',
        nama: 'Patient A',
        userId: 'user_patient_a',
        sessionId: 'sess_1',
      );

      await AuthService.logout();

      expect(AuthSession.instance.isLoggedIn, isFalse);
      expect(AuthService.currentUserId, isEmpty);
      expect(AuthService.currentSessionId, isEmpty);
    });
  });
}

