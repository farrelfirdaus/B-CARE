import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/artikel_model.dart';
import '../data/artikel_data.dart';
import '../data/dummy_articles.dart';

/// Hasil laporan eksekusi migrasi artikel
class MigrationReport {
  final int berhasil;
  final int dilewati;
  final int gagal;
  final List<String> daftarBerhasil;
  final List<String> daftarDilewati;
  final List<String> daftarGagal;

  MigrationReport({
    required this.berhasil,
    required this.dilewati,
    required this.gagal,
    required this.daftarBerhasil,
    required this.daftarDilewati,
    required this.daftarGagal,
  });
}

/// Helper terisolasi untuk migrasi 15 artikel ke Cloud Firestore
class ArtikelMigrationHelper {
  /// Mengambil daftar 15 artikel unik sesuai tabel final
  static List<ArtikelModel> getDaftar15Artikel() {
    // 1. Ambil 6 artikel admin dari artikelList
    final adminMap = {for (var a in artikelList) a.id: a};

    // Format teks waktu baca untuk 6 artikel admin
    final art001 = adminMap['ART-001']!.copyWith(waktuBaca: '4 menit baca');
    final art002 = adminMap['ART-002']!.copyWith(waktuBaca: '3 menit baca');
    final art003 = adminMap['ART-003']!.copyWith(waktuBaca: '4 menit baca');
    final art004 = adminMap['ART-004']!.copyWith(waktuBaca: '5 menit baca');
    final art005 = adminMap['ART-005']!.copyWith(waktuBaca: '4 menit baca');
    final art006 = adminMap['ART-006']!.copyWith(waktuBaca: '5 menit baca');

    // 2. Ambil 9 artikel dari dummyArticles dan konversi ke ArtikelModel dengan teks lengkap
    final userMap = {for (var a in dummyArticles) a.id: a};

    String buildFullContent(String summary, List<dynamic> sections) {
      final buffer = StringBuffer();
      for (final s in sections) {
        if (s.heading != null && s.heading.toString().trim().isNotEmpty) {
          buffer.writeln(s.heading.toString().trim());
        }
        for (final p in s.paragraphs) {
          buffer.writeln(p.toString().trim());
          buffer.writeln();
        }
      }
      final res = buffer.toString().trim();
      return res.isNotEmpty ? res : summary;
    }

    // art-007 -> ART-007 (Dipublikasikan)
    final d007 = userMap['art-007']!;
    final art007 = ArtikelModel(
      id: 'ART-007',
      gambar: d007.imageUrl,
      kategori: 'Pencegahan',
      judul: d007.title,
      tanggal: '20 September 2026',
      waktuBaca: '4 menit baca',
      isiKonten: buildFullContent(d007.summary, d007.sections),
      penulis: 'Tim Medis B-Care',
      status: 'Dipublikasikan',
      gambarDariFile: false,
    );

    // art-008 -> ART-008 (Draft)
    final d008 = userMap['art-008']!;
    final art008 = ArtikelModel(
      id: 'ART-008',
      gambar: d008.imageUrl,
      kategori: 'Ilmiah Populer',
      judul: d008.title,
      tanggal: '30 September 2026',
      waktuBaca: '5 menit baca',
      isiKonten: buildFullContent(d008.summary, d008.sections),
      penulis: 'Tim Edukasi B-Care',
      status: 'Draft',
      gambarDariFile: false,
    );

    // art-009 -> ART-009 (Draft)
    final d009 = userMap['art-009']!;
    final art009 = ArtikelModel(
      id: 'ART-009',
      gambar: d009.imageUrl,
      kategori: 'Ilmiah Populer',
      judul: d009.title,
      tanggal: '08 Oktober 2026',
      waktuBaca: '5 menit baca',
      isiKonten: buildFullContent(d009.summary, d009.sections),
      penulis: 'Tim Edukasi B-Care',
      status: 'Draft',
      gambarDariFile: false,
    );

    // art-011 -> ART-011 (Dipublikasikan)
    final d011 = userMap['art-011']!;
    final art011 = ArtikelModel(
      id: 'ART-011',
      gambar: d011.imageUrl,
      kategori: 'Gaya Hidup',
      judul: d011.title,
      tanggal: '25 Oktober 2026',
      waktuBaca: '4 menit baca',
      isiKonten: buildFullContent(d011.summary, d011.sections),
      penulis: 'Tim Edukasi B-Care',
      status: 'Dipublikasikan',
      gambarDariFile: false,
    );

    // art-012 -> ART-012 (Dipublikasikan)
    final d012 = userMap['art-012']!;
    final art012 = ArtikelModel(
      id: 'ART-012',
      gambar: d012.imageUrl,
      kategori: 'Nutrisi',
      judul: d012.title,
      tanggal: '04 November 2026',
      waktuBaca: '5 menit baca',
      isiKonten: buildFullContent(d012.summary, d012.sections),
      penulis: 'Tim Edukasi B-Care',
      status: 'Dipublikasikan',
      gambarDariFile: false,
    );

    // art-003 -> ART-013 (Dipublikasikan)
    final d003 = userMap['art-003']!;
    final art013 = ArtikelModel(
      id: 'ART-013',
      gambar: d003.imageUrl,
      kategori: 'SADARI',
      judul: d003.title,
      tanggal: '22 Agustus 2026',
      waktuBaca: '4 menit baca',
      isiKonten: buildFullContent(d003.summary, d003.sections),
      penulis: 'Tim Edukasi B-Care',
      status: 'Dipublikasikan',
      gambarDariFile: false,
    );

    // art-004 -> ART-014 (Dipublikasikan)
    final d004 = userMap['art-004']!;
    final art014 = ArtikelModel(
      id: 'ART-014',
      gambar: d004.imageUrl,
      kategori: 'SADARI',
      judul: d004.title,
      tanggal: '28 Agustus 2026',
      waktuBaca: '4 menit baca',
      isiKonten: buildFullContent(d004.summary, d004.sections),
      penulis: 'Tim Edukasi B-Care',
      status: 'Dipublikasikan',
      gambarDariFile: false,
    );

    // art-005 -> ART-015 (Dipublikasikan)
    final d005 = userMap['art-005']!;
    final art015 = ArtikelModel(
      id: 'ART-015',
      gambar: d005.imageUrl,
      kategori: 'Mitos & Fakta',
      judul: d005.title,
      tanggal: '05 September 2026',
      waktuBaca: '5 menit baca',
      isiKonten: buildFullContent(d005.summary, d005.sections),
      penulis: 'Tim Edukasi B-Care',
      status: 'Dipublikasikan',
      gambarDariFile: false,
    );

    // art-006 -> ART-016 (Dipublikasikan)
    final d006 = userMap['art-006']!;
    final art016 = ArtikelModel(
      id: 'ART-016',
      gambar: d006.imageUrl,
      kategori: 'Pencegahan',
      judul: d006.title,
      tanggal: '12 September 2026',
      waktuBaca: '4 menit baca',
      isiKonten: buildFullContent(d006.summary, d006.sections),
      penulis: 'Tim Edukasi B-Care',
      status: 'Dipublikasikan',
      gambarDariFile: false,
    );

    return [
      art001,
      art002,
      art003,
      art004,
      art005,
      art006,
      art007,
      art008,
      art009,
      art011,
      art012,
      art013,
      art014,
      art015,
      art016,
    ];
  }

  /// Menjalankan migrasi satu kali ke Firestore dengan anti-overwrite
  static Future<MigrationReport> runMigration({FirebaseFirestore? firestoreInstance}) async {
    final firestore = firestoreInstance ?? FirebaseFirestore.instance;
    final list = getDaftar15Artikel();

    int berhasil = 0;
    int dilewati = 0;
    int gagal = 0;
    final List<String> daftarBerhasil = [];
    final List<String> daftarDilewati = [];
    final List<String> daftarGagal = [];

    debugPrint('====================================================');
    debugPrint('[MIGRASI ARTIKEL] Memulai migrasi 15 artikel ke Firestore...');
    debugPrint('====================================================');

    for (final artikel in list) {
      try {
        final docRef = firestore.collection('artikel').doc(artikel.id);
        final docSnap = await docRef.get();

        if (docSnap.exists) {
          dilewati++;
          final info = '${artikel.id}: ${artikel.judul} (Sudah ada di Firestore)';
          daftarDilewati.add(info);
          debugPrint('[MIGRASI] [SKIP] $info');
          continue;
        }

        await docRef.set(artikel.toMap());
        berhasil++;
        final info = '${artikel.id}: ${artikel.judul} [${artikel.status}]';
        daftarBerhasil.add(info);
        debugPrint('[MIGRASI] [BERHASIL] $info');
      } catch (e) {
        gagal++;
        final info = '${artikel.id}: ${artikel.judul} (Error: $e)';
        daftarGagal.add(info);
        debugPrint('[MIGRASI] [GAGAL] $info');
      }
    }

    debugPrint('====================================================');
    debugPrint('[MIGRASI ARTIKEL] Selesai: Berhasil=$berhasil, Dilewati=$dilewati, Gagal=$gagal');
    debugPrint('====================================================');

    return MigrationReport(
      berhasil: berhasil,
      dilewati: dilewati,
      gagal: gagal,
      daftarBerhasil: daftarBerhasil,
      daftarDilewati: daftarDilewati,
      daftarGagal: daftarGagal,
    );
  }
}
