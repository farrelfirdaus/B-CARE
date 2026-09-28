import 'dart:collection';
import 'package:device_calendar/device_calendar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:b_care/services/calendar_kemo_service.dart';

/// Mock DeviceCalendarPlugin untuk testing CalendarKemoService
class MockDeviceCalendarPlugin implements DeviceCalendarPlugin {
  bool hasPermissionValue = true;
  bool requestPermissionValue = true;

  final List<Calendar> calendars = [
    Calendar(
      id: 'cal_google_1',
      name: 'Google Calendar (Primary)',
      accountName: 'pasien@gmail.com',
      accountType: 'com.google',
      isReadOnly: false,
      isDefault: true,
    ),
    Calendar(
      id: 'cal_local_2',
      name: 'Phone Local Calendar',
      accountName: 'Device',
      accountType: 'local',
      isReadOnly: false,
      isDefault: false,
    ),
    Calendar(
      id: 'cal_readonly_3',
      name: 'Holidays',
      accountName: 'Holidays',
      accountType: 'read_only',
      isReadOnly: true,
      isDefault: false,
    ),
  ];

  final Map<String, List<Event>> eventsByCalendar = {};
  int _eventIdCounter = 1000;

  @override
  Future<Result<bool>> hasPermissions() async {
    return Result<bool>()..data = hasPermissionValue;
  }

  @override
  Future<Result<bool>> requestPermissions() async {
    return Result<bool>()..data = requestPermissionValue;
  }

  @override
  Future<Result<UnmodifiableListView<Calendar>>> retrieveCalendars() async {
    final res = Result<UnmodifiableListView<Calendar>>();
    res.data = UnmodifiableListView(calendars);
    return res;
  }

  @override
  Future<Result<String>?> createOrUpdateEvent(Event? event) async {
    if (event == null || event.calendarId == null) return null;
    final res = Result<String>();

    final calId = event.calendarId!;
    eventsByCalendar.putIfAbsent(calId, () => []);

    if (event.eventId != null && event.eventId!.isNotEmpty) {
      // Update
      final list = eventsByCalendar[calId]!;
      final idx = list.indexWhere((e) => e.eventId == event.eventId);
      if (idx != -1) {
        list[idx] = event;
        res.data = event.eventId;
        return res;
      }
    }

    // Create new
    _eventIdCounter++;
    final newId = 'evt_$_eventIdCounter';
    final created = Event(
      calId,
      eventId: newId,
      title: event.title,
      description: event.description,
      start: event.start,
      end: event.end,
      reminders: event.reminders,
    );
    eventsByCalendar[calId]!.add(created);
    res.data = newId;
    return res;
  }

  @override
  Future<Result<UnmodifiableListView<Event>>> retrieveEvents(
    String? calendarId,
    RetrieveEventsParams? retrieveEventsParams,
  ) async {
    final res = Result<UnmodifiableListView<Event>>();
    final list = eventsByCalendar[calendarId ?? ''] ?? [];

    if (retrieveEventsParams?.eventIds != null &&
        retrieveEventsParams!.eventIds!.isNotEmpty) {
      final filtered = list.where(
        (e) => retrieveEventsParams.eventIds!.contains(e.eventId),
      ).toList();
      res.data = UnmodifiableListView(filtered);
    } else {
      res.data = UnmodifiableListView(list);
    }
    return res;
  }

  @override
  Future<Result<bool>> deleteEvent(String? calendarId, String? eventId) async {
    final res = Result<bool>();
    if (calendarId == null || eventId == null) {
      res.data = false;
      return res;
    }
    final list = eventsByCalendar[calendarId];
    if (list != null) {
      final prevLen = list.length;
      list.removeWhere((e) => e.eventId == eventId);
      res.data = list.length < prevLen;
      return res;
    }
    res.data = false;
    return res;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    tz.initializeTimeZones();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CalendarKemoService Tests', () {
    late MockDeviceCalendarPlugin mockPlugin;
    late CalendarKemoService calendarService;

    setUp(() {
      mockPlugin = MockDeviceCalendarPlugin();
      calendarService = CalendarKemoService(calendarPlugin: mockPlugin);
    });

    test('Meminta dan memeriksa izin berhasil', () async {
      mockPlugin.hasPermissionValue = false;
      mockPlugin.requestPermissionValue = true;

      final res = await calendarService.requestPermissions();
      expect(res, isTrue);
    });

    test('Mengambil daftar kalender hanya mengembalikan yang writable', () async {
      final writable = await calendarService.getWritableCalendars();
      expect(writable.length, 2);
      expect(writable.any((c) => c.id == 'cal_readonly_3'), isFalse);
    });

    test('Meresolve kalender target memilih Google Calendar utama secara default', () async {
      final targetId = await calendarService.getOrResolveTargetCalendarId();
      expect(targetId, 'cal_google_1');

      // Memastikan tersimpan di SharedPreferences
      final savedId = await calendarService.getSavedCalendarId();
      expect(savedId, 'cal_google_1');
    });

    test('Membuat event kalender (createEvent) menetapkan title, durasi 2 jam, dan tanpa reminder', () async {
      final waktu = DateTime(2026, 10, 5, 8, 30);
      final eventId = await calendarService.createEvent(
        waktu: waktu,
        catatan: 'Dokter Onkologi',
      );

      expect(eventId, isNotNull);
      final events = mockPlugin.eventsByCalendar['cal_google_1']!;
      expect(events.length, 1);

      final event = events.first;
      expect(event.eventId, eventId);
      expect(event.title, 'Kemoterapi');
      expect(event.description, contains('Catatan: Dokter Onkologi'));
      expect(event.reminders, isEmpty); // Tidak ada calendar reminder untuk hindari double alert

      // Durasi 2 jam
      final diff = event.end!.difference(event.start!);
      expect(diff.inHours, 2);
    });

    test('Mengubah event kalender (updateEvent) memperbarui event yang ada', () async {
      final t1 = DateTime(2026, 10, 5, 8, 30);
      final eventId = await calendarService.createEvent(waktu: t1);
      expect(eventId, isNotNull);

      final t2 = DateTime(2026, 10, 5, 10, 0);
      final updatedId = await calendarService.updateEvent(
        calendarEventId: eventId,
        waktuBaru: t2,
        catatanBaru: 'Pindah jam 10',
      );

      expect(updatedId, eventId);
      final events = mockPlugin.eventsByCalendar['cal_google_1']!;
      expect(events.length, 1);
      expect(events.first.start!.hour, 10);
      expect(events.first.description, contains('Pindah jam 10'));
    });

    test('updateEvent ketika event sudah dihapus di Google Calendar membuat event baru', () async {
      final t1 = DateTime(2026, 10, 5, 8, 30);
      final eventId = await calendarService.createEvent(waktu: t1);
      expect(eventId, isNotNull);

      // Simulasi user menghapus event di aplikasi Google Calendar
      mockPlugin.eventsByCalendar['cal_google_1']!.clear();

      final t2 = DateTime(2026, 10, 6, 9, 0);
      final newEventId = await calendarService.updateEvent(
        calendarEventId: eventId,
        waktuBaru: t2,
      );

      expect(newEventId, isNotNull);
      expect(newEventId, isNot(equals(eventId)));
      final events = mockPlugin.eventsByCalendar['cal_google_1']!;
      expect(events.length, 1);
      expect(events.first.eventId, newEventId);
    });

    test('Menghapus event kalender (deleteEvent) menghapus event dari kalender', () async {
      final t1 = DateTime(2026, 10, 5, 8, 30);
      final eventId = await calendarService.createEvent(waktu: t1);
      expect(mockPlugin.eventsByCalendar['cal_google_1']!.length, 1);

      final delRes = await calendarService.deleteEvent(eventId);
      expect(delRes, isTrue);
      expect(mockPlugin.eventsByCalendar['cal_google_1']!, isEmpty);

      // Menghapus ulang (event sudah tidak ada) tidak melempar exception
      final delAgain = await calendarService.deleteEvent(eventId);
      expect(delAgain, isFalse);
    });

    test('Fallback aman: ketika izin kalender ditolak, operasi tidak melempar exception', () async {
      mockPlugin.hasPermissionValue = false;
      mockPlugin.requestPermissionValue = false;

      final resCreate = await calendarService.createEvent(waktu: DateTime(2026, 10, 5, 8, 30));
      expect(resCreate, isNull);

      final resUpdate = await calendarService.updateEvent(
        calendarEventId: 'evt_123',
        waktuBaru: DateTime(2026, 10, 5, 9, 0),
      );
      expect(resUpdate, isNull);

      final resDelete = await calendarService.deleteEvent('evt_123');
      expect(resDelete, isFalse);
    });
  });
}
