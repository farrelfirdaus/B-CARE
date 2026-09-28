import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:b_care/services/faskes_service.dart';

void main() {
  group('FaskesService Tests', () {
    final mockJsonResponse = jsonEncode({
      'elements': [
        {
          'type': 'node',
          'id': 12345,
          'lat': -8.1724,
          'lon': 113.7007,
          'tags': {
            'name': 'RSUD Dr. Soebandi',
            'amenity': 'hospital',
            'healthcare': 'hospital',
            'addr:street': 'Jl. Dr. Soebandi No.1',
            'addr:city': 'Jember',
            'phone': '0331-487441',
          },
        },
        {
          'type': 'way',
          'id': 67890,
          'center': {
            'lat': -8.1700,
            'lon': 113.7050,
          },
          'tags': {
            'name': 'Klinik Pratama Rawat Inap',
            'amenity': 'clinic',
            'phone': '08123456789',
          },
        },
      ],
    });

    test('getNearbyFaskes sends required User-Agent headers and parses elements', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.toString(), 'https://overpass-api.de/api/interpreter');
        expect(request.headers['User-Agent'], isNotEmpty);
        expect(request.headers['Accept'], '*/*');
        expect(request.bodyFields.containsKey('data'), isTrue);
        return http.Response(mockJsonResponse, 200);
      });

      final service = FaskesService(client: mockClient);
      final results = await service.getNearbyFaskes(-8.1724, 113.7007, radiusMeter: 5000);

      expect(results.length, 2);
      expect(results.first.nama, 'RSUD Dr. Soebandi');
      expect(results.first.tipeLayanan, 'Rumah Sakit');
      expect(results.first.alamat, 'Jl. Dr. Soebandi No.1, Jember');
      expect(results.first.telepon, '0331-487441');
      expect(results.first.latitude, -8.1724);
      expect(results.first.longitude, 113.7007);
      expect(results.first.jarakKm, closeTo(0.0, 0.05));

      expect(results.last.nama, 'Klinik Pratama Rawat Inap');
      expect(results.last.tipeLayanan, 'Klinik');
      expect(results.last.alamat, 'Alamat tidak tersedia');
      expect(results.last.telepon, '08123456789');
    });

    test('getNearbyFaskes falls back to next endpoint if first returns error (e.g. 406)', () async {
      int requestCount = 0;
      final requestedUrls = <String>[];

      final mockClient = MockClient((request) async {
        requestCount++;
        requestedUrls.add(request.url.toString());
        if (requestCount == 1) {
          // Endpoint 1 returns 406
          return http.Response('Not Acceptable', 406);
        }
        // Endpoint 2 succeeds with 200
        return http.Response(mockJsonResponse, 200);
      });

      final service = FaskesService(client: mockClient);
      final results = await service.getNearbyFaskes(-8.1724, 113.7007);

      expect(results.length, 2);
      expect(requestCount, 2);
      expect(requestedUrls[0], 'https://overpass-api.de/api/interpreter');
      expect(requestedUrls[1], 'https://overpass.kumi.systems/api/interpreter');
    });

    test('getNearbyFaskes handles empty elements correctly', () async {
      final emptyResponse = jsonEncode({
        'elements': [],
      });

      final mockClient = MockClient((request) async {
        return http.Response(emptyResponse, 200);
      });

      final service = FaskesService(client: mockClient);
      final results = await service.getNearbyFaskes(-8.1724, 113.7007);

      expect(results.isEmpty, isTrue);
    });

    test('getNearbyFaskes throws Exception when all endpoints fail', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Rate limit exceeded', 429);
      });

      final service = FaskesService(client: mockClient);
      expect(
        () => service.getNearbyFaskes(-8.1724, 113.7007),
        throwsA(isA<Exception>()),
      );
    });
  });
}
