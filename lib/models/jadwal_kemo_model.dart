/// Model data untuk jadwal kemoterapi.
class JadwalKemo {
  /// ID integer unik yang muat dalam 32-bit integer Android Notification ID.
  final int id;

  /// Waktu sesi kemoterapi (tanggal & jam lengkap).
  final DateTime waktu;

  /// Catatan tambahan opsional (misalnya jenis obat, dokter, atau faskes).
  final String? catatan;

  const JadwalKemo({
    required this.id,
    required this.waktu,
    this.catatan,
  });

  /// Mengonversi instance ke format Map/JSON untuk penyimpanan lokal.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'waktu': waktu.toIso8601String(),
      'catatan': catatan,
    };
  }

  /// Membuat instance JadwalKemo dari Map/JSON.
  factory JadwalKemo.fromJson(Map<String, dynamic> json) {
    return JadwalKemo(
      id: json['id'] as int,
      waktu: DateTime.parse(json['waktu'] as String),
      catatan: json['catatan'] as String?,
    );
  }

  /// Copy with helper
  JadwalKemo copyWith({
    int? id,
    DateTime? waktu,
    String? catatan,
  }) {
    return JadwalKemo(
      id: id ?? this.id,
      waktu: waktu ?? this.waktu,
      catatan: catatan ?? this.catatan,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JadwalKemo &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          waktu == other.waktu &&
          catatan == other.catatan;

  @override
  int get hashCode => id.hashCode ^ waktu.hashCode ^ (catatan?.hashCode ?? 0);
}
