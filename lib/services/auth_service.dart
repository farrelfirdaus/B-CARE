import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_session.dart';
import 'preference_service.dart';

/// Layanan autentikasi terpusat untuk aplikasi B-Care.
/// Menyediakan fungsi logout terpusat dan pemeriksaan status login in-memory.
class AuthService {
  AuthService._();

  /// Memeriksa status login aktif dari sesi in-memory (bukan dari persistent storage).
  static bool get isLoggedIn => AuthSession.instance.isLoggedIn;

  /// Menghapus seluruh sesi:
  /// - Mengosongkan sesi di memori (AuthSession)
  /// - Sign out Firebase Authentication
  /// - Mengosongkan state pengguna di memori (PreferenceService)
  /// - Menghapus seluruh kunci sesi dan data pengguna di SharedPreferences
  static Future<void> logout() async {
    // 1. Reset state in-memory
    AuthSession.instance.logout();

    // 2. Sign out Firebase Authentication
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      debugPrint('[AuthService] Gagal signOut FirebaseAuth: $e');
    }

    // 3. Reset PreferenceService in-memory state
    try {
      await PreferenceService.instance.clearSession();
    } catch (e) {
      debugPrint('[AuthService] Gagal clearSession PreferenceService: $e');
    }

    // 4. Hapus seluruh data sesi/kredensial lokal di SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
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
