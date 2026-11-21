import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'user_service.dart';

/// Model Pengguna untuk modul Manajemen Pengguna Admin
class AdminUserData {
  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String? photoUrl;
  final String role; // 'admin' atau 'user'
  final bool isActive;
  final DateTime registeredAt;
  final int screeningCount;
  final double latestBmi;
  final String? latestBmiCategory;

  const AdminUserData({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    this.photoUrl,
    this.role = 'user',
    this.isActive = true,
    required this.registeredAt,
    this.screeningCount = 0,
    this.latestBmi = 0.0,
    this.latestBmiCategory,
  });

  String get fullName {
    final name = '$firstName $lastName'.trim();
    return name.isEmpty ? 'Pengguna B-CARE' : name;
  }

  bool get isAdmin => role == 'admin';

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
    return 'BC';
  }

  String get registeredAtFormatted {
    return DateFormat('dd MMM yyyy', 'id_ID').format(registeredAt);
  }

  factory AdminUserData.fromUserAccount(UserAccount u) {
    final parts = u.nama.trim().split(' ');
    final first = parts.isNotEmpty ? parts.first : '';
    final last = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    return AdminUserData(
      uid: u.id,
      firstName: first,
      lastName: last,
      email: u.email,
      phoneNumber: u.noHp,
      photoUrl: u.photoUrl,
      role: u.role,
      isActive: u.aktif,
      registeredAt: u.tanggalDaftar,
      screeningCount: u.screeningCount,
      latestBmi: u.latestBmi,
      latestBmiCategory: u.latestBmiCategory,
    );
  }

  factory AdminUserData.fromMap(String id, Map<String, dynamic> data) {
    DateTime parsedDate;
    final rawDate = data['createdAt'] ?? data['registeredAt'] ?? data['created_at'];
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime(2026, 1, 15);
    } else {
      parsedDate = DateTime(2026, 1, 15);
    }

    final double bmi = (data['latestBmi'] as num?)?.toDouble() ?? 0.0;
    String bmiCat = 'Normal';
    if (bmi > 0) {
      if (bmi < 18.5) {
        bmiCat = 'Berat Kurang';
      } else if (bmi <= 24.9) {
        bmiCat = 'Normal (Ideal)';
      } else if (bmi <= 29.9) {
        bmiCat = 'Kelebihan Berat';
      } else {
        bmiCat = 'Obesitas';
      }
    }

    return AdminUserData(
      uid: id,
      firstName: (data['firstName'] as String?) ?? '',
      lastName: (data['lastName'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      phoneNumber: (data['phoneNumber'] ?? data['phone'] ?? data['nomorHandphone'] as String?) ?? '0812-3456-7890',
      photoUrl: (data['photoUrl'] ?? data['avatarUrl'] as String?),
      role: (data['role'] as String?) ?? 'user',
      isActive: (data['isActive'] as bool?) ?? true,
      registeredAt: parsedDate,
      screeningCount: (data['screeningHistoryCount'] ?? data['screeningCount'] as num?)?.toInt() ?? 0,
      latestBmi: bmi,
      latestBmiCategory: bmiCat,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      'photoUrl': photoUrl,
      'role': role,
      'isActive': isActive,
      'registeredAt': registeredAt.toIso8601String(),
      'screeningCount': screeningCount,
      'latestBmi': latestBmi,
    };
  }

  AdminUserData copyWith({
    String? uid,
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    String? photoUrl,
    String? role,
    bool? isActive,
    DateTime? registeredAt,
    int? screeningCount,
    double? latestBmi,
    String? latestBmiCategory,
  }) {
    return AdminUserData(
      uid: uid ?? this.uid,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      registeredAt: registeredAt ?? this.registeredAt,
      screeningCount: screeningCount ?? this.screeningCount,
      latestBmi: latestBmi ?? this.latestBmi,
      latestBmiCategory: latestBmiCategory ?? this.latestBmiCategory,
    );
  }
}

/// Service untuk Manajemen Pengguna oleh Admin
class AdminUserService extends ChangeNotifier {
  AdminUserService._internal() {
    _initDefaultUsers();
    _syncWithUserService();
    UserService.instance.addListener(_syncWithUserService);
  }

  void _syncWithUserService() {
    final userAccounts = UserService.instance.users;
    if (userAccounts.isNotEmpty) {
      _users.clear();
      for (final u in userAccounts) {
        _users.add(AdminUserData.fromUserAccount(u));
      }
      notifyListeners();
    }
  }

  static final AdminUserService instance = AdminUserService._internal();

  FirebaseFirestore? _mockFirestore;

  /// Memeriksa ketersediaan Firebase sebelum mengakses Firestore
  bool get _isFirebaseAvailable {
    try {
      return _mockFirestore != null || Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Instance FirebaseFirestore (non-null) untuk operasi database pengguna
  FirebaseFirestore get _firestore =>
      _mockFirestore ?? FirebaseFirestore.instance;

  @visibleForTesting
  void setMockFirestore(FirebaseFirestore? firestore) {
    _mockFirestore = firestore;
  }
  final List<AdminUserData> _users = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;
  List<AdminUserData> get users => List.unmodifiable(_users);

  int get totalUsers => _users.length;
  int get activeUsers => _users.where((u) => u.isActive).length;
  int get inactiveUsers => _users.where((u) => !u.isActive).length;

  void _initDefaultUsers() {
    _users.clear();
    _users.addAll([
      AdminUserData(
        uid: 'user_001',
        firstName: 'Carmenita',
        lastName: 'Lestari',
        email: 'carmenita.lestari@gmail.com',
        phoneNumber: '0812-8821-4401',
        photoUrl: 'assets/images/profiles/carmenita_lestari.png',
        role: 'user',
        isActive: true,
        registeredAt: DateTime(2026, 1, 10),
        screeningCount: 3,
        latestBmi: 20.3,
        latestBmiCategory: 'Normal (Ideal)',
      ),
      AdminUserData(
        uid: 'user_002',
        firstName: 'Dewi',
        lastName: 'Anggraeni',
        email: 'dewi.anggraeni@gmail.com',
        phoneNumber: '0813-4920-8812',
        role: 'user',
        isActive: true,
        registeredAt: DateTime(2026, 1, 14),
        screeningCount: 4,
        latestBmi: 28.3,
        latestBmiCategory: 'Kelebihan Berat',
      ),
      AdminUserData(
        uid: 'user_003',
        firstName: 'Ratna',
        lastName: 'Sari',
        email: 'ratna.sari@yahoo.com',
        phoneNumber: '0857-1123-9941',
        role: 'user',
        isActive: true,
        registeredAt: DateTime(2026, 1, 19),
        screeningCount: 2,
        latestBmi: 21.5,
        latestBmiCategory: 'Normal (Ideal)',
      ),
      AdminUserData(
        uid: 'user_004',
        firstName: 'Siti',
        lastName: 'Rahma',
        email: 'siti.rahma@gmail.com',
        phoneNumber: '0821-9988-3312',
        role: 'user',
        isActive: true,
        registeredAt: DateTime(2026, 1, 24),
        screeningCount: 2,
        latestBmi: 22.8,
        latestBmiCategory: 'Normal (Ideal)',
      ),
      AdminUserData(
        uid: 'user_005',
        firstName: 'Maya',
        lastName: 'Indah',
        email: 'maya.indah88@gmail.com',
        phoneNumber: '0878-6654-1290',
        role: 'user',
        isActive: false,
        registeredAt: DateTime(2026, 1, 29),
        screeningCount: 1,
        latestBmi: 24.1,
        latestBmiCategory: 'Normal (Ideal)',
      ),
      AdminUserData(
        uid: 'user_006',
        firstName: 'Dian',
        lastName: 'Sastrowardoyo',
        email: 'dian.sastro@outlook.com',
        phoneNumber: '0811-2345-6789',
        role: 'user',
        isActive: true,
        registeredAt: DateTime(2026, 2, 1),
        screeningCount: 5,
        latestBmi: 19.8,
        latestBmiCategory: 'Normal (Ideal)',
      ),
      AdminUserData(
        uid: 'user_007',
        firstName: 'Nina',
        lastName: 'Kurnia',
        email: 'nina.kurnia@gmail.com',
        phoneNumber: '0856-7890-1234',
        role: 'user',
        isActive: false,
        registeredAt: DateTime(2026, 2, 2),
        screeningCount: 0,
        latestBmi: 0.0,
        latestBmiCategory: 'Belum Skrining',
      ),
      AdminUserData(
        uid: 'admin_001',
        firstName: 'dr. Farida',
        lastName: 'Sp.B(K)Onk',
        email: 'admin.farida@bcare.health',
        phoneNumber: '0812-9900-1122',
        role: 'admin',
        isActive: true,
        registeredAt: DateTime(2025, 12, 1),
        screeningCount: 0,
        latestBmi: 22.0,
        latestBmiCategory: 'Normal (Ideal)',
      ),
    ]);
  }

  /// Sinkronisasi dengan koleksi 'users' di Cloud Firestore (dengan fallback mulus)
  Future<void> fetchUsers({bool notify = true}) async {
    _isLoading = true;
    if (notify) notifyListeners();

    if (!_isFirebaseAvailable) {
      debugPrint('[AdminUserService] Firebase belum diinisialisasi. Menggunakan cache data pengguna lokal.');
      _isLoading = false;
      if (notify) notifyListeners();
      return;
    }

    try {
      final snapshot = await _firestore.collection('users').get();
      if (snapshot.docs.isNotEmpty) {
        final List<AdminUserData> remoteList = [];
        for (final doc in snapshot.docs) {
          final data = doc.data();
          remoteList.add(AdminUserData.fromMap(doc.id, data));
        }

        // Gabungkan pengguna lokal yang belum ada di Firestore
        for (final local in _users) {
          if (!remoteList.any((r) => r.email.toLowerCase() == local.email.toLowerCase())) {
            remoteList.add(local);
          }
        }

        _users.clear();
        _users.addAll(remoteList);
      }
    } catch (e) {
      debugPrint('[AdminUserService] Gagal mengambil data pengguna dari Firestore (menggunakan data lokal): $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mengubah status aktif / nonaktif akun pengguna
  Future<bool> toggleUserStatus(String uid, bool currentStatus) async {
    final nextStatus = !currentStatus;
    final index = _users.indexWhere((u) => u.uid == uid);
    if (index != -1) {
      _users[index] = _users[index].copyWith(isActive: nextStatus);
      notifyListeners();
    }

    await UserService.instance.setAktif(uid, nextStatus);

    if (!_isFirebaseAvailable) {
      debugPrint('[AdminUserService] Firebase belum diinisialisasi. Perubahan status hanya disimpan di memori lokal.');
      return true;
    }

    try {
      await _firestore.collection('users').doc(uid).set({
        'isActive': nextStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return true;
    } catch (e) {
      debugPrint('[AdminUserService] Gagal update status ke Firestore (disimpan secara lokal): $e');
      return true;
    }
  }

  /// Cari pengguna berdasarkan UID
  AdminUserData? findById(String uid) {
    try {
      return _users.firstWhere((u) => u.uid == uid);
    } catch (_) {
      return null;
    }
  }
}

