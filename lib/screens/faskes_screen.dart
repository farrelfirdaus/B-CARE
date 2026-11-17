import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/faskes_model.dart';
import '../services/faskes_service.dart';
import '../widgets/skrining_blob_background.dart';

// ─── Design Tokens ────────────────────────────────────────────────────────────
const Color _primary = Color(0xFFB5405E);
const Color _primarySoft = Color(0xFFF0708F);
const Color _tint = Color(0xFFFFE3EA);
const Color _border = Color(0xFFF0D9DE);
const Color _textTitle = Color(0xFF3A3A3A);
const Color _textBody = Color(0xFF4A4A4A);
const Color _textMuted = Color(0xFF8A8A8A);

// ─── Helper: Poppins TextStyle ────────────────────────────────────────────────
TextStyle _pp(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = _textBody,
  double height = 1.4,
  int? maxLines,
}) =>
    GoogleFonts.poppins(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );

/// Halaman Info Lokasi Fasilitas Kesehatan (Faskes) B-Care
/// Menggunakan OpenStreetMap dan Overpass API untuk menampilkan faskes di sekitar lokasi user.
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

// ─── Error-type enum untuk tampilan pesan berbeda ─────────────────────────────
enum _FaskesError { gpsOff, permissionDenied, permissionForever, noInternet, serverError, none }

class _FaskesScreenState extends State<FaskesScreen>
    with SingleTickerProviderStateMixin {
  late final FaskesService _service;
  final MapController _mapController = MapController();
  final ScrollController _scrollController = ScrollController();

  // Animasi denyut loading
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;

  bool _isLoading = true;
  String? _errorMessage;
  _FaskesError _errorType = _FaskesError.none;
  Position? _userPosition;
  List<FaskesModel> _faskesList = [];
  double _currentRadiusMeter = 5000;
  int? _highlightedIndex;

  // Filter chip
  String _filterType = 'Semua';

  @override
  void initState() {
    super.initState();
    _service = widget.faskesService ?? FaskesService();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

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
    _pulseController.dispose();
    _scrollController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  // ─── Load Data ──────────────────────────────────────────────────────────────

  /// Memuat lokasi user dan faskes terdekat
  Future<void> _loadData({double? newRadiusMeter}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _errorType = _FaskesError.none;
      if (newRadiusMeter != null) {
        _currentRadiusMeter = newRadiusMeter;
        // Reset userPosition agar bisa refresh
        _userPosition = null;
      }
    });

    try {
      // 1. Ambil lokasi user
      Position position;
      if (_userPosition != null) {
        position = _userPosition!;
      } else {
        debugPrint('[FASKES] Mengambil lokasi GPS user...');
        position = await _service.getUserLocation();
        if (mounted) _userPosition = position;
        debugPrint('[FASKES] Lokasi diperoleh: ${position.latitude}, ${position.longitude}');
      }

      // 2. Ambil faskes dari Overpass API
      debugPrint('[FASKES] Memulai pencarian faskes dalam radius ${_currentRadiusMeter}m...');
      final results = await _service.getNearbyFaskes(
        position.latitude,
        position.longitude,
        radiusMeter: _currentRadiusMeter,
      );
      debugPrint('[FASKES] Ditemukan ${results.length} faskes.');

      if (mounted) {
        setState(() {
          _faskesList = results;
          _isLoading = false;
          _filterType = 'Semua';
        });

        // Pindahkan center peta ke lokasi user
        try {
          _mapController.move(
            LatLng(position.latitude, position.longitude),
            14.0,
          );
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('[FASKES] Error: $e');
      if (mounted) {
        final message = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
        setState(() {
          _isLoading = false;
          _errorMessage = message;
          _errorType = _classifyError(message);
        });
      }
    }
  }

  _FaskesError _classifyError(String msg) {
    final m = msg.toLowerCase();
    if (m.contains('gps') || m.contains('layanan lokasi')) return _FaskesError.gpsOff;
    if (m.contains('permanen') || m.contains('permanently')) return _FaskesError.permissionForever;
    if (m.contains('izin') || m.contains('permission') || m.contains('ditolak')) return _FaskesError.permissionDenied;
    if (m.contains('internet') || m.contains('koneksi') || m.contains('socket')) return _FaskesError.noInternet;
    if (m.contains('server') || m.contains('timeout') || m.contains('overpass')) return _FaskesError.serverError;
    return _FaskesError.none;
  }

  // ─── Helper Actions ──────────────────────────────────────────────────────────

  Future<void> _hubungiFaskes(BuildContext context, String phoneNumber) async {
    final cleanedNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    final Uri launchUri = Uri(scheme: 'tel', path: cleanedNumber);
    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Tidak dapat membuka panggilan ke $phoneNumber'),
          backgroundColor: _primary,
        ));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Gagal menghubungi $phoneNumber'),
          backgroundColor: _primary,
        ));
      }
    }
  }

  Future<void> _bukaDiMaps(double lat, double lon) async {
    final Uri mapUri =
        Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lon');
    try {
      if (await canLaunchUrl(mapUri)) {
        await launchUrl(mapUri, mode: LaunchMode.externalApplication);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Tidak dapat membuka aplikasi peta'),
          backgroundColor: _primary,
        ));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Gagal membuka tautan peta'),
          backgroundColor: _primary,
        ));
      }
    }
  }

  void _scrollToFaskes(int index) {
    if (index < 0 || index >= _faskesList.length) return;
    setState(() => _highlightedIndex = index);
    final targetOffset = index * 200.0;
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        targetOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    }
  }

  void _onFaskesMarkerTapped(FaskesModel faskes) {
    final int index = _faskesList.indexOf(faskes);
    final bool hasPhone = faskes.telepon.isNotEmpty && faskes.telepon != '-';
    _mapController.move(LatLng(faskes.latitude, faskes.longitude), 15.0);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: _border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  faskes.nama,
                  style: _pp(17, weight: FontWeight.w700, color: _primary),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildTypeBadge(faskes.tipeLayanan),
                    if (faskes.jarakKm != null) ...[
                      const SizedBox(width: 8),
                      _buildDistanceBadge(faskes.jarakKm!),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  faskes.alamat,
                  style: _pp(13, color: _textMuted, height: 1.4),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _primary,
                          side: const BorderSide(color: _border, width: 1.5),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _scrollToFaskes(index);
                        },
                        icon: const Icon(Icons.list_alt_rounded, size: 18),
                        label: Text('Lihat List',
                            style: _pp(13, weight: FontWeight.w700, color: _primary)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primary,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          elevation: 0,
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _bukaDiMaps(faskes.latitude, faskes.longitude);
                        },
                        icon: const Icon(Icons.map_outlined, size: 18),
                        label: Text('Buka di Maps',
                            style: _pp(13, weight: FontWeight.w700, color: Colors.white)),
                      ),
                    ),
                    if (hasPhone) ...[
                      const SizedBox(width: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: _tint,
                          shape: BoxShape.circle,
                          border: Border.all(color: _border),
                        ),
                        child: IconButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            _hubungiFaskes(context, faskes.telepon);
                          },
                          icon: const Icon(Icons.phone_rounded,
                              size: 20, color: _primary),
                        ),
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

  // ─── Filter logic ─────────────────────────────────────────────────────────
  List<FaskesModel> get _filteredList {
    if (_filterType == 'Semua') return _faskesList;
    return _faskesList
        .where((f) => f.tipeLayanan.contains(_filterType))
        .toList();
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SkriningBlobBackground(
        variant: SkriningBlobVariant.opening,
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tombol Back
                    InkWell(
                      onTap: () => Navigator.maybePop(context),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _primarySoft,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: _primary.withValues(alpha: 0.20),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(Icons.chevron_left_rounded,
                              size: 26, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Info Lokasi Faskes',
                      style: _pp(28,
                          weight: FontWeight.w700,
                          color: _primary,
                          height: 1.15),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Temukan fasilitas kesehatan terdekat\nuntuk konsultasi dan pemeriksaan.',
                      style: _pp(13.5,
                          weight: FontWeight.w500, color: _textMuted),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),

              // ── Body ─────────────────────────────────────────────────────
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return _buildLoadingState();
    if (_errorMessage != null) return _buildErrorState();

    return RefreshIndicator(
      onRefresh: () => _loadData(),
      color: _primary,
      child: Column(
        children: [
          // Peta
          _buildMapSection(),
          // Filter chip (jika ada > 1 tipe layanan)
          if (_hasMultipleTypes()) _buildFilterChips(),
          // List faskes
          Expanded(
            child: _filteredList.isEmpty
                ? _buildEmptyState()
                : _buildListSection(),
          ),
        ],
      ),
    );
  }

  bool _hasMultipleTypes() {
    final types = _faskesList.map((f) => f.tipeLayanan).toSet();
    return types.length > 1;
  }

  // ─── State: Loading ───────────────────────────────────────────────────────

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: _pulseAnim,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: _tint,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _primary.withValues(alpha: 0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(Icons.location_on_rounded,
                    size: 44, color: _primary),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Mencari fasilitas kesehatan terdekat...',
            style: _pp(15,
                weight: FontWeight.w700, color: _textTitle),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Mengakses GPS & OpenStreetMap',
            style: _pp(13, color: _textMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          // Langkah progres visual
          _buildLoadingStep(
            Icons.gps_fixed_rounded,
            'Mengambil lokasimu',
          ),
          const SizedBox(height: 10),
          _buildLoadingStep(
            Icons.local_hospital_rounded,
            'Mencari faskes di sekitar',
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingStep(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _tint,
            shape: BoxShape.circle,
            border: Border.all(color: _border),
          ),
          child: Icon(icon, size: 18, color: _primary),
        ),
        const SizedBox(width: 10),
        Text(label, style: _pp(13, weight: FontWeight.w500, color: _textBody)),
      ],
    );
  }

  // ─── State: Error ─────────────────────────────────────────────────────────

  Widget _buildErrorState() {
    // Konfigurasi per jenis error
    late final IconData icon;
    late final String title;
    late final String desc;
    late final String actionLabel;
    late final VoidCallback action;

    switch (_errorType) {
      case _FaskesError.gpsOff:
        icon = Icons.gps_off_rounded;
        title = 'GPS Tidak Aktif';
        desc =
            'Layanan lokasi (GPS) tidak aktif. Aktifkan GPS pada perangkat Anda agar kami dapat menemukan faskes terdekat.';
        actionLabel = 'Aktifkan GPS';
        action = () => Geolocator.openLocationSettings();
        break;
      case _FaskesError.permissionDenied:
        icon = Icons.location_off_rounded;
        title = 'Izin Lokasi Ditolak';
        desc =
            'Aplikasi membutuhkan izin lokasi untuk menemukan faskes di sekitar Anda. Ketuk tombol di bawah untuk mengizinkan.';
        actionLabel = 'Beri Izin';
        action = () => _loadData();
        break;
      case _FaskesError.permissionForever:
        icon = Icons.location_disabled_rounded;
        title = 'Izin Lokasi Ditolak Permanen';
        desc =
            'Izin lokasi ditolak secara permanen. Buka Pengaturan aplikasi untuk mengaktifkan izin lokasi secara manual.';
        actionLabel = 'Buka Pengaturan';
        action = () => Geolocator.openAppSettings();
        break;
      case _FaskesError.noInternet:
        icon = Icons.wifi_off_rounded;
        title = 'Tidak Ada Koneksi Internet';
        desc =
            'Pastikan perangkat terhubung ke jaringan internet, lalu coba lagi.';
        actionLabel = 'Coba Lagi';
        action = () => _loadData();
        break;
      case _FaskesError.serverError:
        icon = Icons.cloud_off_rounded;
        title = 'Server Tidak Merespons';
        desc =
            'Server data faskes sedang sibuk atau timeout. Silakan coba beberapa saat lagi.';
        actionLabel = 'Coba Lagi';
        action = () => _loadData();
        break;
      default:
        icon = Icons.error_outline_rounded;
        title = 'Gagal Memuat Lokasi & Faskes';
        desc = _errorMessage ??
            'Tidak dapat mengakses lokasi. Pastikan GPS aktif dan izin lokasi diberikan.';
        actionLabel = 'Coba Lagi';
        action = () => _loadData();
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: _tint,
                shape: BoxShape.circle,
                border: Border.all(color: _border, width: 1.5),
              ),
              child: Icon(icon, size: 48, color: _primary),
            ),
            const SizedBox(height: 20),
            Text(title,
                textAlign: TextAlign.center,
                style:
                    _pp(18, weight: FontWeight.w700, color: _textTitle)),
            const SizedBox(height: 10),
            Text(desc,
                textAlign: TextAlign.center,
                style: _pp(13.5, color: _textMuted, height: 1.5)),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                ),
                onPressed: action,
                child: Text(
                  actionLabel,
                  style: _pp(15, weight: FontWeight.w700, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Peta ─────────────────────────────────────────────────────────────────

  Widget _buildMapSection() {
    final double mapHeight = MediaQuery.of(context).size.height * 0.36;
    final LatLng userLatLng = _userPosition != null
        ? LatLng(_userPosition!.latitude, _userPosition!.longitude)
        : const LatLng(-8.1724, 113.7007);

    return Container(
      height: mapHeight,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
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
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.b_care',
                ),
                MarkerLayer(
                  markers: [
                    // Marker Lokasi User (biru)
                    Marker(
                      point: userLatLng,
                      width: 46,
                      height: 46,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.22),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.all(7),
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
                            child: const Icon(Icons.my_location,
                                color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                    ),

                    // Marker Faskes (pink + ikon plus)
                    ..._faskesList.map((faskes) {
                      return Marker(
                        point: LatLng(faskes.latitude, faskes.longitude),
                        width: 40,
                        height: 40,
                        child: GestureDetector(
                          onTap: () => _onFaskesMarkerTapped(faskes),
                          child: Container(
                            decoration: BoxDecoration(
                              color: _primary,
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
                            child: const Icon(Icons.add_rounded,
                                color: Colors.white, size: 20),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
                // Atribusi OSM (legal requirement)
                const RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution('OpenStreetMap contributors'),
                  ],
                ),
              ],
            ),

            // Badge Radius
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _border),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2)),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.radar_rounded, size: 15, color: _primary),
                    const SizedBox(width: 4),
                    Text(
                      'Radius: ${(_currentRadiusMeter / 1000).toStringAsFixed(0)} KM',
                      style: _pp(11.5,
                          weight: FontWeight.w700, color: _primary),
                    ),
                  ],
                ),
              ),
            ),

            // Tombol lokasiku (kanan bawah)
            Positioned(
              bottom: 36,
              right: 10,
              child: GestureDetector(
                onTap: () {
                  if (_userPosition != null) {
                    _mapController.move(
                      LatLng(
                          _userPosition!.latitude, _userPosition!.longitude),
                      14.0,
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: _border),
                    boxShadow: [
                      BoxShadow(
                          color: _primary.withValues(alpha: 0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 2)),
                    ],
                  ),
                  child: const Icon(Icons.my_location_rounded,
                      size: 20, color: _primary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Filter Chips ─────────────────────────────────────────────────────────

  Widget _buildFilterChips() {
    final types = ['Semua', ..._faskesList.map((f) => f.tipeLayanan).toSet()];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: types.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, i) {
            final isActive = _filterType == types[i];
            return GestureDetector(
              onTap: () => setState(() => _filterType = types[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isActive ? _primary : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive ? _primary : _border,
                    width: 1.5,
                  ),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                              color: _primary.withValues(alpha: 0.20),
                              blurRadius: 8,
                              offset: const Offset(0, 2))
                        ]
                      : null,
                ),
                child: Text(
                  types[i],
                  style: _pp(12.5,
                      weight: FontWeight.w600,
                      color: isActive ? Colors.white : _textBody),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ─── List Faskes ──────────────────────────────────────────────────────────

  Widget _buildListSection() {
    final list = _filteredList;
    return ListView.builder(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      itemCount: list.length + 1, // +1 untuk catatan di bawah
      itemBuilder: (context, index) {
        if (index == list.length) {
          return Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '* Data faskes bersumber dari OpenStreetMap dan mungkin tidak selalu lengkap.',
              style: _pp(11.5, color: _textMuted),
              textAlign: TextAlign.center,
            ),
          );
        }
        final faskes = list[index];
        final isHighlighted = _highlightedIndex == index;
        return _buildFaskesCard(faskes, isHighlighted, index);
      },
    );
  }

  // ─── State: Empty ─────────────────────────────────────────────────────────

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: _tint,
                shape: BoxShape.circle,
                border: Border.all(color: _border),
              ),
              child: const Icon(Icons.search_off_rounded,
                  size: 44, color: _primary),
            ),
            const SizedBox(height: 18),
            Text(
              'Tidak ditemukan fasilitas kesehatan\ndalam radius ${(_currentRadiusMeter / 1000).toStringAsFixed(0)} KM',
              textAlign: TextAlign.center,
              style: _pp(16, weight: FontWeight.w700, color: _textTitle),
            ),
            const SizedBox(height: 8),
            Text(
              'Coba perbesar jangkauan radius pencarian untuk melihat fasilitas di area sekitar.',
              textAlign: TextAlign.center,
              style: _pp(13, color: _textMuted, height: 1.5),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                ),
                onPressed: () {
                  final double nextRadius =
                      _currentRadiusMeter >= 10000 ? 15000 : 10000;
                  _loadData(newRadiusMeter: nextRadius);
                },
                icon: const Icon(Icons.zoom_out_map_rounded, size: 18),
                label: Text(
                  'Perbesar ke ${_currentRadiusMeter >= 10000 ? 15 : 10} KM',
                  style:
                      _pp(14, weight: FontWeight.w700, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Card Faskes ──────────────────────────────────────────────────────────

  Widget _buildFaskesCard(FaskesModel faskes, bool isHighlighted, int index) {
    final bool hasPhone =
        faskes.telepon.isNotEmpty && faskes.telepon != '-';
    final String displayJarak = faskes.jarak ??
        (faskes.jarakKm != null
            ? '${faskes.jarakKm!.toStringAsFixed(2).replaceAll('.', ',')} KM'
            : '- KM');

    return GestureDetector(
      onTap: () {
        setState(() => _highlightedIndex = index);
        _mapController.move(
            LatLng(faskes.latitude, faskes.longitude), 15.0);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isHighlighted ? _primary : _border,
            width: isHighlighted ? 2 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: _primary.withValues(
                  alpha: isHighlighted ? 0.18 : 0.08),
              blurRadius: isHighlighted ? 16 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Baris atas: ikon + nama + badge tipe ──────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ikon jenis faskes
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _tint,
                      shape: BoxShape.circle,
                      border: Border.all(color: _border),
                    ),
                    child: Icon(
                      _iconForType(faskes.tipeLayanan),
                      size: 22,
                      color: _primary,
                    ),
                  ),
                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          faskes.nama,
                          style: _pp(14.5,
                              weight: FontWeight.w700,
                              color: _textTitle),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            _buildTypeBadge(faskes.tipeLayanan),
                            const SizedBox(width: 6),
                            _buildDistanceBadge(faskes.jarakKm ?? 0,
                                label: displayJarak),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              const Divider(color: Color(0xFFF5E5E9), height: 1),
              const SizedBox(height: 12),

              // ── Alamat ───────────────────────────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.place_outlined,
                      size: 16, color: _primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      faskes.alamat,
                      style: _pp(12.5, color: _textMuted),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),

              // ── Telepon (opsional) ────────────────────────────────────
              if (hasPhone) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.phone_outlined,
                        size: 16, color: _primary),
                    const SizedBox(width: 6),
                    Text(faskes.telepon,
                        style: _pp(12.5, color: _textMuted)),
                  ],
                ),
              ],

              const SizedBox(height: 14),

              // ── Tombol Aksi ───────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _primary,
                        side: const BorderSide(color: _border, width: 1.5),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onPressed: () =>
                          _bukaDiMaps(faskes.latitude, faskes.longitude),
                      icon: const Icon(Icons.map_outlined, size: 16),
                      label: Text('Rute',
                          style: _pp(12.5,
                              weight: FontWeight.w700, color: _primary)),
                    ),
                  ),
                  if (hasPhone) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primary,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          padding:
                              const EdgeInsets.symmetric(vertical: 10),
                          elevation: 0,
                        ),
                        onPressed: () =>
                            _hubungiFaskes(context, faskes.telepon),
                        icon: const Icon(Icons.phone_rounded, size: 16),
                        label: Text('Telepon',
                            style: _pp(12.5,
                                weight: FontWeight.w700,
                                color: Colors.white)),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Helper Badge & Icon ──────────────────────────────────────────────────

  Widget _buildTypeBadge(String tipe) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _tint,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: Text(
        tipe,
        style: _pp(11, weight: FontWeight.w600, color: _primary),
      ),
    );
  }

  Widget _buildDistanceBadge(double jarakKm, {String? label}) {
    final String text =
        label ?? '${jarakKm.toStringAsFixed(2).replaceAll('.', ',')} KM';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.location_on_rounded, size: 13, color: _primary),
        const SizedBox(width: 2),
        Text(text,
            style:
                _pp(11.5, weight: FontWeight.w700, color: _primary)),
      ],
    );
  }

  IconData _iconForType(String tipe) {
    final t = tipe.toLowerCase();
    if (t.contains('rumah sakit') || t.contains('hospital')) {
      return Icons.local_hospital_rounded;
    } else if (t.contains('klinik') || t.contains('clinic')) {
      return Icons.medical_services_rounded;
    } else if (t.contains('puskesmas')) {
      return Icons.health_and_safety_rounded;
    }
    return Icons.local_hospital_outlined;
  }
}
