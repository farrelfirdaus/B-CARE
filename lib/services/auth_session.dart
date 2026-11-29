import 'package:flutter/foundation.dart';

/// State sesi autentikasi murni di memori (in-memory only).
/// State ini TIDAK disimpan ke SharedPreferences atau disk.
/// Setiap cold start atau hot restart aplikasi otomatis kembali dalam keadaan belum login (isLoggedIn = false).
class AuthSession extends ChangeNotifier {
  AuthSession._() {
    sedangKeluarAplikasi = false;
  }
  static final AuthSession instance = AuthSession._();

  /// Flag penanda proses keluar aplikasi sedang berlangsung (hanya di memori).
  /// Saat bernilai true, seluruh pendengar sesi, route guard (AuthGuard & AdminRouteGuard),
  /// dan pengecekan lifecycle mengabaikan perubahan sesi (tidak menavigasi ke layar Selamat Datang).
  bool sedangKeluarAplikasi = false;

  bool _isLoggedIn = false;
  String? _role; // "user" atau "petugas"
  String? _nama;
  String? _userId;
  String? _sessionId;

  bool get isLoggedIn => _isLoggedIn;
  String? get role => _role;
  String? get nama => _nama;
  String? get userId => _userId;
  String? get sessionId => _sessionId;

  /// Reset flag penanda keluar aplikasi agar kembali false
  void resetKeluarAplikasi() {
    sedangKeluarAplikasi = false;
  }

  /// Menandai sesi pengguna aktif setelah login berhasil di layar Masuk Akun.
  void login({
    required String role,
    String? nama,
    String? userId,
    String? sessionId,
  }) {
    sedangKeluarAplikasi = false;
    _isLoggedIn = true;
    final r = role.toLowerCase();
    _role = (r == 'admin' || r == 'petugas') ? 'petugas' : 'user';
    _nama = nama;
    _userId = userId;
    _sessionId = sessionId ?? 'sess_${DateTime.now().millisecondsSinceEpoch}';
    notifyListeners();
  }

  /// Mengosongkan seluruh sesi dari memori.
  void logout() {
    _isLoggedIn = false;
    _role = null;
    _nama = null;
    _userId = null;
    _sessionId = null;
    notifyListeners();
  }
}
