import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Fungsi murni (pure function) untuk menentukan apakah suatu jadwal harus
/// memasang alarm/pengingat pada perangkat saat ini.
/// Tidak memiliki efek samping sehingga aman dan mudah diuji di unit test.
bool shouldScheduleOnThisDevice(
  JadwalKemo jadwal,
  String thisDeviceId,
  DateTime now,
) {
  if (thisDeviceId.isEmpty) return false;
  if (!jadwal.pengingatDevices.contains(thisDeviceId)) return false;
  if (jadwal.status == 'Selesai' || jadwal.status == 'Dibatalkan') return false;

  final p = jadwal.pengingat.toLowerCase();
  if (p.contains('tidak') || p.contains('none')) return false;

  if (!jadwal.waktu.isAfter(now)) return false;

  return true;
}

/// Menghasilkan integer 31-bit positif deterministik dari ID dokumen Firestore
/// untuk dipakai sebagai Android Notification ID stabil.
int docIdToNotificationId(String docId) {
  if (docId.isEmpty) return 1;
  int hash = 0x811c9dc5;
  for (int i = 0; i < docId.length; i++) {
    hash ^= docId.codeUnitAt(i);
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  final base = hash % 100000000;
  return base == 0 ? 1 : base;
}

/// Model data untuk jadwal kemoterapi.
class JadwalKemo {
  /// ID dokumen di Cloud Firestore `users/{uid}/jadwal_kemo/{docId}`
  final String? docId;

  /// ID integer unik (kompatibel 32-bit Android Notification ID)
  final int id;

  /// Waktu sesi kemoterapi (tanggal & jam lengkap).
  final DateTime waktu;

  /// Nama sesi atau jenis tindakan kemoterapi.
  final String tindakan;

  /// Catatan tambahan atau persiapan sebelum kemoterapi.
  final String? catatan;

  /// Nama rumah sakit atau fasilitas kesehatan.
  final String? rumahSakit;

  /// Alamat fasilitas kesehatan (opsional).
  final String? alamatFaskes;

  /// Nomor kontak fasilitas kesehatan (opsional).
  final String? kontakFaskes;

  /// Status jadwal: 'Akan datang', 'Hari ini', 'Selesai', 'Dibatalkan'.
  final String status;

  /// Pengaturan pengingat (contoh: '30 Menit', '3 Jam', '12 Jam', '1 Hari', 'Tidak Ada').
  final String pengingat;

  /// ID event di kalender perangkat Android (Google Calendar / Local). Null jika belum tersinkronisasi.
  final String? calendarEventId;

  /// User ID pemilik jadwal untuk isolasi sesi notifikasi
  final String? userId;

  /// Session ID saat jadwal dibuat/dijadwalkan
  final String? sessionId;

  /// Daftar ID perangkat (device IDs) yang mengaktifkan alarm di perangkatnya masing-masing.
  /// Memastikan satu akun di dua HP hanya berbunyi di HP yang mengaktifkan pengingat.
  final List<String> pengingatDevices;

  const JadwalKemo({
    this.docId,
    required this.id,
    required this.waktu,
    this.tindakan = 'Sesi Kemoterapi',
    this.catatan,
    this.rumahSakit,
    this.alamatFaskes,
    this.kontakFaskes,
    this.status = 'Akan datang',
    this.pengingat = '30 Menit Sebelumnya',
    this.calendarEventId,
    this.userId,
    this.sessionId,
    this.pengingatDevices = const [],
  });

  /// Mengonversi instance ke format Map untuk penyimpanan Cloud Firestore.
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'waktu': Timestamp.fromDate(waktu),
      'tindakan': tindakan,
      'catatan': catatan,
      'rumahSakit': rumahSakit,
      'alamatFaskes': alamatFaskes,
      'kontakFaskes': kontakFaskes,
      'status': status,
      'pengingat': pengingat,
      'calendarEventId': calendarEventId,
      'userId': userId,
      'sessionId': sessionId,
      'pengingatDevices': pengingatDevices,
    };
  }

  /// Membuat instance JadwalKemo dari Firestore DocumentSnapshot atau Map data.
  factory JadwalKemo.fromFirestore(
    Map<String, dynamic> data,
    String documentId,
  ) {
    DateTime parsedWaktu;
    final rawWaktu = data['waktu'];
    if (rawWaktu is Timestamp) {
      parsedWaktu = rawWaktu.toDate();
    } else if (rawWaktu is String) {
      parsedWaktu = DateTime.tryParse(rawWaktu) ?? DateTime.now();
    } else {
      parsedWaktu = DateTime.now();
    }

    final rawDevices = data['pengingatDevices'];
    List<String> parsedDevices = [];
    if (rawDevices is List) {
      parsedDevices = rawDevices.map((e) => e.toString()).toList();
    }

    final rawId = data['id'];
    int parsedId;
    if (rawId is int) {
      parsedId = rawId;
    } else {
      parsedId = docIdToNotificationId(documentId);
    }

    return JadwalKemo(
      docId: documentId,
      id: parsedId,
      waktu: parsedWaktu,
      tindakan: (data['tindakan'] as String?) ?? 'Sesi Kemoterapi',
      catatan: data['catatan'] as String?,
      rumahSakit: data['rumahSakit'] as String?,
      alamatFaskes: data['alamatFaskes'] as String?,
      kontakFaskes: data['kontakFaskes'] as String?,
      status: (data['status'] as String?) ?? 'Akan datang',
      pengingat: (data['pengingat'] as String?) ?? '30 Menit Sebelumnya',
      calendarEventId: data['calendarEventId'] as String?,
      userId: data['userId'] as String?,
      sessionId: data['sessionId'] as String?,
      pengingatDevices: parsedDevices,
    );
  }

  /// Mengonversi instance ke format Map/JSON untuk penyimpanan lokal / backup.
  Map<String, dynamic> toJson() {
    return {
      'docId': docId,
      'id': id,
      'waktu': waktu.toIso8601String(),
      'tindakan': tindakan,
      'catatan': catatan,
      'rumahSakit': rumahSakit,
      'alamatFaskes': alamatFaskes,
      'kontakFaskes': kontakFaskes,
      'status': status,
      'pengingat': pengingat,
      'calendarEventId': calendarEventId,
      'userId': userId,
      'sessionId': sessionId,
      'pengingatDevices': pengingatDevices,
    };
  }

  /// Membuat instance JadwalKemo dari Map/JSON lokal.
  factory JadwalKemo.fromJson(Map<String, dynamic> json) {
    final rawDevices = json['pengingatDevices'];
    List<String> parsedDevices = [];
    if (rawDevices is List) {
      parsedDevices = rawDevices.map((e) => e.toString()).toList();
    }

    final rawDocId = json['docId'] as String?;
    final rawId = json['id'];
    int parsedId;
    if (rawId is int) {
      parsedId = rawId;
    } else if (rawDocId != null && rawDocId.isNotEmpty) {
      parsedId = docIdToNotificationId(rawDocId);
    } else {
      parsedId = 1;
    }

    return JadwalKemo(
      docId: rawDocId,
      id: parsedId,
      waktu: DateTime.parse(json['waktu'] as String),
      tindakan: (json['tindakan'] as String?) ?? 'Sesi Kemoterapi',
      catatan: json['catatan'] as String?,
      rumahSakit: json['rumahSakit'] as String?,
      alamatFaskes: json['alamatFaskes'] as String?,
      kontakFaskes: json['kontakFaskes'] as String?,
      status: (json['status'] as String?) ?? 'Akan datang',
      pengingat: (json['pengingat'] as String?) ?? '30 Menit Sebelumnya',
      calendarEventId: json['calendarEventId'] as String?,
      userId: json['userId'] as String?,
      sessionId: json['sessionId'] as String?,
      pengingatDevices: parsedDevices,
    );
  }

  /// Copy with helper
  JadwalKemo copyWith({
    String? docId,
    int? id,
    DateTime? waktu,
    String? tindakan,
    String? catatan,
    String? rumahSakit,
    String? alamatFaskes,
    String? kontakFaskes,
    String? status,
    String? pengingat,
    String? calendarEventId,
    String? userId,
    String? sessionId,
    List<String>? pengingatDevices,
  }) {
    return JadwalKemo(
      docId: docId ?? this.docId,
      id: id ?? this.id,
      waktu: waktu ?? this.waktu,
      tindakan: tindakan ?? this.tindakan,
      catatan: catatan ?? this.catatan,
      rumahSakit: rumahSakit ?? this.rumahSakit,
      alamatFaskes: alamatFaskes ?? this.alamatFaskes,
      kontakFaskes: kontakFaskes ?? this.kontakFaskes,
      status: status ?? this.status,
      pengingat: pengingat ?? this.pengingat,
      calendarEventId: calendarEventId ?? this.calendarEventId,
      userId: userId ?? this.userId,
      sessionId: sessionId ?? this.sessionId,
      pengingatDevices: pengingatDevices ?? this.pengingatDevices,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JadwalKemo &&
          runtimeType == other.runtimeType &&
          docId == other.docId &&
          id == other.id &&
          waktu == other.waktu &&
          tindakan == other.tindakan &&
          catatan == other.catatan &&
          rumahSakit == other.rumahSakit &&
          alamatFaskes == other.alamatFaskes &&
          kontakFaskes == other.kontakFaskes &&
          status == other.status &&
          pengingat == other.pengingat &&
          calendarEventId == other.calendarEventId &&
          listEquals(pengingatDevices, other.pengingatDevices);

  @override
  int get hashCode =>
      (docId?.hashCode ?? 0) ^
      id.hashCode ^
      waktu.hashCode ^
      tindakan.hashCode ^
      (catatan?.hashCode ?? 0) ^
      (rumahSakit?.hashCode ?? 0) ^
      (alamatFaskes?.hashCode ?? 0) ^
      (kontakFaskes?.hashCode ?? 0) ^
      status.hashCode ^
      pengingat.hashCode ^
      (calendarEventId?.hashCode ?? 0) ^
      Object.hashAll(pengingatDevices);
}
