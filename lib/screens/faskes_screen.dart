import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/faskes_model.dart';
import '../services/faskes_service.dart';
import '../widgets/edukasi_app_bar.dart';

/// Halaman Info Lokasi Fasilitas Kesehatan (Faskes) B-Care
class FaskesScreen extends StatefulWidget {
  const FaskesScreen({super.key});

  @override
  State<FaskesScreen> createState() => _FaskesScreenState();
}

class _FaskesScreenState extends State<FaskesScreen> {
  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _darkPink = Color(0xFFC73E58);
  static const Color _textGrey = Color(0xFF757575);

  final FaskesService _faskesService = FaskesService();
  final MapController _mapController = MapController();
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _cardKeys = {};

  bool _isLoading = true;
  String? _errorMessage;
  Position? _userPosition;
  List<FaskesModel> _faskesList = [];
  double _currentRadiusMeter = 5000;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadData({double? radiusMeter}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      if (radiusMeter != null) {
        _currentRadiusMeter = radiusMeter;
      }
    });

    try {
      // 1. Ambil lokasi user jika belum ada
      final Position position =
          _userPosition ?? await _faskesService.getUserLocation();
      _userPosition = position;

      // 2. Ambil data faskes dari Overpass API
      final List<FaskesModel> list = await _faskesService.getNearbyFaskes(
        position.latitude,
        position.longitude,
        radiusMeter: _currentRadiusMeter,
      );

      if (!mounted) return;

      setState(() {
        _faskesList = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _hubungiFaskes(BuildContext context, String phoneNumber) async {
    if (phoneNumber == '-' || phoneNumber.trim().isEmpty) return;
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

  Future<void> _bukaDiMaps(BuildContext context, double lat, double lon) async {
    final Uri uri =
        Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lon');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tidak dapat membuka Google Maps'),
              backgroundColor: _primaryPink,
            ),
          );
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal membuka peta eksternal'),
            backgroundColor: _primaryPink,
          ),
        );
      }
    }
  }

  void _scrollToFaskes(FaskesModel faskes) {
    final String keyId = '${faskes.nama}_${faskes.latitude}_${faskes.longitude}';
    final key = _cardKeys[keyId];
    if (key != null && key.currentContext != null) {
      Scrollable.ensureVisible(
        key.currentContext!,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
        alignment: 0.05,
      );
    }
  }

  void _showFaskesPopup(FaskesModel faskes) {
    _mapController.move(
      LatLng(faskes.latitude, faskes.longitude),
      15.0,
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBECEF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.local_hospital_rounded,
                      color: _darkPink,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          faskes.nama,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C2C2C),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: _primaryPink,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                faskes.tipeLayanan,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '• ${faskes.formattedJarak}',
                              style: const TextStyle(
                                color: _textGrey,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: _textGrey,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      faskes.alamat,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: _textGrey,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _darkPink,
                        side: const BorderSide(color: _primaryPink),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        _scrollToFaskes(faskes);
                      },
                      icon: const Icon(Icons.list_alt_rounded, size: 18),
                      label: const Text(
                        'Lihat di Daftar',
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
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        _bukaDiMaps(context, faskes.latitude, faskes.longitude);
                      },
                      icon: const Icon(Icons.directions_rounded, size: 18),
                      label: const Text(
                        'Buka Maps',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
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
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(_primaryPink),
            ),
            const SizedBox(height: 18),
            Text(
              'Mencari fasilitas kesehatan terdekat...',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textGrey.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBECEF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_off_rounded,
                  color: _darkPink,
                  size: 56,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Tidak Dapat Mengakses Data',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C2C2C),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                _errorMessage!,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: _textGrey,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryPink,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: () => _loadData(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text(
                  'Coba Lagi',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final double screenHeight = MediaQuery.of(context).size.height;
    final LatLng userLatLng = LatLng(
      _userPosition?.latitude ?? -8.1724,
      _userPosition?.longitude ?? 113.7007,
    );

    return Column(
      children: [
        // a. PETA (bagian atas, tinggi sekitar 40% layar)
        SizedBox(
          height: screenHeight * 0.40,
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: userLatLng,
                  initialZoom: 14.0,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'b_care',
                  ),
                  MarkerLayer(
                    markers: [
                      // Marker Lokasi Pengguna (Biru)
                      Marker(
                        point: userLatLng,
                        width: 44,
                        height: 44,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.blue.shade600,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withValues(alpha: 0.4),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.my_location,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                      // Marker Faskes (Merah/Pink)
                      for (final faskes in _faskesList)
                        Marker(
                          point: LatLng(faskes.latitude, faskes.longitude),
                          width: 40,
                          height: 40,
                          child: GestureDetector(
                            onTap: () => _showFaskesPopup(faskes),
                            child: Container(
                              decoration: BoxDecoration(
                                color: _darkPink,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 2.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: _darkPink.withValues(alpha: 0.4),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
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
                        ),
                    ],
                  ),
                ],
              ),

              // Tombol Reset Lokasi ke Posisi User
              Positioned(
                bottom: 12,
                right: 12,
                child: FloatingActionButton.small(
                  heroTag: 'my_location_btn',
                  backgroundColor: Colors.white,
                  foregroundColor: _primaryPink,
                  elevation: 4,
                  onPressed: () {
                    _mapController.move(userLatLng, 14.5);
                  },
                  child: const Icon(Icons.my_location_rounded),
                ),
              ),

              // Info Radius Badge
              Positioned(
                top: 12,
                left: 14,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.radar_rounded,
                        size: 15,
                        color: _darkPink,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Radius ${(_currentRadiusMeter / 1000).toStringAsFixed(0)} KM (${_faskesList.length} Ditemukan)',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // b. LIST FASKES (bagian bawah peta, sisa layar, scrollable)
        Expanded(
          child: _faskesList.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  itemCount: _faskesList.length,
                  itemBuilder: (context, index) {
                    final faskes = _faskesList[index];
                    final String keyId =
                        '${faskes.nama}_${faskes.latitude}_${faskes.longitude}';
                    _cardKeys[keyId] ??= GlobalKey();

                    return Container(
                      key: _cardKeys[keyId],
                      child: _buildFaskesCard(context, faskes),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    final int currentKm = (_currentRadiusMeter / 1000).toInt();
    final int nextKm = currentKm < 10 ? 10 : currentKm + 5;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFFBECEF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                color: _darkPink,
                size: 48,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Tidak ditemukan fasilitas kesehatan dalam radius $currentKm KM',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C2C2C),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Cobalah memperluas jarak pencarian untuk menemukan faskes terdekat lainnya.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: _textGrey,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              height: 40,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFE58C9E), _darkPink],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: _darkPink.withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _loadData(radiusMeter: nextKm * 1000.0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.zoom_out_map_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Perbesar Radius ke $nextKm KM',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaskesCard(BuildContext context, FaskesModel faskes) {
    final bool hasPhone = faskes.telepon != '-' && faskes.telepon.trim().isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFF3CBD4),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withValues(alpha: 0.08),
            blurRadius: 10,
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
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.2,
              ),
            ),
          ),

          // 2. Isi Card (Badge, Alamat, Telepon, Tombol Hubungi & Buka Maps)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row Badge (Tipe Layanan, Jarak, Optional Rating)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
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

                    // Badge Rating (jika tersedia)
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
                              faskes.rating!.toString().replaceAll('.', ','),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Badge Jarak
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
                            faskes.formattedJarak,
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

                // Info Telepon (hanya tampil jika tersedia)
                if (hasPhone) ...[
                  const SizedBox(height: 12),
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

                // Tombol Aksi: "Hubungi" dan "Buka di Maps"
                Row(
                  children: [
                    // Tombol Hubungi
                    if (hasPhone) ...[
                      Expanded(
                        child: Container(
                          height: 42,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Color(0xFFE58C9E),
                                _darkPink,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(21),
                            boxShadow: [
                              BoxShadow(
                                color: _darkPink.withValues(alpha: 0.25),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(21),
                              onTap: () =>
                                  _hubungiFaskes(context, faskes.telepon),
                              child: const Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.phone,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Hubungi',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],

                    // Tombol Buka di Maps
                    Expanded(
                      child: Container(
                        height: 42,
                        decoration: BoxDecoration(
                          color: hasPhone ? Colors.white : null,
                          gradient: hasPhone
                              ? null
                              : const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0xFFE58C9E),
                                    _darkPink,
                                  ],
                                ),
                          border: hasPhone
                              ? Border.all(color: _primaryPink, width: 1.5)
                              : null,
                          borderRadius: BorderRadius.circular(21),
                          boxShadow: [
                            BoxShadow(
                              color: hasPhone
                                  ? _primaryPink.withValues(alpha: 0.1)
                                  : _darkPink.withValues(alpha: 0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(21),
                            onTap: () => _bukaDiMaps(
                              context,
                              faskes.latitude,
                              faskes.longitude,
                            ),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.map_rounded,
                                    color: hasPhone ? _darkPink : Colors.white,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Buka di Maps',
                                    style: TextStyle(
                                      color:
                                          hasPhone ? _darkPink : Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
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
