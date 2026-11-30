import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../screens/login_screen.dart';
import '../screens/verifikasi_screen.dart';
import '../services/auth_session.dart';

/// Widget penjaga rute (Route Guard) untuk mencegah akses tanpa login atau peran tidak cocok.
/// Jika [AuthSession.instance.isLoggedIn] bernilai false atau peran tidak sesuai,
/// AuthGuard langsung mengalihkan pengguna ke layar Selamat Datang ([LoginScreen])
/// dengan pushAndRemoveUntil dan TIDAK menampilkan child.
class AuthGuard extends StatefulWidget {
  final String requiredRole; // 'user' atau 'petugas' (admin)
  final Widget child;

  const AuthGuard({
    super.key,
    required this.requiredRole,
    required this.child,
  });

  @override
  State<AuthGuard> createState() => _AuthGuardState();
}

class _AuthGuardState extends State<AuthGuard> {
  static const Set<String> _unverifiedBypassEmails = {
    'admin12345@gmail.com',
    'carmenayu@gmail.com',
  };

  @override
  void initState() {
    super.initState();
    AuthSession.instance.addListener(_checkAccess);
    _checkAccess();
  }

  @override
  void dispose() {
    AuthSession.instance.removeListener(_checkAccess);
    super.dispose();
  }

  User? _getUnverifiedNonBypassUser() {
    try {
      final fbUser = FirebaseAuth.instance.currentUser;
      if (fbUser == null) return null;
      final normalizedEmail = (fbUser.email ?? '').trim().toLowerCase();
      if (_unverifiedBypassEmails.contains(normalizedEmail)) return null;
      if (!fbUser.emailVerified) return fbUser;
    } catch (_) {}
    return null;
  }

  void _checkAccess() {
    if (!mounted) return;
    if (AuthSession.instance.sedangKeluarAplikasi) return;
    final session = AuthSession.instance;
    final unverifiedUser = _getUnverifiedNonBypassUser();
    final isAuthorized = session.isLoggedIn &&
        _matchesRole(session.role, widget.requiredRole) &&
        unverifiedUser == null;

    if (!isAuthorized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (AuthSession.instance.sedangKeluarAplikasi) return;
        if (unverifiedUser != null) {
          AuthSession.instance.logout();
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => VerifikasiScreen(
                email: unverifiedUser.email ?? '',
                sendOnInit: true,
              ),
            ),
            (route) => false,
          );
          return;
        }
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      });
    }
  }

  bool _matchesRole(String? userRole, String requiredRole) {
    if (userRole == null) return false;
    final u = userRole.toLowerCase();
    final r = requiredRole.toLowerCase();
    if (u == r) return true;
    if ((u == 'admin' || u == 'petugas') && (r == 'admin' || r == 'petugas')) {
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (AuthSession.instance.sedangKeluarAplikasi) {
      return widget.child;
    }
    final session = AuthSession.instance;
    final unverifiedUser = _getUnverifiedNonBypassUser();
    final isAuthorized = session.isLoggedIn &&
        _matchesRole(session.role, widget.requiredRole) &&
        unverifiedUser == null;

    if (!isAuthorized) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: SizedBox.shrink(),
      );
    }

    return widget.child;
  }
}
