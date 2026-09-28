import 'dart:async';
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../models/faskes_model.dart';

/// Service untuk menangani lokasi pengguna dan pengambilan data fasilitas kesehatan dari Overpass API
class FaskesService {
  final http.Client _client;

  FaskesService({http.Client? client}) : _client = client ?? http.Client();

  /// Mendapatkan lokasi GPS pengguna saat ini
  Future<Position> getUserLocation() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Layanan lokasi (GPS) tidak aktif. Silakan aktifkan GPS.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception(
          'Izin lokasi ditolak. Silakan izinkan akses lokasi untuk mencari faskes terdekat.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Izin lokasi ditolak secara permanen. Silakan aktifkan izin lokasi di pengaturan aplikasi.',
      );
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  /// Mengambil data fasilitas kesehatan (RS & Klinik) di sekitar koordinat [lat], [lon]
  Future<List<FaskesModel>> getNearbyFaskes(
    double lat,
    double lon, {
    double radiusMeter = 5000,
  }) async {
    final int radiusInt = radiusMeter.round();
    final String query = '''
[out:json][timeout:25];
(
  node["amenity"="hospital"](around:$radiusInt,$lat,$lon);
  node["amenity"="clinic"](around:$radiusInt,$lat,$lon);
  way["amenity"="hospital"](around:$radiusInt,$lat,$lon);
  way["amenity"="clinic"](around:$radiusInt,$lat,$lon);
);
out center;
''';

    final Uri uri = Uri.parse('https://overpass-api.de/api/interpreter');

    http.Response response;
    try {
      response = await _client.post(
        uri,
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded; charset=utf-8',
          'User-Agent': 'BCareApp/1.0.0',
        },
        body: {'data': query},
      ).timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw Exception(
        'Permintaan data faskes melebihi batas waktu (timeout). Silakan periksa koneksi internet Anda.',
      );
    } on http.ClientException {
      throw Exception(
        'Gagal terhubung ke server Overpass API. Periksa koneksi internet Anda.',
      );
    } catch (e) {
      if (e.toString().toLowerCase().contains('timeout')) {
        throw Exception(
          'Permintaan data faskes melebihi batas waktu (timeout). Silakan periksa koneksi internet Anda.',
        );
      }
      throw Exception('Terjadi kesalahan saat memuat data faskes: $e');
    }

    if (response.statusCode != 200) {
      throw Exception(
        'Server Overpass API merespons dengan kode ${response.statusCode}. Silakan coba beberapa saat lagi.',
      );
    }

    final dynamic decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic> || !decoded.containsKey('elements')) {
      throw Exception('Format data dari server tidak valid.');
    }

    final List elements = decoded['elements'] as List;
    final List<FaskesModel> result = [];

    for (final element in elements) {
      if (element is! Map<String, dynamic>) continue;

      final Map<String, dynamic> tags =
          (element['tags'] as Map<String, dynamic>?) ?? {};

      // Koordinat faskes
      double? faskesLat;
      double? faskesLon;

      if (element['type'] == 'node') {
        faskesLat = (element['lat'] as num?)?.toDouble();
        faskesLon = (element['lon'] as num?)?.toDouble();
      } else if (element['center'] != null && element['center'] is Map) {
        final center = element['center'] as Map<String, dynamic>;
        faskesLat = (center['lat'] as num?)?.toDouble();
        faskesLon = (center['lon'] as num?)?.toDouble();
      }

      if (faskesLat == null || faskesLon == null) continue;

      // Nama faskes
      final String rawName = tags['name']?.toString().trim() ?? '';
      final String nama = rawName.isNotEmpty ? rawName : 'Fasilitas Kesehatan';

      // Alamat faskes
      final String? street = tags['addr:street']?.toString().trim();
      final String? city = tags['addr:city']?.toString().trim();
      final String? fullAddr = tags['addr:full']?.toString().trim();
      String alamat = 'Alamat tidak tersedia';
      if (fullAddr != null && fullAddr.isNotEmpty) {
        alamat = fullAddr;
      } else if (street != null && street.isNotEmpty) {
        alamat = (city != null && city.isNotEmpty) ? '$street, $city' : street;
      } else if (city != null && city.isNotEmpty) {
        alamat = city;
      }

      // Telepon
      final String? rawPhone = tags['phone']?.toString().trim() ??
          tags['contact:phone']?.toString().trim();
      final String telepon =
          (rawPhone != null && rawPhone.isNotEmpty) ? rawPhone : '-';

      // Tipe layanan
      final String? healthcare = tags['healthcare']?.toString().trim();
      final String? amenity = tags['amenity']?.toString().trim();
      String tipeLayanan;
      if (healthcare != null && healthcare.isNotEmpty) {
        tipeLayanan = healthcare
            .split('_')
            .map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '')
            .join(' ');
      } else if (amenity == 'hospital') {
        tipeLayanan = 'Rumah Sakit';
      } else if (amenity == 'clinic') {
        tipeLayanan = 'Klinik';
      } else {
        tipeLayanan = 'Fasilitas Kesehatan';
      }

      // Hitung jarak KM dari lokasi user
      final double distanceMeter = Geolocator.distanceBetween(
        lat,
        lon,
        faskesLat,
        faskesLon,
      );
      final double distanceKm = distanceMeter / 1000.0;

      result.add(
        FaskesModel(
          nama: nama,
          tipeLayanan: tipeLayanan,
          alamat: alamat,
          telepon: telepon,
          latitude: faskesLat,
          longitude: faskesLon,
          jarakKm: distanceKm,
        ),
      );
    }

    // Urutkan dari yang terdekat
    result.sort((a, b) => (a.jarakKm ?? 0).compareTo(b.jarakKm ?? 0));

    return result;
  }
}
