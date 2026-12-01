import 'package:cloud_firestore/cloud_firestore.dart';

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
  final String status; // "Draft" atau "Dipublikasikan"
  final bool gambarDariFile; // default false; true jika gambar dari galeri
  final dynamic createdAt;
  final dynamic updatedAt;
  final dynamic publishedAt;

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
    this.createdAt,
    this.updatedAt,
    this.publishedAt,
  });

  /// Factory untuk membuat instance dari Map / Firestore data
  factory ArtikelModel.fromMap(Map<String, dynamic> map, String docId) {
    final String gambarVal = (map['gambar'] ?? '').toString();
    final bool isFromDeviceFile = map['gambarDariFile'] == true;

    return ArtikelModel(
      id: docId.isNotEmpty ? docId : (map['id'] ?? '').toString(),
      gambar: gambarVal,
      kategori: (map['kategori'] ?? '').toString(),
      judul: (map['judul'] ?? '').toString(),
      tanggal: (map['tanggal'] ?? '').toString(),
      waktuBaca: (map['waktuBaca'] ?? '').toString(),
      isiKonten: (map['isiKonten'] ?? '').toString(),
      penulis: (map['penulis'] ?? '').toString(),
      ditinjauOleh: map['ditinjauOleh'] != null ? map['ditinjauOleh'].toString() : null,
      status: (map['status'] ?? 'Draft').toString(),
      gambarDariFile: isFromDeviceFile,
      createdAt: map['createdAt'],
      updatedAt: map['updatedAt'],
      publishedAt: map['publishedAt'],
    );
  }

  /// Factory untuk membaca langsung dari Firestore DocumentSnapshot
  factory ArtikelModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ArtikelModel.fromMap(data, doc.id);
  }

  /// Konversi data ke Map untuk disimpan ke Cloud Firestore
  Map<String, dynamic> toMap() {
    String safeGambar = gambar;
    if (gambarDariFile ||
        safeGambar.startsWith('/') ||
        safeGambar.startsWith(r'C:\') ||
        safeGambar.startsWith('file:')) {
      if (!safeGambar.startsWith('http://') &&
          !safeGambar.startsWith('https://') &&
          !safeGambar.startsWith('assets/')) {
        safeGambar = '';
      }
    }

    return {
      'id': id,
      'gambar': safeGambar,
      'kategori': kategori,
      'judul': judul,
      'tanggal': tanggal,
      'waktuBaca': waktuBaca,
      'isiKonten': isiKonten,
      'penulis': penulis,
      'ditinjauOleh': ditinjauOleh,
      'status': status,
      'gambarDariFile': false,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      if (publishedAt != null) 'publishedAt': publishedAt,
    };
  }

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
    dynamic createdAt,
    dynamic updatedAt,
    dynamic publishedAt,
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
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      publishedAt: publishedAt ?? this.publishedAt,
    );
  }
}
