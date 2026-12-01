import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/preference_service.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Hasil proses autentikasi
class AuthResult {
  final bool isSuccess;
  final String? errorMessage;
  final String role; // 'admin' atau 'user'
  final String email;
  final User? user;
  final bool belumTerdaftar;
  /// Pesan peringatan jika pengiriman email verifikasi saat registrasi gagal.
  /// Non-null berarti akun berhasil dibuat tetapi email verifikasi tidak terkirim;
  /// pengguna perlu menekan "Kirim ulang" di VerifikasiScreen.
  final String? emailVerificationWarning;

  const AuthResult({
    required this.isSuccess,
    this.errorMessage,
    this.role = 'user',
    required this.email,
    this.user,
    this.emailVerificationWarning,
    this.belumTerdaftar = false,  
  });

  factory AuthResult.success({
    required String email,
    required String role,
    User? user,
    String? emailVerificationWarning,
  }) {
    return AuthResult(
      isSuccess: true,
      email: email,
      role: role,
      user: user,
      emailVerificationWarning: emailVerificationWarning,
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
  
  factory AuthResult.notRegistered({String email = ''}) {
    return AuthResult(
      isSuccess: false,
      errorMessage:
          'Akun B-CARE dengan email ini belum terdaftar. Silakan daftar terlebih dahulu.',
      email: email,
      role: 'user',
      belumTerdaftar: true,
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

      // Ambil dokumen user dari Cloud Firestore untuk membaca role & status aktif
      final status = await _fetchAndSyncUserStatus(user.uid, cleanEmail);
      if (!status.isActive) {
        await AuthService.logout();
        return AuthResult.failed(
          'Akun Anda dinonaktifkan. Silakan hubungi petugas.',
          email: cleanEmail,
        );
      }
      final role = status.role;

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

      // Buat dokumen users/{uid} di Cloud Firestore (nomor HP kosong; diisi di Identitas Pengguna)
      await _firestore.collection('users').doc(user.uid).set({
        'firstName': cleanFirst,
        'lastName': cleanLast,
        'email': cleanEmail,
        'role': 'user',
        'aktif': true,
        'isActive': true,
        'screeningHistoryCount': 0,
        'latestBmi': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Update displayName di Firebase Auth
      await user.updateDisplayName('$cleanFirst $cleanLast'.trim());

      // Kirim email verifikasi bawaan Firebase; jika gagal, teruskan peringatan ke layar
      String? emailVerificationWarning;
      try {
        await user.sendEmailVerification();
      } catch (e) {
        debugPrint('[RoleService] Gagal mengirim email verifikasi awal: $e');
        String warnMsg = 'Email verifikasi gagal terkirim otomatis. Gunakan tombol "Kirim ulang" di layar verifikasi.';
        if (e is FirebaseAuthException && e.code == 'too-many-requests') {
          warnMsg = 'Terlalu banyak permintaan pengiriman email verifikasi. Gunakan tombol "Kirim ulang" setelah beberapa saat.';
        }
        emailVerificationWarning = warnMsg;
      }

      // Update cache in-memory PreferenceService
      PreferenceService.instance.updateUser(
        UserModel(
          firstName: cleanFirst,
          lastName: cleanLast,
          email: cleanEmail,
          phoneNumber: '',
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
        emailVerificationWarning: emailVerificationWarning,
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

  /// Mengambil role & status aktif dari dokumen Firestore users/{uid}
  /// serta menyelaraskan PreferenceService.
  Future<({String role, bool isActive})> _fetchAndSyncUserStatus(
      String uid, String fallbackEmail) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        final role = (data['role'] as String?) ?? 'user';
        final bool isActive =
            (data['aktif'] as bool?) ?? (data['isActive'] as bool?) ?? true;
        if (!isActive) {
          return (role: role, isActive: false);
        }
        // Sinkronkan seluruh data profil (termasuk nomor HP & foto) langsung dari Firestore
        await PreferenceService.instance.syncUserDataFromFirestore();
        return (role: role, isActive: true);
      }
    } catch (e) {
      debugPrint('[RoleService] Gagal membaca dokumen user di Firestore: $e');
    }
    return (role: 'user', isActive: true);
  }

  /// Mengambil role dari dokumen Firestore users/{uid} dan menyelaraskan PreferenceService
  Future<String> _fetchAndSyncUserRole(String uid, String fallbackEmail) async {
    final status = await _fetchAndSyncUserStatus(uid, fallbackEmail);
    return status.role;
  }

  /// Memeriksa role aktif pengguna saat ini dari Cloud Firestore
  Future<String> getCurrentRole() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return 'user';
      }
      return await _fetchAndSyncUserRole(user.uid, user.email ?? '');
    } catch (e) {
      debugPrint('[RoleService] Gagal membaca user auth: $e');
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
        final effectiveEmail =
            cleanEmail.isNotEmpty ? cleanEmail : (user.email ?? '');
        final status = await _fetchAndSyncUserStatus(user.uid, effectiveEmail);
        if (!status.isActive) {
          await AuthService.logout();
          return AuthResult.failed(
            'Akun Anda dinonaktifkan. Silakan hubungi petugas.',
            email: effectiveEmail,
          );
        }
        final role = status.role;
        debugPrint('[RoleService] Google login berhasil sebagai $role ($effectiveEmail, uid: ${user.uid})');
        return AuthResult.success(
          email: effectiveEmail,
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
  /// Hanya akun yang SUDAH terdaftar di B-CARE (punya dokumen users/{uid}) yang boleh masuk.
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

      // Hanya akun yang SUDAH terdaftar di B-CARE yang boleh masuk
      bool sudahTerdaftar;
      try {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        sudahTerdaftar = doc.exists;
      } catch (e) {
        debugPrint('[RoleService] Gagal memeriksa akun Google: $e');
        await _keluarkanSesiGoogle();
        return AuthResult.failed(
          'Tidak dapat memeriksa akun. Periksa koneksi internet lalu coba lagi.',
          email: email,
        );
      }

      if (!sudahTerdaftar) {
        // Firebase otomatis membuat akun saat login Google pertama kali.
        // Hapus agar tidak ada akun yatim.
        try {
          if (userCredential.additionalUserInfo?.isNewUser == true) {
            await user.delete();
          }
        } catch (e) {
          debugPrint('[RoleService] Gagal menghapus akun Google baru: $e');
        }
        await _keluarkanSesiGoogle();
        return AuthResult.notRegistered(email: email);
      }

      final status = await _fetchAndSyncUserStatus(user.uid, email);
      if (!status.isActive) {
        await AuthService.logout();
        return AuthResult.failed(
          'Akun Anda dinonaktifkan. Silakan hubungi petugas.',
          email: email,
        );
      }
      final role = status.role;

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

  /// Keluar dari sesi Firebase dan Google (dipakai saat akun Google belum terdaftar)
  Future<void> _keluarkanSesiGoogle() async {
    try {
      await _auth.signOut();
    } catch (_) {}
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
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
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        await PreferenceService.instance.syncUserDataFromFirestore();
      } else {
        await PreferenceService.instance.syncUserDataFromFirestore();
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
