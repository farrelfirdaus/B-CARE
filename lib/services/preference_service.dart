import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

/// Service lokal untuk menyimpan preferensi aplikasi dan sesi pengguna
class PreferenceService {
  PreferenceService._();
  static final PreferenceService instance = PreferenceService._();

  static const String _keyIsLoggedIn = 'bcare_is_logged_in';
  static const String _keyUserEmail = 'bcare_user_email';
  static const String _keyUserRole = 'bcare_user_role';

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

  /// Menyimpan sesi login (hanya role, email, status login - TANPA password)
  Future<void> saveSession({
    required String email,
    required String role,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, true);
      await prefs.setString(_keyUserEmail, email);
      await prefs.setString(_keyUserRole, role);

      if (role == 'admin') {
        _currentUser = UserModel(
          firstName: 'Petugas',
          lastName: 'B-Care',
          email: email,
          screeningHistoryCount: 0,
          latestBmi: 0.0,
          role: 'admin',
        );
      } else {
        _currentUser = UserModel(
          firstName: 'Carmenita',
          lastName: 'Lestari',
          email: email,
          screeningHistoryCount: 12,
          latestBmi: 21.5,
          role: 'user',
        );
      }
    } catch (_) {}
  }

  /// Memeriksa status login tersimpan
  Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_keyIsLoggedIn) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Mengambil role tersimpan ('admin' atau 'user')
  Future<String> getSavedRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyUserRole) ?? 'user';
    } catch (_) {
      return 'user';
    }
  }

  /// Mengambil email pengguna tersimpan
  Future<String?> getSavedEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyUserEmail);
    } catch (_) {
      return null;
    }
  }

  /// Memulihkan data sesi pengguna saat startup
  Future<void> restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isLogged = prefs.getBool(_keyIsLoggedIn) ?? false;
      if (isLogged) {
        final email = prefs.getString(_keyUserEmail) ?? 'user@bcare.id';
        final role = prefs.getString(_keyUserRole) ?? 'user';
        if (role == 'admin') {
          _currentUser = UserModel(
            firstName: 'Petugas',
            lastName: 'B-Care',
            email: email,
            screeningHistoryCount: 0,
            latestBmi: 0.0,
            role: 'admin',
          );
        } else {
          _currentUser = UserModel(
            firstName: 'Carmenita',
            lastName: 'Lestari',
            email: email,
            screeningHistoryCount: 12,
            latestBmi: 21.5,
            role: 'user',
          );
        }
      }
    } catch (_) {}
  }

  /// Menghapus sesi dan reset preferensi
  Future<void> clearSession() async {
    _hasShownNotifPrompt = false;
    _currentUser = UserModel.initial();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyIsLoggedIn);
      await prefs.remove(_keyUserEmail);
      await prefs.remove(_keyUserRole);
    } catch (_) {}
  }
}
