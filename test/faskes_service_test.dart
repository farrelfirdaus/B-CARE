import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:b_care/services/faskes_service.dart';
import 'package:b_care/models/faskes_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('FaskesService Automated Multi-Source Tests', () {
    const double userLat = -8.1724;
    const double userLon = 113.7007;

    final String mockOverpassResponse = jsonEncode({
      'elements': [
        {
          'type': 'node',
          'id': 12345,
          'lat': -8.1724,
          'lon': 113.7007,
          'tags': {
            'name': 'RSUD Dr. Soebandi',
            'amenity': 'hospital',
            'addr:street': 'Jl. Dr. Soebandi No.1',
            'phone': '0331-487441',
          },
        },
      ],
    });

    final String mockNominatimHospitalResponse = jsonEncode([
      {
        'place_id': 1001,
        'lat': '-8.1725',
        'lon': '113.7008',
        'name': 'RS Jember Klinik',
        'display_name': 'RS Jember Klinik, Jl. Bedadung No. 2, Jember',
        'type': 'hospital',
        'phone': '0331-485999',
      }
    ]);

    final String mockNominatimClinicResponse = jsonEncode([
      {
        'place_id': 1002,
        'lat': '-8.1750',
        'lon': '113.7050',
        'name': 'Klinik Pratama Rawat Inap',
        'display_name': 'Klinik Pratama Rawat Inap, Jl. Kalimantan, Jember',
        'type': 'clinic',
      }
    ]);

    test('Overpass berhasil -> mengembalikan faskes dari Overpass dan simpan ke cache', () async {
      final mockClient = MockClient((request) async {
        if (request.url.toString().contains('overpass')) {
          return http.Response(mockOverpassResponse, 200);
        }
        return http.Response('Not Found', 404);
      });

      final service = FaskesService(client: mockClient);
      final result = await service.getNearbyFaskes(userLat, userLon);

      expect(result.isSuccess, isTrue);
      expect(result.source, FaskesSource.overpass);
      expect(result.data.length, 1);
      expect(result.data.first.nama, 'RSUD Dr. Soebandi');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('bcare_faskes_cache_data'), isNotNull);
    });

    test('Overpass gagal -> Nominatim berhasil', () async {
      final mockClient = MockClient((request) async {
        final uriString = request.url.toString();
        // Overpass endpoints gagal
        if (uriString.contains('overpass')) {
          return http.Response('Overpass Gateway Timeout', 504);
        }
        // Nominatim hospital
        if (uriString.contains('nominatim') && uriString.contains('q=hospital')) {
          return http.Response(mockNominatimHospitalResponse, 200);
        }
        // Nominatim clinic
        if (uriString.contains('nominatim') && uriString.contains('q=clinic')) {
          return http.Response(mockNominatimClinicResponse, 200);
        }
        return http.Response('Not Found', 404);
      });

      final service = FaskesService(client: mockClient);
      final result = await service.getNearbyFaskes(userLat, userLon);

      expect(result.isSuccess, isTrue);
      expect(result.source, FaskesSource.nominatim);
      expect(result.data.length, 2);
      expect(result.data.first.nama, 'RS Jember Klinik');
      expect(result.data.last.nama, 'Klinik Pratama Rawat Inap');
      expect(result.data.first.jarakKm! <= result.data.last.jarakKm!, isTrue);

      // Pastikan tersimpan ke cache
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('bcare_faskes_cache_data'), isNotNull);
    });

    test('Semua online gagal -> cache SharedPreferences dipakai (<1 km & <7 hari)', () async {
      final cachedList = [
        {
          'nama': 'RS Dari Cache',
          'tipeLayanan': 'Rumah Sakit',
          'alamat': 'Jl. Dari Cache No. 5',
          'telepon': '0331-123456',
          'latitude': -8.1730,
          'longitude': 113.7010,
        }
      ];

      // Cache berjarak ~70 meter dari user (< 1 km) dan baru disimpan 1 jam yang lalu (< 7 hari)
      SharedPreferences.setMockInitialValues({
        'bcare_faskes_cache_data': jsonEncode(cachedList),
        'bcare_faskes_cache_timestamp': DateTime.now().subtract(const Duration(hours: 1)).millisecondsSinceEpoch,
        'bcare_faskes_cache_lat': userLat,
        'bcare_faskes_cache_lon': userLon,
      });

      final mockClient = MockClient((request) async {
        return http.Response('Server Error', 500);
      });

      final service = FaskesService(client: mockClient);
      final result = await service.getNearbyFaskes(userLat, userLon);

      expect(result.isOffline, isTrue);
      expect(result.source, FaskesSource.cache);
      expect(result.data.length, 1);
      expect(result.data.first.nama, 'RS Dari Cache');
    });

    test('Cache tidak dipakai jika jarak user ke cache > 1 km', () async {
      final cachedList = [
        {
          'nama': 'RS Dari Cache Jauh',
          'tipeLayanan': 'Rumah Sakit',
          'alamat': 'Jl. Jauh',
          'telepon': '0331-1111',
          'latitude': -8.2500,
          'longitude': 113.8000,
        }
      ];

      // Titik cache berada ~10 km dari userLat/userLon
      SharedPreferences.setMockInitialValues({
        'bcare_faskes_cache_data': jsonEncode(cachedList),
        'bcare_faskes_cache_timestamp': DateTime.now().millisecondsSinceEpoch,
        'bcare_faskes_cache_lat': -8.2500,
        'bcare_faskes_cache_lon': 113.8000,
      });

      final mockClient = MockClient((request) async {
        return http.Response('Server Error', 500);
      });

      final service = FaskesService(client: mockClient);
      final result = await service.getNearbyFaskes(userLat, userLon);

      // Cache dilewati karena jarak > 1 km, dan online gagal sehingga return failure
      expect(result.isFailure, isTrue);
      expect(result.errorMessage, contains('Periksa koneksi internet'));
    });

    test('Cache tidak dipakai jika usia cache > 7 hari', () async {
      final cachedList = [
        {
          'nama': 'RS Dari Cache Lama',
          'tipeLayanan': 'Rumah Sakit',
          'alamat': 'Jl. Lama',
          'telepon': '0331-1111',
          'latitude': -8.1725,
          'longitude': 113.7008,
        }
      ];

      // Usia cache 8 hari yang lalu (> 7 hari)
      SharedPreferences.setMockInitialValues({
        'bcare_faskes_cache_data': jsonEncode(cachedList),
        'bcare_faskes_cache_timestamp': DateTime.now().subtract(const Duration(days: 8)).millisecondsSinceEpoch,
        'bcare_faskes_cache_lat': userLat,
        'bcare_faskes_cache_lon': userLon,
      });

      final mockClient = MockClient((request) async {
        return http.Response('Server Error', 500);
      });

      final service = FaskesService(client: mockClient);
      final result = await service.getNearbyFaskes(userLat, userLon);

      expect(result.isFailure, isTrue);
      expect(result.errorMessage, contains('Periksa koneksi internet'));
    });

    test('Duplikat digabung (nama sama ATAU jarak < 100m) dan terurut terdekat', () {
      final rawList = [
        // Faskes 1
        const FaskesModel(
          nama: 'RSUD Dr. Soebandi',
          tipeLayanan: 'Rumah Sakit',
          alamat: 'Jl. Dr. Soebandi No. 1',
          telepon: '0331-487441',
          latitude: -8.1724,
          longitude: 113.7007,
        ),
        // Duplikat Faskes 1 (nama sama kapitalisasi beda, koordinat sedikit beda 5m)
        const FaskesModel(
          nama: 'rsud dr. soebandi',
          tipeLayanan: 'Rumah Sakit',
          alamat: 'Jl. Dr. Soebandi',
          telepon: '0331-487441',
          latitude: -8.17243,
          longitude: 113.70073,
        ),
        // Duplikat Faskes 1 (nama beda tapi jarak < 100m, misal 20m)
        const FaskesModel(
          nama: 'Poliklinik Teratai RSUD',
          tipeLayanan: 'Klinik',
          alamat: 'Gedung Teratai Lt. 1',
          telepon: '-',
          latitude: -8.1725,
          longitude: 113.7008,
        ),
        // Faskes 2 (terpisah ~1.5 km)
        const FaskesModel(
          nama: 'Klinik Pratama Sehat',
          tipeLayanan: 'Klinik',
          alamat: 'Jl. Sehat No. 10',
          telepon: '08123456',
          latitude: -8.1850,
          longitude: 113.7100,
        ),
      ];

      final deduped = FaskesService.deduplicateAndSort(rawList, userLat, userLon);

      // RSUD Dr. Soebandi dan Poliklinik Teratai (jarak < 100m) digabung menjadi 1
      expect(deduped.length, 2);
      expect(deduped.first.nama, 'RSUD Dr. Soebandi');
      expect(deduped.last.nama, 'Klinik Pratama Sehat');

      // Terurut jarak
      expect(deduped.first.jarakKm! < deduped.last.jarakKm!, isTrue);
    });

    test('Pesan periksa koneksi internet hanya bila cache kosong dan semua online gagal', () async {
      SharedPreferences.setMockInitialValues({});

      final mockClient = MockClient((request) async {
        return http.Response('Network Error', 503);
      });

      final service = FaskesService(client: mockClient);
      final result = await service.getNearbyFaskes(userLat, userLon);

      expect(result.isFailure, isTrue);
      expect(result.errorMessage, 'Gagal memuat data faskes. Periksa koneksi internet.');
      expect(result.data.isEmpty, isTrue);
    });

    test('Geoapify berhasil jika API key diberikan dan sumber sebelumnya gagal', () async {
      final mockGeoapifyResponse = jsonEncode({
        'features': [
          {
            'type': 'Feature',
            'properties': {
              'name': 'Klinik Geoapify Sehat',
              'formatted': 'Jl. Geoapify Sehat No. 12',
              'categories': ['healthcare.clinic'],
            },
            'geometry': {
              'type': 'Point',
              'coordinates': [113.7020, -8.1735],
            }
          }
        ]
      });

      final mockClient = MockClient((request) async {
        final url = request.url.toString();
        if (url.contains('overpass') || url.contains('nominatim')) {
          return http.Response('Failed', 500);
        }
        if (url.contains('geoapify.com')) {
          return http.Response(mockGeoapifyResponse, 200);
        }
        return http.Response('Not Found', 404);
      });

      final service = FaskesService(
        client: mockClient,
        geoapifyKey: 'dummy_geoapify_key',
      );

      final result = await service.getNearbyFaskes(userLat, userLon);

      expect(result.isSuccess, isTrue);
      expect(result.source, FaskesSource.geoapify);
      expect(result.data.length, 1);
      expect(result.data.first.nama, 'Klinik Geoapify Sehat');
    });
  });
}
