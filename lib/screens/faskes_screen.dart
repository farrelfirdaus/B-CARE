import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/faskes_model.dart';
import '../services/faskes_service.dart';
import '../widgets/edukasi_app_bar.dart';

/// Halaman Info Lokasi Fasilitas Kesehatan (Faskes) B-Care
/// Menggunakan OpenStreetMap dan Overpass API untuk menampilkan faskes di sekitar lokasi user
class FaskesScreen extends StatefulWidget {
  final FaskesService? faskesService;
  final List<FaskesModel>? initialFaskesList;
  final Position? initialUserPosition;

  const FaskesScreen({
    super.key,
    this.faskesService,
    this.initialFaskesList,
    this.initialUserPosition,
  });

  @override
  State<FaskesScreen> createState() => _FaskesScreenState();
}

class _FaskesScreenState extends State<FaskesScreen> {
  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _darkPink = Color(0xFFC73E58);
  static const Color _textGrey = Color(0xFF757575);

  late final FaskesService _service;
  final MapController _mapController = MapController();
  final ScrollController _scrollController = ScrollController();

  bool _isLoading = true;
  String? _errorMessage;
  Position? _userPosition;
  List<FaskesModel> _faskesList = [];
  double _currentRadiusMeter = 5000;
  int? _highlightedIndex;

  @override
  void initState() {
    super.initState();
    _service = widget.faskesService ?? FaskesService();

    if (widget.initialFaskesList != null && widget.initialUserPosition != null) {
      _userPosition = widget.initialUserPosition;
      _faskesList = widget.initialFaskesList!;
      _isLoading = false;
    } else {
      _loadData();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  /// Memuat lokasi user dan faskes terdekat
  Future<void> _loadData({double? newRadiusMeter}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      if (newRadiusMeter != null) {
        _currentRadiusMeter = newRadiusMeter;
      }
    });

    try {
      // 1. Ambil lokasi user
      Position position;
      if (_userPosition != null) {
        position = _userPosition!;
      } else {
        position = await _service.getUserLocation();
        _userPosition = position;
      }

      // 2. Ambil faskes dari Overpass API
      final results = await _service.getNearbyFaskes(
        position.latitude,
        position.longitude,
        radiusMeter: _currentRadiusMeter,
      );

      if (mounted) {
        setState(() {
          _faskesList = results;
          _isLoading = false;
        });

        // Pindahkan center peta ke lokasi user jika controller sudah siap
        try {
          _mapController.move(
            LatLng(position.latitude, position.longitude),
            14.0,
          );
        } catch (_) {}
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
        });
      }
    }
  }

  /// Membuka panggilan telepon ke faskes
  Future<void> _hubungiFaskes(BuildContext context, String phoneNumber) async {
    final cleanedNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: cleanedNumber,
    );

    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Tidak dapat membuka panggilan ke $phoneNumber'),
              backgroundColor: _primaryPink,
            ),
          );
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghubungi $phoneNumber'),
            backgroundColor: _primaryPink,
          ),
        );
      }
    }
  }

  /// Membuka aplikasi Google Maps eksternal
  Future<void> _bukaDiMaps(double lat, double lon) async {
    final Uri mapUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lon');
    try {
      if (await canLaunchUrl(mapUri)) {
        await launchUrl(mapUri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tidak dapat membuka aplikasi peta'),
              backgroundColor: _primaryPink,
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal membuka tautan peta'),
            backgroundColor: _primaryPink,
          ),
        );
      }
    }
  }

  /// Scroll list ke faskes yang dipilih
  void _scrollToFaskes(int index) {
    if (index < 0 || index >= _faskesList.length) return;
    setState(() {
      _highlightedIndex = index;
    });

    final targetOffset = index * 260.0;
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        targetOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    }
  }

  /// Menampilkan popup bottom sheet saat marker faskes di peta ditekan
  void _onFaskesMarkerTapped(FaskesModel faskes) {
    final int index = _faskesList.indexOf(faskes);
    final bool hasPhone = faskes.telepon.isNotEmpty && faskes.telepon != '-';

    _mapController.move(LatLng(faskes.latitude, faskes.longitude), 15.0);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  faskes.nama,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _darkPink,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildBadge(
                      child: Text(
                        faskes.tipeLayanan,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (faskes.jarakKm != null)
                      _buildBadge(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${faskes.jarakKm!.toStringAsFixed(2).replaceAll('.', ',')} KM',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  faskes.alamat,
                  style: const TextStyle(
                    fontSize: 13,
                    color: _textGrey,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _primaryPink,
                          side: const BorderSide(color: _primaryPink),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _scrollToFaskes(index);
                        },
                        icon: const Icon(Icons.list_alt_rounded, size: 18),
                        label: const Text(
                          'Lihat di List',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryPink,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _bukaDiMaps(faskes.latitude, faskes.longitude);
                        },
                        icon: const Icon(Icons.map_outlined, size: 18),
                        label: const Text(
                          'Buka di Maps',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    if (hasPhone) ...[
                      const SizedBox(width: 10),
                      IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: _darkPink,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(12),
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _hubungiFaskes(context, faskes.telepon);
                        },
                        icon: const Icon(Icons.phone_rounded, size: 20),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const EdukasiAppBar(title: 'Info Lokasi Faskes'),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    return Column(
      children: [
        // a. PETA (bagian atas, tinggi sekitar 40% layar)
        _buildMapSection(),

        // b. LIST FASKES (bagian bawah peta, sisa layar, scrollable)
        Expanded(
          child: _faskesList.isEmpty ? _buildEmptyState() : _buildListSection(),
        ),
      ],
    );
  }

  /// State Loading Full Screen
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            color: _primaryPink,
            strokeWidth: 3,
          ),
          const SizedBox(height: 20),
          Text(
            'Mencari fasilitas kesehatan terdekat...',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Mengakses GPS & OpenStreetMap',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  /// State Error Full Screen
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _primaryPink.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_off_rounded,
                size: 54,
                color: _darkPink,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Gagal Memuat Lokasi & Faskes',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _errorMessage ??
                  'Tidak dapat mengakses lokasi. Pastikan GPS aktif dan izin lokasi diberikan.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: _textGrey,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryPink,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                elevation: 3,
              ),
              onPressed: () => _loadData(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text(
                'Coba Lagi',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Bagian Atas: Peta OpenStreetMap (Tinggi ~40% Layar)
  Widget _buildMapSection() {
    final double mapHeight = MediaQuery.of(context).size.height * 0.40;
    final LatLng userLatLng = _userPosition != null
        ? LatLng(_userPosition!.latitude, _userPosition!.longitude)
        : const LatLng(-8.1724, 113.7007); // Default fallback jika belum tersedia

    return SizedBox(
      height: mapHeight,
      width: double.infinity,
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: userLatLng,
              initialZoom: 14.0,
              minZoom: 5.0,
              maxZoom: 18.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.b_care',
              ),
              MarkerLayer(
                markers: [
                  // Marker 1: Lokasi User (Biru dengan icon Icons.my_location)
                  Marker(
                    point: userLatLng,
                    width: 44,
                    height: 44,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Color(0xFF1E88E5),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.my_location,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Marker Faskes: Merah/Pink dengan icon Icons.local_hospital
                  ..._faskesList.map((faskes) {
                    return Marker(
                      point: LatLng(faskes.latitude, faskes.longitude),
                      width: 40,
                      height: 40,
                      child: GestureDetector(
                        onTap: () => _onFaskesMarkerTapped(faskes),
                        child: Container(
                          decoration: BoxDecoration(
                            color: _darkPink,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 5,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.local_hospital,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),

          // Badge Info Radius di Sudut Kiri Atas Peta
          Positioned(
            top: 12,
            left: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.radar_rounded, size: 16, color: _darkPink),
                  const SizedBox(width: 4),
                  Text(
                    'Radius: ${(_currentRadiusMeter / 1000).toStringAsFixed(0)} KM',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _darkPink,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Tombol Re-center ke Lokasi User di Sudut Kanan Bawah Peta
          Positioned(
            bottom: 12,
            right: 14,
            child: FloatingActionButton.small(
              heroTag: 'recenter_user_location',
              backgroundColor: Colors.white,
              foregroundColor: _primaryPink,
              elevation: 4,
              onPressed: () {
                if (_userPosition != null) {
                  _mapController.move(
                    LatLng(_userPosition!.latitude, _userPosition!.longitude),
                    14.0,
                  );
                }
              },
              child: const Icon(Icons.my_location),
            ),
          ),
        ],
      ),
    );
  }

  /// Bagian Bawah: List Faskes Scrollable
  Widget _buildListSection() {
    return ListView.builder(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: _faskesList.length,
      itemBuilder: (context, index) {
        final faskes = _faskesList[index];
        final isHighlighted = _highlightedIndex == index;
        return _buildFaskesCard(context, faskes, isHighlighted);
      },
    );
  }

  /// State Jika Faskes Tidak Ditemukan dalam Radius Tertentu
  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 56,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 14),
            Text(
              'Tidak ditemukan fasilitas kesehatan dalam radius ${(_currentRadiusMeter / 1000).toStringAsFixed(0)} KM',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Coba perbesar jangkauan radius pencarian untuk melihat fasilitas di area sekitar.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: _textGrey,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryPink,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: () {
                final double nextRadius = _currentRadiusMeter >= 10000 ? 15000 : 10000;
                _loadData(newRadiusMeter: nextRadius);
              },
              icon: const Icon(Icons.zoom_out_map_rounded, size: 18),
              label: Text(
                'Perbesar Radius ke ${(_currentRadiusMeter >= 10000 ? 15 : 10)} KM',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Card Faskes dengan Desain Konsisten
  Widget _buildFaskesCard(
    BuildContext context,
    FaskesModel faskes,
    bool isHighlighted,
  ) {
    final bool hasPhone = faskes.telepon.isNotEmpty && faskes.telepon != '-';
    final String displayJarak = faskes.jarak ??
        (faskes.jarakKm != null
            ? '${faskes.jarakKm!.toStringAsFixed(2).replaceAll('.', ',')} KM'
            : '- KM');

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isHighlighted ? _darkPink : const Color(0xFFF3CBD4),
          width: isHighlighted ? 2.2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withValues(alpha: isHighlighted ? 0.2 : 0.08),
            blurRadius: isHighlighted ? 14 : 10,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Header Card dengan Gradient Pink Horizontal
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFFE58C9E),
                  _darkPink,
                ],
              ),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(19),
              ),
            ),
            child: Text(
              faskes.nama,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.2,
              ),
            ),
          ),

          // 2. Isi Card (Badge, Alamat, Telepon, Tombol Hubungi & Buka di Maps)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row Badge Sejajar (Rating opsional, Tipe Layanan, Jarak)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (faskes.rating != null)
                      _buildBadge(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Color(0xFFFFD233),
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              faskes.rating.toString().replaceAll('.', ','),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Badge Tipe Layanan
                    _buildBadge(
                      child: Text(
                        faskes.tipeLayanan,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    // Badge Jarak + Icon Lokasi
                    _buildBadge(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            displayJarak,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Info Alamat
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1.0),
                      child: Icon(
                        Icons.home_outlined,
                        size: 18,
                        color: _darkPink,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Alamat',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: _darkPink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            faskes.alamat,
                            style: const TextStyle(
                              fontSize: 13,
                              color: _textGrey,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                if (hasPhone) ...[
                  const SizedBox(height: 12),
                  // Info Telepon
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1.0),
                        child: Icon(
                          Icons.phone_outlined,
                          size: 18,
                          color: _darkPink,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Telepon',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: _darkPink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              faskes.telepon,
                              style: const TextStyle(
                                fontSize: 13,
                                color: _textGrey,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 18),

                // Tombol Aksi: "Buka di Maps" dan "Hubungi"
                Row(
                  children: [
                    // Tombol Buka di Maps
                    Expanded(
                      flex: hasPhone ? 1 : 2,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _darkPink,
                          side: const BorderSide(color: Color(0xFFF3CBD4)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () => _bukaDiMaps(faskes.latitude, faskes.longitude),
                        icon: const Icon(Icons.map_outlined, size: 18),
                        label: const Text(
                          'Buka di Maps',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    if (hasPhone) ...[
                      const SizedBox(width: 10),
                      // Tombol Hubungi
                      Expanded(
                        flex: 1,
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Color(0xFFE58C9E),
                                _darkPink,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: _darkPink.withValues(alpha: 0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(22),
                              onTap: () => _hubungiFaskes(context, faskes.telepon),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.phone_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Hubungi',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _primaryPink,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}
