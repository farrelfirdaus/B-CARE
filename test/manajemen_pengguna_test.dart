import 'package:b_care/admin/manajemen_pengguna_detail_screen.dart';
import 'package:b_care/admin/manajemen_pengguna_screen.dart';
import 'package:b_care/models/user_model.dart';
import 'package:b_care/services/admin_user_service.dart';
import 'package:b_care/services/preference_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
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
        latestBmi: 0.0,
        role: 'admin',
      ),
    );
  });

  group('AdminUserService Unit Tests', () {
    test('Initial users are populated with realistic data', () {
      final service = AdminUserService.instance;
      expect(service.totalUsers, greaterThan(0));
      expect(service.activeUsers, greaterThan(0));
      expect(service.inactiveUsers, greaterThan(0));
      expect(service.activeUsers + service.inactiveUsers, equals(service.totalUsers));
    });

    test('Toggle user status updates active/inactive counts', () async {
      final service = AdminUserService.instance;
      final targetUser = service.users.firstWhere((u) => u.isActive);
      final initialActive = service.activeUsers;
      final initialInactive = service.inactiveUsers;

      final result = await service.toggleUserStatus(targetUser.uid, true);
      expect(result, isTrue);

      final updated = service.findById(targetUser.uid);
      expect(updated?.isActive, isFalse);
      expect(service.activeUsers, equals(initialActive - 1));
      expect(service.inactiveUsers, equals(initialInactive + 1));

      // Revert back
      await service.toggleUserStatus(targetUser.uid, false);
      expect(service.findById(targetUser.uid)?.isActive, isTrue);
    });
  });

  group('ManajemenPenggunaScreen Widget Tests', () {
    Widget buildScreen() {
      return const MaterialApp(
        home: ManajemenPenggunaScreen(),
      );
    }

    testWidgets('Renders Header, Summary cards, Search bar, and Filter chips',
        (tester) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      // Header
      expect(find.text('Manajemen Pengguna'), findsOneWidget);

      // Summary Cards
      expect(find.text('Total'), findsOneWidget);
      expect(find.text('Aktif'), findsWidgets);
      expect(find.text('Nonaktif'), findsWidgets);

      // Search Bar
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Cari nama, email, no HP...'), findsOneWidget);

      // Filter Chips
      expect(find.text('Semua'), findsOneWidget);

      // User Cards
      expect(find.text('Carmenita Lestari'), findsOneWidget);
    });

    testWidgets('Search query filters users correctly', (tester) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      // Enter query 'Dewi'
      await tester.enterText(find.byType(TextField), 'Dewi');
      await tester.pumpAndSettle();

      expect(find.text('Dewi Anggraeni'), findsOneWidget);
      expect(find.text('Carmenita Lestari'), findsNothing);
    });
  });

  group('ManajemenPenggunaDetailScreen Widget Tests', () {
    testWidgets('Renders user details, contact info, and status toggle card',
        (tester) async {
      final testUser = AdminUserService.instance.users.first;

      await tester.pumpWidget(
        MaterialApp(
          home: ManajemenPenggunaDetailScreen(user: testUser),
        ),
      );
      await tester.pumpAndSettle();

      // Title & User Info
      expect(find.text('Detail Pengguna'), findsOneWidget);
      expect(find.text(testUser.fullName), findsOneWidget);
      expect(find.text(testUser.email), findsOneWidget);

      // Contact Info Card
      expect(find.text('Informasi Kontak & Akun'), findsOneWidget);
      expect(find.text(testUser.phoneNumber), findsOneWidget);

      // Status Toggle Card
      expect(find.text('Kontrol Status Akun'), findsOneWidget);
      expect(find.text('Nonaktifkan Akun Pengguna'), findsOneWidget);
    });
  });
}

