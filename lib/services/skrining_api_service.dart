import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

/// Alamat server backend Flask.
/// Dapat di-override saat menjalankan aplikasi menggunakan:
/// `--dart-define=API_URL=http://<IP_LAPTOP>:8000`
const String kBaseUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://10.0.2.2:8000',
);

/// Exception khusus untuk kesalahan komunikasi dengan API skrining.
class SkriningApiException implements Exception {
  final String message;
  const SkriningApiException(this.message);

  @override
  String toString() => message;
}

/// Service untuk menghubungkan skrining B-Care dengan model prediksi backend Flask.
class SkriningApiService {
  static http.Client? defaultClient;
  final http.Client _client;

  SkriningApiService({http.Client? client})
      : _client = client ?? defaultClient ?? http.Client();

  /// Mengirimkan 13 data skrining ke endpoint `/prediksi` backend Flask.
  /// Mengembalikan nilai `hasil_kode`: 0 (Stadium Awal) atau 1 (Stadium Lanjut).
  Future<int> prediksi(Map<String, dynamic> data) async {
    final uri = Uri.parse('$kBaseUrl/prediksi');

    http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 15));
    } on SocketException catch (e) {
      throw SkriningApiException(
        'Tidak dapat terhubung ke server ($kBaseUrl). '
        'Pastikan koneksi internet dan server backend aktif. (${e.message})',
      );
    } on http.ClientException catch (e) {
      throw SkriningApiException(
        'Gagal berkomunikasi dengan server ($kBaseUrl): ${e.message}',
      );
    } on TimeoutException {
      throw const SkriningApiException(
        'Waktu koneksi habis (timeout 15 detik). Server tidak merespons.',
      );
    } catch (e) {
      throw SkriningApiException(
        'Terjadi kesalahan koneksi saat menghubungi server: $e',
      );
    }

    if (response.statusCode != 200) {
      throw SkriningApiException(
        'Server mengembalikan kode status ${response.statusCode}: ${response.body}',
      );
    }

    try {
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const SkriningApiException(
          'Format respon server tidak valid (bukan JSON object).',
        );
      }

      if (!decoded.containsKey('hasil_kode')) {
        throw const SkriningApiException(
          'Respon server tidak memuat data "hasil_kode".',
        );
      }

      final rawHasil = decoded['hasil_kode'];
      int? hasilKode;
      if (rawHasil is int) {
        hasilKode = rawHasil;
      } else if (rawHasil is num) {
        hasilKode = rawHasil.toInt();
      } else if (rawHasil is String) {
        hasilKode = int.tryParse(rawHasil);
      }

      if (hasilKode == null || (hasilKode != 0 && hasilKode != 1)) {
        throw SkriningApiException(
          'Nilai "hasil_kode" dari server tidak valid: $rawHasil. Harus bernilai 0 atau 1.',
        );
      }

      return hasilKode;
    } on FormatException {
      throw SkriningApiException(
        'Gagal memproses respon dari server: respon bukan format JSON yang valid.',
      );
    }
  }
}
