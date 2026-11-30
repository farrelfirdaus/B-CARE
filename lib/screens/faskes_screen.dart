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
}) =>
    GoogleFonts.poppins(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );

/// Halaman Info Lokasi Fasilitas Kesehatan (Faskes) B-Care
/// Peta dan posisi pengguna tampil lebih dahulu. Menampilkan cache (<1km, <7 hari) seketika,
/// lalu memperbarui otomatis dari Overpass / Nominatim / Geoapify di latar belakang.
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

enum _LocationErrorType {
  none,
  gpsOff,
  permissionDenied,
  permissionForever,
  timeout,
  general,
}

class _FaskesScreenState extends State<FaskesScreen>
    with SingleTickerProviderStateMixin {
  late final FaskesService _service;
  final MapController _mapController = MapController();
  final ScrollController _scrollController = ScrollController();

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;

  // State Lokasi GPS
  bool _isLocating = true;
  String? _locationErrorMessage;
  _LocationErrorType _locationErrorType = _LocationErrorType.none;
  Position? _userPosition;

  // State Status Faskes & Chip
  bool _isSearchingFaskes = false;
  bool _isUpdatingChipVisible = false;
  bool _isCacheChipVisible = false;
  String? _faskesErrorMessage;
  List<FaskesModel> _faskesList = [];
  final double _currentRadiusMeter = 5000;
  int? _highlightedIndex;

  // Penanda request untuk membatalkan/mengabaikan hasil request lama
  int _activeRequestId = 0;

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
      _isLocating = false;
      _isSearchingFaskes = false;
    } else {
      _initLocationAndFaskes();
    }
  }

  @override
  void dispose() {
    _activeRequestId++;
    _pulseController.dispose();
    _scrollController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  // ─── Tahap 1: Ambil Lokasi GPS & Tampilkan Cache (Jika Ada) ────────────────

  Future<void> _initLocationAndFaskes() async {
    if (!mounted) return;
    setState(() {
      _isLocating = true;
      _locationErrorMessage = null;
      _locationErrorType = _LocationErrorType.none;
      _faskesErrorMessage = null;
      _isUpdatingChipVisible = false;
      _isCacheChipVisible = false;
    });

    try {
      debugPrint('[FaskesService] Mengambil lokasi GPS user...');
      final position = await _service.getUserLocation();
      if (!mounted) return;

      // 1. Cek cache SharedPreferences (< 1 km & < 7 hari)
      final cachedResult = await _service.getCachedFaskes(
        position.latitude,
        position.longitude,
      );

      if (!mounted) return;

      setState(() {
        _userPosition = position;
        _isLocating = false;
        if (cachedResult != null && cachedResult.data.isNotEmpty) {
          _faskesList = cachedResult.data;
          _isUpdatingChipVisible = true; // Menampilkan chip "Memperbarui..."
          _isCacheChipVisible = false;
        } else {
          _isSearchingFaskes = true;
        }
      });

      // Pindahkan peta ke posisi user
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        try {
          _mapController.move(
            LatLng(position.latitude, position.longitude),
            14.0,
          );
        } catch (_) {}
      });

      // 2. Di latar belakang, lakukan pencarian online otomatis
      _searchFaskesForPosition(position);
    } on LocationDisabledException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLocating = false;
        _locationErrorMessage = e.message;
        _locationErrorType = _LocationErrorType.gpsOff;
      });
    } on LocationPermissionDeniedException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLocating = false;
        _locationErrorMessage = e.message;
        _locationErrorType = _LocationErrorType.permissionDenied;
      });
    } on LocationPermissionPermanentlyDeniedException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLocating = false;
        _locationErrorMessage = e.message;
        _locationErrorType = _LocationErrorType.permissionForever;
      });
    } on LocationTimeoutException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLocating = false;
        _locationErrorMessage = e.message;
        _locationErrorType = _LocationErrorType.timeout;
      });
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
      setState(() {
        _isLocating = false;
        _locationErrorMessage = msg;
        _locationErrorType = _LocationErrorType.general;
      });
    }
  }

  // ─── Tahap 2: Pencarian Online Multi-Sumber di Latar Belakang ───────────────

  Future<void> _searchFaskesForPosition(Position position) async {
    final int currentRequestId = ++_activeRequestId;

    if (!mounted) return;
    setState(() {
      _isSearchingFaskes = true;
      _faskesErrorMessage = null;
      if (_faskesList.isNotEmpty) {
        _isUpdatingChipVisible = true;
        _isCacheChipVisible = false;
      }
    });

    try {
      debugPrint('[FaskesService] Memulai pencarian faskes online...');
      final result = await _service.getNearbyFaskes(
        position.latitude,
        position.longitude,
      );

      if (!mounted || currentRequestId != _activeRequestId) return;

      setState(() {
        _isSearchingFaskes = false;
        _isUpdatingChipVisible = false;

        if (result.isSuccess) {
          _faskesList = result.data;
          _isCacheChipVisible = false;
          _filterType = 'Semua';
          debugPrint('[FaskesService] Tampilan diperbarui dari sumber: ${result.source.name.toUpperCase()} (${result.data.length} faskes)');
        } else if (result.isOffline) {
          // Semua sumber online gagal, tetapi cache ada
          _faskesList = result.data;
          _isCacheChipVisible = true; // Chip "Data tersimpan, mungkin belum terbaru"
          debugPrint('[FaskesService] Memakai data cache (${result.data.length} faskes)');
        } else if (result.isFailure) {
          // Cache kosong dan semua sumber gagal
          if (_faskesList.isEmpty) {
            _faskesErrorMessage = 'Gagal memuat data faskes. Periksa koneksi internet.';
          } else {
            _isCacheChipVisible = true;
          }
          debugPrint('[FaskesService] Pencarian online gagal: ${result.errorMessage}');
        } else {
          // Hasil kosong
          _faskesList = [];
        }
      });
    } catch (e) {
      if (!mounted || currentRequestId != _activeRequestId) return;
      setState(() {
        _isSearchingFaskes = false;
        _isUpdatingChipVisible = false;
        if (_faskesList.isEmpty) {
          _faskesErrorMessage = 'Gagal memuat data faskes. Periksa koneksi internet.';
        } else {
          _isCacheChipVisible = true;
        }
      });
      debugPrint('[FaskesService] Error pencarian: $e');
    }
  }

  // ─── Actions: Buka di Google Maps & Telepon ─────────────────────────────────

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

  Future<void> _bukaDiMaps(double? lat, double? lon, {String? namaFaskes}) async {
    final bool hasValidCoords = lat != null &&
        lon != null &&
        !lat.isNaN &&
        !lon.isNaN &&
        (lat != 0.0 || lon != 0.0);

    String query;
    if (hasValidCoords) {
      query = '$lat,$lon';
    } else if (namaFaskes != null && namaFaskes.trim().isNotEmpty) {
      query = namaFaskes.trim();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Lokasi fasilitas kesehatan tidak valid'),
          backgroundColor: _primary,
        ));
      }
      return;
    }

    final Uri mapUri = Uri.https(
      'www.google.com',
      '/maps/search/',
      {
        'api': '1',
        'query': query,
      },
    );

    try {
      bool launched = false;
      try {
        launched = await launchUrl(mapUri, mode: LaunchMode.externalApplication);
      } catch (e) {
        debugPrint('[FaskesScreen] launchUrl externalApplication gagal: $e');
      }

      if (!launched) {
        try {
          launched = await launchUrl(mapUri, mode: LaunchMode.platformDefault);
        } catch (e) {
          debugPrint('[FaskesScreen] launchUrl platformDefault gagal: $e');
        }
      }

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Tidak dapat membuka aplikasi Google Maps'),
          backgroundColor: _primary,
        ));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Gagal membuka Google Maps'),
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
                          _bukaDiMaps(faskes.latitude, faskes.longitude,
                              namaFaskes: faskes.nama);
                        },
                        icon: const Icon(Icons.map_outlined, size: 18),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Buka di Google Maps',
                            style: _pp(13, weight: FontWeight.w700, color: Colors.white),
                          ),
                        ),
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

  // ─── Filter Logic ─────────────────────────────────────────────────────────

  List<FaskesModel> get _filteredList {
    if (_filterType == 'Semua') return _faskesList;
    return _faskesList
        .where((f) => f.tipeLayanan.contains(_filterType))
        .toList();
  }

  bool _hasMultipleTypes() {
    final types = _faskesList.map((f) => f.tipeLayanan).toSet();
    return types.length > 1;
  }

  // ─── Build Method ─────────────────────────────────────────────────────────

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
                    const SizedBox(height: 14),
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
    if (_isLocating) {
      return _buildLocationLoadingState();
    }

    if (_userPosition == null && _locationErrorMessage != null) {
      return _buildLocationErrorState();
    }

    return RefreshIndicator(
      onRefresh: () async {
        if (_userPosition != null) {
          await _searchFaskesForPosition(_userPosition!);
        } else {
          await _initLocationAndFaskes();
        }
      },
      color: _primary,
      child: Column(
        children: [
          // Peta (selalu tampil dan interaktif)
          _buildMapSection(),

          // Chip "Memperbarui..." (saat sinkronisasi online berjalan dengan data cache sudah tampil)
          if (_isUpdatingChipVisible) _buildUpdatingChip(),

          // Chip "Data tersimpan, mungkin belum terbaru" (saat semua sumber online gagal)
          if (_isCacheChipVisible) _buildCacheWarningChip(),

          // Filter chips (jika ada > 1 jenis faskes)
          if (_hasMultipleTypes()) _buildFilterChips(),

          // Konten bawah peta: Jarak > 100km / Error / Kosong / Hasil list
          Expanded(child: _buildBottomContentSection()),
        ],
      ),
    );
  }

  // ─── Chips Status ─────────────────────────────────────────────────────────

  Widget _buildUpdatingChip() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF90CAF9)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFF1976D2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Memperbarui...',
            style: _pp(11.5, weight: FontWeight.w600, color: const Color(0xFF1976D2)),
          ),
        ],
      ),
    );
  }

  Widget _buildCacheWarningChip() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFCC80)),
      ),
      child: Row(
        children: [
          const Icon(Icons.history_rounded, size: 16, color: Color(0xFFE65100)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Data tersimpan, mungkin belum terbaru',
              style: _pp(11.5, weight: FontWeight.w600, color: const Color(0xFFE65100)),
            ),
          ),
          InkWell(
            onTap: () {
              if (_userPosition != null) {
                _searchFaskesForPosition(_userPosition!);
              }
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.refresh_rounded, size: 14, color: Color(0xFFE65100)),
                  const SizedBox(width: 3),
                  Text(
                    'Muat ulang',
                    style: _pp(11.5, weight: FontWeight.w700, color: const Color(0xFFE65100)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Konten Bawah Peta ────────────────────────────────────────────────────

  Widget _buildBottomContentSection() {
    // 1. Jika faskes terdekat > 100 KM
    if (_faskesList.isNotEmpty && (_faskesList.first.jarakKm ?? 0) > 100.0) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _tint,
                  shape: BoxShape.circle,
                  border: Border.all(color: _border),
                ),
                child: const Icon(Icons.location_off_rounded,
                    size: 32, color: _primary),
              ),
              const SizedBox(height: 10),
              Text(
                'Belum ada data faskes untuk area Anda',
                style: _pp(15, weight: FontWeight.w700, color: _textTitle),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Fasilitas kesehatan terdekat berada lebih dari 100 KM dari lokasi Anda saat ini.',
                style: _pp(12.5, color: _textMuted, height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  elevation: 0,
                ),
                onPressed: () {
                  if (_userPosition != null) {
                    _searchFaskesForPosition(_userPosition!);
                  } else {
                    _initLocationAndFaskes();
                  }
                },
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text('Muat ulang',
                    style:
                        _pp(13, weight: FontWeight.w700, color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    // 2. Sedang mencari faskes dan belum ada list faskes
    if (_isSearchingFaskes && _faskesList.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: _primary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Mencari fasilitas kesehatan terdekat...',
                style: _pp(14, weight: FontWeight.w600, color: _textTitle),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                'Peta di atas sudah dapat digunakan.',
                style: _pp(12, color: _textMuted),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // 3. Pesan "Periksa koneksi internet" HANYA jika cache kosong dan semua sumber gagal
    if (_faskesErrorMessage != null && _faskesList.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _tint,
                  shape: BoxShape.circle,
                  border: Border.all(color: _border),
                ),
                child: const Icon(Icons.wifi_off_rounded,
                    size: 32, color: _primary),
              ),
              const SizedBox(height: 10),
              Text(
                'Gagal Memuat Data Faskes',
                style: _pp(15, weight: FontWeight.w700, color: _textTitle),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Periksa koneksi internet Anda untuk memuat data faskes.',
                style: _pp(12.5, color: _textMuted, height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  elevation: 0,
                ),
                onPressed: () {
                  if (_userPosition != null) {
                    _searchFaskesForPosition(_userPosition!);
                  } else {
                    _initLocationAndFaskes();
                  }
                },
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text('Coba Lagi',
                    style:
                        _pp(13, weight: FontWeight.w700, color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    // 4. Hasil kosong
    if (_faskesList.isEmpty && !_isSearchingFaskes) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _tint,
                  shape: BoxShape.circle,
                  border: Border.all(color: _border),
                ),
                child: const Icon(Icons.search_off_rounded,
                    size: 32, color: _primary),
              ),
              const SizedBox(height: 10),
              Text(
                'Tidak ada faskes ditemukan di sekitar Anda',
                style: _pp(15, weight: FontWeight.w700, color: _textTitle),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Tidak ada fasilitas kesehatan ditemukan dalam radius hingga ${(_currentRadiusMeter / 1000).toStringAsFixed(0)} KM.',
                style: _pp(12.5, color: _textMuted, height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  elevation: 0,
                ),
                onPressed: () {
                  if (_userPosition != null) {
                    _searchFaskesForPosition(_userPosition!);
                  } else {
                    _initLocationAndFaskes();
                  }
                },
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text('Muat ulang',
                    style:
                        _pp(13, weight: FontWeight.w700, color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    // 5. Tampilkan daftar faskes
    return _buildListSection();
  }

  // ─── Peta (FlutterMap) ────────────────────────────────────────────────────

  Widget _buildMapSection() {
    final double mapHeight = MediaQuery.of(context).size.height * 0.35;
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
                  userAgentPackageName: 'com.bcare.app',
                ),
                MarkerLayer(
                  markers: [
                    // Marker Lokasi User
                    if (_userPosition != null)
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

                    // Marker Faskes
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

            // Chip "Mencari faskes..." saat belum ada data sama sekali
            if (_isSearchingFaskes && _faskesList.isEmpty)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.96),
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
                      const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _primary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Mencari faskes...',
                        style: _pp(11,
                            weight: FontWeight.w600, color: _primary),
                      ),
                    ],
                  ),
                ),
              ),

            // Tombol "Lokasiku"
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
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: types.length,
          separatorBuilder: (context, index) => const SizedBox(width: 8),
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
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      itemCount: list.length + 1,
      itemBuilder: (context, index) {
        if (index == list.length) {
          return Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 12),
            child: Text(
              '* Data fasilitas kesehatan bersumber dari OpenStreetMap.',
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
        margin: const EdgeInsets.only(bottom: 12),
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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

              const SizedBox(height: 10),
              const Divider(color: Color(0xFFF5E5E9), height: 1),
              const SizedBox(height: 10),

              // Alamat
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

              // Telepon (opsional)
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

              const SizedBox(height: 12),

              // Tombol Aksi: Buka di Google Maps & Telepon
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
                      onPressed: () => _bukaDiMaps(
                          faskes.latitude, faskes.longitude,
                          namaFaskes: faskes.nama),
                      icon: const Icon(Icons.map_outlined, size: 16),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Buka di Google Maps',
                          style: _pp(12,
                              weight: FontWeight.w700, color: _primary),
                        ),
                      ),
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

  // ─── Loading Awal Lokasi GPS ───────────────────────────────────────────────

  Widget _buildLocationLoadingState() {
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
            style: _pp(15, weight: FontWeight.w700, color: _textTitle),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Mengakses GPS & OpenStreetMap',
            style: _pp(13, color: _textMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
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

  // ─── State: Error Lokasi GPS ───────────────────────────────────────────────

  Widget _buildLocationErrorState() {
    late final IconData icon;
    late final String title;
    late final String desc;
    VoidCallback? settingsAction;
    String? settingsLabel;

    switch (_locationErrorType) {
      case _LocationErrorType.gpsOff:
        icon = Icons.gps_off_rounded;
        title = 'GPS Tidak Aktif';
        desc =
            'Layanan lokasi (GPS) tidak aktif. Pastikan GPS aktif pada perangkat Anda agar kami dapat menampilkan faskes terdekat.';
        settingsLabel = 'Buka Pengaturan Lokasi';
        settingsAction = () => Geolocator.openLocationSettings();
        break;
      case _LocationErrorType.permissionDenied:
        icon = Icons.location_off_rounded;
        title = 'Izin Lokasi Ditolak';
        desc =
            'Aplikasi membutuhkan izin lokasi untuk menampilkan fasilitas kesehatan di sekitar Anda.';
        break;
      case _LocationErrorType.permissionForever:
        icon = Icons.location_disabled_rounded;
        title = 'Izin Lokasi Ditolak Permanen';
        desc =
            'Izin lokasi ditolak secara permanen. Buka pengaturan aplikasi untuk mengizinkan akses lokasi secara manual.';
        settingsLabel = 'Buka Pengaturan Aplikasi';
        settingsAction = () => Geolocator.openAppSettings();
        break;
      case _LocationErrorType.timeout:
        icon = Icons.timer_off_rounded;
        title = 'Waktu Perolehan Lokasi Habis';
        desc =
            'Gagal mendapatkan posisi lokasi saat ini. Pastikan sinyal GPS memadai lalu coba lagi.';
        break;
      default:
        icon = Icons.error_outline_rounded;
        title = 'Gagal Mengakses Lokasi';
        desc = _locationErrorMessage ??
            'Tidak dapat mengakses lokasi. Pastikan GPS aktif dan izin lokasi diberikan.';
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
            const SizedBox(height: 18),
            Text(title,
                textAlign: TextAlign.center,
                style: _pp(18, weight: FontWeight.w700, color: _textTitle)),
            const SizedBox(height: 8),
            Text(desc,
                textAlign: TextAlign.center,
                style: _pp(13, color: _textMuted, height: 1.45)),
            const SizedBox(height: 24),
            if (settingsAction != null && settingsLabel != null) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    elevation: 0,
                  ),
                  onPressed: settingsAction,
                  child: Text(
                    settingsLabel,
                    style:
                        _pp(14, weight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _primary,
                    side: const BorderSide(color: _primary, width: 1.5),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  onPressed: _initLocationAndFaskes,
                  child: Text(
                    'Coba Lagi',
                    style: _pp(14, weight: FontWeight.w700, color: _primary),
                  ),
                ),
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    elevation: 0,
                  ),
                  onPressed: _initLocationAndFaskes,
                  child: Text(
                    'Coba Lagi',
                    style:
                        _pp(14, weight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              ),
            ],
          ],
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
    } else if (t.contains('puskesmas') || t.contains('dokter') || t.contains('doctor')) {
      return Icons.health_and_safety_rounded;
    }
    return Icons.local_hospital_outlined;
  }
}
