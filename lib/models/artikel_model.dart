/// Model data untuk fitur Artikel B-Care
class ArtikelModel {
  final String id;
  final String gambar;
  final String kategori;
  final String judul;
  final String tanggal;
  final String waktuBaca;
  final String isiKonten;
  final String penulis;
  final String? ditinjauOleh;
  final String status; // "Draft", "Dipublikasikan", atau "Ditolak"
  final bool gambarDariFile; // default false; true jika gambar dari galeri

  const ArtikelModel({
    required this.id,
    required this.gambar,
    required this.kategori,
    required this.judul,
    required this.tanggal,
    required this.waktuBaca,
    required this.isiKonten,
    required this.penulis,
    this.ditinjauOleh,
    this.status = 'Draft',
    this.gambarDariFile = false,
  });

  ArtikelModel copyWith({
    String? id,
    String? gambar,
    String? kategori,
    String? judul,
    String? tanggal,
    String? waktuBaca,
    String? isiKonten,
    String? penulis,
    String? ditinjauOleh,
    String? status,
    bool? gambarDariFile,
  }) {
    return ArtikelModel(
      id: id ?? this.id,
      gambar: gambar ?? this.gambar,
      kategori: kategori ?? this.kategori,
      judul: judul ?? this.judul,
      tanggal: tanggal ?? this.tanggal,
      waktuBaca: waktuBaca ?? this.waktuBaca,
      isiKonten: isiKonten ?? this.isiKonten,
      penulis: penulis ?? this.penulis,
      ditinjauOleh: ditinjauOleh ?? this.ditinjauOleh,
      status: status ?? this.status,
      gambarDariFile: gambarDariFile ?? this.gambarDariFile,
    );
  }
}
