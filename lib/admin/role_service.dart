import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/preference_service.dart';
import '../services/user_service.dart';
import 'package:google_sign_in/google_sign_in.dart';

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
  FirebaseAuth? _mockAuth;
  FirebaseFirestore? _mockFirestore;

  FirebaseAuth get _auth => _mockAuth ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore => _mockFirestore ?? FirebaseFirestore.instance;

  @visibleForTesting
  void setMockInstances({FirebaseAuth? auth, FirebaseFirestore? firestore}) {
    _mockAuth = auth;
    _mockFirestore = firestore;
  }

  /// Stream perubahan status autentikasi pengguna
  Stream<User?> get authStateChanges {
    try {
      return _auth.authStateChanges();
    } catch (_) {
      return const Stream.empty();
    }
  }

  /// Pengguna yang sedang login saat ini
  User? get currentUser {
    try {
      return _auth.currentUser;
    } catch (_) {
      return null;
    }
  }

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
        'aktif': true,
        'isActive': true,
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

      // Tambahkan ke UserService agar Total Pengguna bertambah realtime
      UserService.instance.tambahAkun(
        UserAccount(
          id: user.uid,
          nama: '$cleanFirst $cleanLast'.trim().isEmpty
              ? 'Pengguna B-CARE'
              : '$cleanFirst $cleanLast'.trim(),
          email: cleanEmail,
          noHp: '',
          tanggalDaftar: DateTime.now(),
          aktif: true,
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
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return 'user';
      }
      return await _fetchAndSyncUserRole(user.uid, user.email ?? '');
    } catch (_) {
      return 'user';
    }
  }

  /// Memeriksa apakah pengguna yang sedang login memiliki role admin
  Future<bool> isAdmin() async {
    final role = await getCurrentRole();
    return role == 'admin';
  }

  /// Melakukan logout dan membersihkan sesi terpusat
  Future<void> logout() async {
    await AuthService.logout();
  }

  /// Mengambil pengguna aktif jika sudah terautentikasi ke Firebase Authentication.
  /// Tidak melakukan login otomatis jika belum ada sesi.
  Future<User?> ensureAuthenticatedUser() async {
    return _auth.currentUser;
  }

  /// Login Google: masuk menggunakan akun ke Firebase Authentication saat dipilih eksplisit
  Future<AuthResult> authenticateGoogle({required String email}) async {
    final cleanEmail = email.trim();
    try {
      if (_auth.currentUser == null) {
        return await signInWithGoogle();
      }
      final user = _auth.currentUser;
      if (user != null) {
        final role = await _fetchAndSyncUserRole(
          user.uid,
          cleanEmail.isNotEmpty ? cleanEmail : (user.email ?? ''),
        );
        debugPrint('[RoleService] Google login berhasil sebagai $role ($cleanEmail, uid: ${user.uid})');
        return AuthResult.success(
          email: cleanEmail,
          role: role,
          user: user,
        );
      }
    } catch (e) {
      debugPrint('[RoleService] authenticateGoogle error: $e');
      if (e is FirebaseAuthException) {
        return AuthResult.failed(_mapAuthErrorMessage(e), email: cleanEmail);
      }
      return AuthResult.failed('Gagal masuk dengan Google: $e', email: cleanEmail);
    }
    return AuthResult.success(email: cleanEmail, role: 'user');
  }

  /// Login resmi Google menggunakan GoogleAuthProvider di Firebase Authentication.
  /// Membuka alur resmi Google (pemilih akun / form email & password resmi dari Google).
  Future<AuthResult> signInWithGoogle() async {
    try {
    final googleSignIn = GoogleSignIn.instance;

    await googleSignIn.initialize();

    final googleUser = await googleSignIn.authenticate();
    final googleAuth = googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    final user = userCredential.user;

    if (user == null) {
      return AuthResult.failed(
        'Gagal masuk dengan Google. Akun tidak ditemukan.',
      );
    }

    final email = user.email ?? '';
    await _ensureFirestoreUserExists(user, email);
    final role = await _fetchAndSyncUserRole(user.uid, email);

    debugPrint(
      '[RoleService] Google login berhasil sebagai $role '
      '($email, uid: ${user.uid})',
    );

    return AuthResult.success(
      email: email,
      role: role,
      user: user,
    );
  } on FirebaseAuthException catch (e) {
    debugPrint(
      '[RoleService] FirebaseAuthException saat login Google '
      '[${e.code}]: ${e.message}',
    );

    return AuthResult.failed(_mapAuthErrorMessage(e));
  } catch (e) {
    debugPrint('[RoleService] Error signInWithGoogle: $e');

    final errorStr = e.toString().toLowerCase();

    if (errorStr.contains('cancel') ||
        errorStr.contains('batal') ||
        errorStr.contains('closed')) {
      return AuthResult.failed('Proses login Google dibatalkan.');
    }

    if (errorStr.contains('network') || errorStr.contains('socket')) {
      return AuthResult.failed(
        'Tidak ada koneksi internet. Pastikan perangkat Anda terhubung ke internet.',
      );
    }

    return AuthResult.failed('Gagal masuk dengan Google: $e');
  }
}

  /// Memastikan dokumen pengguna Google tersimpan di Cloud Firestore jika pengguna baru
  Future<void> _ensureFirestoreUserExists(User user, String email) async {
    try {
      final docRef = _firestore.collection('users').doc(user.uid);
      final doc = await docRef.get();
      if (!doc.exists) {
        final displayName = user.displayName ?? '';
        final parts = displayName.trim().split(' ');
        final firstName = parts.isNotEmpty ? parts.first : 'User';
        final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

        await docRef.set({
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'role': 'user',
          'screeningHistoryCount': 0,
          'latestBmi': 0,
          'aktif': true,
          'isActive': true,
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        PreferenceService.instance.updateUser(
          UserModel(
            firstName: firstName,
            lastName: lastName,
            email: email,
            screeningHistoryCount: 0,
            latestBmi: 0.0,
            role: 'user',
          ),
        );

        // Tambahkan ke UserService
        UserService.instance.tambahAkun(
          UserAccount(
            id: user.uid,
            nama: displayName.trim().isEmpty ? 'Pengguna B-CARE' : displayName.trim(),
            email: email,
            noHp: '',
            tanggalDaftar: DateTime.now(),
            aktif: true,
            role: 'user',
          ),
        );
      }
    } catch (e) {
      debugPrint('[RoleService] _ensureFirestoreUserExists error: $e');
    }
  }

  /// Pemetaan kode error FirebaseAuth ke pesan bahasa Indonesia yang ramah
  String _mapAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'web-context-cancelled':
      case 'user-cancelled':
      case 'canceled':
      case 'popup-closed-by-user':
        return 'Proses login Google dibatalkan.';
      case 'account-exists-with-different-credential':
        return 'Akun dengan email ini sudah terdaftar dengan metode masuk lain.';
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
