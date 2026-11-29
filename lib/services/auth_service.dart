import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_session.dart';
import 'preference_service.dart';
import 'skrining_service.dart';

/// Layanan autentikasi terpusat untuk aplikasi B-Care.
/// Menyediakan fungsi logout terpusat dan pemeriksaan status login in-memory.
class AuthService {
  AuthService._();

  /// Memeriksa status login aktif dari sesi in-memory (bukan dari persistent storage).
  static bool get isLoggedIn => AuthSession.instance.isLoggedIn;

  /// Mengambil nama pengguna aktif sesuai urutan prioritas:
  /// 1. Firebase Authentication currentUser.displayName (jika tersedia dan tidak kosong)
  /// 2. Nama dari profil pengguna tersimpan (PreferenceService.instance.currentUser.fullName)
  /// 3. Nama dari sesi aktif in-memory (AuthSession.instance.nama)
  /// 4. Teks netral: "Pengguna" (jangan tampilkan nama akun lain)
  static String get activeUserName {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final fbDisplayName = user?.displayName?.trim();
      if (fbDisplayName != null &&
          fbDisplayName.isNotEmpty &&
          fbDisplayName.toLowerCase() != 'carmenita lestari') {
        return fbDisplayName;
      }
    } catch (_) {}

    final prefFullName = PreferenceService.instance.currentUser.fullName.trim();
    if (prefFullName.isNotEmpty &&
        prefFullName.toLowerCase() != 'carmenita lestari' &&
        prefFullName.toLowerCase() != 'user') {
      return prefFullName;
    }

    final sessionName = AuthSession.instance.nama?.trim();
    if (sessionName != null &&
        sessionName.isNotEmpty &&
        sessionName.toLowerCase() != 'carmenita lestari') {
      return sessionName;
    }

    return 'Pengguna';
  }

  /// Mengambil email pengguna aktif sesuai urutan prioritas:
  /// 1. Firebase Authentication currentUser.email (jika tersedia dan tidak kosong)
  /// 2. Email dari profil pengguna tersimpan (PreferenceService.instance.currentUser.email)
  static String get activeUserEmail {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final fbEmail = user?.email?.trim();
      if (fbEmail != null && fbEmail.isNotEmpty) {
        return fbEmail;
      }
    } catch (_) {}

    final prefEmail = PreferenceService.instance.currentUser.email.trim();
    if (prefEmail.isNotEmpty) {
      return prefEmail;
    }

    return '';
  }

  /// Menghapus seluruh sesi:
  /// - Mengosongkan sesi di memori (AuthSession)
  /// - Mengosongkan cache skrining lokal (SkriningService)
  /// - Sign out Firebase Authentication
  /// - Mengosongkan state pengguna di memori (PreferenceService)
  /// - Menghapus seluruh kunci sesi dan data pengguna di SharedPreferences
  static Future<void> logout() async {
    // 1. Reset state in-memory
    AuthSession.instance.logout();

    // 2. Bersihkan cache skrining lokal agar data tidak tertukar ke akun berikutnya
    try {
      SkriningService.instance.clear();
    } catch (e) {
      debugPrint('[AuthService] Gagal membersihkan SkriningService: $e');
    }

    // 3. Sign out Firebase Authentication secara terpisah dengan timeout 2 detik
    try {
      await FirebaseAuth.instance
          .signOut()
          .timeout(const Duration(seconds: 2), onTimeout: () {
        debugPrint('[AuthService] signOut FirebaseAuth timeout 2 detik');
      });
    } catch (e) {
      debugPrint('[AuthService] Gagal signOut FirebaseAuth: $e');
    }

    // 4. Sign out Google Sign-In secara terpisah dengan timeout 2 detik
    try {
      await GoogleSignIn.instance
          .signOut()
          .timeout(const Duration(seconds: 2), onTimeout: () {
        debugPrint('[AuthService] signOut GoogleSignIn timeout 2 detik');
      });
    } catch (e) {
      debugPrint('[AuthService] Gagal signOut GoogleSignIn: $e');
    }

    // 5. Reset PreferenceService in-memory state
    try {
      await PreferenceService.instance.clearSession();
    } catch (e) {
      debugPrint('[AuthService] Gagal clearSession PreferenceService: $e');
    }

    // 6. Hapus seluruh data sesi/kredensial lokal di SharedPreferences dengan timeout 2 detik
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 2),
        onTimeout: () => throw TimeoutException('SharedPreferences timeout'),
      );
      await prefs.remove('bcare_is_logged_in');
      await prefs.remove('bcare_user_email');
      await prefs.remove('bcare_user_role');
      await prefs.remove('user_token');
      await prefs.remove('user_role');
      await prefs.remove('is_logged_in');
    } catch (e) {
      debugPrint('[AuthService] Gagal membersihkan SharedPreferences: $e');
    }

    debugPrint('[AuthService] Sesi logout terpusat telah selesai');
  }
}
