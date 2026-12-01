import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../models/artikel_model.dart';

/// Service state management untuk fitur Artikel (Edukasi & Kelola Artikel)
/// Menggunakan Cloud Firestore koleksi 'artikel' dengan sinkronisasi realtime.
class ArtikelService extends ChangeNotifier {
  final FirebaseFirestore? _firestore;
  List<ArtikelModel> _daftarArtikel = [];
  StreamSubscription<QuerySnapshot>? _artikelSubscription;

  bool _isLoading = true;
  String? _errorMessage;

  ArtikelService({FirebaseFirestore? firestore})
      : _firestore = firestore ??
            (Firebase.apps.isNotEmpty ? FirebaseFirestore.instance : null) {
    if (_firestore != null) {
      _initRealtimeListener();
    } else {
      _isLoading = false;
    }
  }

  /// Menandakan apakah data sedang pertama kali dimuat dari Firestore
  bool get isLoading => _isLoading;

  /// Pesan error terakhir jika terjadi kegagalan sinkronisasi
  String? get errorMessage => _errorMessage;

  /// Semua daftar artikel (untuk admin / petugas)
  List<ArtikelModel> get daftarArtikel => List.unmodifiable(_daftarArtikel);

  /// Hanya artikel yang berstatus 'Dipublikasikan' (untuk sisi user)
  List<ArtikelModel> get artikelDipublikasikan =>
      _daftarArtikel.where((a) => a.status == 'Dipublikasikan').toList();

  /// Jumlah artikel dengan status 'Dipublikasikan'
  int get jumlahDipublikasikan =>
      _daftarArtikel.where((a) => a.status == 'Dipublikasikan').length;

  /// Jumlah artikel dengan status 'Draft'
  int get jumlahDraft =>
      _daftarArtikel.where((a) => a.status == 'Draft').length;

  /// Peta nama bulan Indonesia & Inggris ke indeks bulan (1-12) agar parsing
  /// tanggal tidak bergantung pada inisialisasi locale eksternal.
  static const Map<String, int> _monthMap = {
    'januari': 1,
    'jan': 1,
    'january': 1,
    'februari': 2,
    'feb': 2,
    'february': 2,
    'maret': 3,
    'mar': 3,
    'march': 3,
    'april': 4,
    'apr': 4,
    'mei': 5,
    'may': 5,
    'juni': 6,
    'jun': 6,
    'june': 6,
    'juli': 7,
    'jul': 7,
    'july': 7,
    'agustus': 8,
    'agu': 8,
    'ags': 8,
    'aug': 8,
    'august': 8,
    'september': 9,
    'sep': 9,
    'sept': 9,
    'oktober': 10,
    'okt': 10,
    'oct': 10,
    'october': 10,
    'november': 11,
    'nov': 11,
    'desember': 12,
    'des': 12,
    'dec': 12,
    'december': 12,
  };

  /// Mengonversi nilai Timestamp / DateTime / int / String menjadi DateTime.
  static DateTime? parseTimestampOrDate(dynamic raw) {
    if (raw == null) return null;
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
    if (raw is String) return parseIndonesianDate(raw);
    return null;
  }

  /// Mem-parsing string tanggal format Indonesia (mis. "02 Agustus 2025",
  /// "14 Agu 2026") maupun ISO ("2026-08-14") atau "dd/MM/yyyy".
  static DateTime? parseIndonesianDate(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    // 1. Coba format ISO (yyyy-MM-dd...)
    final isoParsed = DateTime.tryParse(trimmed);
    if (isoParsed != null) return isoParsed;

    // 2. Coba format manual "dd MMMM yyyy" / "d MMM yyyy"
    final spaceParts = trimmed.split(RegExp(r'\s+'));
    if (spaceParts.length >= 3) {
      final day = int.tryParse(spaceParts[0]);
      final month = _monthMap[spaceParts[1].toLowerCase()];
      final year = int.tryParse(spaceParts[2]);
      if (day != null && month != null && year != null && day >= 1 && day <= 31) {
        return DateTime(year, month, day);
      }
    }

    // 3. Coba format dd/MM/yyyy atau dd-MM-yyyy
    final slashMatch =
        RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})$').firstMatch(trimmed);
    if (slashMatch != null) {
      final day = int.tryParse(slashMatch.group(1)!);
      final month = int.tryParse(slashMatch.group(2)!);
      final year = int.tryParse(slashMatch.group(3)!);
      if (day != null &&
          month != null &&
          year != null &&
          month >= 1 &&
          month <= 12 &&
          day >= 1 &&
          day <= 31) {
        return DateTime(year, month, day);
      }
    }

    // 4. Fallback via DateFormat jika locale sudah terinisialisasi
    try {
      return DateFormat('dd MMMM yyyy', 'id_ID').parse(trimmed);
    } catch (_) {
      return null;
    }
  }

  /// Menentukan tanggal publikasi efektif suatu artikel secara konsisten:
  /// 1. `publishedAt` (jika tersedia)
  /// 2. `tanggal` (format tanggal publikasi Indonesia)
  /// 3. `createdAt` (fallback jika belum memiliki publishedAt maupun tanggal valid)
  /// Catatan: `updatedAt` TIDAK digunakan agar artikel lama yang baru diedit
  /// tidak melompat ke urutan paling atas.
  static DateTime? resolvePublishDate(ArtikelModel model) {
    return parseTimestampOrDate(model.publishedAt) ??
        parseIndonesianDate(model.tanggal) ??
        parseTimestampOrDate(model.createdAt);
  }

  /// Mengurutkan daftar artikel agar publikasi terbaru selalu berada paling atas
  /// secara deterministik dan stabil ketika tanggal publikasi sama.
  static void sortArticles(List<ArtikelModel> list) {
    list.sort((a, b) {
      final aPub = resolvePublishDate(a);
      final bPub = resolvePublishDate(b);

      if (aPub != null && bPub != null) {
        final pubComp = bPub.compareTo(aPub);
        if (pubComp != 0) return pubComp;
      } else if (aPub != null) {
        return -1;
      } else if (bPub != null) {
        return 1;
      }

      // Tie-breaker 1: createdAt descending bila tanggal publikasi sama
      final aCreated = parseTimestampOrDate(a.createdAt);
      final bCreated = parseTimestampOrDate(b.createdAt);
      if (aCreated != null && bCreated != null) {
        final createdComp = bCreated.compareTo(aCreated);
        if (createdComp != 0) return createdComp;
      } else if (aCreated != null) {
        return -1;
      } else if (bCreated != null) {
        return 1;
      }

      // Tie-breaker 2: ID descending agar hasil selalu deterministik & stabil
      return b.id.compareTo(a.id);
    });
  }

  /// Menginisialisasi listener realtime ke koleksi 'artikel' di Firestore
  void _initRealtimeListener() {
    final firestore = _firestore;
    if (firestore == null) return;

    _isLoading = true;
    _errorMessage = null;

    _artikelSubscription?.cancel();
    _artikelSubscription = firestore
        .collection('artikel')
        .snapshots()
        .listen(
      (snapshot) {
        _daftarArtikel = snapshot.docs
            .map((doc) => ArtikelModel.fromFirestore(doc))
            .toList();

        sortArticles(_daftarArtikel);

        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        debugPrint('Error saat mendengarkan koleksi artikel Firestore: $error');
        _isLoading = false;
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  /// Memuat ulang listener (bila dipicu oleh pull-to-refresh)
  Future<void> refresh() async {
    _initRealtimeListener();
  }

  /// Menambah artikel baru ke koleksi Firestore 'artikel'
  Future<void> tambahArtikel(ArtikelModel artikel) async {
    final firestore = _firestore;
    if (firestore == null) {
      _daftarArtikel.add(artikel);
      sortArticles(_daftarArtikel);
      notifyListeners();
      return;
    }

    try {
      final docRef = firestore.collection('artikel').doc(artikel.id);
      await docRef.set(artikel.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error saat tambahArtikel di Firestore: $e');
      rethrow;
    }
  }

  /// Memperbarui artikel yang sudah ada di Firestore
  Future<void> updateArtikel(ArtikelModel artikel) async {
    final firestore = _firestore;
    if (firestore == null) {
      final idx = _daftarArtikel.indexWhere((a) => a.id == artikel.id);
      if (idx != -1) {
        _daftarArtikel[idx] = artikel;
        sortArticles(_daftarArtikel);
        notifyListeners();
      }
      return;
    }

    try {
      final docRef = firestore.collection('artikel').doc(artikel.id);
      await docRef.set(artikel.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error saat updateArtikel di Firestore: $e');
      rethrow;
    }
  }

  /// Menghapus artikel berdasarkan ID dari Firestore
  Future<void> hapusArtikel(String id) async {
    final firestore = _firestore;
    if (firestore == null) {
      _daftarArtikel.removeWhere((a) => a.id == id);
      notifyListeners();
      return;
    }

    try {
      await firestore.collection('artikel').doc(id).delete();
    } catch (e) {
      debugPrint('Error saat hapusArtikel di Firestore: $e');
      rethrow;
    }
  }

  /// Mengubah status artikel (Draft, Dipublikasikan) di Firestore
  Future<void> ubahStatus(String id, String statusBaru) async {
    final firestore = _firestore;
    if (firestore == null) {
      final idx = _daftarArtikel.indexWhere((a) => a.id == id);
      if (idx != -1) {
        final nowStr = DateFormat('dd MMMM yyyy', 'id_ID').format(DateTime.now());
        _daftarArtikel[idx] = _daftarArtikel[idx].copyWith(
          status: statusBaru,
          tanggal: statusBaru == 'Dipublikasikan' ? nowStr : _daftarArtikel[idx].tanggal,
        );
        sortArticles(_daftarArtikel);
        notifyListeners();
      }
      return;
    }

    try {
      final Map<String, dynamic> updateData = {
        'status': statusBaru,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (statusBaru == 'Dipublikasikan') {
        updateData['tanggal'] =
            DateFormat('dd MMMM yyyy', 'id_ID').format(DateTime.now());
      }

      await firestore.collection('artikel').doc(id).update(updateData);
    } catch (e) {
      debugPrint('Error saat ubahStatus di Firestore: $e');
      rethrow;
    }
  }

  /// Mencari artikel berdasarkan ID
  ArtikelModel? findById(String id) {
    try {
      return _daftarArtikel.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _artikelSubscription?.cancel();
    super.dispose();
  }
}
