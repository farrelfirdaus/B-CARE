import 'package:b_care/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UserModel Unit Tests', () {
    test('default phoneNumber is empty string and identitas is incomplete', () {
      const user = UserModel(
        firstName: 'Ayu',
        lastName: 'Lestari',
        email: 'ayu@gmail.com',
        screeningHistoryCount: 0,
        latestBmi: 20.0,
      );

      expect(user.phoneNumber, '');
      expect(user.nik, isNull);
      expect(user.tanggalLahir, isNull);
      expect(user.jenisKelamin, isNull);
      expect(user.alamat, isNull);
      expect(user.isIdentitasLengkap, isFalse);
    });

    test('isIdentitasLengkap returns false if phoneNumber is empty', () {
      final tgl = DateTime(1995, 5, 20);
      final user = UserModel(
        firstName: 'Ayu',
        lastName: 'Lestari',
        email: 'ayu@gmail.com',
        phoneNumber: '', // No HP kosong
        screeningHistoryCount: 0,
        latestBmi: 20.0,
        nik: '1234567890123456',
        tanggalLahir: tgl,
        jenisKelamin: 'Perempuan',
        alamat: 'Jl. Merdeka No. 10',
      );
      expect(user.isIdentitasLengkap, isFalse);
    });

    test('isIdentitasLengkap returns false if phoneNumber is only whitespace', () {
      final tgl = DateTime(1995, 5, 20);
      final user = UserModel(
        firstName: 'Ayu',
        lastName: 'Lestari',
        email: 'ayu@gmail.com',
        phoneNumber: '   ',
        screeningHistoryCount: 0,
        latestBmi: 20.0,
        nik: '1234567890123456',
        tanggalLahir: tgl,
        jenisKelamin: 'Perempuan',
        alamat: 'Jl. Merdeka No. 10',
      );
      expect(user.isIdentitasLengkap, isFalse);
    });

    test('isIdentitasLengkap returns true only when all 5 fields are filled', () {
      final tgl = DateTime(1995, 5, 20);
      final incomplete1 = UserModel(
        firstName: 'Ayu',
        lastName: 'Lestari',
        email: 'ayu@gmail.com',
        phoneNumber: '081234567890',
        screeningHistoryCount: 0,
        latestBmi: 20.0,
        nik: '1234567890123456',
        tanggalLahir: tgl,
        jenisKelamin: 'Perempuan',
        alamat: null, // missing alamat
      );
      expect(incomplete1.isIdentitasLengkap, isFalse);

      final complete = incomplete1.copyWith(alamat: 'Jl. Merdeka No. 10');
      expect(complete.isIdentitasLengkap, isTrue);
    });

    test('fromFirestore and toMap serialization works properly', () {
      final tgl = DateTime(1990, 1, 15);
      final mapData = {
        'firstName': 'Budi',
        'lastName': 'Santoso',
        'email': 'budi@gmail.com',
        'phoneNumber': '08123456789',
        'role': 'user',
        'screeningHistoryCount': 2,
        'latestBmi': 22.5,
        'nik': '3201012345678901',
        'tanggalLahir': Timestamp.fromDate(tgl),
        'jenisKelamin': 'Laki-laki',
        'alamat': 'Jl. Sudirman No. 5',
      };

      final user = UserModel.fromFirestore(mapData);
      expect(user.firstName, 'Budi');
      expect(user.nik, '3201012345678901');
      expect(user.tanggalLahir, tgl);
      expect(user.jenisKelamin, 'Laki-laki');
      expect(user.alamat, 'Jl. Sudirman No. 5');
      expect(user.phoneNumber, '08123456789');
      expect(user.isIdentitasLengkap, isTrue);

      final exportedMap = user.toMap();
      expect(exportedMap['nik'], '3201012345678901');
      expect(exportedMap['jenisKelamin'], 'Laki-laki');
      expect(exportedMap['alamat'], 'Jl. Sudirman No. 5');
      expect(exportedMap['tanggalLahir'], isA<Timestamp>());
    });

    test('initials returns 2 letters for two words and 1 letter for single word', () {
      const user1 = UserModel(
        firstName: 'Louis',
        lastName: 'Ingshot',
        email: 'louis@gmail.com',
        screeningHistoryCount: 0,
        latestBmi: 21.0,
      );
      expect(user1.initials, 'LI');

      const user2 = UserModel(
        firstName: 'Louis',
        lastName: '',
        email: 'louis@gmail.com',
        screeningHistoryCount: 0,
        latestBmi: 21.0,
      );
      expect(user2.initials, 'L');

      const user3 = UserModel(
        firstName: 'Budi',
        lastName: '',
        email: 'budi@gmail.com',
        screeningHistoryCount: 0,
        latestBmi: 21.0,
      );
      expect(user3.initials, 'B');
    });

    test('photoUrl is null by default and does not fallback to carmenita_lestari.png', () {
      const user = UserModel(
        firstName: 'Louis',
        lastName: 'Ingshot',
        email: 'louis@gmail.com',
        screeningHistoryCount: 0,
        latestBmi: 21.0,
      );
      expect(user.photoUrl, isNull);

      final fromMapNoPhoto = UserModel.fromFirestore({
        'firstName': 'Louis',
        'lastName': 'Ingshot',
        'email': 'louis@gmail.com',
      });
      expect(fromMapNoPhoto.photoUrl, isNull);

      final fromMapWithPhoto = UserModel.fromFirestore({
        'firstName': 'Louis',
        'lastName': 'Ingshot',
        'email': 'louis@gmail.com',
        'photoUrl': 'https://firebasestorage.googleapis.com/photo.jpg',
      });
      expect(fromMapWithPhoto.photoUrl, 'https://firebasestorage.googleapis.com/photo.jpg');
    });
  });
}
