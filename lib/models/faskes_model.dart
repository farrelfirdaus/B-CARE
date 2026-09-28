/// Model data untuk informasi lokasi fasilitas kesehatan (Faskes) B-Care
class FaskesModel {
  final String nama;
  final String tipeLayanan;
  final String alamat;
  final String telepon;
  final double latitude;
  final double longitude;
  final double? jarakKm;
  final double? rating;
  final String? jarak;

  const FaskesModel({
    required this.nama,
    required this.tipeLayanan,
    required this.alamat,
    required this.telepon,
    required this.latitude,
    required this.longitude,
    this.jarakKm,
    this.rating,
    this.jarak,
  });

  FaskesModel copyWith({
    String? nama,
    String? tipeLayanan,
    String? alamat,
    String? telepon,
    double? latitude,
    double? longitude,
    double? jarakKm,
    double? rating,
    String? jarak,
  }) {
    return FaskesModel(
      nama: nama ?? this.nama,
      tipeLayanan: tipeLayanan ?? this.tipeLayanan,
      alamat: alamat ?? this.alamat,
      telepon: telepon ?? this.telepon,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      jarakKm: jarakKm ?? this.jarakKm,
      rating: rating ?? this.rating,
      jarak: jarak ?? this.jarak,
    );
  }
}
