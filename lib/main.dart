import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'config/session_config.dart';
import 'data/mock_data.dart';
import 'firebase_options.dart';
import 'providers/post_provider.dart';
import 'screens/daftar_screen.dart';
import 'screens/jadwal_kemo_screen.dart';
import 'screens/login_screen.dart';
import 'screens/masuk_screen.dart';
import 'screens/post_detail_screen.dart';
import 'screens/splash_screen.dart';
import 'services/artikel_service.dart';
import 'services/auth_service.dart';
import 'services/auth_session.dart';
import 'services/deep_link_service.dart';
import 'services/jadwal_kemo_service.dart';
import 'services/notifikasi_kemo_service.dart';
import 'services/skrining_service.dart';
import 'services/user_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// Observer navigasi untuk memantau stack layar aktif
class SessionRouteObserver extends NavigatorObserver {
  final List<Route<dynamic>> _routeStack = [];

  List<Route<dynamic>> get routeStack => List.unmodifiable(_routeStack);
  Route<dynamic>? get topRoute =>
      _routeStack.isNotEmpty ? _routeStack.last : null;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _routeStack.add(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _routeStack.remove(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (oldRoute != null) {
      final index = _routeStack.indexOf(oldRoute);
      if (index != -1 && newRoute != null) {
        _routeStack[index] = newRoute;
      } else {
        _routeStack.remove(oldRoute);
        if (newRoute != null) _routeStack.add(newRoute);
      }
    } else if (newRoute != null) {
      _routeStack.add(newRoute);
    }
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    _routeStack.remove(route);
  }
}

final SessionRouteObserver sessionRouteObserver = SessionRouteObserver();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AuthSession.instance.resetKeluarAplikasi();

  // Inisialisasi Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Inisialisasi locale formatting bahasa Indonesia
  await initializeDateFormatting('id_ID', null);

  // Seed mock data ke Firestore sekali saat pertama install
  try {
    await seedMockPostsToFirestore();
  } catch (_) {
    // Gagal seed tidak kritis — app tetap lanjut
  }

  // Inisialisasi NotifikasiKemoService (termasuk deteksi timezone dinamis)
  final notifikasiService = NotifikasiKemoService();
  await notifikasiService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserService.instance),
        ChangeNotifierProvider(create: (_) => ArtikelService()),
        ChangeNotifierProvider(create: (_) => SkriningService()),
        ChangeNotifierProvider(
          create: (_) =>
              JadwalKemoService(notifikasiService: notifikasiService),
        ),
        ChangeNotifierProvider(create: (_) => PostProvider()),
      ],
      child: MyApp(notifikasiService: notifikasiService),
    ),
  );
}

class MyApp extends StatefulWidget {
  final NotifikasiKemoService? notifikasiService;

  const MyApp({super.key, this.notifikasiService});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  String? _pendingDeepLinkPostId;
  DateTime? _pausedAt;
  bool _isHandlingSessionTimeout = false;
  bool _isHandlingDeactivation = false;

  @override
  void initState() {
    super.initState();
    AuthSession.instance.resetKeluarAplikasi();
    WidgetsBinding.instance.addObserver(this);
    UserService.instance.addListener(_checkActiveUserStatus);

    // Cek deep link awal saat cold start dari platformDispatcher
    final defaultRoute =
        WidgetsBinding.instance.platformDispatcher.defaultRouteName;
    final initialPostId = DeepLinkHelper.extractPostId(defaultRoute);
    if (initialPostId != null) {
      _pendingDeepLinkPostId = initialPostId;
    }

    // Dengarkan ketukan notifikasi saat aplikasi berjalan (foreground / background)
    widget.notifikasiService?.onNotificationSelected.listen((payload) {
      _handleNotificationPayload(payload);
    });

    // Tangani notifikasi atau cold-start deep link setelah frame pertama
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final initialPayload = widget.notifikasiService?.initialPayload;
      if (initialPayload != null && initialPayload.isNotEmpty) {
        _handleNotificationPayload(initialPayload);
      } else if (_pendingDeepLinkPostId != null) {
        _navigateToPost(_pendingDeepLinkPostId!);
        _pendingDeepLinkPostId = null;
      }
    });
  }

  @override
  void dispose() {
    UserService.instance.removeListener(_checkActiveUserStatus);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.paused) {
      // Simpan waktu saat aplikasi berpindah ke latar belakang.
      // Tidak menggunakan state inactive karena muncul saat dialog sistem,
      // pemilih gambar, atau login Google tampil.
      _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      _checkSessionTimeout();
      _checkActiveUserStatus();
    }
  }

  Future<void> _checkActiveUserStatus() async {
    if (AuthSession.instance.sedangKeluarAplikasi) return;
    if (!AuthService.isLoggedIn || _isHandlingDeactivation) return;

    final uid = AuthService.currentUserId;
    final email = AuthService.activeUserEmail;
    if (uid.isEmpty && email.isEmpty) return;

    final account = (uid.isNotEmpty ? UserService.instance.findById(uid) : null) ??
        (email.isNotEmpty ? UserService.instance.cariByEmail(email) : null);
    if (account != null && !account.aktif) {
      _isHandlingDeactivation = true;
      try {
        await AuthService.logout();

        final navState = navigatorKey.currentState;
        if (navState != null) {
          navState.pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          );

          WidgetsBinding.instance.addPostFrameCallback((_) {
            final dialogContext = navigatorKey.currentContext;
            if (dialogContext != null && dialogContext.mounted) {
              showDialog(
                context: dialogContext,
                barrierDismissible: false,
                builder: (ctx) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  title: const Text(
                    'Akun Dinonaktifkan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  content: const Text(
                    'Akun Anda dinonaktifkan. Silakan hubungi petugas.',
                  ),
                  actions: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFBD4560),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            }
          });
        }
      } finally {
        _isHandlingDeactivation = false;
      }
    }
  }

  bool _isRouteAuthScreen(Route<dynamic> route) {
    if (route is ModalRoute) {
      final ctx = route.subtreeContext;
      if (ctx != null) {
        bool isAuth = false;
        void visitor(Element el) {
          final w = el.widget;
          if (w is LoginScreen || w is MasukScreen || w is DaftarScreen) {
            isAuth = true;
            return;
          }
          if (!isAuth) {
            el.visitChildren(visitor);
          }
        }

        ctx.visitChildElements(visitor);
        return isAuth;
      }
    }
    return false;
  }

  bool _isCurrentScreenAuth() {
    for (final route in sessionRouteObserver.routeStack.reversed) {
      if (route is PageRoute) {
        return _isRouteAuthScreen(route);
      }
    }
    final top = sessionRouteObserver.topRoute;
    if (top != null) {
      return _isRouteAuthScreen(top);
    }
    return false;
  }

  Future<void> _checkSessionTimeout() async {
    if (AuthSession.instance.sedangKeluarAplikasi) return;
    final pausedTime = _pausedAt;
    _pausedAt = null;

    if (pausedTime == null || _isHandlingSessionTimeout) return;

    // Jangan lakukan apa pun jika pengguna belum login atau sedang berada di layar Selamat Datang, Masuk Akun, atau Daftar Akun
    if (!AuthService.isLoggedIn) return;
    if (_isCurrentScreenAuth()) return;

    final elapsed = DateTime.now().difference(pausedTime);
    if (elapsed > kSessionTimeout) {
      _isHandlingSessionTimeout = true;
      try {
        // a. Panggil fungsi logout terpusat (await)
        await AuthService.logout();

        // b. Navigasi ke layar Selamat Datang dengan navigatorKey.currentState!.pushAndRemoveUntil(...) dan hapus seluruh stack navigasi
        final navState = navigatorKey.currentState;
        if (navState != null) {
          navState.pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          );

          // c. Setelah navigasi, tampilkan AlertDialog dengan judul "Sesi Berakhir", isi "Demi keamanan, silakan masuk kembali.", dan satu tombol "OK" (warna tombol #BD4560)
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final dialogContext = navigatorKey.currentContext;
            if (dialogContext != null && dialogContext.mounted) {
              showDialog(
                context: dialogContext,
                barrierDismissible: false,
                builder: (ctx) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  title: const Text(
                    'Sesi Berakhir',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  content: const Text('Demi keamanan, silakan masuk kembali.'),
                  actions: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFBD4560),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            }
          });
        }
      } finally {
        _isHandlingSessionTimeout = false;
      }
    }
  }

  @override
  Future<bool> didPushRouteInformation(RouteInformation routeInformation) async {
    final uriStr = routeInformation.uri.toString();
    final postId = DeepLinkHelper.extractPostId(uriStr);
    if (postId != null) {
      _navigateToPost(postId);
      return true;
    }
    return super.didPushRouteInformation(routeInformation);
  }

  void _navigateToPost(String postId) {
    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => PostDetailScreen(postId: postId),
      ),
    );
  }

  void _handleNotificationPayload(String? payload) {
    if (payload == null || payload.isEmpty || payload == 'DEBUG_TEST') {
      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => const JadwalKemoScreen()),
      );
      return;
    }

    int? jadwalId;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        final payloadUserId = decoded['userId'] as String?;
        final currentUserId = AuthService.currentUserId;
        if (payloadUserId != null &&
            payloadUserId.isNotEmpty &&
            currentUserId.isNotEmpty &&
            payloadUserId != currentUserId) {
          debugPrint(
              '[MyApp] Mengabaikan ketukan notifikasi: userId payload ($payloadUserId) tidak cocok dengan sesi aktif ($currentUserId)');
          return;
        }
        jadwalId = decoded['jadwalId'] is int
            ? decoded['jadwalId'] as int
            : int.tryParse(decoded['jadwalId'].toString());
      } else {
        jadwalId = int.tryParse(payload);
      }
    } catch (_) {
      jadwalId = int.tryParse(payload);
    }

    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => JadwalKemoScreen(initialJadwalId: jadwalId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      navigatorObservers: [sessionRouteObserver],
      title: 'B-Care',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD9536B),
        ),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      onGenerateRoute: (settings) {
        final name = settings.name ?? '';
        final postId = DeepLinkHelper.extractPostId(name);
        if (postId != null) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => PostDetailScreen(postId: postId),
          );
        }
        return null;
      },
      home: const SplashScreen(),
    );
  }
}
