/// Model data untuk informasi lokasi fasilitas kesehatan (Faskes) B-Care
class FaskesModel {
  final String nama;
  final double? rating;
  final String tipeLayanan;
  final String? jarak;
  final String alamat;
  final String telepon;
  final double latitude;
  final double longitude;
  final double? jarakKm;

  const FaskesModel({
    required this.nama,
    this.rating,
    required this.tipeLayanan,
    this.jarak,
    required this.alamat,
    required this.telepon,
    required this.latitude,
    required this.longitude,
    this.jarakKm,
  });

  /// Helper untuk memformat jarak menjadi string "X,X KM"
  String get formattedJarak {
    if (jarakKm != null) {
      return '${jarakKm!.toStringAsFixed(1).replaceAll('.', ',')} KM';
    }
    return jarak ?? '- KM';
  }

  FaskesModel copyWith({
    String? nama,
    double? rating,
    String? tipeLayanan,
    String? jarak,
    String? alamat,
    String? telepon,
    double? latitude,
    double? longitude,
    double? jarakKm,
  }) {
    return FaskesModel(
      nama: nama ?? this.nama,
      rating: rating ?? this.rating,
      tipeLayanan: tipeLayanan ?? this.tipeLayanan,
      jarak: jarak ?? this.jarak,
      alamat: alamat ?? this.alamat,
      telepon: telepon ?? this.telepon,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      jarakKm: jarakKm ?? this.jarakKm,
    );
  }
}
