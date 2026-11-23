import 'package:cloud_firestore/cloud_firestore.dart';

/// Model Data Pengguna untuk Menu Profil B-Care
class UserModel {
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String? photoUrl;
  final int screeningHistoryCount;
  final double latestBmi;
  final String role; // 'admin' atau 'user'
  final String? nik;
  final DateTime? tanggalLahir;
  final String? jenisKelamin;
  final String? alamat;

  const UserModel({
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phoneNumber = '',
    this.photoUrl = 'assets/images/profiles/carmenita_lestari.png',
    required this.screeningHistoryCount,
    required this.latestBmi,
    this.role = 'user',
    this.nik,
    this.tanggalLahir,
    this.jenisKelamin,
    this.alamat,
  });

  /// Cek apakah pengguna memiliki hak akses admin
  bool get isAdmin => role == 'admin';

  /// Nama lengkap gabungan nama depan & belakang
  String get fullName => '$firstName $lastName'.trim();

  /// Apakah identitas wajib (NIK, tanggal lahir, jenis kelamin, alamat) sudah lengkap
  bool get isIdentitasLengkap {
    final hasNik = nik != null && nik!.trim().isNotEmpty;
    final hasTanggalLahir = tanggalLahir != null;
    final hasJenisKelamin =
        jenisKelamin != null && jenisKelamin!.trim().isNotEmpty;
    final hasAlamat = alamat != null && alamat!.trim().isNotEmpty;
    return hasNik && hasTanggalLahir && hasJenisKelamin && hasAlamat;
  }

  /// Inisial 2 huruf untuk Avatar lingkaran (misal: "CL", "AD", "PG")
  String get initials {
    final cleanFirst = firstName.trim();
    final cleanLast = lastName.trim();
    if (cleanFirst.isNotEmpty && cleanLast.isNotEmpty) {
      return '${cleanFirst[0]}${cleanLast[0]}'.toUpperCase();
    }
    if (cleanFirst.length >= 2) {
      return cleanFirst.substring(0, 2).toUpperCase();
    }
    if (cleanFirst.isNotEmpty) {
      return cleanFirst[0].toUpperCase();
    }
    return 'P';
  }

  /// Data bawaan awal netral pengguna
  factory UserModel.initial() {
    return const UserModel(
      firstName: 'Pengguna',
      lastName: '',
      email: '',
      phoneNumber: '',
      screeningHistoryCount: 0,
      latestBmi: 0.0,
      role: 'user',
      nik: null,
      tanggalLahir: null,
      jenisKelamin: null,
      alamat: null,
    );
  }

  /// Membuat instance UserModel dari data dokumen Cloud Firestore
  factory UserModel.fromFirestore(Map<String, dynamic> data) {
    DateTime? parsedTanggalLahir;
    final rawTgl = data['tanggalLahir'] ?? data['birthDate'] ?? data['dob'];
    if (rawTgl is Timestamp) {
      parsedTanggalLahir = rawTgl.toDate();
    } else if (rawTgl is String && rawTgl.isNotEmpty) {
      parsedTanggalLahir = DateTime.tryParse(rawTgl);
    }

    return UserModel(
      firstName: (data['firstName'] as String?) ?? '',
      lastName: (data['lastName'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      phoneNumber: (data['phoneNumber'] ??
              data['phone'] ??
              data['nomorHandphone'] as String?) ??
          '',
      photoUrl: (data['photoUrl'] ??
              data['avatarUrl'] ??
              data['photoPath'] as String?) ??
          'assets/images/profiles/carmenita_lestari.png',
      screeningHistoryCount:
          (data['screeningHistoryCount'] as num?)?.toInt() ?? 0,
      latestBmi: (data['latestBmi'] as num?)?.toDouble() ?? 0.0,
      role: (data['role'] as String?) ?? 'user',
      nik: data['nik'] as String?,
      tanggalLahir: parsedTanggalLahir,
      jenisKelamin: (data['jenisKelamin'] ?? data['gender']) as String?,
      alamat: (data['alamat'] ?? data['address']) as String?,
    );
  }

  /// Mengonversi instance ke Map untuk disimpan ke Cloud Firestore
  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      'photoUrl': photoUrl,
      'screeningHistoryCount': screeningHistoryCount,
      'latestBmi': latestBmi,
      'role': role,
      'nik': nik,
      'tanggalLahir':
          tanggalLahir != null ? Timestamp.fromDate(tanggalLahir!) : null,
      'jenisKelamin': jenisKelamin,
      'alamat': alamat,
    };
  }

  UserModel copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    String? photoUrl,
    int? screeningHistoryCount,
    double? latestBmi,
    String? role,
    String? nik,
    DateTime? tanggalLahir,
    String? jenisKelamin,
    String? alamat,
  }) {
    return UserModel(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      screeningHistoryCount:
          screeningHistoryCount ?? this.screeningHistoryCount,
      latestBmi: latestBmi ?? this.latestBmi,
      role: role ?? this.role,
      nik: nik ?? this.nik,
      tanggalLahir: tanggalLahir ?? this.tanggalLahir,
      jenisKelamin: jenisKelamin ?? this.jenisKelamin,
      alamat: alamat ?? this.alamat,
    );
  }
}
