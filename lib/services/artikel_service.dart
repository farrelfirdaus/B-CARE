import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../models/artikel_model.dart';

/// Service state management untuk fitur Artikel (Edukasi & Kelola Artikel)
/// Menggunakan Cloud Firestore koleksi 'artikel' dengan sinkronisasi realtime.
class ArtikelService extends ChangeNotifier {
  final FirebaseFirestore _firestore;
  List<ArtikelModel> _daftarArtikel = [];
  StreamSubscription<QuerySnapshot>? _artikelSubscription;

  bool _isLoading = true;
  String? _errorMessage;

  ArtikelService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance {
    _initRealtimeListener();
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

  /// Menginisialisasi listener realtime ke koleksi 'artikel' di Firestore
  void _initRealtimeListener() {
    _isLoading = true;
    _errorMessage = null;

    _artikelSubscription?.cancel();
    _artikelSubscription = _firestore
        .collection('artikel')
        .snapshots()
        .listen(
      (snapshot) {
        _daftarArtikel = snapshot.docs
            .map((doc) => ArtikelModel.fromFirestore(doc))
            .toList();

        // Urutkan berdasarkan waktu: jika ada createdAt/updatedAt atau fallback ke ID
        _daftarArtikel.sort((a, b) {
          if (a.createdAt != null && b.createdAt != null) {
            try {
              final aTime = a.createdAt is Timestamp
                  ? (a.createdAt as Timestamp).toDate()
                  : DateTime.tryParse(a.createdAt.toString());
              final bTime = b.createdAt is Timestamp
                  ? (b.createdAt as Timestamp).toDate()
                  : DateTime.tryParse(b.createdAt.toString());
              if (aTime != null && bTime != null) {
                return bTime.compareTo(aTime); // Terbaru di atas
              }
            } catch (_) {}
          }
          return b.id.compareTo(a.id);
        });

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
    try {
      final docRef = _firestore.collection('artikel').doc(artikel.id);
      await docRef.set(artikel.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error saat tambahArtikel di Firestore: $e');
      rethrow;
    }
  }

  /// Memperbarui artikel yang sudah ada di Firestore
  Future<void> updateArtikel(ArtikelModel artikel) async {
    try {
      final docRef = _firestore.collection('artikel').doc(artikel.id);
      await docRef.set(artikel.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error saat updateArtikel di Firestore: $e');
      rethrow;
    }
  }

  /// Menghapus artikel berdasarkan ID dari Firestore
  Future<void> hapusArtikel(String id) async {
    try {
      await _firestore.collection('artikel').doc(id).delete();
    } catch (e) {
      debugPrint('Error saat hapusArtikel di Firestore: $e');
      rethrow;
    }
  }

  /// Mengubah status artikel (Draft, Dipublikasikan) di Firestore
  Future<void> ubahStatus(String id, String statusBaru) async {
    try {
      final Map<String, dynamic> updateData = {
        'status': statusBaru,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (statusBaru == 'Dipublikasikan') {
        updateData['tanggal'] =
            DateFormat('dd MMMM yyyy', 'id_ID').format(DateTime.now());
      }

      await _firestore.collection('artikel').doc(id).update(updateData);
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
