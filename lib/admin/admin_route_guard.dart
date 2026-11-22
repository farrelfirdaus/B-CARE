import 'package:flutter/material.dart';
import '../screens/beranda_screen.dart';
import '../services/preference_service.dart';
import 'role_service.dart';

/// Route Guard Widget untuk melindungi layar khusus Admin.
///
/// Jika pengguna yang mencoba mengakses halaman admin tidak memiliki role 'admin'
/// (misalnya user biasa), guard ini akan secara otomatis mengalihkan navigasi
/// ke `BerandaScreen()` user biasa.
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
    _checkAdminAccess();
  }

  Future<void> _checkAdminAccess() async {
    bool isAdmin = false;
    try {
      isAdmin = await RoleService.instance.isAdmin();
    } catch (_) {}
    final currentRole = PreferenceService.instance.currentUser.role;

    if (!mounted) return;

    if (isAdmin || currentRole == 'admin') {
      setState(() {
        _isAuthorized = true;
        _isLoading = false;
      });
    } else {
      debugPrint('[AdminRouteGuard] Akses ditolak: bukan admin. Mengalihkan ke Beranda User.');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const BerandaScreen()),
          (route) => false,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
