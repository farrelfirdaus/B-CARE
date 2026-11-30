import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:b_care/models/jadwal_kemo_model.dart';
import 'package:b_care/services/auth_session.dart';
import 'package:b_care/services/calendar_kemo_service.dart';
import 'package:b_care/services/jadwal_kemo_repository.dart';
import 'package:b_care/services/jadwal_kemo_service.dart';
import 'package:b_care/services/notifikasi_kemo_service.dart';

// Mock NotifikasiKemoService untuk testing unit
class MockNotifikasiKemoService extends NotifikasiKemoService {
  MockNotifikasiKemoService() : super.custom();

  final List<int> scheduledJadwalIds = [];
  final List<int> cancelledJadwalIds = [];

  @override
  Future<void> batalkanSemua() async {}

  @override
  Future<void> init() async {}

  @override
  Future<bool> checkNotificationPermission() async => true;

  @override
  Future<bool> canScheduleExactAlarms() async => true;

  @override
  Future<JadwalNotifikasiResult> jadwalkanNotifikasi(
    JadwalKemo jadwal, {
    String? userId,
    String? sessionId,
  }) async {
    final now = DateTime.now();
    if (jadwal.waktu.isBefore(now)) {
      return const JadwalNotifikasiResult(
        sukses: false,
        exactAlarmDigunakan: false,
        pesan: 'Waktu sudah lewat',
      );
    }
    scheduledJadwalIds.add(jadwal.id);
    return const JadwalNotifikasiResult(
      sukses: true,
      exactAlarmDigunakan: true,
      pesan: 'Notifikasi dan alarm berhasil dijadwalkan',
    );
  }

  @override
  Future<void> batalkanNotifikasi(int idJadwal, {String? docId}) async {
    cancelledJadwalIds.add(idJadwal);
  }
}

// Mock CalendarKemoService untuk testing JadwalKemoService
class MockCalendarKemoService extends CalendarKemoService {
  final List<String> createdEvents = [];
  final List<String> updatedEvents = [];
  final List<String> deletedEvents = [];

  @override
  Future<String?> createEvent({
    required DateTime waktu,
    String? catatan,
    String? calendarIdOverride,
  }) async {
    final id = 'mock_cal_evt_${createdEvents.length + 1}';
    createdEvents.add(id);
    return id;
  }

  @override
  Future<String?> updateEvent({
    required String? calendarEventId,
    required DateTime waktuBaru,
    String? catatanBaru,
    String? calendarIdOverride,
  }) async {
    final id = calendarEventId ?? 'mock_cal_evt_new';
    updatedEvents.add(id);
    return id;
  }

  @override
  Future<bool> deleteEvent(String? calendarEventId, {String? calendarIdOverride}) async {
    if (calendarEventId != null) {
      deletedEvents.add(calendarEventId);
    }
    return true;
  }
}

// Mock JadwalKemoRepository untuk testing unit tanpa ketergantungan Firebase langsung
class MockJadwalKemoRepository extends JadwalKemoRepository {
  final List<JadwalKemo> _items = [];
  final StreamController<List<JadwalKemo>> _controller =
      StreamController<List<JadwalKemo>>.broadcast();

  @override
  Stream<List<JadwalKemo>> streamSemua() {
    return _controller.stream;
  }

  @override
  Future<String> tambah(JadwalKemo jadwal, {required String deviceId}) async {
    final docId = 'doc_${_items.length + 1}';
    final bool reminderActive =
        jadwal.pengingat != 'Tidak Ada' && deviceId.isNotEmpty;
    final itemWithDoc = jadwal.copyWith(
      docId: docId,
      pengingatDevices: reminderActive ? [deviceId] : const [],
    );
    _items.add(itemWithDoc);
    _controller.add(List.unmodifiable(_items));
    return docId;
  }

  @override
  Future<void> ubah(String docId, Map<String, dynamic> dataYangBerubah) async {
    final index = _items.indexWhere((j) => j.docId == docId);
    if (index != -1) {
      final cur = _items[index];
      DateTime waktu = cur.waktu;
      if (dataYangBerubah['waktu'] != null) {
        final w = dataYangBerubah['waktu'];
        if (w is Timestamp) waktu = w.toDate();
        else if (w is DateTime) waktu = w;
      }
      _items[index] = cur.copyWith(
        waktu: waktu,
        tindakan: dataYangBerubah['tindakan'] as String? ?? cur.tindakan,
        catatan: dataYangBerubah['catatan'] as String? ?? cur.catatan,
        status: dataYangBerubah['status'] as String? ?? cur.status,
      );
      _controller.add(List.unmodifiable(_items));
    }
  }

  @override
  Future<void> hapus(String docId) async {
    _items.removeWhere((j) => j.docId == docId);
    _controller.add(List.unmodifiable(_items));
  }

  @override
  Future<void> migrasiDataLokalJikaPerlu(List<JadwalKemo> localJadwals, {required String deviceId}) async {}

  @override
  Future<void> updateCalendarEventId(String docId, String? calendarEventId) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('JadwalKemo Model Tests', () {
    test('toJson and fromJson roundtrip preserves values including calendarEventId', () {
      final now = DateTime(2026, 9, 12, 7, 0);
      final jadwal = JadwalKemo(
        id: 101,
        waktu: now,
        catatan: 'Siklus 1',
        calendarEventId: 'cal_event_999',
      );

      final json = jadwal.toJson();
      expect(json['id'], 101);
      expect(json['waktu'], now.toIso8601String());
      expect(json['catatan'], 'Siklus 1');
      expect(json['calendarEventId'], 'cal_event_999');

      final restored = JadwalKemo.fromJson(json);
      expect(restored.id, 101);
      expect(restored.waktu, now);
      expect(restored.catatan, 'Siklus 1');
      expect(restored.calendarEventId, 'cal_event_999');
      expect(restored, equals(jadwal));
    });

    test('fromJson handles legacy JSON without calendarEventId safely', () {
      final legacyJson = {
        'id': 102,
        'waktu': '2026-09-15T08:00:00.000',
        'catatan': 'Siklus Lama',
      };

      final restored = JadwalKemo.fromJson(legacyJson);
      expect(restored.id, 102);
      expect(restored.calendarEventId, isNull);
      expect(restored.catatan, 'Siklus Lama');
    });
  });

  group('JadwalKemoService Logic Tests', () {
    late MockNotifikasiKemoService mockNotif;
    late MockCalendarKemoService mockCalendar;
    late MockJadwalKemoRepository mockRepo;
    late JadwalKemoService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'bcare_device_id': 'mock_device_123',
        'bcare_is_logged_in': true,
        'bcare_user_id': 'test_user_kemo_123',
      });
      AuthSession.instance.login(
        role: 'user',
        userId: 'test_user_kemo_123',
        nama: 'Pasien Test',
      );
      mockNotif = MockNotifikasiKemoService();
      mockCalendar = MockCalendarKemoService();
      mockRepo = MockJadwalKemoRepository();
      service = JadwalKemoService(
        notifikasiService: mockNotif,
        calendarService: mockCalendar,
        repository: mockRepo,
      );
      await service.inisialisasiFuture;
    });

    tearDown(() {
      AuthSession.instance.logout();
    });

    test('Menambahkan jadwal masa depan berhasil dan terjadwal', () async {
      final futureTime = DateTime.now().add(const Duration(days: 3, hours: 2));
      final res = await service.tambahJadwal(futureTime);

      expect(res.sukses, isTrue);
      expect(service.daftarJadwal.length, 1);
      expect(mockNotif.scheduledJadwalIds.length, 1);
      expect(mockCalendar.createdEvents.length, 1);
      expect(service.daftarJadwal.first.calendarEventId, isNotNull);
      expect(service.daftarJadwal.first.waktu, futureTime);
    });

    test('Menolak jadwal di masa lalu dengan pesan "Waktu sudah lewat"', () async {
      final pastTime = DateTime.now().subtract(const Duration(minutes: 5));
      final res = await service.tambahJadwal(pastTime);

      expect(res.sukses, isFalse);
      expect(res.pesan, 'Waktu sudah lewat');
      expect(service.daftarJadwal, isEmpty);
      expect(mockNotif.scheduledJadwalIds, isEmpty);
      expect(mockCalendar.createdEvents, isEmpty);
    });

    test('Mencegah jadwal ganda pada tanggal dan jam yang persis sama', () async {
      final time1 = DateTime.now().add(const Duration(days: 5));
      final res1 = await service.tambahJadwal(time1);
      expect(res1.sukses, isTrue);

      final res2 = await service.tambahJadwal(time1);
      expect(res2.sukses, isFalse);
      expect(res2.pesan, contains('sudah pernah dibuat'));
      expect(service.daftarJadwal.length, 1);
    });

    test('Mengubah jadwal berhasil memperbarui waktu dan reschedule', () async {
      final t1 = DateTime.now().add(const Duration(days: 4));
      final addRes = await service.tambahJadwal(t1);
      expect(addRes.sukses, isTrue);

      final id = addRes.jadwal!.id;
      final t2 = DateTime.now().add(const Duration(days: 6));
      final editRes = await service.ubahJadwal(id, t2);

      expect(editRes.sukses, isTrue);
      expect(mockNotif.cancelledJadwalIds, contains(id));
      expect(mockCalendar.updatedEvents.length, 1);
      expect(service.daftarJadwal.first.waktu, t2);
    });

    test('Menghapus jadwal membatalkan notifikasi dan menghapus dari list serta kalender', () async {
      final t1 = DateTime.now().add(const Duration(days: 2));
      final addRes = await service.tambahJadwal(t1);
      final id = addRes.jadwal!.id;
      final calId = addRes.jadwal!.calendarEventId;

      final deleted = await service.hapusJadwal(id);
      expect(deleted, isTrue);
      expect(mockNotif.cancelledJadwalIds, contains(id));
      expect(mockCalendar.deletedEvents, contains(calId));
      expect(service.daftarJadwal, isEmpty);
    });

    test('jadwalPadaTanggal menyaring jadwal berdasarkan hari kalender', () async {

      // Pakai waktu yang dijamin masa depan relatif terhadap unit test
      final now = DateTime.now();
      final targetDate = DateTime(now.year + 1, 5, 20);
      final d1 = DateTime(targetDate.year, targetDate.month, targetDate.day, 7, 0);
      final d2 = DateTime(targetDate.year, targetDate.month, targetDate.day, 13, 0);
      final dOther = DateTime(targetDate.year, targetDate.month, targetDate.day + 1, 9, 0);

      await service.tambahJadwal(d1);
      await service.tambahJadwal(d2);
      await service.tambahJadwal(dOther);

      final filtered = service.jadwalPadaTanggal(targetDate);
      expect(filtered.length, 2);
      expect(service.adaJadwalPadaTanggal(targetDate), isTrue);
      expect(service.adaJadwalPadaTanggal(DateTime(targetDate.year, targetDate.month, targetDate.day + 5)), isFalse);
    });
  });

  group('Calendar Math and Offset Tests', () {
    test('1 September 2026 = Selasa (weekday 2, offset 1), 12 September 2026 = Sabtu', () {
      final d1 = DateTime(2026, 9, 1);
      expect(d1.weekday, DateTime.tuesday); // Selasa = 2
      final offset = d1.weekday - 1; // Senin = 0, Selasa = 1
      expect(offset, 1);

      final d12 = DateTime(2026, 9, 12);
      expect(d12.weekday, DateTime.saturday); // Sabtu = 6
    });

    test('Grid 7 kolom x 6 baris memiliki 42 total sel', () {
      const totalCells = 7 * 6;
      expect(totalCells, 42);

      // September has 30 days, offset is 1. Days occupy index 1 to 30.
      // Valid days count is 30, empty cells is 42 - 30 = 12.
      const daysInSeptember = 30;
      const offset = 1;
      int validDays = 0;
      int emptyCells = 0;

      for (int i = 0; i < totalCells; i++) {
        final day = i - offset + 1;
        if (day >= 1 && day <= daysInSeptember) {
          validDays++;
        } else {
          emptyCells++;
        }
      }

      expect(validDays, 30);
      expect(emptyCells, 12);
      expect(validDays + emptyCells, 42);
    });
  });

  group('Unit Test shouldScheduleOnThisDevice (Isolasi Pengingat Multi-Perangkat)', () {
    final now = DateTime(2026, 11, 30, 20, 0, 0);
    final futureTime = now.add(const Duration(days: 2));
    final pastTime = now.subtract(const Duration(hours: 1));

    test('1. Perangkat ada di daftar dan jadwal mendatang -> dijadwalkan (true)', () {
      final jadwal = JadwalKemo(
        id: 101,
        docId: 'doc_123',
        waktu: futureTime,
        status: 'Akan datang',
        pengingat: '30 Menit Sebelumnya',
        pengingatDevices: const ['device_hp_a'],
      );

      final result = shouldScheduleOnThisDevice(jadwal, 'device_hp_a', now);
      expect(result, isTrue);
    });

    test('2. Perangkat tidak ada di daftar -> jangan dijadwalkan (false)', () {
      final jadwal = JadwalKemo(
        id: 102,
        docId: 'doc_124',
        waktu: futureTime,
        status: 'Akan datang',
        pengingat: '30 Menit Sebelumnya',
        pengingatDevices: const ['device_hp_a'],
      );

      final result = shouldScheduleOnThisDevice(jadwal, 'device_hp_b', now);
      expect(result, isFalse);
    });

    test('3a. Jadwal status Selesai -> jangan dijadwalkan (false)', () {
      final jadwal = JadwalKemo(
        id: 103,
        docId: 'doc_125',
        waktu: futureTime,
        status: 'Selesai',
        pengingat: '30 Menit Sebelumnya',
        pengingatDevices: const ['device_hp_a'],
      );

      final result = shouldScheduleOnThisDevice(jadwal, 'device_hp_a', now);
      expect(result, isFalse);
    });

    test('3b. Jadwal status Dibatalkan -> jangan dijadwalkan (false)', () {
      final jadwal = JadwalKemo(
        id: 104,
        docId: 'doc_126',
        waktu: futureTime,
        status: 'Dibatalkan',
        pengingat: '30 Menit Sebelumnya',
        pengingatDevices: const ['device_hp_a'],
      );

      final result = shouldScheduleOnThisDevice(jadwal, 'device_hp_a', now);
      expect(result, isFalse);
    });

    test('3c. Jadwal waktu sudah lewat -> jangan dijadwalkan (false)', () {
      final jadwal = JadwalKemo(
        id: 105,
        docId: 'doc_127',
        waktu: pastTime,
        status: 'Akan datang',
        pengingat: '30 Menit Sebelumnya',
        pengingatDevices: const ['device_hp_a'],
      );

      final result = shouldScheduleOnThisDevice(jadwal, 'device_hp_a', now);
      expect(result, isFalse);
    });

    test('4a. Daftar pengingatDevices kosong -> jangan dijadwalkan (false)', () {
      final jadwal = JadwalKemo(
        id: 106,
        docId: 'doc_128',
        waktu: futureTime,
        status: 'Akan datang',
        pengingat: '30 Menit Sebelumnya',
        pengingatDevices: const [],
      );

      final result = shouldScheduleOnThisDevice(jadwal, 'device_hp_a', now);
      expect(result, isFalse);
    });

    test('4b. Device ID kosong atau null -> jangan dijadwalkan (false)', () {
      final jadwal = JadwalKemo(
        id: 107,
        docId: 'doc_129',
        waktu: futureTime,
        status: 'Akan datang',
        pengingat: '30 Menit Sebelumnya',
        pengingatDevices: const ['device_hp_a'],
      );

      final result = shouldScheduleOnThisDevice(jadwal, '', now);
      expect(result, isFalse);
    });

    test('4c. Opsi pengingat "Tidak Ada" -> jangan dijadwalkan (false)', () {
      final jadwal = JadwalKemo(
        id: 108,
        docId: 'doc_130',
        waktu: futureTime,
        status: 'Akan datang',
        pengingat: 'Tidak Ada',
        pengingatDevices: const ['device_hp_a'],
      );

      final result = shouldScheduleOnThisDevice(jadwal, 'device_hp_a', now);
      expect(result, isFalse);
    });

    test('5. Dua perangkat berbeda mendapat keputusan berbeda untuk jadwal yang sama', () {
      final jadwal = JadwalKemo(
        id: 109,
        docId: 'doc_131',
        waktu: futureTime,
        status: 'Akan datang',
        pengingat: '30 Menit Sebelumnya',
        pengingatDevices: const ['device_hp_1'],
      );

      // HP 1 yang mengaktifkan pengingat
      final keputusanHp1 = shouldScheduleOnThisDevice(jadwal, 'device_hp_1', now);
      // HP 2 yang login akun sama tapi tidak mengaktifkan pengingat
      final keputusanHp2 = shouldScheduleOnThisDevice(jadwal, 'device_hp_2', now);

      expect(keputusanHp1, isTrue, reason: 'HP 1 harus membunyikan alarm');
      expect(keputusanHp2, isFalse, reason: 'HP 2 TIDAK boleh membunyikan alarm');
      expect(keputusanHp1 != keputusanHp2, isTrue, reason: 'Kedua HP mendapat keputusan berbeda');
    });

    test('6. Uji docIdToNotificationId menghasilkan hash deterministik positif stabil', () {
      final hash1 = docIdToNotificationId('sample_doc_id_xyz');
      final hash2 = docIdToNotificationId('sample_doc_id_xyz');
      final hash3 = docIdToNotificationId('different_doc_id_abc');

      expect(hash1, equals(hash2), reason: 'Hash harus deterministik');
      expect(hash1 > 0, isTrue, reason: 'Hash harus bernilai bulat positif');
      expect((hash1 * 10 + 2) < 2147483647, isTrue, reason: 'Muat dalam 31-bit integer Android');
      expect(hash1 != hash3, isTrue, reason: 'ID berbeda harus menghasilkan hash berbeda');
    });
  });
}
