/// Model data untuk fitur Artikel B-Care
class ArtikelModel {
  final String gambar;
  final String kategori;
  final String judul;
  final String tanggal;
  final String waktuBaca;
  final String isiKonten;
  final String penulis;
  final String? ditinjauOleh;

  const ArtikelModel({
    required this.gambar,
    required this.kategori,
    required this.judul,
    required this.tanggal,
    required this.waktuBaca,
    required this.isiKonten,
    required this.penulis,
    this.ditinjauOleh,
  });
}
