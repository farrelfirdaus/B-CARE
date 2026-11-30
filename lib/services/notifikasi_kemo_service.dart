import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/jadwal_kemo_model.dart';
import 'auth_service.dart';

/// Hasil penjadwalan notifikasi untuk feedback UI
class JadwalNotifikasiResult {
  final bool sukses;
  final bool exactAlarmDigunakan;
  final bool pengingatDilewati;
  final String? pesan;

  const JadwalNotifikasiResult({
    required this.sukses,
    required this.exactAlarmDigunakan,
    this.pengingatDilewati = false,
    this.pesan,
  });
}

/// Service pengelola notifikasi dan alarm lokal untuk jadwal kemoterapi.
class NotifikasiKemoService {
  static final NotifikasiKemoService _instance = NotifikasiKemoService._internal();
  factory NotifikasiKemoService({FlutterLocalNotificationsPlugin? plugin}) {
    if (plugin != null) {
      return NotifikasiKemoService.custom(plugin: plugin);
    }
    return _instance;
  }
  NotifikasiKemoService._internal() : _plugin = FlutterLocalNotificationsPlugin();
  NotifikasiKemoService.custom({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  /// Stream controller untuk mendengarkan ketukan notifikasi (payload = ID jadwal)
  final StreamController<String?> _selectNotificationStream =
      StreamController<String?>.broadcast();
  Stream<String?> get onNotificationSelected => _selectNotificationStream.stream;

  /// Menyimpan payload dari notifikasi yang membuka aplikasi saat terminated
  String? _initialPayload;
  String? get initialPayload => _initialPayload;

  bool _isInitialized = false;

  /// Inisialisasi plugin, konfigurasi timezone perangkat, dan channel Android.
  Future<void> init() async {
    if (_isInitialized) return;

    // 1. Inisialisasi database Timezone dan deteksi zona waktu perangkat dinamis
    tz.initializeTimeZones();
    try {
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      final String currentTimeZone = tzInfo.identifier;
      tz.setLocalLocation(tz.getLocation(currentTimeZone));
      debugPrint('[NotifikasiKemoService] Zona waktu perangkat: $currentTimeZone');
    } catch (e) {
      debugPrint('[NotifikasiKemoService] Gagal memuat timezone dinamis: $e. Fallback ke Asia/Jakarta.');
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
      } catch (_) {
        // Fallback terakhir: gunakan tz.local default
      }
    }

    // 2. Pengaturan Platform Android
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // 3. Pengaturan Platform iOS / Darwin
    // CATATAN iOS:
    // - iOS memiliki batas sistem maksimum ~64 local notifications yang menunggu.
    // - iOS tidak mengizinkan bunyi berulang tak terbatas (FLAG_INSISTENT) seperti Android.
    // - Notifikasi time-sensitive memerlukan capability 'Time Sensitive Notifications' di Apple Developer Portal.
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    await _plugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        debugPrint('[NotifikasiKemoService] Notifikasi diklik, payload: ${response.payload}');
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          if (_isPayloadValidForActiveUser(payload)) {
            _selectNotificationStream.add(payload);
          }
        }
      },
    );

    // 4. Periksa apakah aplikasi dibuka dari notifikasi saat terminated
    try {
      final NotificationAppLaunchDetails? launchDetails =
          await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails != null && launchDetails.didNotificationLaunchApp) {
        final p = launchDetails.notificationResponse?.payload;
        if (_isPayloadValidForActiveUser(p)) {
          _initialPayload = p;
          debugPrint('[NotifikasiKemoService] Aplikasi dibuka dari notifikasi terminated: $_initialPayload');
        } else {
          debugPrint('[NotifikasiKemoService] Mengabaikan initialPayload terminated karena userId tidak cocok dengan sesi aktif');
        }
      }
    } catch (e) {
      debugPrint('[NotifikasiKemoService] Error getNotificationAppLaunchDetails: $e');
    }

    // 5. Buat Notification Channels di Android
    await _setupAndroidChannels();

    _isInitialized = true;
  }

  /// Membuat dua notification channel Android: Pengingat & Alarm
  Future<void> _setupAndroidChannels() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin == null) return;

    // Channel 1: Pengingat 30 Menit Sebelumnya
    const AndroidNotificationChannel reminderChannel = AndroidNotificationChannel(
      'pengingat_kemo_channel',
      'Pengingat Kemoterapi',
      description: 'Pengingat 30 menit sebelum jadwal kemoterapi dimulai',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    // Channel 2: Alarm Tepat Waktu
    const AndroidNotificationChannel alarmChannel = AndroidNotificationChannel(
      'alarm_kemo_channel',
      'Alarm Kemoterapi',
      description: 'Alarm bersuara kencang tepat pada waktu jadwal kemoterapi',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );

    await androidPlugin.createNotificationChannel(reminderChannel);
    await androidPlugin.createNotificationChannel(alarmChannel);
  }

  /// Cek apakah izin notifikasi dasar sudah diberikan (Android 13+ & iOS)
  Future<bool> checkNotificationPermission() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      final bool? granted = await androidPlugin.areNotificationsEnabled();
      return granted ?? false;
    }
    return true;
  }

  /// Meminta izin notifikasi (Android 13+ POST_NOTIFICATIONS & iOS alerts)
  Future<bool> requestNotificationPermission() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      final bool? granted = await androidPlugin.requestNotificationsPermission();
      return granted ?? false;
    }

    final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (iosPlugin != null) {
      final bool? granted = await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    return true;
  }

  /// Cek apakah izin exact alarm sudah diizinkan (Android 12+ / 14+)
  Future<bool> canScheduleExactAlarms() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      final bool? canSchedule = await androidPlugin.requestExactAlarmsPermission();
      return canSchedule ?? true;
    }
    return true;
  }

  /// Meminta izin exact alarm (mengarahkan pengguna ke halaman pengaturan sistem jika diperlukan)
  Future<bool> requestExactAlarmsPermission() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      final bool? granted = await androidPlugin.requestExactAlarmsPermission();
      return granted ?? false;
    }
    return true;
  }

  /// Validasi apakah notifikasi yang diterima milik akun/sesi aktif saat ini
  bool _isPayloadValidForActiveUser(String? payload) {
    if (payload == null || payload.isEmpty || payload == 'DEBUG_TEST') {
      return true;
    }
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
              '[NotifikasiKemoService] MENGABAIKAN notifikasi jadwal: userId payload ($payloadUserId) tidak cocok dengan sesi aktif saat ini ($currentUserId)');
          return false;
        }
      }
    } catch (_) {
      // payload bukan json (misal id integer lama), loloskan
    }
    return true;
  }

  /// ID notifikasi turunan untuk Pengingat (-30 menit)
  int _idPengingat(int idJadwal) => (idJadwal * 10 + 1) % 2147483647;

  /// ID notifikasi turunan untuk Alarm tepat waktu
  int _idAlarm(int idJadwal) => (idJadwal * 10 + 2) % 2147483647;

  /// Menjadwalkan 2 notifikasi (Pengingat 30m & Alarm tepat waktu) untuk suatu JadwalKemo
  Future<JadwalNotifikasiResult> jadwalkanNotifikasi(
    JadwalKemo jadwal, {
    String? userId,
    String? sessionId,
  }) async {
    await init();

    final now = DateTime.now();
    if (jadwal.waktu.isBefore(now)) {
      return const JadwalNotifikasiResult(
        sukses: false,
        exactAlarmDigunakan: false,
        pesan: 'Waktu sudah lewat',
      );
    }

    // Periksa status izin exact alarm
    final bool canExact = await canScheduleExactAlarms();
    final AndroidScheduleMode scheduleMode = canExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    final String jamStr = DateFormat('HH:mm').format(jadwal.waktu);

    final String activeUserId =
        userId ?? jadwal.userId ?? AuthService.currentUserId;
    final String activeSessionId =
        sessionId ?? jadwal.sessionId ?? AuthService.currentSessionId;

    final int baseId = (jadwal.docId != null && jadwal.docId!.isNotEmpty)
        ? docIdToNotificationId(jadwal.docId!)
        : jadwal.id;

    final String payloadData = jsonEncode({
      'docId': jadwal.docId,
      'jadwalId': baseId,
      'userId': activeUserId,
      'sessionId': activeSessionId,
    });

    debugPrint(
        '[NotifikasiKemoService] Menjadwalkan alarm #$baseId pada ${jadwal.waktu}');

    // 1. Notifikasi Pengingat (disesuaikan dengan preferensi pengingat)
    Duration? reminderOffset;
    String reminderText = 'sebentar lagi';
    final p = jadwal.pengingat.toLowerCase();
    if (p.contains('1 hari') || p.contains('24 jam')) {
      reminderOffset = const Duration(days: 1);
      reminderText = '1 hari lagi';
    } else if (p.contains('12 jam')) {
      reminderOffset = const Duration(hours: 12);
      reminderText = '12 jam lagi';
    } else if (p.contains('3 jam')) {
      reminderOffset = const Duration(hours: 3);
      reminderText = '3 jam lagi';
    } else if (p.contains('tidak') || p.contains('none')) {
      reminderOffset = null;
    } else {
      // Default: 30 menit
      reminderOffset = const Duration(minutes: 30);
      reminderText = '30 menit lagi';
    }

    final waktuPengingat = reminderOffset != null
        ? jadwal.waktu.subtract(reminderOffset)
        : null;
    bool pengingatDilewati = false;

    if (waktuPengingat != null && waktuPengingat.isAfter(now)) {
      const AndroidNotificationDetails androidReminderDetails =
          AndroidNotificationDetails(
        'pengingat_kemo_channel',
        'Pengingat Kemoterapi',
        channelDescription: 'Pengingat sebelum jadwal kemoterapi dimulai',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      );

      const DarwinNotificationDetails darwinReminderDetails =
          DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.timeSensitive,
      );

      final reminderDetails = const NotificationDetails(
        android: androidReminderDetails,
        iOS: darwinReminderDetails,
      );

      await _plugin.zonedSchedule(
        id: _idPengingat(baseId),
        title: 'Pengingat ${jadwal.tindakan}',
        body: '$reminderText: ${jadwal.tindakan} Anda pukul $jamStr.',
        scheduledDate: tz.TZDateTime.from(waktuPengingat, tz.local),
        notificationDetails: reminderDetails,
        androidScheduleMode: scheduleMode,
        payload: payloadData,
      );
    } else {
      pengingatDilewati = true;
      debugPrint('[NotifikasiKemoService] Waktu pengingat sudah lewat atau tidak diaktifkan.');
    }

    // 2. Notifikasi Alarm (Tepat pada waktu jadwal)
    // Menggunakan flag insistent (4) agar bunyi terus sampai ditutup pengguna jika didukung sistem
    final AndroidNotificationDetails androidAlarmDetails =
        AndroidNotificationDetails(
      'alarm_kemo_channel',
      'Alarm Kemoterapi',
      channelDescription: 'Alarm bersuara kencang tepat pada waktu jadwal kemoterapi',
      importance: Importance.max,
      priority: Priority.max,
      category: AndroidNotificationCategory.alarm,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      playSound: true,
      enableVibration: true,
      fullScreenIntent: true,
      additionalFlags: Int32List.fromList(<int>[4]), // FLAG_INSISTENT
    );

    const DarwinNotificationDetails darwinAlarmDetails =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.critical,
    );

    final alarmDetails = NotificationDetails(
      android: androidAlarmDetails,
      iOS: darwinAlarmDetails,
    );

    await _plugin.zonedSchedule(
      id: _idAlarm(baseId),
      title: 'Waktunya Kemoterapi',
      body: 'Jadwal kemoterapi Anda pukul $jamStr sekarang.',
      scheduledDate: tz.TZDateTime.from(jadwal.waktu, tz.local),
      notificationDetails: alarmDetails,
      androidScheduleMode: scheduleMode,
      payload: payloadData,
    );

    return JadwalNotifikasiResult(
      sukses: true,
      exactAlarmDigunakan: canExact,
      pengingatDilewati: pengingatDilewati,
      pesan: canExact
          ? 'Notifikasi dan alarm berhasil dijadwalkan'
          : 'Izin exact alarm belum aktif. Notifikasi dijadwalkan dalam mode inexact (waktu bisa sedikit meleset).',
    );
  }

  /// Membatalkan kedua notifikasi untuk suatu jadwal
  Future<void> batalkanNotifikasi(int idJadwal, {String? docId}) async {
    await init();
    final baseId = (docId != null && docId.isNotEmpty)
        ? docIdToNotificationId(docId)
        : idJadwal;
    await _plugin.cancel(id: _idPengingat(baseId));
    await _plugin.cancel(id: _idAlarm(baseId));
    debugPrint('[NotifikasiKemoService] Notifikasi & alarm dibatalkan untuk #$baseId');
  }

  /// Batalkan seluruh notifikasi dan alarm lokal (misal saat logout atau sesi berakhir)
  Future<void> batalkanSemua() async {
    await init();
    await _plugin.cancelAll();
    debugPrint('[NotifikasiKemoService] SELURUH notifikasi dan alarm lokal berhasil dibatalkan');
  }

  /// Menjadwalkan alarm uji coba 10 detik ke depan untuk keperluan DEBUG
  Future<bool> ujiCobaNotifikasi10Detik() async {
    await init();
    final waktuUji = DateTime.now().add(const Duration(seconds: 10));
    final String jamStr = DateFormat('HH:mm:ss').format(waktuUji);

    final AndroidNotificationDetails androidAlarmDetails =
        AndroidNotificationDetails(
      'alarm_kemo_channel',
      'Alarm Kemoterapi (Tes Debug)',
      channelDescription: 'Uji coba alarm kemoterapi 10 detik',
      importance: Importance.max,
      priority: Priority.max,
      category: AndroidNotificationCategory.alarm,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      playSound: true,
      enableVibration: true,
      fullScreenIntent: true,
      additionalFlags: Int32List.fromList(<int>[4]), // FLAG_INSISTENT
    );

    final alarmDetails = NotificationDetails(
      android: androidAlarmDetails,
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    final bool canExact = await canScheduleExactAlarms();

    await _plugin.zonedSchedule(
      id: 999999,
      title: 'Tes Alarm Kemoterapi',
      body: 'Ini adalah uji coba alarm kemoterapi ($jamStr). Berbunyi tepat waktu!',
      scheduledDate: tz.TZDateTime.from(waktuUji, tz.local),
      notificationDetails: alarmDetails,
      androidScheduleMode: canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'DEBUG_TEST',
    );

    return canExact;
  }

  void dispose() {
    _selectNotificationStream.close();
  }
}
