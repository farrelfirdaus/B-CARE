import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/preference_service.dart';
import 'admin_constants.dart';

/// Hasil proses autentikasi
class AuthResult {
  final bool isSuccess;
  final String? errorMessage;
  final String role; // 'admin' atau 'user'
  final String email;

  const AuthResult({
    required this.isSuccess,
    this.errorMessage,
    this.role = 'user',
    required this.email,
  });

  factory AuthResult.success({required String email, required String role}) {
    return AuthResult(
      isSuccess: true,
      email: email,
      role: role,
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

/// Service untuk mengelola autentikasi dan pengecekan role pengguna.
///
/// CATATAN PENTING:
/// Implementasi saat ini menggunakan data mock untuk keperluan development lokal
/// sebelum Firebase Authentication dan Cloud Firestore dihubungkan.
///
/// ============================================================================
/// TODO (TAHAP BERIKUTNYA): Ganti implementasi ini ke Firebase Authentication & Firestore:
/// 1. Panggil `FirebaseAuth.instance.signInWithEmailAndPassword(email: ..., password: ...)`.
/// 2. Ambil dokumen user dari Firestore: `FirebaseFirestore.instance.collection('users').doc(uid).get()`.
/// 3. Baca field `role` dari dokumen tersebut.
/// 4. Validasi server-side via Firestore Security Rules untuk data sensitif.
/// ============================================================================
class RoleService {
  RoleService._();
  static final RoleService instance = RoleService._();

  /// Mengecek kredensial login dan menentukan role.
  ///
  /// Aturan:
  /// - Jika email adalah akun admin development (admin12345@gmail.com):
  ///   Kata sandi harus sesuai dengan AdminDevConstants.devAdminPassword.
  ///   Jika salah, kembalikan pesan error.
  /// - Untuk email user biasa:
  ///   Perilaku lama dipertahankan (email dan password apa pun yang terisi diizinkan)
  ///   dan selalu menghasilkan role 'user'.
  Future<AuthResult> authenticate({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();
    final cleanPassword = password.trim();

    // Simulasi delay jaringan kecil (300ms) agar transisi UI & spinner halus
    await Future.delayed(const Duration(milliseconds: 300));

    // Pengecekan khusus akun admin development sementara
    if (cleanEmail.toLowerCase() == AdminDevConstants.devAdminEmail.toLowerCase()) {
      if (cleanPassword == AdminDevConstants.devAdminPassword) {
        debugPrint('[RoleService] Login berhasil sebagai ADMIN ($cleanEmail)');
        await PreferenceService.instance.saveSession(
          email: cleanEmail,
          role: 'admin',
        );
        return AuthResult.success(email: cleanEmail, role: 'admin');
      } else {
        debugPrint('[RoleService] Password admin salah untuk $cleanEmail');
        // Pesan error berbahasa Indonesia tanpa membocorkan eksistensi akun
        return AuthResult.failed(
          'Email atau kata sandi yang Anda masukkan salah. Silakan coba lagi.',
          email: cleanEmail,
        );
      }
    }

    // Untuk semua user biasa: email & password apa pun yang terisi diizinkan (perilaku lama)
    debugPrint('[RoleService] Login berhasil sebagai USER ($cleanEmail)');
    await PreferenceService.instance.saveSession(
      email: cleanEmail,
      role: 'user',
    );
    return AuthResult.success(email: cleanEmail, role: 'user');
  }

  /// Login Google hanya untuk user biasa dan TIDAK PERNAH menghasilkan role admin
  Future<AuthResult> authenticateGoogle({required String email}) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final cleanEmail = email.trim().isEmpty ? 'carmenita.lestari@gmail.com' : email.trim();
    
    debugPrint('[RoleService] Login Google berhasil sebagai USER ($cleanEmail)');
    await PreferenceService.instance.saveSession(
      email: cleanEmail,
      role: 'user', // Selalu user biasa
    );
    return AuthResult.success(email: cleanEmail, role: 'user');
  }

  /// Memeriksa role aktif pengguna dari sesi lokal
  Future<String> getCurrentRole() async {
    return await PreferenceService.instance.getSavedRole();
  }

  /// Memeriksa apakah sesi saat ini adalah role admin
  Future<bool> isAdmin() async {
    final role = await getCurrentRole();
    return role == 'admin';
  }

  /// Melakukan logout dan membersihkan seluruh sesi lokal
  Future<void> logout() async {
    await PreferenceService.instance.clearSession();
    debugPrint('[RoleService] Sesi telah dibersihkan');
  }
}
