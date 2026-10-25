import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../admin/role_service.dart';
import '../models/user_model.dart';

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

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        _currentUser = UserModel(
          firstName: (data['firstName'] as String?) ?? 'Pengguna',
          lastName: (data['lastName'] as String?) ?? '',
          email: user.email ?? (data['email'] as String?) ?? '',
          screeningHistoryCount:
              (data['screeningHistoryCount'] as num?)?.toInt() ?? 0,
          latestBmi: (data['latestBmi'] as num?)?.toDouble() ?? 0.0,
          role: (data['role'] as String?) ?? 'user',
        );
      }
    } catch (e) {
      debugPrint('[PreferenceService] Gagal sinkronisasi data user dari Firestore: $e');
    }
  }

  /// Memeriksa status login melalui FirebaseAuth
  Future<bool> isLoggedIn() async {
    if (FirebaseAuth.instance.currentUser != null) return true;
    final user = await RoleService.instance.ensureAuthenticatedUser();
    return user != null;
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

  /// Memulihkan data sesi pengguna saat startup dari Cloud Firestore
  Future<void> restoreSession() async {
    if (FirebaseAuth.instance.currentUser == null) {
      await RoleService.instance.ensureAuthenticatedUser();
    }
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
