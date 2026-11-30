import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_session.dart';
import 'jadwal_kemo_service.dart';
import 'notifikasi_kemo_service.dart';
import 'preference_service.dart';
import 'skrining_service.dart';

/// Layanan autentikasi terpusat untuk aplikasi B-Care.
/// Menyediakan fungsi logout terpusat dan pemeriksaan status login in-memory.
class AuthService {
  AuthService._();

  /// Memeriksa status login aktif dari sesi in-memory (bukan dari persistent storage).
  static bool get isLoggedIn => AuthSession.instance.isLoggedIn;

  /// Mengambil user ID pengguna aktif (UID Firebase, Session User ID, atau Email)
  static String get currentUserId {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && user.uid.isNotEmpty) {
        return user.uid;
      }
    } catch (_) {}

    final sessionUserId = AuthSession.instance.userId;
    if (sessionUserId != null && sessionUserId.isNotEmpty) {
      return sessionUserId;
    }

    final prefEmail = PreferenceService.instance.currentUser.email.trim();
    if (prefEmail.isNotEmpty && prefEmail != 'user@example.com') {
      return prefEmail;
    }

    return '';
  }

/// Mengambil Firebase ID Token pengguna yang sedang login.
static Future<String?> getFirebaseIdToken() async {
  try {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      debugPrint('[AuthService] Tidak ada pengguna Firebase yang login.');
      return null;
    }

    return await user.getIdToken();
  } catch (e) {
    debugPrint('[AuthService] Gagal mengambil Firebase ID Token: ${e.runtimeType}');
    return null;
  }
}

  /// Mengambil Session ID aktif di perangkat
  static String get currentSessionId {
    return AuthSession.instance.sessionId ?? '';
  }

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
  /// - Membatalkan seluruh alarm dan notifikasi lokal kemoterapi
  /// - Mengosongkan sesi di memori (AuthSession)
  /// - Mengosongkan cache skrining lokal (SkriningService)
  /// - Sign out Firebase Authentication
  /// - Sign out Google Sign-In
  /// - Mengosongkan state pengguna di memori (PreferenceService)
  /// - Menghapus seluruh kunci sesi dan data pengguna di SharedPreferences
  static Future<void> logout() async {
    final prevUserId = currentUserId;
    final prevSessionId = currentSessionId;

    // 1. Batalkan seluruh alarm dan notifikasi lokal kemoterapi agar tidak bocor ke akun lain
    try {
      await NotifikasiKemoService()
          .batalkanSemua()
          .timeout(const Duration(seconds: 2), onTimeout: () {
        debugPrint('[AuthService] batalkanSemua notifikasi timeout 2 detik');
      });
      debugPrint('[AuthService] Seluruh alarm/notifikasi dibatalkan saat logout untuk user: $prevUserId, session: $prevSessionId');
    } catch (e) {
      debugPrint('[AuthService] Gagal membatalkan notifikasi kemo saat logout: $e');
    }

    // 2. Bersihkan memori jadwal kemoterapi
    try {
      JadwalKemoService.activeInstance?.bersihkanDataMemori();
    } catch (e) {
      debugPrint('[AuthService] Gagal membersihkan memori JadwalKemoService: $e');
    }

    // 3. Reset state in-memory
    AuthSession.instance.logout();

    // 4. Bersihkan cache skrining lokal agar data tidak tertukar ke akun berikutnya
    try {
      SkriningService.instance.clear();
    } catch (e) {
      debugPrint('[AuthService] Gagal membersihkan SkriningService: $e');
    }

    // 5. Sign out Firebase Authentication secara terpisah dengan timeout 2 detik
    try {
      await FirebaseAuth.instance
          .signOut()
          .timeout(const Duration(seconds: 2), onTimeout: () {
        debugPrint('[AuthService] signOut FirebaseAuth timeout 2 detik');
      });
    } catch (e) {
      debugPrint('[AuthService] Gagal signOut FirebaseAuth: $e');
    }

    // 6. Sign out Google Sign-In secara terpisah dengan timeout 2 detik
    try {
      await GoogleSignIn.instance
          .signOut()
          .timeout(const Duration(seconds: 2), onTimeout: () {
        debugPrint('[AuthService] signOut GoogleSignIn timeout 2 detik');
      });
    } catch (e) {
      debugPrint('[AuthService] Gagal signOut GoogleSignIn: $e');
    }

    // 7. Reset PreferenceService in-memory state
    try {
      await PreferenceService.instance.clearSession();
    } catch (e) {
      debugPrint('[AuthService] Gagal clearSession PreferenceService: $e');
    }

    // 8. Hapus seluruh data sesi/kredensial lokal di SharedPreferences dengan timeout 2 detik
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 2),
        onTimeout: () => throw TimeoutException('SharedPreferences timeout'),
      );
      await prefs.remove('bcare_is_logged_in');
      await prefs.remove('bcare_user_email');
      await prefs.remove('bcare_user_role');
      await prefs.remove('bcare_user_id');
      await prefs.remove('bcare_session_id');
      await prefs.remove('user_token');
      await prefs.remove('user_role');
      await prefs.remove('is_logged_in');
    } catch (e) {
      debugPrint('[AuthService] Gagal membersihkan SharedPreferences: $e');
    }

    debugPrint('[AuthService] Sesi logout terpusat telah selesai untuk user: $prevUserId');
  }
}
