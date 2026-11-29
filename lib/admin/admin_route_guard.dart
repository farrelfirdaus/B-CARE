import 'package:flutter/material.dart';
import '../screens/beranda_screen.dart';
import '../screens/login_screen.dart';
import '../services/auth_session.dart';
import '../services/preference_service.dart';
import 'role_service.dart';

/// Route Guard Widget untuk melindungi layar khusus Admin.
///
/// Jika pengguna yang mencoba mengakses halaman admin belum login,
/// guard ini akan mengalihkan navigasi ke `LoginScreen()`.
/// Jika sudah login tetapi tidak memiliki role 'admin' (misalnya user biasa),
/// guard ini akan secara otomatis mengalihkan navigasi ke `BerandaScreen()` user biasa.
class AdminRouteGuard extends StatefulWidget {
  final Widget child;

  const AdminRouteGuard({super.key, required this.child});

  @override
  State<AdminRouteGuard> createState() => _AdminRouteGuardState();
}

class _AdminRouteGuardState extends State<AdminRouteGuard> {
  bool _isLoading = true;
  bool _isAuthorized = false;

  @override
  void initState() {
    super.initState();
    AuthSession.instance.addListener(_checkAdminAccess);
    _checkAdminAccess();
  }

  @override
  void dispose() {
    AuthSession.instance.removeListener(_checkAdminAccess);
    super.dispose();
  }

  Future<void> _checkAdminAccess() async {
    if (AuthSession.instance.sedangKeluarAplikasi) return;
    final session = AuthSession.instance;
    if (!session.isLoggedIn) {
      debugPrint('[AdminRouteGuard] Pengguna belum login. Mengalihkan ke LoginScreen.');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (AuthSession.instance.sedangKeluarAplikasi) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      });
      return;
    }

    bool isAdmin = false;
    try {
      isAdmin = await RoleService.instance.isAdmin();
    } catch (_) {}
    final currentRole = PreferenceService.instance.currentUser.role;

    if (!mounted) return;

    if (isAdmin || currentRole == 'admin' || session.role == 'petugas') {
      setState(() {
        _isAuthorized = true;
        _isLoading = false;
      });
    } else {
      debugPrint('[AdminRouteGuard] Akses ditolak: bukan admin. Mengalihkan ke Beranda User.');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (AuthSession.instance.sedangKeluarAplikasi) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const BerandaScreen()),
          (route) => false,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (AuthSession.instance.sedangKeluarAplikasi) {
      return widget.child;
    }
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFFBD4560),
          ),
        ),
      );
    }

    if (!_isAuthorized) {
      return const SizedBox.shrink();
    }

    return widget.child;
  }
}
