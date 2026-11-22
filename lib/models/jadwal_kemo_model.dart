/// Model data untuk jadwal kemoterapi.
class JadwalKemo {
  /// ID integer unik yang muat dalam 32-bit integer Android Notification ID.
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

  /// ID event di kalender perangkat Android (Google Calendar). Null jika belum tersinkronisasi.
  final String? calendarEventId;

  /// User ID pemilik jadwal untuk isolasi sesi notifikasi
  final String? userId;

  /// Session ID saat jadwal dibuat/dijadwalkan
  final String? sessionId;

  const JadwalKemo({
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
  });

  /// Mengonversi instance ke format Map/JSON untuk penyimpanan lokal.
  Map<String, dynamic> toJson() {
    return {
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
    };
  }

  /// Membuat instance JadwalKemo dari Map/JSON.
  factory JadwalKemo.fromJson(Map<String, dynamic> json) {
    return JadwalKemo(
      id: json['id'] as int,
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
    );
  }

  /// Copy with helper
  JadwalKemo copyWith({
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
  }) {
    return JadwalKemo(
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
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JadwalKemo &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          waktu == other.waktu &&
          tindakan == other.tindakan &&
          catatan == other.catatan &&
          rumahSakit == other.rumahSakit &&
          alamatFaskes == other.alamatFaskes &&
          kontakFaskes == other.kontakFaskes &&
          status == other.status &&
          pengingat == other.pengingat &&
          calendarEventId == other.calendarEventId;

  @override
  int get hashCode =>
      id.hashCode ^
      waktu.hashCode ^
      tindakan.hashCode ^
      (catatan?.hashCode ?? 0) ^
      (rumahSakit?.hashCode ?? 0) ^
      (alamatFaskes?.hashCode ?? 0) ^
      (kontakFaskes?.hashCode ?? 0) ^
      status.hashCode ^
      pengingat.hashCode ^
      (calendarEventId?.hashCode ?? 0);
}
