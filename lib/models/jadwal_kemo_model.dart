/// Model data untuk jadwal kemoterapi.
class JadwalKemo {
  /// ID integer unik yang muat dalam 32-bit integer Android Notification ID.
  final int id;

  /// Waktu sesi kemoterapi (tanggal & jam lengkap).
  final DateTime waktu;

  /// Catatan tambahan opsional (misalnya jenis obat, dokter, atau faskes).
  final String? catatan;

  /// ID event di kalender perangkat Android (Google Calendar). Null jika belum tersinkronisasi.
  final String? calendarEventId;

  const JadwalKemo({
    required this.id,
    required this.waktu,
    this.catatan,
    this.calendarEventId,
  });

  /// Mengonversi instance ke format Map/JSON untuk penyimpanan lokal.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'waktu': waktu.toIso8601String(),
      'catatan': catatan,
      'calendarEventId': calendarEventId,
    };
  }

  /// Membuat instance JadwalKemo dari Map/JSON.
  factory JadwalKemo.fromJson(Map<String, dynamic> json) {
    return JadwalKemo(
      id: json['id'] as int,
      waktu: DateTime.parse(json['waktu'] as String),
      catatan: json['catatan'] as String?,
      calendarEventId: json['calendarEventId'] as String?,
    );
  }

  /// Copy with helper
  JadwalKemo copyWith({
    int? id,
    DateTime? waktu,
    String? catatan,
    String? calendarEventId,
  }) {
    return JadwalKemo(
      id: id ?? this.id,
      waktu: waktu ?? this.waktu,
      catatan: catatan ?? this.catatan,
      calendarEventId: calendarEventId ?? this.calendarEventId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JadwalKemo &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          waktu == other.waktu &&
          catatan == other.catatan &&
          calendarEventId == other.calendarEventId;

  @override
  int get hashCode =>
      id.hashCode ^
      waktu.hashCode ^
      (catatan?.hashCode ?? 0) ^
      (calendarEventId?.hashCode ?? 0);
}
