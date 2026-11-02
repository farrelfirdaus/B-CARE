import 'package:flutter/foundation.dart';

/// State sesi autentikasi murni di memori (in-memory only).
/// State ini TIDAK disimpan ke SharedPreferences atau disk.
/// Setiap cold start atau hot restart aplikasi otomatis kembali dalam keadaan belum login (isLoggedIn = false).
class AuthSession extends ChangeNotifier {
  AuthSession._();
  static final AuthSession instance = AuthSession._();

  bool _isLoggedIn = false;
  String? _role; // "user" atau "petugas"
  String? _nama;

  bool get isLoggedIn => _isLoggedIn;
  String? get role => _role;
  String? get nama => _nama;

  /// Menandai sesi pengguna aktif setelah login berhasil di layar Masuk Akun.
  void login({required String role, String? nama}) {
    _isLoggedIn = true;
    final r = role.toLowerCase();
    _role = (r == 'admin' || r == 'petugas') ? 'petugas' : 'user';
    _nama = nama;
    notifyListeners();
  }

  /// Mengosongkan seluruh sesi dari memori.
  void logout() {
    _isLoggedIn = false;
    _role = null;
    _nama = null;
    notifyListeners();
  }
}
