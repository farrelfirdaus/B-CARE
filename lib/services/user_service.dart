import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../utils/phone_helper.dart';

/// Model Akun Pengguna B-CARE
class UserAccount {
  final String id;
  final String nama;
  final String email;
  final String noHp;
  final DateTime tanggalDaftar;
  final bool aktif;
  final int screeningCount;
  final String? photoUrl;
  final String role; // 'user' atau 'admin'
  final double latestBmi;
  final String? latestBmiCategory;

  const UserAccount({
    required this.id,
    required this.nama,
    required this.email,
    required this.noHp,
    required this.tanggalDaftar,
    this.aktif = true,
    this.screeningCount = 0,
    this.photoUrl,
    this.role = 'user',
    this.latestBmi = 0.0,
    this.latestBmiCategory,
  });

  bool get isAdmin => role == 'admin';

  String get initials {
    final parts = nama.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (nama.trim().length >= 2) {
      return nama.trim().substring(0, 2).toUpperCase();
    }
    if (nama.trim().isNotEmpty) {
      return nama.trim()[0].toUpperCase();
    }
    return 'BC';
  }

  String get tanggalDaftarFormatted {
    return DateFormat('dd MMM yyyy', 'id_ID').format(tanggalDaftar);
  }

  // Kompatibilitas alias properti
  String get fullName => nama;
  bool get isActive => aktif;
  String get phoneNumber => noHp;
  String get registeredAtFormatted => tanggalDaftarFormatted;

  UserAccount copyWith({
    String? id,
    String? nama,
    String? email,
    String? noHp,
    DateTime? tanggalDaftar,
    bool? aktif,
    int? screeningCount,
    String? photoUrl,
    String? role,
    double? latestBmi,
    String? latestBmiCategory,
  }) {
    return UserAccount(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      noHp: noHp ?? this.noHp,
      tanggalDaftar: tanggalDaftar ?? this.tanggalDaftar,
      aktif: aktif ?? this.aktif,
      screeningCount: screeningCount ?? this.screeningCount,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      latestBmi: latestBmi ?? this.latestBmi,
      latestBmiCategory: latestBmiCategory ?? this.latestBmiCategory,
    );
  }

  factory UserAccount.fromMap(String id, Map<String, dynamic> data) {
    DateTime parsedDate;
    final rawDate =
        data['createdAt'] ?? data['registeredAt'] ?? data['tanggalDaftar'];
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime(2026, 1, 15);
    } else {
      parsedDate = DateTime(2026, 1, 15);
    }

    final double bmi = (data['latestBmi'] as num?)?.toDouble() ?? 0.0;
    String bmiCat = (data['latestBmiCategory'] as String?) ?? 'Normal';
    if (bmi > 0 && data['latestBmiCategory'] == null) {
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

    final firstName = (data['firstName'] as String?) ?? '';
    final lastName = (data['lastName'] as String?) ?? '';
    final rawNama = (data['nama'] as String?) ?? '$firstName $lastName'.trim();
    final nama = rawNama.isEmpty ? 'Pengguna B-CARE' : rawNama;

    final isAktif = (data['aktif'] as bool?) ?? (data['isActive'] as bool?) ?? true;

    return UserAccount(
      id: id,
      nama: nama,
      email: (data['email'] as String?) ?? '',
      noHp: PhoneHelper.extractFromMap(data),
      photoUrl: (data['photoUrl'] ?? data['avatarUrl'] as String?),
      tanggalDaftar: parsedDate,
      aktif: isAktif,
      screeningCount: (data['screeningHistoryCount'] ??
              data['screeningCount'] as num?)
          ?.toInt() ??
          0,
      role: (data['role'] as String?) ?? 'user',
      latestBmi: bmi,
      latestBmiCategory: bmiCat,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'email': email,
      'noHp': noHp,
      'phoneNumber': noHp,
      'tanggalDaftar': tanggalDaftar.toIso8601String(),
      'aktif': aktif,
      'isActive': aktif,
      'screeningCount': screeningCount,
      'photoUrl': photoUrl,
      'role': role,
      'latestBmi': latestBmi,
      'latestBmiCategory': latestBmiCategory,
    };
  }
}

/// Service Pengguna terpusat (ChangeNotifier)
class UserService extends ChangeNotifier {
  static final UserService instance = UserService._internal();

  factory UserService() => instance;

  UserService._internal() {
    _initFirestoreListener();
  }

  final List<UserAccount> _users = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _firestoreSubscription;
  StreamSubscription<User?>? _authSubscription;
  FirebaseFirestore? _overrideFirestore;

  /// Mengganti instance Firestore atau seed data lokal khusus untuk unit testing
  @visibleForTesting
  void configureForTesting({
    FirebaseFirestore? firestore,
    List<UserAccount>? seedUsers,
  }) {
    _overrideFirestore = firestore;
    if (seedUsers != null) {
      _users
        ..clear()
        ..addAll(seedUsers);
      notifyListeners();
    }
  }

  /// Semua akun pengguna
  List<UserAccount> get users => List.unmodifiable(_users);

  /// Total pengguna terdaftar
  int get total => _users.length;

  /// Jumlah pengguna aktif
  int get jumlahAktif => _users.where((u) => u.aktif).length;

  /// Jumlah pengguna nonaktif
  int get jumlahNonaktif => _users.where((u) => !u.aktif).length;

  /// Realtime snapshot listener dari Firestore collection 'users'.
  /// Hanya aktif saat pengguna sudah terautentikasi agar tidak terkena PERMISSION_DENIED.
  void _initFirestoreListener() {
    try {
      if (Firebase.apps.isEmpty) return;

      if (FirebaseAuth.instance.currentUser != null) {
        _startUsersSnapshotListener();
      }

      _authSubscription?.cancel();
      _authSubscription =
          FirebaseAuth.instance.authStateChanges().listen((user) {
        if (user != null) {
          if (_firestoreSubscription == null) {
            _startUsersSnapshotListener();
          }
        } else {
          _firestoreSubscription?.cancel();
          _firestoreSubscription = null;
        }
      });
    } catch (e) {
      debugPrint('[UserService] Firebase not initialized: $e');
    }
  }

  void _startUsersSnapshotListener() {
    try {
      final firestore = _overrideFirestore ?? FirebaseFirestore.instance;
      _firestoreSubscription?.cancel();
      _firestoreSubscription =
          firestore.collection('users').snapshots().listen((snapshot) {
        final List<UserAccount> remoteUsers = snapshot.docs
            .map((doc) => UserAccount.fromMap(doc.id, doc.data()))
            .toList();

        _users
          ..clear()
          ..addAll(remoteUsers);

        notifyListeners();
      }, onError: (err) {
        debugPrint('[UserService] Firestore snapshots error: $err');
        _firestoreSubscription = null;
      });
    } catch (e) {
      debugPrint('[UserService] Gagal memulai listener users: $e');
    }
  }

  /// Memastikan listener realtime aktif jika user sudah login
  void ensureListening() {
    try {
      if (Firebase.apps.isNotEmpty &&
          FirebaseAuth.instance.currentUser != null &&
          _firestoreSubscription == null) {
        _startUsersSnapshotListener();
      }
    } catch (_) {}
  }

  /// Mengubah status aktif/nonaktif akun secara realtime
  Future<void> setAktif(String id, bool aktif) async {
    final index = _users.indexWhere((u) => u.id == id);
    final previousStatus = index != -1 ? _users[index].aktif : null;

    if (index != -1) {
      _users[index] = _users[index].copyWith(aktif: aktif);
      notifyListeners();
    }

    try {
      final firestore = _overrideFirestore ??
          (Firebase.apps.isNotEmpty ? FirebaseFirestore.instance : null);
      if (firestore != null) {
        await firestore.collection('users').doc(id).set({
          'aktif': aktif,
          'isActive': aktif,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('[UserService] Gagal sync status ke Firestore: $e');
      // Rollback status lokal jika gagal ke Firestore
      if (index != -1 && previousStatus != null) {
        _users[index] = _users[index].copyWith(aktif: previousStatus);
        notifyListeners();
      }
      rethrow;
    }
  }

  /// Menambahkan akun baru (misal saat registrasi)
  Future<void> tambahAkun(UserAccount akun) async {
    final cleanEmail = akun.email.trim().toLowerCase();
    final index = _users.indexWhere(
        (u) => u.id == akun.id || u.email.trim().toLowerCase() == cleanEmail);

    if (index != -1) {
      _users[index] = akun;
    } else {
      _users.insert(0, akun);
    }
    notifyListeners();

    try {
      if (Firebase.apps.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(akun.id)
            .set(akun.toMap(), SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('[UserService] Gagal menyimpan akun ke Firestore: $e');
    }
  }

  /// Mencari akun berdasarkan email (case-insensitive)
  UserAccount? cariByEmail(String email) {
    final clean = email.trim().toLowerCase();
    try {
      return _users.firstWhere((u) => u.email.trim().toLowerCase() == clean);
    } catch (_) {
      return null;
    }
  }

  /// Mencari akun berdasarkan ID
  UserAccount? findById(String id) {
    try {
      return _users.firstWhere((u) => u.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _firestoreSubscription?.cancel();
    super.dispose();
  }
}
