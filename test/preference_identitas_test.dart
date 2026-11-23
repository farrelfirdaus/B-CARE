import 'package:b_care/models/user_model.dart';
import 'package:b_care/services/preference_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('PreferenceService Identity & Security Tests', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await PreferenceService.instance.clearSession();
    });

    test('NIK is not stored in SharedPreferences (sensitive data)', () async {
      final prefService = PreferenceService.instance;
      final tgl = DateTime(1998, 4, 12);
      final user = UserModel(
        firstName: 'Siti',
        lastName: 'Fatimah',
        email: 'siti@gmail.com',
        phoneNumber: '081234567890',
        screeningHistoryCount: 0,
        latestBmi: 21.0,
        nik: '3201019804120001',
        tanggalLahir: tgl,
        jenisKelamin: 'Perempuan',
        alamat: 'Jl. Melati No. 4',
      );

      await prefService.updateUser(user);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('bcare_user_first_name'), 'Siti');
      expect(prefs.getString('bcare_user_last_name'), 'Fatimah');
      expect(prefs.getString('bcare_user_email'), 'siti@gmail.com');
      expect(prefs.getString('bcare_user_phone'), '081234567890');
      expect(prefs.getString('bcare_user_gender'), 'Perempuan');
      expect(prefs.getString('bcare_user_alamat'), 'Jl. Melati No. 4');
      expect(prefs.getString('bcare_user_tgl_lahir'), tgl.toIso8601String());

      // NIK must NOT be in SharedPreferences keys
      expect(prefs.containsKey('bcare_user_nik'), isFalse);
      expect(prefs.getString('bcare_user_nik'), isNull);
    });

    test('isIdentitasLengkap is false when phoneNumber is empty', () async {
      final prefService = PreferenceService.instance;
      final tgl = DateTime(1998, 4, 12);
      final user = UserModel(
        firstName: 'Siti',
        lastName: 'Fatimah',
        email: 'siti@gmail.com',
        phoneNumber: '', // empty phone
        screeningHistoryCount: 0,
        latestBmi: 21.0,
        nik: '3201019804120001',
        tanggalLahir: tgl,
        jenisKelamin: 'Perempuan',
        alamat: 'Jl. Melati No. 4',
      );

      await prefService.updateUser(user);
      expect(prefService.currentUser.isIdentitasLengkap, isFalse);
    });

    test('Updating name or phone does not erase or overwrite identity with null', () async {
      final prefService = PreferenceService.instance;
      final tgl = DateTime(1995, 8, 17);

      // Initial user with full identity
      final user = UserModel(
        firstName: 'Dewi',
        lastName: 'Sartika',
        email: 'dewi@gmail.com',
        phoneNumber: '081299998888',
        screeningHistoryCount: 0,
        latestBmi: 22.0,
        nik: '3201019508170002',
        tanggalLahir: tgl,
        jenisKelamin: 'Perempuan',
        alamat: 'Jl. Pahlawan No. 1',
      );

      await prefService.updateUser(user);
      expect(prefService.currentUser.isIdentitasLengkap, isTrue);

      // Now user only updates phone number (e.g., identity passed as null)
      final updateOnlyPhone = UserModel(
        firstName: 'Dewi',
        lastName: 'Sartika',
        email: 'dewi@gmail.com',
        phoneNumber: '089988776655',
        screeningHistoryCount: 0,
        latestBmi: 22.0,
        nik: null, // should NOT overwrite existing NIK
        tanggalLahir: null,
        jenisKelamin: null,
        alamat: null,
      );

      await prefService.updateUser(updateOnlyPhone);

      expect(prefService.currentUser.phoneNumber, '089988776655');
      expect(prefService.currentUser.nik, '3201019508170002');
      expect(prefService.currentUser.tanggalLahir, tgl);
      expect(prefService.currentUser.jenisKelamin, 'Perempuan');
      expect(prefService.currentUser.alamat, 'Jl. Pahlawan No. 1');
      expect(prefService.currentUser.isIdentitasLengkap, isTrue);
    });

    test('isIdentitasLengkap is true only when phoneNumber and all other fields are filled', () async {
      final prefService = PreferenceService.instance;
      final tgl = DateTime(1998, 4, 12);
      final user = UserModel(
        firstName: 'Siti',
        lastName: 'Fatimah',
        email: 'siti@gmail.com',
        phoneNumber: '081234567890',
        screeningHistoryCount: 0,
        latestBmi: 21.0,
        nik: '3201019804120001',
        tanggalLahir: tgl,
        jenisKelamin: 'Perempuan',
        alamat: 'Jl. Melati No. 4',
      );

      await prefService.updateUser(user);
      expect(prefService.currentUser.phoneNumber, '081234567890');
      expect(prefService.currentUser.isIdentitasLengkap, isTrue);
    });

    test('clearSession resets session but does not delete database data', () async {
      final prefService = PreferenceService.instance;
      final user = UserModel(
        firstName: 'Dewi',
        lastName: 'Sartika',
        email: 'dewi@gmail.com',
        phoneNumber: '081234567890',
        photoUrl: 'https://storage.googleapis.com/photo.jpg',
        screeningHistoryCount: 0,
        latestBmi: 22.0,
      );
      await prefService.updateUser(user);
      expect(prefService.currentUser.phoneNumber, '081234567890');

      // Logout clears local session
      await prefService.clearSession();
      expect(prefService.currentUser.phoneNumber, '');
      expect(prefService.currentUser.photoUrl, isNull);

      // Next login loads from data map (simulating Firestore document)
      final firestoreData = {
        'firstName': 'Dewi',
        'lastName': 'Sartika',
        'email': 'dewi@gmail.com',
        'phoneNumber': '081234567890',
        'photoUrl': 'https://storage.googleapis.com/photo.jpg',
      };
      final restoredUser = UserModel.fromFirestore(firestoreData);
      expect(restoredUser.phoneNumber, '081234567890');
      expect(restoredUser.photoUrl, 'https://storage.googleapis.com/photo.jpg');
    });

    test('updatePhoto and deletePhoto persist and fallback properly', () async {
      final prefService = PreferenceService.instance;
      await prefService.updatePhoto('https://firebasestorage.googleapis.com/profile.jpg');
      expect(prefService.currentUser.photoUrl, 'https://firebasestorage.googleapis.com/profile.jpg');

      await prefService.deletePhoto();
      expect(prefService.currentUser.photoUrl, isNull);
    });
  });
}
