import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'providers/post_provider.dart';
import 'screens/jadwal_kemo_screen.dart';
import 'screens/splash_screen.dart';
import 'services/jadwal_kemo_service.dart';
import 'services/notifikasi_kemo_service.dart';
import 'services/skrining_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi locale formatting bahasa Indonesia
  await initializeDateFormatting('id_ID', null);

  // Inisialisasi NotifikasiKemoService (termasuk deteksi timezone dinamis)
  final notifikasiService = NotifikasiKemoService();
  await notifikasiService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SkriningService()),
        ChangeNotifierProvider(
          create: (_) => JadwalKemoService(notifikasiService: notifikasiService),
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

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();

    // Dengarkan ketukan notifikasi saat aplikasi berjalan (foreground / background)
    widget.notifikasiService?.onNotificationSelected.listen((payload) {
      _handleNotificationPayload(payload);
    });

    // Tangani notifikasi jika aplikasi dibuka dari keadaan terminated
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final initialPayload = widget.notifikasiService?.initialPayload;
      if (initialPayload != null && initialPayload.isNotEmpty) {
        _handleNotificationPayload(initialPayload);
      }
    });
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
      home: const SplashScreen(),
    );
  }
}
