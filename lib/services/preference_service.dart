import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'auth_session.dart';

/// Service lokal untuk menyimpan preferensi aplikasi dan cache pengguna
class PreferenceService {
  PreferenceService._();
  static final PreferenceService instance = PreferenceService._();

  // In-memory state cache
  bool _hasShownNotifPrompt = false;
  bool _notifJadwal = true;
  bool _notifHasil = true;
  bool _notifTips = true;
  bool _notifPromo = false;

  UserModel _currentUser = UserModel.initial();

  // Getters
  bool get hasShownNotifPrompt => _hasShownNotifPrompt;
  bool get notifJadwal => _notifJadwal;
  bool get notifHasil => _notifHasil;
  bool get notifTips => _notifTips;
  bool get notifPromo => _notifPromo;
  UserModel get currentUser => _currentUser;

  // Setters
  void setShownNotifPrompt(bool value) {
    _hasShownNotifPrompt = value;
  }

  void setNotifJadwal(bool value) {
    _notifJadwal = value;
  }

  void setNotifHasil(bool value) {
    _notifHasil = value;
  }

  void setNotifTips(bool value) {
    _notifTips = value;
  }

  void setNotifPromo(bool value) {
    _notifPromo = value;
  }

  void updateUser(UserModel user) {
    _currentUser = user;
  }

  /// Sinkronisasi data pengguna dari Cloud Firestore berdasarkan user login saat ini
  Future<void> syncUserDataFromFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    String resolvedFirstName = '';
    String resolvedLastName = '';
    final fbDisplayName = user.displayName?.trim() ?? '';
    if (fbDisplayName.isNotEmpty &&
        fbDisplayName.toLowerCase() != 'carmenita lestari') {
      final parts = fbDisplayName.split(' ');
      resolvedFirstName = parts.first;
      if (parts.length > 1) {
        resolvedLastName = parts.sublist(1).join(' ');
      }
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        final fName = (data['firstName'] as String?)?.trim() ?? '';
        final lName = (data['lastName'] as String?)?.trim() ?? '';

        final effectiveFirst = resolvedFirstName.isNotEmpty
            ? resolvedFirstName
            : (fName.isNotEmpty && fName.toLowerCase() != 'carmenita'
                ? fName
                : 'Pengguna');
        final effectiveLast = resolvedLastName.isNotEmpty
            ? resolvedLastName
            : (lName.toLowerCase() != 'lestari' ? lName : '');

        _currentUser = UserModel(
          firstName: effectiveFirst,
          lastName: effectiveLast,
          email: user.email ?? (data['email'] as String?) ?? '',
          screeningHistoryCount:
              (data['screeningHistoryCount'] as num?)?.toInt() ?? 0,
          latestBmi: (data['latestBmi'] as num?)?.toDouble() ?? 0.0,
          role: (data['role'] as String?) ?? 'user',
        );
      } else {
        _currentUser = UserModel(
          firstName:
              resolvedFirstName.isNotEmpty ? resolvedFirstName : 'Pengguna',
          lastName: resolvedLastName,
          email: user.email ?? '',
          screeningHistoryCount: 0,
          latestBmi: 0.0,
          role: 'user',
        );
      }
    } catch (e) {
      debugPrint('[PreferenceService] Gagal sinkronisasi data user dari Firestore: $e');
      if (resolvedFirstName.isNotEmpty) {
        _currentUser = UserModel(
          firstName: resolvedFirstName,
          lastName: resolvedLastName,
          email: user.email ?? '',
          screeningHistoryCount: 0,
          latestBmi: 0.0,
          role: 'user',
        );
      }
    }
  }

  /// Memeriksa status login melalui AuthSession in-memory
  Future<bool> isLoggedIn() async {
    return AuthSession.instance.isLoggedIn;
  }

  /// Mengambil role tersimpan ('admin' atau 'user') dari pengguna aktif
  Future<String> getSavedRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'user';

    if (_currentUser.role == 'admin') return 'admin';

    await syncUserDataFromFirestore();
    return _currentUser.role;
  }

  /// Mengambil email pengguna aktif saat ini
  Future<String?> getSavedEmail() async {
    final user = FirebaseAuth.instance.currentUser;
    return user?.email ?? _currentUser.email;
  }

  /// Memulihkan data sesi pengguna saat startup dari Cloud Firestore jika sudah login
  Future<void> restoreSession() async {
    if (!AuthSession.instance.isLoggedIn) return;
    await syncUserDataFromFirestore();
  }

  /// Menghapus sesi dan reset preferensi
  Future<void> clearSession() async {
    _hasShownNotifPrompt = false;
    _currentUser = UserModel.initial();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('bcare_is_logged_in');
      await prefs.remove('bcare_user_email');
      await prefs.remove('bcare_user_role');
    } catch (_) {}
  }
}
