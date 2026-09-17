/// Model data untuk informasi lokasi fasilitas kesehatan (Faskes) B-Care
class FaskesModel {
  final String nama;
  final double rating;
  final String tipeLayanan;
  final String jarak;
  final String alamat;
  final String telepon;

  const FaskesModel({
    required this.nama,
    required this.rating,
    required this.tipeLayanan,
    required this.jarak,
    required this.alamat,
    required this.telepon,
  });
}
