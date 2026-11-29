import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/faskes_model.dart';

// ─── Custom Exceptions untuk Lokasi ──────────────────────────────────────────

class LocationDisabledException implements Exception {
  final String message;
  const LocationDisabledException([
    this.message = 'Layanan lokasi (GPS) tidak aktif. Pastikan GPS aktif pada perangkat Anda.',
  ]);
  @override
  String toString() => message;
}

class LocationPermissionDeniedException implements Exception {
  final String message;
  const LocationPermissionDeniedException([
    this.message = 'Izin lokasi ditolak. Aplikasi membutuhkan izin lokasi untuk menampilkan faskes terdekat.',
  ]);
  @override
  String toString() => message;
}

class LocationPermissionPermanentlyDeniedException implements Exception {
  final String message;
  const LocationPermissionPermanentlyDeniedException([
    this.message = 'Izin lokasi ditolak secara permanen. Mohon aktifkan izin lokasi di pengaturan aplikasi.',
  ]);
  @override
  String toString() => message;
}

class LocationTimeoutException implements Exception {
  final String message;
  const LocationTimeoutException([
    this.message = 'Gagal mendapatkan posisi lokasi saat ini (waktu habis). Silakan coba lagi.',
  ]);
  @override
  String toString() => message;
}

// ─── Sumber & Hasil Faskes ───────────────────────────────────────────────────

enum FaskesSource { cache, overpass, nominatim, geoapify, none }

enum FaskesResultStatus { success, offline, empty, failure }

/// Objek hasil pencarian faskes yang mencatat status dan sumber data yang berhasil
class FaskesResult extends IterableMixin<FaskesModel> {
  final FaskesResultStatus status;
  final List<FaskesModel> data;
  final FaskesSource source;
  final String? errorMessage;
  final double radiusMeter;

  const FaskesResult.success(
    this.data, {
    required this.source,
    this.radiusMeter = 5000,
  })  : status = FaskesResultStatus.success,
        errorMessage = null;

  const FaskesResult.cache(
    this.data, {
    this.radiusMeter = 5000,
  })  : status = FaskesResultStatus.offline,
        source = FaskesSource.cache,
        errorMessage = null;

  const FaskesResult.empty({
    this.source = FaskesSource.none,
    this.radiusMeter = 5000,
  })  : status = FaskesResultStatus.empty,
        data = const [],
        errorMessage = null;

  const FaskesResult.failure(
    this.errorMessage, {
    this.source = FaskesSource.none,
    this.radiusMeter = 5000,
  })  : status = FaskesResultStatus.failure,
        data = const [];

  bool get isSuccess => status == FaskesResultStatus.success;
  bool get isOffline => status == FaskesResultStatus.offline;
  bool get isEmptyResult => status == FaskesResultStatus.empty;
  bool get isFailure => status == FaskesResultStatus.failure;

  @override
  Iterator<FaskesModel> get iterator => data.iterator;

  @override
  int get length => data.length;

  FaskesModel operator [](int index) => data[index];
}

// ─── Service Faskes ──────────────────────────────────────────────────────────

/// Service untuk mendapatkan lokasi user dan data faskes terdekat secara otomatis
/// dengan urutan sumber: Cache (<1km, <7 hari) -> Overpass -> Nominatim -> Geoapify.
class FaskesService {
  final http.Client _client;
  final String? _customGeoapifyKey;

  static const String _kCacheDataKey = 'bcare_faskes_cache_data';
  static const String _kCacheTimestampKey = 'bcare_faskes_cache_timestamp';
  static const String _kCacheLatKey = 'bcare_faskes_cache_lat';
  static const String _kCacheLonKey = 'bcare_faskes_cache_lon';
  static const Duration _kCacheValidity = Duration(days: 7);

  FaskesService({
    http.Client? client,
    String? geoapifyKey,
  })  : _client = client ?? http.Client(),
        _customGeoapifyKey = geoapifyKey;

  /// Mendapatkan lokasi GPS user saat ini dengan timeLimit 8 detik
  Future<Position> getUserLocation() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationDisabledException();
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationPermissionDeniedException();
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationPermissionPermanentlyDeniedException();
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );
    } catch (e) {
      debugPrint('[FaskesService] getCurrentPosition gagal ($e), mencoba getLastKnownPosition...');
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        return lastKnown;
      }
      throw LocationTimeoutException(
        'Gagal mendapatkan posisi lokasi saat ini: $e',
      );
    }
  }

  // ─── A. Cache SharedPreferences (< 1 KM & < 7 Hari) ─────────────────────────

  /// Membaca cache terakhir dari SharedPreferences.
  /// Dipakai jika pengguna berada kurang dari 1 km dari titik cache dan umur cache < 7 hari.
  Future<FaskesResult?> getCachedFaskes(double userLat, double userLon) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? timestamp = prefs.getInt(_kCacheTimestampKey);
      final double? cacheLat = prefs.getDouble(_kCacheLatKey);
      final double? cacheLon = prefs.getDouble(_kCacheLonKey);
      final String? rawJson = prefs.getString(_kCacheDataKey);

      if (timestamp == null || cacheLat == null || cacheLon == null || rawJson == null || rawJson.isEmpty) {
        return null;
      }

      // Cek umur cache (< 7 hari)
      final cacheAge = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(timestamp));
      if (cacheAge > _kCacheValidity) {
        debugPrint('[FaskesService] Cache kedaluwarsa (> 7 hari)');
        return null;
      }

      // Cek jarak titik cache ke posisi pengguna (< 1 KM)
      final double distanceToCache = Geolocator.distanceBetween(
        userLat,
        userLon,
        cacheLat,
        cacheLon,
      );
      if (distanceToCache > 1000.0) {
        debugPrint('[FaskesService] Pengguna berada ${distanceToCache.toStringAsFixed(0)}m dari titik cache (> 1 km), cache dilewati');
        return null;
      }

      final decoded = jsonDecode(rawJson);
      if (decoded is! List) return null;

      final List<FaskesModel> rawList = [];
      for (final item in decoded) {
        if (item is! Map<String, dynamic>) continue;
        final lat = (item['latitude'] as num?)?.toDouble();
        final lon = (item['longitude'] as num?)?.toDouble();
        if (lat == null || lon == null) continue;

        rawList.add(FaskesModel(
          nama: item['nama'] as String? ?? 'Fasilitas Kesehatan',
          tipeLayanan: item['tipeLayanan'] as String? ?? 'Fasilitas Kesehatan',
          alamat: item['alamat'] as String? ?? 'Alamat tidak tersedia',
          telepon: item['telepon'] as String? ?? '-',
          latitude: lat,
          longitude: lon,
        ));
      }

      if (rawList.isEmpty) return null;

      // Hitung ulang jarak ke posisi pengguna terkini dan urutkan
      final sortedList = deduplicateAndSort(rawList, userLat, userLon);
      debugPrint('[FaskesService] Berhasil mendapatkan faskes dari sumber: CACHE (${sortedList.length} faskes, jarak titik cache: ${distanceToCache.toStringAsFixed(0)}m)');
      return FaskesResult.cache(sortedList);
    } catch (e) {
      debugPrint('[FaskesService] Error membaca cache: $e');
      return null;
    }
  }

  /// Menyimpan hasil pencarian sukses ke cache SharedPreferences
  Future<void> saveToCache(double userLat, double userLon, List<FaskesModel> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = list
          .map((f) => {
                'nama': f.nama,
                'tipeLayanan': f.tipeLayanan,
                'alamat': f.alamat,
                'telepon': f.telepon,
                'latitude': f.latitude,
                'longitude': f.longitude,
              })
          .toList();

      await prefs.setDouble(_kCacheLatKey, userLat);
      await prefs.setDouble(_kCacheLonKey, userLon);
      await prefs.setInt(_kCacheTimestampKey, DateTime.now().millisecondsSinceEpoch);
      await prefs.setString(_kCacheDataKey, jsonEncode(jsonList));
      debugPrint('[FaskesService] Tersimpan ke cache: ${list.length} faskes pada koordinat $userLat, $userLon');
    } catch (e) {
      debugPrint('[FaskesService] Gagal menyimpan ke cache: $e');
    }
  }

  static Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kCacheLatKey);
      await prefs.remove(_kCacheLonKey);
      await prefs.remove(_kCacheTimestampKey);
      await prefs.remove(_kCacheDataKey);
    } catch (_) {}
  }

  // ─── Deduplikasi & Urutkan ──────────────────────────────────────────────────

  /// Menghitung jarak ke user, membuang duplikat (nama sama atau jarak antar titik < 100m),
  /// dan mengurutkan dari yang terdekat
  static List<FaskesModel> deduplicateAndSort(
    List<FaskesModel> list,
    double userLat,
    double userLon,
  ) {
    final List<FaskesModel> uniqueList = [];

    for (final item in list) {
      final double distMeters = Geolocator.distanceBetween(
        userLat,
        userLon,
        item.latitude,
        item.longitude,
      );
      final double jarakKm = distMeters / 1000.0;
      final String formattedJarak =
          '${jarakKm.toStringAsFixed(2).replaceAll('.', ',')} KM';

      final withDistance = item.copyWith(
        jarakKm: jarakKm,
        jarak: formattedJarak,
      );

      final bool isDuplicate = uniqueList.any((existing) {
        final nameA = existing.nama.trim().toLowerCase();
        final nameB = withDistance.nama.trim().toLowerCase();
        final bool sameName = nameA.isNotEmpty &&
            nameB.isNotEmpty &&
            (nameA == nameB || nameA.contains(nameB) || nameB.contains(nameA));

        final double distanceBetweenPoints = Geolocator.distanceBetween(
          existing.latitude,
          existing.longitude,
          withDistance.latitude,
          withDistance.longitude,
        );
        final bool closeDistance = distanceBetweenPoints < 100.0;

        return sameName || closeDistance;
      });

      if (!isDuplicate) {
        uniqueList.add(withDistance);
      }
    }

    uniqueList.sort((a, b) => (a.jarakKm ?? 0).compareTo(b.jarakKm ?? 0));
    return uniqueList;
  }

  // ─── Pencarian Utama Multi-Sumber ──────────────────────────────────────────

  /// Mengambil faskes dengan urutan:
  /// 1. Overpass (3 server @8s)
  /// 2. Nominatim (hospital + clinic @8s)
  /// 3. Geoapify (jika API key tersedia @8s)
  /// 4. Fallback ke Cache jika ada
  /// Berhenti di sumber online pertama yang mengembalikan hasil tidak kosong.
  /// Total waktu pencarian dibatasi maksimal sekitar 30 detik.
  Future<FaskesResult> getNearbyFaskes(
    double lat,
    double lon,
  ) async {
    try {
      return await _fetchMultiSourceOnline(lat, lon).timeout(
        const Duration(seconds: 30),
        onTimeout: () async {
          debugPrint('[FaskesService] Batas waktu pencarian online tercapai (30 detik). Memeriksa cache...');
          final cached = await getCachedFaskes(lat, lon);
          if (cached != null) return cached;
          return const FaskesResult.failure(
            'Gagal memuat data faskes. Periksa koneksi internet.',
          );
        },
      );
    } catch (e) {
      debugPrint('[FaskesService] Error tidak terduga pada pencarian faskes: $e');
      final cached = await getCachedFaskes(lat, lon);
      if (cached != null) return cached;
      return const FaskesResult.failure(
        'Gagal memuat data faskes. Periksa koneksi internet.',
      );
    }
  }

  Future<FaskesResult> _fetchMultiSourceOnline(double lat, double lon) async {
    // ── 1. Coba Overpass API (3 Server @8 detik) ─────────────────────────────
    final overpassResults = await _queryOverpass(lat, lon);
    if (overpassResults.isNotEmpty) {
      final sorted = deduplicateAndSort(overpassResults, lat, lon);
      await saveToCache(lat, lon, sorted);
      debugPrint('[FaskesService] Berhasil mendapatkan faskes dari sumber: OVERPASS (${sorted.length} faskes)');
      return FaskesResult.success(sorted, source: FaskesSource.overpass);
    }

    // ── 2. Coba Nominatim API (hospital & clinic, jeda 1s, timeout 8s) ────────
    final nominatimResults = await _queryNominatim(lat, lon);
    if (nominatimResults.isNotEmpty) {
      final sorted = deduplicateAndSort(nominatimResults, lat, lon);
      await saveToCache(lat, lon, sorted);
      debugPrint('[FaskesService] Berhasil mendapatkan faskes dari sumber: NOMINATIM (${sorted.length} faskes)');
      return FaskesResult.success(sorted, source: FaskesSource.nominatim);
    }

    // ── 3. Coba Geoapify API (opsional jika key ada) ─────────────────────────
    final geoapifyResults = await _queryGeoapify(lat, lon);
    if (geoapifyResults.isNotEmpty) {
      final sorted = deduplicateAndSort(geoapifyResults, lat, lon);
      await saveToCache(lat, lon, sorted);
      debugPrint('[FaskesService] Berhasil mendapatkan faskes dari sumber: GEOAPIFY (${sorted.length} faskes)');
      return FaskesResult.success(sorted, source: FaskesSource.geoapify);
    }

    // ── 4. Jika seluruh sumber online gagal / kosong: gunakan Cache jika ada ───
    final cached = await getCachedFaskes(lat, lon);
    if (cached != null) {
      debugPrint('[FaskesService] Seluruh sumber online gagal, menggunakan CACHE (${cached.data.length} faskes)');
      return cached;
    }

    // ── 5. Jika cache juga kosong ─────────────────────────────────────────────
    debugPrint('[FaskesService] Seluruh sumber gagal dan cache kosong.');
    return const FaskesResult.failure(
      'Gagal memuat data faskes. Periksa koneksi internet.',
    );
  }

  // ─── Query Overpass ────────────────────────────────────────────────────────

  Future<List<FaskesModel>> _queryOverpass(double lat, double lon) async {
    final List<String> endpoints = [
      'https://overpass-api.de/api/interpreter',
      'https://overpass.kumi.systems/api/interpreter',
      'https://overpass.private.coffee/api/interpreter',
    ];

    final Map<String, String> headers = {
      'User-Agent': 'com.bcare.app/1.0',
      'Accept': '*/*',
      'Content-Type': 'application/x-www-form-urlencoded',
    };

    const String query =
        '[out:json][timeout:10];'
        '('
        'node["amenity"~"hospital|clinic|doctors"](around:5000,LAT,LON);'
        'way["amenity"~"hospital|clinic|doctors"](around:5000,LAT,LON);'
        'relation["amenity"~"hospital|clinic|doctors"](around:5000,LAT,LON);'
        ');'
        'out center 40;';
    final formattedQuery = query.replaceAll('LAT', lat.toString()).replaceAll('LON', lon.toString());

    for (final endpoint in endpoints) {
      try {
        final response = await _client
            .post(
              Uri.parse(endpoint),
              headers: headers,
              body: {'data': formattedQuery},
            )
            .timeout(const Duration(seconds: 8));

        if (response.statusCode == 200) {
          final Map<String, dynamic> data = jsonDecode(response.body) as Map<String, dynamic>;
          final List<dynamic> elements = data['elements'] as List<dynamic>? ?? [];
          final list = _parseOverpassElements(elements);
          if (list.isNotEmpty) {
            return list;
          }
        }
      } catch (e) {
        debugPrint('[FaskesService] Overpass server $endpoint tidak berhasil: $e');
      }
    }

    return [];
  }

  List<FaskesModel> _parseOverpassElements(List<dynamic> elements) {
    final List<FaskesModel> list = [];

    for (final el in elements) {
      if (el is! Map<String, dynamic>) continue;
      final tags = el['tags'] as Map<String, dynamic>? ?? {};

      double? fLat;
      double? fLon;

      if (el['type'] == 'node') {
        fLat = (el['lat'] as num?)?.toDouble();
        fLon = (el['lon'] as num?)?.toDouble();
      } else if (el['type'] == 'way' || el['type'] == 'relation') {
        final center = el['center'] as Map<String, dynamic>?;
        if (center != null) {
          fLat = (center['lat'] as num?)?.toDouble();
          fLon = (center['lon'] as num?)?.toDouble();
        } else {
          fLat = (el['lat'] as num?)?.toDouble();
          fLon = (el['lon'] as num?)?.toDouble();
        }
      }

      if (fLat == null || fLon == null) continue;

      final String rawName = tags['name'] as String? ?? '';
      final String nama = rawName.trim().isNotEmpty ? rawName : 'Fasilitas Kesehatan';

      final String? healthcare = tags['healthcare'] as String?;
      final String? amenity = tags['amenity'] as String?;
      String tipeLayanan;

      if (healthcare != null && healthcare.trim().isNotEmpty) {
        final hLower = healthcare.toLowerCase();
        if (hLower == 'hospital') {
          tipeLayanan = 'Rumah Sakit';
        } else if (hLower == 'clinic') {
          tipeLayanan = 'Klinik';
        } else if (hLower == 'doctor' || hLower == 'doctors') {
          tipeLayanan = 'Praktik Dokter';
        } else {
          tipeLayanan = healthcare[0].toUpperCase() + healthcare.substring(1);
        }
      } else if (amenity == 'hospital') {
        tipeLayanan = 'Rumah Sakit';
      } else if (amenity == 'clinic') {
        tipeLayanan = 'Klinik';
      } else if (amenity == 'doctors') {
        tipeLayanan = 'Praktik Dokter';
      } else {
        tipeLayanan = 'Fasilitas Kesehatan';
      }

      final String? street = tags['addr:street'] as String?;
      final String? city = tags['addr:city'] as String?;
      final String? fullAddr = tags['addr:full'] as String?;
      String alamat;

      if (fullAddr != null && fullAddr.trim().isNotEmpty) {
        alamat = fullAddr;
      } else if (street != null && street.trim().isNotEmpty && city != null && city.trim().isNotEmpty) {
        alamat = '$street, $city';
      } else if (street != null && street.trim().isNotEmpty) {
        alamat = street;
      } else if (city != null && city.trim().isNotEmpty) {
        alamat = city;
      } else {
        alamat = 'Alamat tidak tersedia';
      }

      final String rawPhone = (tags['phone'] as String?) ?? (tags['contact:phone'] as String?) ?? '';
      final String telepon = rawPhone.trim().isNotEmpty ? rawPhone : '-';

      list.add(
        FaskesModel(
          nama: nama,
          tipeLayanan: tipeLayanan,
          alamat: alamat,
          telepon: telepon,
          latitude: fLat,
          longitude: fLon,
        ),
      );
    }

    return list;
  }

  // ─── Query Nominatim ───────────────────────────────────────────────────────

  Future<List<FaskesModel>> _queryNominatim(double lat, double lon) async {
    final List<FaskesModel> list = [];
    final Map<String, String> headers = {
      'User-Agent': 'com.bcare.app/1.0',
      'Accept': 'application/json',
    };

    // Viewbox sekitar 0.1 derajat di sekitar pengguna (~11 km)
    final double minLon = lon - 0.1;
    final double maxLon = lon + 0.1;
    final double minLat = lat - 0.1;
    final double maxLat = lat + 0.1;
    final String viewbox = '$minLon,$maxLat,$maxLon,$minLat';

    // 1. Cari hospital
    try {
      final hospitalUri = Uri.parse(
        'https://nominatim.openstreetmap.org/search?q=hospital&format=jsonv2&limit=20&viewbox=$viewbox&bounded=1',
      );
      final responseHospital = await _client.get(hospitalUri, headers: headers).timeout(const Duration(seconds: 8));

      if (responseHospital.statusCode == 200) {
        final decoded = jsonDecode(responseHospital.body);
        if (decoded is List) {
          list.addAll(_parseNominatimList(decoded, defaultType: 'Rumah Sakit'));
        }
      }
    } catch (e) {
      debugPrint('[FaskesService] Nominatim hospital error: $e');
    }

    // Jeda minimal 1 detik antar permintaan sesuai kebijakan Nominatim
    await Future.delayed(const Duration(seconds: 1));

    // 2. Cari clinic
    try {
      final clinicUri = Uri.parse(
        'https://nominatim.openstreetmap.org/search?q=clinic&format=jsonv2&limit=20&viewbox=$viewbox&bounded=1',
      );
      final responseClinic = await _client.get(clinicUri, headers: headers).timeout(const Duration(seconds: 8));

      if (responseClinic.statusCode == 200) {
        final decoded = jsonDecode(responseClinic.body);
        if (decoded is List) {
          list.addAll(_parseNominatimList(decoded, defaultType: 'Klinik'));
        }
      }
    } catch (e) {
      debugPrint('[FaskesService] Nominatim clinic error: $e');
    }

    return list;
  }

  List<FaskesModel> _parseNominatimList(List<dynamic> items, {required String defaultType}) {
    final List<FaskesModel> list = [];

    for (final item in items) {
      if (item is! Map<String, dynamic>) continue;
      final lat = double.tryParse(item['lat']?.toString() ?? '');
      final lon = double.tryParse(item['lon']?.toString() ?? '');
      if (lat == null || lon == null) continue;

      final rawName = item['name'] as String? ?? '';
      final displayName = item['display_name'] as String? ?? '';
      final String nama = rawName.trim().isNotEmpty
          ? rawName
          : (displayName.split(',').first.trim().isNotEmpty
              ? displayName.split(',').first.trim()
              : 'Fasilitas Kesehatan');

      final rawType = (item['type'] as String?)?.toLowerCase() ?? '';
      String tipeLayanan = defaultType;
      if (rawType == 'hospital') {
        tipeLayanan = 'Rumah Sakit';
      } else if (rawType == 'clinic') {
        tipeLayanan = 'Klinik';
      } else if (rawType == 'doctors') {
        tipeLayanan = 'Praktik Dokter';
      }

      list.add(
        FaskesModel(
          nama: nama,
          tipeLayanan: tipeLayanan,
          alamat: displayName.isNotEmpty ? displayName : 'Alamat tidak tersedia',
          telepon: (item['phone'] as String?) ?? '-',
          latitude: lat,
          longitude: lon,
        ),
      );
    }

    return list;
  }

  // ─── Query Geoapify (Opsional) ─────────────────────────────────────────────

  Future<List<FaskesModel>> _queryGeoapify(double lat, double lon) async {
    // API key dapat diberikan via constructor (mis. untuk test) atau via dart-define GEOAPIFY_KEY
    const String envKey = String.fromEnvironment('GEOAPIFY_KEY', defaultValue: '');
    final String activeKey = _customGeoapifyKey ?? envKey;

    if (activeKey.isEmpty) {
      debugPrint('[FaskesService] GEOAPIFY_KEY tidak tersedia, sumber Geoapify dilewati');
      return [];
    }

    try {
      final uri = Uri.parse(
        'https://api.geoapify.com/v2/places?categories=healthcare.hospital,healthcare.clinic_or_praxis&filter=circle:$lon,$lat,5000&bias=proximity:$lon,$lat&limit=20&apiKey=$activeKey',
      );

      final response = await _client.get(uri).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final features = decoded['features'] as List<dynamic>? ?? [];
        final List<FaskesModel> list = [];

        for (final feat in features) {
          if (feat is! Map<String, dynamic>) continue;
          final properties = feat['properties'] as Map<String, dynamic>? ?? {};
          final geometry = feat['geometry'] as Map<String, dynamic>? ?? {};
          final coords = geometry['coordinates'] as List<dynamic>? ?? [];

          if (coords.length < 2) continue;
          final double? fLon = (coords[0] as num?)?.toDouble();
          final double? fLat = (coords[1] as num?)?.toDouble();
          if (fLat == null || fLon == null) continue;

          final String nama = (properties['name'] as String?) ?? 'Fasilitas Kesehatan';
          final String alamat = (properties['formatted'] as String?) ??
              (properties['address_line2'] as String?) ??
              'Alamat tidak tersedia';
          final String telepon = (properties['contact']?['phone'] as String?) ??
              (properties['datasource']?['raw']?['phone'] as String?) ??
              '-';

          final categories = (properties['categories'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [];
          String tipeLayanan = 'Fasilitas Kesehatan';
          if (categories.any((c) => c.contains('hospital'))) {
            tipeLayanan = 'Rumah Sakit';
          } else if (categories.any((c) => c.contains('clinic'))) {
            tipeLayanan = 'Klinik';
          }

          list.add(
            FaskesModel(
              nama: nama,
              tipeLayanan: tipeLayanan,
              alamat: alamat,
              telepon: telepon,
              latitude: fLat,
              longitude: fLon,
            ),
          );
        }

        return list;
      }
    } catch (e) {
      debugPrint('[FaskesService] Geoapify error: $e');
    }

    return [];
  }
}
