import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../utils/phone_helper.dart';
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
      phoneNumber: PhoneHelper.extractFromMap(data),
      photoUrl: (data['photoUrl'] ?? data['avatarUrl'] as String?),
      role: (data['role'] as String?) ?? 'user',
      isActive: (data['aktif'] as bool?) ?? (data['isActive'] as bool?) ?? true,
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
      'noHp': phoneNumber,
      'phoneNumber': phoneNumber,
      'photoUrl': photoUrl,
      'role': role,
      'aktif': isActive,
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
    _syncWithUserService();
    UserService.instance.addListener(_syncWithUserService);
  }

  void _syncWithUserService() {
    final userAccounts = UserService.instance.users;
    _users
      ..clear()
      ..addAll(userAccounts.map(AdminUserData.fromUserAccount));
    notifyListeners();
  }

  static final AdminUserService instance = AdminUserService._internal();

  final List<AdminUserData> _users = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;
  List<AdminUserData> get users => List.unmodifiable(_users);

  int get totalUsers => _users.length;
  int get activeUsers => _users.where((u) => u.isActive).length;
  int get inactiveUsers => _users.where((u) => !u.isActive).length;

  /// Sinkronisasi data pengguna dari UserService
  Future<void> fetchUsers({bool notify = true}) async {
    _isLoading = true;
    if (notify) notifyListeners();

    UserService.instance.ensureListening();
    _syncWithUserService();

    _isLoading = false;
    if (notify) notifyListeners();
  }

  /// Mengubah status aktif / nonaktif akun pengguna
  Future<bool> toggleUserStatus(String uid, bool currentStatus) async {
    final nextStatus = !currentStatus;
    final index = _users.indexWhere((u) => u.uid == uid);
    if (index != -1) {
      _users[index] = _users[index].copyWith(isActive: nextStatus);
      notifyListeners();
    }

    try {
      await UserService.instance.setAktif(uid, nextStatus);
      return true;
    } catch (e) {
      debugPrint('[AdminUserService] Gagal toggleUserStatus: $e');
      if (index != -1) {
        _users[index] = _users[index].copyWith(isActive: currentStatus);
        notifyListeners();
      }
      return false;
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

