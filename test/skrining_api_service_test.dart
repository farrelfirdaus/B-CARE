import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:b_care/services/skrining_api_service.dart';

class MockClient extends http.BaseClient {
  final Future<http.Response> Function(http.Request request) _handler;

  MockClient(this._handler);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await _handler(request as http.Request);
    return http.StreamedResponse(
      Stream.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
    );
  }
}

void main() {
  group('SkriningApiService Unit Tests', () {
    final sampleData = <String, dynamic>{
      'imt': 22.5,
      'usia': 28,
      'riwayat_keluarga': 'Ya',
      'riwayat_payudara_sebelumnya': 'Tidak',
      'nyeri_payudara': 'Tidak',
      'benjolan_payudara': 'Ya',
      'benjolan_ketiak': 'Tidak',
      'perubahan_bentuk_ukuran': 'Tidak',
      'cairan_puting': 'Tidak',
      'perubahan_puting': 'Tidak',
      'kelainan_kulit': 'Tidak',
      'status_lokalis': 'Unilateral',
      'ukuran_tumor': '<=2',
    };

    test('Mengembalikan hasil_kode 0 jika server membalas hasil_kode: 0',
        () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/prediksi');
        expect(request.headers['Content-Type'], 'application/json');
        final decoded = jsonDecode(request.body);
        expect(decoded['imt'], 22.5);
        expect(decoded['usia'], 28);
        return http.Response(jsonEncode({'hasil_kode': 0}), 200);
      });

      final service = SkriningApiService(client: client);
      final hasil = await service.prediksi(sampleData);
      expect(hasil, equals(0));
    });

    test('Mengembalikan hasil_kode 1 jika server membalas hasil_kode: 1',
        () async {
      final client = MockClient((request) async {
        return http.Response(jsonEncode({'hasil_kode': 1}), 200);
      });

      final service = SkriningApiService(client: client);
      final hasil = await service.prediksi(sampleData);
      expect(hasil, equals(1));
    });

    test('Melempar SkriningApiException jika status code bukan 200', () async {
      final client = MockClient((request) async {
        return http.Response('Internal Server Error', 500);
      });

      final service = SkriningApiService(client: client);
      expect(
        () => service.prediksi(sampleData),
        throwsA(isA<SkriningApiException>()),
      );
    });

    test('Melempar SkriningApiException jika response tidak ada hasil_kode',
        () async {
      final client = MockClient((request) async {
        return http.Response(jsonEncode({'status': 'ok'}), 200);
      });

      final service = SkriningApiService(client: client);
      expect(
        () => service.prediksi(sampleData),
        throwsA(isA<SkriningApiException>()),
      );
    });
  });
}
