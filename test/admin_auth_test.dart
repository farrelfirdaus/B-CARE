import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:b_care/models/user_model.dart';
import 'package:b_care/screens/masuk_screen.dart';
import 'package:b_care/screens/profil_screen.dart';
import 'package:b_care/services/preference_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('UserModel Role Tests', () {
    test('Default UserModel role adalah user', () {
      final user = UserModel.initial();
      expect(user.role, 'user');
      expect(user.isAdmin, isFalse);
    });

    test('UserModel role admin terdeteksi via isAdmin getter', () {
      const adminUser = UserModel(
        firstName: 'Petugas',
        lastName: 'B-Care',
        email: 'admin12345@gmail.com',
        screeningHistoryCount: 0,
        latestBmi: 0.0,
        role: 'admin',
      );

      expect(adminUser.role, 'admin');
      expect(adminUser.isAdmin, isTrue);
    });

    test('UserModel serialization toMap and fromFirestore', () {
      const user = UserModel(
        firstName: 'Farrel',
        lastName: 'Firdaus',
        email: 'farrel@example.com',
        screeningHistoryCount: 2,
        latestBmi: 21.5,
        role: 'user',
      );

      final map = user.toMap();
      expect(map['firstName'], 'Farrel');
      expect(map['lastName'], 'Firdaus');
      expect(map['email'], 'farrel@example.com');
      expect(map['screeningHistoryCount'], 2);
      expect(map['latestBmi'], 21.5);
      expect(map['role'], 'user');
    });
  });

  group('Admin Widgets Tests', () {
    testWidgets('MasukScreen menampilkan tombol Masuk disabled saat kosong dan aktif saat terisi',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: MasukScreen()));

      expect(find.text('Masuk Akun'), findsOneWidget);
      expect(find.text('Google'), findsOneWidget);

      // Tombol disabled saat kosong
      final initialButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Masuk'),
      );
      expect(initialButton.onPressed, isNull);

      // Isi email
      await tester.enterText(find.byType(TextField).at(0), 'admin12345@gmail.com');
      await tester.pump();
      expect(
        tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Masuk')).onPressed,
        isNull,
      );

      // Isi password
      await tester.enterText(find.byType(TextField).at(1), 'admin12345');
      await tester.pump();
      expect(
        tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Masuk')).onPressed,
        isNotNull,
      );
    });

    testWidgets('ProfilScreen menyembunyikan riwayat skrining dan statistik untuk role admin',
        (WidgetTester tester) async {
      // Simpan user dengan role admin
      PreferenceService.instance.updateUser(
        const UserModel(
          firstName: 'Petugas',
          lastName: 'B-Care',
          email: 'admin12345@gmail.com',
          screeningHistoryCount: 0,
          latestBmi: 0.0,
          role: 'admin',
        ),
      );

      await tester.pumpWidget(const MaterialApp(home: ProfilScreen()));
      await tester.pumpAndSettle();

      // Untuk admin: Riwayat Skrining & IMT tidak boleh tampil
      expect(find.text('IMT Terakhir'), findsNothing);
      expect(find.text('Riwayat Skrining'), findsNothing);

      // Tombol Keluar dan menu umum tetap tampil
      expect(find.text('Keluar'), findsOneWidget);
      expect(find.text('Edit Profil'), findsOneWidget);
      expect(find.text('Bantuan'), findsOneWidget);
    });
  });
}
