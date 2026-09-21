import '../models/user_model.dart';

/// Service lokal untuk menyimpan preferensi aplikasi dan sesi pengguna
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

  void clearSession() {
    _hasShownNotifPrompt = false;
    _currentUser = UserModel.initial();
  }
}
