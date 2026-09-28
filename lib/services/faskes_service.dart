import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../models/faskes_model.dart';

/// Service untuk mendapatkan lokasi user dan data faskes dari Overpass API (OpenStreetMap)
class FaskesService {
  final http.Client _client;

  FaskesService({http.Client? client}) : _client = client ?? http.Client();

  /// Mendapatkan lokasi GPS user saat ini dengan pengecekan izin lokasi
  Future<Position> getUserLocation() async {
    // Cek apakah layanan GPS aktif
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Layanan lokasi (GPS) tidak aktif. Pastikan GPS aktif pada perangkat Anda.');
    }

    // Cek izin akses lokasi
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Izin lokasi ditolak. Aplikasi membutuhkan izin lokasi untuk menampilkan faskes terdekat.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Izin lokasi ditolak secara permanen. Mohon aktifkan izin lokasi di pengaturan aplikasi.');
    }

    // Ambil posisi user saat ini dengan akurasi medium
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (e) {
      // Fallback ke posisi terakhir jika timeout
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        return lastKnown;
      }
      throw Exception('Gagal mendapatkan posisi lokasi saat ini: $e');
    }
  }

  /// Mengambil data fasilitas kesehatan di sekitar koordinat menggunakan Overpass API
  /// dengan multi-endpoint fallback dan header User-Agent yang sesuai
  Future<List<FaskesModel>> getNearbyFaskes(
    double lat,
    double lon, {
    double radiusMeter = 5000,
  }) async {
    final int radius = radiusMeter.round();
    final String query = '''
[out:json][timeout:25];
(
  node["amenity"="hospital"](around:$radius,$lat,$lon);
  node["amenity"="clinic"](around:$radius,$lat,$lon);
  way["amenity"="hospital"](around:$radius,$lat,$lon);
  way["amenity"="clinic"](around:$radius,$lat,$lon);
);
out center;
''';

    final List<String> endpoints = [
      'https://overpass-api.de/api/interpreter',
      'https://overpass.kumi.systems/api/interpreter',
      'https://overpass.private.coffee/api/interpreter',
    ];

    final Map<String, String> headers = {
      'User-Agent': 'BCareApp/1.0 (contact@bcare.app)',
      'Accept': '*/*',
      'Content-Type': 'application/x-www-form-urlencoded',
    };

    http.Response? lastResponse;
    dynamic lastError;

    for (final endpoint in endpoints) {
      final Uri uri = Uri.parse(endpoint);
      debugPrint('[FaskesService] Mengirim request ke endpoint: $endpoint');

      try {
        final response = await _client.post(
          uri,
          headers: headers,
          body: {'data': query},
        ).timeout(const Duration(seconds: 20));

        debugPrint('[FaskesService] $endpoint merespons dengan status code: ${response.statusCode}');

        if (response.statusCode == 200) {
          final Map<String, dynamic> data = jsonDecode(response.body) as Map<String, dynamic>;
          final List<dynamic> elements = data['elements'] as List<dynamic>? ?? [];

          final List<FaskesModel> faskesList = [];

          for (final el in elements) {
            if (el is! Map<String, dynamic>) continue;
            final tags = el['tags'] as Map<String, dynamic>? ?? {};

            // 1. Ambil nama faskes
            final String rawName = tags['name'] as String? ?? '';
            final String nama = rawName.trim().isNotEmpty ? rawName : 'Fasilitas Kesehatan';

            // 2. Tipe layanan
            String tipeLayanan;
            final String? healthcare = tags['healthcare'] as String?;
            final String? amenity = tags['amenity'] as String?;

            if (healthcare != null && healthcare.trim().isNotEmpty) {
              final hLower = healthcare.toLowerCase();
              if (hLower == 'hospital') {
                tipeLayanan = 'Rumah Sakit';
              } else if (hLower == 'clinic') {
                tipeLayanan = 'Klinik';
              } else {
                tipeLayanan = healthcare[0].toUpperCase() + healthcare.substring(1);
              }
            } else if (amenity == 'hospital') {
              tipeLayanan = 'Rumah Sakit';
            } else if (amenity == 'clinic') {
              tipeLayanan = 'Klinik';
            } else {
              tipeLayanan = 'Fasilitas Kesehatan';
            }

            // 3. Alamat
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

            // 4. Nomor Telepon
            final String rawPhone = (tags['phone'] as String?) ??
                (tags['contact:phone'] as String?) ??
                '';
            final String telepon = rawPhone.trim().isNotEmpty ? rawPhone : '-';

            // 5. Latitude & Longitude
            double? faskesLat;
            double? faskesLon;

            if (el['type'] == 'node') {
              faskesLat = (el['lat'] as num?)?.toDouble();
              faskesLon = (el['lon'] as num?)?.toDouble();
            } else if (el['type'] == 'way') {
              final center = el['center'] as Map<String, dynamic>?;
              if (center != null) {
                faskesLat = (center['lat'] as num?)?.toDouble();
                faskesLon = (center['lon'] as num?)?.toDouble();
              }
            }

            if (faskesLat == null || faskesLon == null) continue;

            // 6. Jarak dari posisi user
            final double distanceMeters = Geolocator.distanceBetween(
              lat,
              lon,
              faskesLat,
              faskesLon,
            );
            final double jarakKm = distanceMeters / 1000.0;
            final String formattedJarak = '${jarakKm.toStringAsFixed(2).replaceAll('.', ',')} KM';

            faskesList.add(
              FaskesModel(
                nama: nama,
                tipeLayanan: tipeLayanan,
                alamat: alamat,
                telepon: telepon,
                latitude: faskesLat,
                longitude: faskesLon,
                jarakKm: jarakKm,
                jarak: formattedJarak,
              ),
            );
          }

          // Urutkan dari jarak terdekat
          faskesList.sort((a, b) => (a.jarakKm ?? 0).compareTo(b.jarakKm ?? 0));

          return faskesList;
        } else {
          lastResponse = response;
          debugPrint('[FaskesService] Endpoint $endpoint gagal dengan status ${response.statusCode}, mencoba endpoint berikutnya...');
        }
      } on TimeoutException catch (e) {
        lastError = e;
        debugPrint('[FaskesService] Endpoint $endpoint timeout setelah 20 detik, mencoba endpoint berikutnya...');
      } on SocketException catch (e) {
        lastError = e;
        debugPrint('[FaskesService] Masalah jaringan pada $endpoint: $e, mencoba endpoint berikutnya...');
      } catch (e) {
        lastError = e;
        debugPrint('[FaskesService] Error saat mengakses $endpoint: $e, mencoba endpoint berikutnya...');
      }
    }

    // Jika seluruh endpoint gagal
    if (lastResponse != null) {
      throw Exception(
        'Server Overpass API merespons dengan status error: ${lastResponse.statusCode}. Gagal memuat data dari semua server.',
      );
    } else if (lastError is TimeoutException) {
      throw Exception('Waktu koneksi ke server Overpass API habis (timeout). Silakan periksa jaringan Anda dan coba lagi.');
    } else if (lastError is SocketException) {
      throw Exception('Tidak ada koneksi internet. Pastikan perangkat terhubung ke internet.');
    } else {
      throw Exception('Terjadi kesalahan saat memuat data faskes: ${lastError ?? "Semua server tidak merespons"}');
    }
  }
}
