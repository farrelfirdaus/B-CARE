import 'package:flutter/material.dart';
import '../screens/login_screen.dart';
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

  void _checkAccess() {
    if (!mounted) return;
    if (AuthSession.instance.sedangKeluarAplikasi) return;
    final session = AuthSession.instance;
    final isAuthorized = session.isLoggedIn && _matchesRole(session.role, widget.requiredRole);

    if (!isAuthorized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (AuthSession.instance.sedangKeluarAplikasi) return;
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
    final isAuthorized = session.isLoggedIn && _matchesRole(session.role, widget.requiredRole);

    if (!isAuthorized) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: SizedBox.shrink(),
      );
    }

    return widget.child;
  }
}
