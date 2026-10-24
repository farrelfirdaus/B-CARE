import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'data/mock_data.dart';
import 'firebase_options.dart';
import 'providers/post_provider.dart';
import 'screens/jadwal_kemo_screen.dart';
import 'screens/post_detail_screen.dart';
import 'screens/splash_screen.dart';
import 'services/artikel_service.dart';
import 'services/deep_link_service.dart';
import 'services/jadwal_kemo_service.dart';
import 'services/notifikasi_kemo_service.dart';
import 'services/skrining_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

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
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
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

    final int? jadwalId = int.tryParse(payload);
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
