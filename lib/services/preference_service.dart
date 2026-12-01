import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../utils/phone_helper.dart';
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
  bool _isUserLoaded = false;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userStreamSub;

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
  bool get isUserLoaded => _isUserLoaded;

  /// Memastikan data profil telah selesai dimuat sebelum dicek
  Future<void> ensureUserLoaded() async {
    if (_isUserLoaded) return;
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await syncUserDataFromFirestore();
      } else {
        await loadLocalPreferences();
      }
    } catch (_) {
      await loadLocalPreferences();
    }
  }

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

      // Muat data profil yang tersimpan lokal jika ada (NIK TIDAK disimpan di SharedPreferences)
      final savedFirstName = prefs.getString('bcare_user_first_name');
      final savedLastName = prefs.getString('bcare_user_last_name');
      final savedEmail = prefs.getString('bcare_user_email');
      final savedPhone = prefs.getString('bcare_user_phone');
      final savedPhoto = prefs.getString('bcare_user_photo');
      final photoToUse =
          (savedPhoto != null && !savedPhoto.contains('carmenita_lestari'))
              ? savedPhoto
              : null;
      final savedTglLahirStr = prefs.getString('bcare_user_tgl_lahir');
      final savedGender = prefs.getString('bcare_user_gender');
      final savedAlamat = prefs.getString('bcare_user_alamat');

      DateTime? parsedTglLahir;
      if (savedTglLahirStr != null && savedTglLahirStr.isNotEmpty) {
        parsedTglLahir = DateTime.tryParse(savedTglLahirStr);
      }

      final savedRole = prefs.getString('bcare_user_role');
      if (savedFirstName != null || savedEmail != null || savedPhone != null || savedRole != null) {
        _currentUser = _currentUser.copyWith(
          firstName: savedFirstName ?? _currentUser.firstName,
          lastName: savedLastName ?? _currentUser.lastName,
          email: savedEmail ?? _currentUser.email,
          phoneNumber: savedPhone ?? _currentUser.phoneNumber,
          photoUrl: photoToUse ?? _currentUser.photoUrl,
          tanggalLahir: parsedTglLahir ?? _currentUser.tanggalLahir,
          jenisKelamin: savedGender ?? _currentUser.jenisKelamin,
          alamat: savedAlamat ?? _currentUser.alamat,
          role: savedRole ?? _currentUser.role,
        );
        userNotifier.value = _currentUser;
      }
      _isUserLoaded = true;
    } catch (e) {
      debugPrint('[PreferenceService] Error loadLocalPreferences: $e');
      _isUserLoaded = true;
    }
  }

  /// Memperbarui data pengguna secara menyeluruh ke in-memory, SharedPreferences,
  /// dan disinkronkan ke Cloud Firestore jika pengguna terautentikasi.
  /// Proteksi Firestore: jangan pernah menimpa field identitas atau nomor HP dengan null/kosong.
  Future<void> updateUser(UserModel user) async {
    // Pertahankan nilai identitas yang sudah ada jika model yang masuk bernilai null atau kosong
    final effectiveNik = (user.nik != null && user.nik!.trim().isNotEmpty)
        ? user.nik!.trim()
        : _currentUser.nik;
    final effectiveTglLahir = user.tanggalLahir ?? _currentUser.tanggalLahir;
    final effectiveGender =
        (user.jenisKelamin != null && user.jenisKelamin!.trim().isNotEmpty)
            ? user.jenisKelamin!.trim()
            : _currentUser.jenisKelamin;
    final effectiveAlamat =
        (user.alamat != null && user.alamat!.trim().isNotEmpty)
            ? user.alamat!.trim()
            : _currentUser.alamat;
    final cleanPhone = user.phoneNumber.trim();
    final effectivePhoto =
        (user.photoUrl != null && user.photoUrl!.trim().isNotEmpty)
            ? user.photoUrl!.trim()
            : (user.photoUrl == '' ? null : _currentUser.photoUrl);

    _currentUser = user.copyWith(
      nik: effectiveNik,
      tanggalLahir: effectiveTglLahir,
      jenisKelamin: effectiveGender,
      alamat: effectiveAlamat,
      phoneNumber: cleanPhone,
      photoUrl: effectivePhoto,
    );
    userNotifier.value = _currentUser;

    // 1. Simpan ke SharedPreferences (Kecuali NIK demi privasi & keamanan)
    await _cacheCurrentUser();

    // 2. Sinkronkan ke Cloud Firestore hanya field yang tidak kosong
    try {
      final fbUser = FirebaseAuth.instance.currentUser;
      if (fbUser != null) {
        final Map<String, dynamic> firestoreMap = {
          'firstName': user.firstName.trim(),
          'lastName': user.lastName.trim(),
          'email': user.email.trim(),
          'updatedAt': FieldValue.serverTimestamp(),
        };
        // PENTING: Hanya simpan noHp & phoneNumber jika tidak kosong agar tetap konsisten
        // dan tidak mengosongkan nomor HP lama di Firestore.
        if (cleanPhone.isNotEmpty) {
          firestoreMap['noHp'] = cleanPhone;
          firestoreMap['phoneNumber'] = cleanPhone;
        }
        if (effectivePhoto != null && effectivePhoto.isNotEmpty) {
          firestoreMap['photoUrl'] = effectivePhoto;
          firestoreMap['avatarUrl'] = effectivePhoto;
        }
        if (effectiveNik != null && effectiveNik.isNotEmpty) {
          firestoreMap['nik'] = effectiveNik;
        }
        if (effectiveTglLahir != null) {
          firestoreMap['tanggalLahir'] =
              Timestamp.fromDate(effectiveTglLahir);
        }
        if (effectiveGender != null && effectiveGender.isNotEmpty) {
          firestoreMap['jenisKelamin'] = effectiveGender;
        }
        if (effectiveAlamat != null && effectiveAlamat.isNotEmpty) {
          firestoreMap['alamat'] = effectiveAlamat;
        }

        await FirebaseFirestore.instance
            .collection('users')
            .doc(fbUser.uid)
            .set(firestoreMap, SetOptions(merge: true));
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
    _currentUser = UserModel(
      firstName: _currentUser.firstName,
      lastName: _currentUser.lastName,
      email: _currentUser.email,
      phoneNumber: _currentUser.phoneNumber,
      photoUrl: null, // Kosong agar fallback ke inisial
      screeningHistoryCount: _currentUser.screeningHistoryCount,
      latestBmi: _currentUser.latestBmi,
      role: _currentUser.role,
      nik: _currentUser.nik,
      tanggalLahir: _currentUser.tanggalLahir,
      jenisKelamin: _currentUser.jenisKelamin,
      alamat: _currentUser.alamat,
    );
    userNotifier.value = _currentUser;
    await _cacheCurrentUser();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('bcare_user_photo');
      final fbUser = FirebaseAuth.instance.currentUser;
      if (fbUser != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(fbUser.uid)
            .update({
          'photoUrl': FieldValue.delete(),
          'avatarUrl': FieldValue.delete(),
        });
      }
    } catch (_) {}
  }

    /// Sinkronisasi data pengguna dari Cloud Firestore berdasarkan user login saat ini
  Future<void> syncUserDataFromFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      await loadLocalPreferences();
      return;
    }

    startRealtimeUserListener();

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        _applyFirestoreData(doc.data()!, user);
      } else {
        _isUserLoaded = true;
      }
    } catch (e) {
      debugPrint(
          '[PreferenceService] Gagal sinkronisasi data user dari Firestore: $e');
      _isUserLoaded = true;
    }
  }

  /// Memulai listener realtime stream Firestore pada dokumen users/{uid}
  void startRealtimeUserListener() {
    User? user;
    try {
      user = FirebaseAuth.instance.currentUser;
    } catch (_) {
      return;
    }
    if (user == null) return;

    _userStreamSub?.cancel();
    try {
      _userStreamSub = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots()
          .listen(
        (doc) {
          if (doc.exists && doc.data() != null) {
            _applyFirestoreData(doc.data()!, user!);
          }
        },
        onError: (e) {
          debugPrint('[PreferenceService] Error user realtime stream: $e');
        },
      );
    } catch (e) {
      debugPrint('[PreferenceService] Gagal inisialisasi stream user: $e');
    }
  }

  void _applyFirestoreData(Map<String, dynamic> data, User user) {
    final fName = (data['firstName'] as String?)?.trim() ?? '';
    final lName = (data['lastName'] as String?)?.trim() ?? '';

    final effectiveFirst =
        fName.isNotEmpty && fName.toLowerCase() != 'carmenita'
            ? fName
            : (_currentUser.firstName.isNotEmpty
                ? _currentUser.firstName
                : 'Pengguna');
    final effectiveLast = lName.isNotEmpty && lName.toLowerCase() != 'lestari'
        ? lName
        : _currentUser.lastName;

    final rawPhone = PhoneHelper.extractFromMap(data);
    // Gunakan nomor telepon dari Firestore jika ada, atau pertahankan yang sudah tersimpan
    final phone =
        rawPhone.isNotEmpty ? rawPhone : _currentUser.phoneNumber.trim();

    final rawPhoto = (data['photoUrl'] ??
            data['avatarUrl'] ??
            data['photoPath'])
        ?.toString()
        ?.trim();
    final photo = (rawPhoto != null &&
            rawPhoto.isNotEmpty &&
            !rawPhoto.contains('carmenita_lestari'))
        ? rawPhoto
        : null;

    DateTime? parsedTglLahir;
    final rawTgl = data['tanggalLahir'] ?? data['birthDate'] ?? data['dob'];
    if (rawTgl is Timestamp) {
      parsedTglLahir = rawTgl.toDate();
    } else if (rawTgl is String && rawTgl.isNotEmpty) {
      parsedTglLahir = DateTime.tryParse(rawTgl);
    }

    final nikVal = (data['nik'] as String?)?.trim();
    final jkVal = (data['jenisKelamin'] ?? data['gender'] as String?)?.trim();
    final alamatVal = (data['alamat'] ?? data['address'] as String?)?.trim();

    _currentUser = UserModel(
      firstName: effectiveFirst,
      lastName: effectiveLast,
      email: user.email ?? (data['email'] as String?) ?? _currentUser.email,
      phoneNumber: phone,
      photoUrl: photo,
      screeningHistoryCount:
          (data['screeningHistoryCount'] as num?)?.toInt() ?? 0,
      latestBmi: (data['latestBmi'] as num?)?.toDouble() ?? 0.0,
      role: (data['role'] as String?) ?? 'user',
      nik: nikVal ?? _currentUser.nik,
      tanggalLahir: parsedTglLahir ?? _currentUser.tanggalLahir,
      jenisKelamin: jkVal ?? _currentUser.jenisKelamin,
      alamat: alamatVal ?? _currentUser.alamat,
    );

    userNotifier.value = _currentUser;
    _cacheCurrentUser();
    _isUserLoaded = true;
  }

  /// Menyimpan hasil sinkronisasi ke SharedPreferences sebagai cadangan offline
  /// NIK secara eksplisit TIDAK disimpan ke SharedPreferences (data sensitif)
  Future<void> _cacheCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('bcare_user_first_name', _currentUser.firstName);
      await prefs.setString('bcare_user_last_name', _currentUser.lastName);
      await prefs.setString('bcare_user_email', _currentUser.email);
      await prefs.setString('bcare_user_phone', _currentUser.phoneNumber);
      final photo = _currentUser.photoUrl;
      if (photo != null &&
          photo.isNotEmpty &&
          !photo.contains('carmenita_lestari')) {
        await prefs.setString('bcare_user_photo', photo);
      } else {
        await prefs.remove('bcare_user_photo');
      }

      if (_currentUser.tanggalLahir != null) {
        await prefs.setString(
          'bcare_user_tgl_lahir',
          _currentUser.tanggalLahir!.toIso8601String(),
        );
      } else {
        await prefs.remove('bcare_user_tgl_lahir');
      }

      if (_currentUser.jenisKelamin != null &&
          _currentUser.jenisKelamin!.isNotEmpty) {
        await prefs.setString('bcare_user_gender', _currentUser.jenisKelamin!);
      } else {
        await prefs.remove('bcare_user_gender');
      }

      if (_currentUser.alamat != null && _currentUser.alamat!.isNotEmpty) {
        await prefs.setString('bcare_user_alamat', _currentUser.alamat!);
      } else {
        await prefs.remove('bcare_user_alamat');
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
    _userStreamSub?.cancel();
    _userStreamSub = null;
    _isUserLoaded = false;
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
      await prefs.remove('bcare_user_tgl_lahir');
      await prefs.remove('bcare_user_gender');
      await prefs.remove('bcare_user_alamat');
    } catch (_) {}
  }
}
