import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:b_care/admin/admin_constants.dart';
import 'package:b_care/admin/role_service.dart';
import 'package:b_care/models/user_model.dart';
import 'package:b_care/screens/masuk_screen.dart';
import 'package:b_care/screens/profil_screen.dart';
import 'package:b_care/services/preference_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('RoleService Unit Tests', () {
    test('Admin login berhasil dengan kredensial yang tepat', () async {
      final result = await RoleService.instance.authenticate(
        email: AdminDevConstants.devAdminEmail,
        password: AdminDevConstants.devAdminPassword,
      );

      expect(result.isSuccess, isTrue);
      expect(result.role, 'admin');

      // Cek sesi tersimpan
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('bcare_is_logged_in'), isTrue);
      expect(prefs.getString('bcare_user_role'), 'admin');
      expect(prefs.getString('bcare_user_email'), AdminDevConstants.devAdminEmail);

      // Pastikan password TIDAK disimpan di SharedPreferences
      expect(prefs.getString('password'), isNull);
      expect(prefs.getString('admin_password'), isNull);
    });

    test('Admin login gagal dengan password salah', () async {
      final result = await RoleService.instance.authenticate(
        email: AdminDevConstants.devAdminEmail,
        password: 'passwordsalah',
      );

      expect(result.isSuccess, isFalse);
      expect(
        result.errorMessage,
        'Email atau kata sandi yang Anda masukkan salah. Silakan coba lagi.',
      );
    });

    test('User biasa dapat login dengan email dan password sembarang', () async {
      final result = await RoleService.instance.authenticate(
        email: 'pasien@gmail.com',
        password: 'sembarangpassword',
      );

      expect(result.isSuccess, isTrue);
      expect(result.role, 'user');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('bcare_user_role'), 'user');
    });

    test('Google login selalu menghasilkan role user', () async {
      final result = await RoleService.instance.authenticateGoogle(
        email: 'user.google@gmail.com',
      );

      expect(result.isSuccess, isTrue);
      expect(result.role, 'user');
    });

    test('Logout menghapus sesi tersimpan di SharedPreferences', () async {
      await RoleService.instance.authenticate(
        email: AdminDevConstants.devAdminEmail,
        password: AdminDevConstants.devAdminPassword,
      );

      var isLogged = await PreferenceService.instance.isLoggedIn();
      expect(isLogged, isTrue);

      await RoleService.instance.logout();

      isLogged = await PreferenceService.instance.isLoggedIn();
      expect(isLogged, isFalse);
    });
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
      // Simpan sesi admin
      await PreferenceService.instance.saveSession(
        email: 'admin12345@gmail.com',
        role: 'admin',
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
