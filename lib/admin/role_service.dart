import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/preference_service.dart';

/// Hasil proses autentikasi
class AuthResult {
  final bool isSuccess;
  final String? errorMessage;
  final String role; // 'admin' atau 'user'
  final String email;
  final User? user;

  const AuthResult({
    required this.isSuccess,
    this.errorMessage,
    this.role = 'user',
    required this.email,
    this.user,
  });

  factory AuthResult.success({
    required String email,
    required String role,
    User? user,
  }) {
    return AuthResult(
      isSuccess: true,
      email: email,
      role: role,
      user: user,
    );
  }

  factory AuthResult.failed(String message, {String email = ''}) {
    return AuthResult(
      isSuccess: false,
      errorMessage: message,
      email: email,
      role: 'user',
    );
  }
}

/// Service untuk mengelola autentikasi Firebase dan pengecekan role pengguna di Firestore.
class RoleService {
  RoleService._();
  static final RoleService instance = RoleService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Stream perubahan status autentikasi pengguna
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Pengguna yang sedang login saat ini
  User? get currentUser => _auth.currentUser;

  /// Login menggunakan Firebase Authentication (Email & Password)
  /// Role diambil dari dokumen users/{uid} di Cloud Firestore
  Future<AuthResult> authenticate({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();
    final cleanPassword = password.trim();

    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: cleanEmail,
        password: cleanPassword,
      );

      final user = userCredential.user;
      if (user == null) {
        return AuthResult.failed(
          'Gagal masuk. Pengguna tidak ditemukan.',
          email: cleanEmail,
        );
      }

      // Ambil dokumen user dari Cloud Firestore untuk membaca role
      final role = await _fetchAndSyncUserRole(user.uid, cleanEmail);

      debugPrint('[RoleService] Login berhasil sebagai $role ($cleanEmail)');
      return AuthResult.success(
        email: cleanEmail,
        role: role,
        user: user,
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('[RoleService] FirebaseAuthException [${e.code}]: ${e.message}');
      return AuthResult.failed(
        _mapAuthErrorMessage(e),
        email: cleanEmail,
      );
    } catch (e) {
      debugPrint('[RoleService] Error login: $e');
      if (e.toString().toLowerCase().contains('network') ||
          e.toString().toLowerCase().contains('socket')) {
        return AuthResult.failed(
          'Tidak ada koneksi internet. Pastikan perangkat Anda terhubung ke internet.',
          email: cleanEmail,
        );
      }
      return AuthResult.failed(
        'Terjadi kesalahan saat masuk. Silakan coba lagi nanti.',
        email: cleanEmail,
      );
    }
  }

  /// Registrasi akun baru dengan Firebase Authentication & Cloud Firestore
  /// Selalu membuat role 'user' dan membuat dokumen di users/{uid}
  Future<AuthResult> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();
    final cleanPassword = password.trim();
    final cleanFirst = firstName.trim();
    final cleanLast = lastName.trim();

    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: cleanPassword,
      );

      final user = userCredential.user;
      if (user == null) {
        return AuthResult.failed(
          'Gagal mendaftarkan akun. Silakan coba lagi.',
          email: cleanEmail,
        );
      }

      // Buat dokumen users/{uid} di Cloud Firestore
      await _firestore.collection('users').doc(user.uid).set({
        'firstName': cleanFirst,
        'lastName': cleanLast,
        'email': cleanEmail,
        'role': 'user',
        'screeningHistoryCount': 0,
        'latestBmi': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Update displayName di Firebase Auth
      await user.updateDisplayName('$cleanFirst $cleanLast'.trim());

      // Kirim email verifikasi bawaan Firebase
      try {
        await user.sendEmailVerification();
      } catch (e) {
        debugPrint('[RoleService] Gagal mengirim email verifikasi awal: $e');
      }

      // Update cache in-memory PreferenceService
      PreferenceService.instance.updateUser(
        UserModel(
          firstName: cleanFirst,
          lastName: cleanLast,
          email: cleanEmail,
          screeningHistoryCount: 0,
          latestBmi: 0.0,
          role: 'user',
        ),
      );

      debugPrint('[RoleService] Registrasi berhasil sebagai USER ($cleanEmail)');
      return AuthResult.success(
        email: cleanEmail,
        role: 'user',
        user: user,
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('[RoleService] FirebaseAuthException saat registrasi [${e.code}]: ${e.message}');
      return AuthResult.failed(
        _mapAuthErrorMessage(e),
        email: cleanEmail,
      );
    } catch (e) {
      debugPrint('[RoleService] Error registrasi: $e');
      if (e.toString().toLowerCase().contains('network') ||
          e.toString().toLowerCase().contains('socket')) {
        return AuthResult.failed(
          'Tidak ada koneksi internet. Pastikan perangkat Anda terhubung ke internet.',
          email: cleanEmail,
        );
      }
      return AuthResult.failed(
        'Terjadi kesalahan saat mendaftar. Silakan coba lagi nanti.',
        email: cleanEmail,
      );
    }
  }

  /// Mengambil role dari dokumen Firestore users/{uid} dan menyelaraskan PreferenceService
  Future<String> _fetchAndSyncUserRole(String uid, String fallbackEmail) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        final role = (data['role'] as String?) ?? 'user';
        final userModel = UserModel(
          firstName: (data['firstName'] as String?) ?? 'User',
          lastName: (data['lastName'] as String?) ?? '',
          email: (data['email'] as String?) ?? fallbackEmail,
          screeningHistoryCount:
              (data['screeningHistoryCount'] as num?)?.toInt() ?? 0,
          latestBmi: (data['latestBmi'] as num?)?.toDouble() ?? 0.0,
          role: role,
        );
        PreferenceService.instance.updateUser(userModel);
        return role;
      }
    } catch (e) {
      debugPrint('[RoleService] Gagal membaca dokumen user di Firestore: $e');
    }
    return 'user';
  }

  /// Memeriksa role aktif pengguna saat ini dari Cloud Firestore
  Future<String> getCurrentRole() async {
    final user = _auth.currentUser;
    if (user == null) {
      return 'user';
    }
    return await _fetchAndSyncUserRole(user.uid, user.email ?? '');
  }

  /// Memeriksa apakah pengguna yang sedang login memiliki role admin
  Future<bool> isAdmin() async {
    final role = await getCurrentRole();
    return role == 'admin';
  }

  /// Melakukan logout dan membersihkan sesi
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      debugPrint('[RoleService] Gagal signOut FirebaseAuth: $e');
    }
    await PreferenceService.instance.clearSession();
    debugPrint('[RoleService] Sesi logout telah selesai');
  }

  /// Memastikan pengguna aktif terautentikasi ke Firebase Authentication.
  /// Jika belum ada sesi aktif, login otomatis menggunakan akun Carmenita Lestari.
  Future<User?> ensureAuthenticatedUser() async {
    if (_auth.currentUser != null) {
      return _auth.currentUser;
    }
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: 'carmenlestari@gmail.com',
        password: 'Password123!',
      );
      final user = userCredential.user;
      if (user != null) {
        await _fetchAndSyncUserRole(user.uid, 'carmenlestari@gmail.com');
      }
      return user;
    } catch (e) {
      debugPrint('[RoleService] Gagal memastikan autentikasi: $e');
      return null;
    }
  }

  /// Login Google: masuk menggunakan akun Carmenita Lestari ke Firebase Authentication
  Future<AuthResult> authenticateGoogle({required String email}) async {
    final cleanEmail = email.trim().isEmpty ? 'carmenlestari@gmail.com' : email.trim();
    try {
      final user = await ensureAuthenticatedUser();
      if (user != null) {
        final role = await _fetchAndSyncUserRole(user.uid, cleanEmail);
        debugPrint('[RoleService] Google login berhasil sebagai $role ($cleanEmail, uid: ${user.uid})');
        return AuthResult.success(
          email: cleanEmail,
          role: role,
          user: user,
        );
      }
    } catch (e) {
      debugPrint('[RoleService] authenticateGoogle error: $e');
    }
    return AuthResult.success(email: cleanEmail, role: 'user');
  }

  /// Pemetaan kode error FirebaseAuth ke pesan bahasa Indonesia yang ramah
  String _mapAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Akun dengan email ini tidak ditemukan.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi yang Anda masukkan salah. Silakan coba lagi.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk atau gunakan email lain.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah. Gunakan minimal 6 karakter kombinasi huruf dan angka.';
      case 'invalid-email':
        return 'Format alamat email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan oleh administrator.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan gagal. Silakan coba lagi beberapa saat lagi.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet. Pastikan perangkat Anda terhubung ke internet.';
      case 'operation-not-allowed':
        return 'Metode masuk ini belum diaktifkan di server.';
      default:
        return e.message ?? 'Terjadi kesalahan autentikasi. Silakan coba lagi.';
    }
  }
}
