import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'auth_session.dart';

/// Service lokal untuk menyimpan preferensi aplikasi dan cache pengguna
class PreferenceService {
  PreferenceService._() {
    loadLocalPreferences();
  }
  static final PreferenceService instance = PreferenceService._();

  // In-memory state cache
  bool _hasShownNotifPrompt = false;
  bool _notifEnabled = true;
  bool _notifJadwal = true;
  bool _notifHasil = true;
  bool _notifAktivitas = true;
  bool _notifTips = true;
  bool _notifPromo = false;
  bool _dataUsagePermission = true;

  UserModel _currentUser = UserModel.initial();

  /// Notifier untuk reaktivitas UI ketika profil diperbarui
  final ValueNotifier<UserModel> userNotifier =
      ValueNotifier<UserModel>(UserModel.initial());

  // Getters
  bool get hasShownNotifPrompt => _hasShownNotifPrompt;
  bool get notifEnabled => _notifEnabled;
  bool get notifJadwal => _notifJadwal;
  bool get notifHasil => _notifHasil;
  bool get notifAktivitas => _notifAktivitas;
  bool get notifTips => _notifTips;
  bool get notifPromo => _notifPromo;
  bool get dataUsagePermission => _dataUsagePermission;
  UserModel get currentUser => _currentUser;

  // Setters dengan persistensi lokal
  void setShownNotifPrompt(bool value) {
    _hasShownNotifPrompt = value;
  }

  Future<void> setNotifEnabled(bool value) async {
    _notifEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('bcare_notif_enabled', value);
  }

  Future<void> setNotifJadwal(bool value) async {
    _notifJadwal = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('bcare_notif_jadwal', value);
  }

  Future<void> setNotifHasil(bool value) async {
    _notifHasil = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('bcare_notif_hasil', value);
  }

  Future<void> setNotifAktivitas(bool value) async {
    _notifAktivitas = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('bcare_notif_aktivitas', value);
  }

  Future<void> setNotifTips(bool value) async {
    _notifTips = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('bcare_notif_tips', value);
  }

  Future<void> setNotifPromo(bool value) async {
    _notifPromo = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('bcare_notif_promo', value);
  }

  Future<void> setDataUsagePermission(bool value) async {
    _dataUsagePermission = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('bcare_data_usage_permission', value);
  }

  /// Memuat preferensi dan profil tersimpan dari SharedPreferences lokal
  Future<void> loadLocalPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _notifEnabled = prefs.getBool('bcare_notif_enabled') ?? true;
      _notifJadwal = prefs.getBool('bcare_notif_jadwal') ?? true;
      _notifHasil = prefs.getBool('bcare_notif_hasil') ?? true;
      _notifAktivitas = prefs.getBool('bcare_notif_aktivitas') ?? true;
      _notifTips = prefs.getBool('bcare_notif_tips') ?? true;
      _notifPromo = prefs.getBool('bcare_notif_promo') ?? false;
      _dataUsagePermission =
          prefs.getBool('bcare_data_usage_permission') ?? true;

      // Muat data profil yang tersimpan lokal jika ada
      final savedFirstName = prefs.getString('bcare_user_first_name');
      final savedLastName = prefs.getString('bcare_user_last_name');
      final savedEmail = prefs.getString('bcare_user_email');
      final savedPhone = prefs.getString('bcare_user_phone');
      final savedPhoto = prefs.getString('bcare_user_photo');

      if (savedFirstName != null || savedEmail != null || savedPhone != null) {
        _currentUser = _currentUser.copyWith(
          firstName: savedFirstName ?? _currentUser.firstName,
          lastName: savedLastName ?? _currentUser.lastName,
          email: savedEmail ?? _currentUser.email,
          phoneNumber: savedPhone ?? _currentUser.phoneNumber,
          photoUrl: savedPhoto ?? _currentUser.photoUrl,
        );
        userNotifier.value = _currentUser;
      }
    } catch (e) {
      debugPrint('[PreferenceService] Error loadLocalPreferences: $e');
    }
  }

  /// Memperbarui data pengguna secara menyeluruh ke in-memory, SharedPreferences,
  /// dan disinkronkan ke Cloud Firestore jika pengguna terautentikasi.
  Future<void> updateUser(UserModel user) async {
    _currentUser = user;
    userNotifier.value = user;

    // 1. Simpan ke SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('bcare_user_first_name', user.firstName);
      await prefs.setString('bcare_user_last_name', user.lastName);
      await prefs.setString('bcare_user_email', user.email);
      await prefs.setString('bcare_user_phone', user.phoneNumber);
      if (user.photoUrl != null && user.photoUrl!.isNotEmpty) {
        await prefs.setString('bcare_user_photo', user.photoUrl!);
      } else {
        await prefs.remove('bcare_user_photo');
      }
    } catch (e) {
      debugPrint('[PreferenceService] Gagal simpan user ke SharedPreferences: $e');
    }

    // 2. Sinkronkan ke Cloud Firestore jika terhubung dengan akun Firebase
    try {
      final fbUser = FirebaseAuth.instance.currentUser;
      if (fbUser != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(fbUser.uid)
            .set(user.toMap(), SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('[PreferenceService] Gagal simpan user ke Firestore: $e');
    }
  }

  /// Memperbarui foto profil secara spesifik
  Future<void> updatePhoto(String? photoUrl) async {
    final updated = _currentUser.copyWith(photoUrl: photoUrl);
    await updateUser(updated);
  }

  /// Menghapus foto profil
  Future<void> deletePhoto() async {
    final updated = UserModel(
      firstName: _currentUser.firstName,
      lastName: _currentUser.lastName,
      email: _currentUser.email,
      phoneNumber: _currentUser.phoneNumber,
      photoUrl: '', // Kosong agar fallback ke inisial
      screeningHistoryCount: _currentUser.screeningHistoryCount,
      latestBmi: _currentUser.latestBmi,
      role: _currentUser.role,
    );
    await updateUser(updated);
  }

    /// Sinkronisasi data pengguna dari Cloud Firestore berdasarkan user login saat ini
  Future<void> syncUserDataFromFirestore() async {
    User? user;
    try {
      user = FirebaseAuth.instance.currentUser;
    } catch (_) {
      await loadLocalPreferences();
      return;
    }
    if (user == null) {
      await loadLocalPreferences();
      return;
    }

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

        // Telepon dan foto diambil dari dokumen akun ini, kosong jika tidak ada
        final phone = (data['phoneNumber'] ??
                    data['phone'] ??
                    data['nomorHandphone'])
                ?.toString() ??
            '';
        final photo = (data['photoUrl'] ??
                    data['avatarUrl'] ??
                    data['photoPath'])
                ?.toString() ??
            '';

        _currentUser = UserModel(
          firstName: effectiveFirst,
          lastName: effectiveLast,
          email: user.email ?? (data['email'] as String?) ?? '',
          phoneNumber: phone,
          photoUrl: photo,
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
          phoneNumber: '',
          photoUrl: '',
          screeningHistoryCount: 0,
          latestBmi: 0.0,
          role: 'user',
        );
      }

      userNotifier.value = _currentUser;
      await _cacheCurrentUser();
    } catch (e) {
      debugPrint('[PreferenceService] Gagal sinkronisasi data user dari Firestore: $e');
      if (resolvedFirstName.isNotEmpty) {
        _currentUser = UserModel(
          firstName: resolvedFirstName,
          lastName: resolvedLastName,
          email: user.email ?? '',
          phoneNumber: '',
          photoUrl: '',
          screeningHistoryCount: 0,
          latestBmi: 0.0,
          role: 'user',
        );
        userNotifier.value = _currentUser;
      }
    }
  }

  /// Menyimpan hasil sinkronisasi ke SharedPreferences sebagai cadangan offline
  Future<void> _cacheCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('bcare_user_first_name', _currentUser.firstName);
      await prefs.setString('bcare_user_last_name', _currentUser.lastName);
      await prefs.setString('bcare_user_email', _currentUser.email);
      await prefs.setString('bcare_user_phone', _currentUser.phoneNumber);
      final photo = _currentUser.photoUrl;
      if (photo != null && photo.isNotEmpty) {
        await prefs.setString('bcare_user_photo', photo);
      } else {
        await prefs.remove('bcare_user_photo');
      }
    } catch (e) {
      debugPrint('[PreferenceService] Gagal menyimpan cache user: $e');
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
    await loadLocalPreferences();
    if (!AuthSession.instance.isLoggedIn) return;
    await syncUserDataFromFirestore();
  }

  /// Menghapus sesi dan reset preferensi
  Future<void> clearSession() async {
    _hasShownNotifPrompt = false;
    _currentUser = UserModel.initial();
    userNotifier.value = _currentUser;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('bcare_is_logged_in');
      await prefs.remove('bcare_user_email');
      await prefs.remove('bcare_user_role');
      await prefs.remove('bcare_user_first_name');
      await prefs.remove('bcare_user_last_name');
      await prefs.remove('bcare_user_phone');
      await prefs.remove('bcare_user_photo');
    } catch (_) {}
  }
}
