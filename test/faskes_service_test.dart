import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:b_care/services/faskes_service.dart';

void main() {
  group('FaskesService Overpass API Parsing Test', () {
    test('getNearbyFaskes successfully parses node and way elements and calculates distances', () async {
      final mockJsonResponse = jsonEncode({
        'version': 0.6,
        'generator': 'Overpass API',
        'elements': [
          {
            'type': 'node',
            'id': 1001,
            'lat': -8.1724,
            'lon': 113.7007,
            'tags': {
              'amenity': 'hospital',
              'name': 'RSUD dr. Soebandi',
              'addr:street': 'Jl. Dr. Soebandi No.1',
              'addr:city': 'Jember',
              'phone': '0331-487441',
            }
          },
          {
            'type': 'way',
            'id': 2001,
            'center': {
              'lat': -8.1633,
              'lon': 113.7145,
            },
            'tags': {
              'amenity': 'clinic',
              'name': 'Klinik Rawat Inap Sehat',
              'healthcare': 'clinic',
            }
          },
          {
            'type': 'node',
            'id': 1002,
            'lat': -8.1800,
            'lon': 113.6900,
            'tags': {
              'amenity': 'hospital',
              // No name tag, should fallback
            }
          }
        ]
      });

      final mockClient = MockClient((request) async {
        expect(request.url.toString(), 'https://overpass-api.de/api/interpreter');
        expect(request.bodyFields.containsKey('data'), isTrue);
        return http.Response(mockJsonResponse, 200, headers: {
          'content-type': 'application/json; charset=utf-8',
        });
      });

      final service = FaskesService(client: mockClient);
      final results = await service.getNearbyFaskes(-8.1700, 113.7000);

      expect(results.length, 3);

      // Verify RSUD dr. Soebandi
      final rs = results.firstWhere((e) => e.nama == 'RSUD dr. Soebandi');
      expect(rs.tipeLayanan, 'Rumah Sakit');
      expect(rs.alamat, 'Jl. Dr. Soebandi No.1, Jember');
      expect(rs.telepon, '0331-487441');
      expect(rs.jarakKm, isNotNull);
      expect(rs.latitude, -8.1724);
      expect(rs.longitude, 113.7007);

      // Verify Way clinic
      final clinic = results.firstWhere((e) => e.nama == 'Klinik Rawat Inap Sehat');
      expect(clinic.tipeLayanan, 'Clinic');
      expect(clinic.alamat, 'Alamat tidak tersedia');
      expect(clinic.telepon, '-');
      expect(clinic.latitude, -8.1633);
      expect(clinic.longitude, 113.7145);

      // Verify fallback name
      final unnamed = results.firstWhere((e) => e.nama == 'Fasilitas Kesehatan');
      expect(unnamed.tipeLayanan, 'Rumah Sakit');
      expect(unnamed.alamat, 'Alamat tidak tersedia');

      // Verify distance ascending sorting
      for (int i = 0; i < results.length - 1; i++) {
        expect(results[i].jarakKm! <= results[i + 1].jarakKm!, isTrue);
      }
    });

    test('getNearbyFaskes handles server error response', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Rate limit exceeded', 429);
      });

      final service = FaskesService(client: mockClient);
      expect(
        () async => await service.getNearbyFaskes(-8.1700, 113.7000),
        throwsA(isA<Exception>()),
      );
    });
  });
}
