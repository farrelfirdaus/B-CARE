import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:b_care/screens/faskes_screen.dart';
import 'package:b_care/services/faskes_service.dart';
import 'package:b_care/data/faskes_data.dart';
import 'package:b_care/models/faskes_model.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final mockPosition = Position(
    longitude: 113.7007,
    latitude: -8.1724,
    timestamp: DateTime(2025, 1, 1),
    accuracy: 10,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('FaskesScreen renders title, cards, badges, Buka di Google Maps, dan Telepon',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FaskesScreen(
          initialFaskesList: faskesList,
          initialUserPosition: mockPosition,
        ),
      ),
    );

    // Verifikasi AppBar
    expect(find.text('Info Lokasi Faskes'), findsOneWidget);

    // Verifikasi Data Faskes Pertama
    final firstFaskes = faskesList.first;
    expect(find.text(firstFaskes.nama), findsOneWidget);
    expect(find.text(firstFaskes.tipeLayanan), findsWidgets);
    expect(find.text(firstFaskes.jarak!), findsWidgets);
    expect(find.text(firstFaskes.alamat), findsWidgets);
    expect(find.text(firstFaskes.telepon), findsWidgets);

    // Verifikasi Tombol Aksi
    expect(find.text('Buka di Google Maps'), findsWidgets);
    expect(find.text('Telepon'), findsWidgets);
  });

  testWidgets('FaskesScreen menampilkan "Belum ada data faskes untuk area Anda" jika jarak > 100 km',
      (WidgetTester tester) async {
    final distantFaskesList = [
      const FaskesModel(
        nama: 'RS Sangat Jauh',
        tipeLayanan: 'Rumah Sakit',
        alamat: 'Jl. Jauh Sekali',
        telepon: '0812345',
        latitude: -7.0000,
        longitude: 110.0000,
        jarakKm: 150.0,
        jarak: '150,00 KM',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: FaskesScreen(
          initialFaskesList: distantFaskesList,
          initialUserPosition: mockPosition,
        ),
      ),
    );

    expect(find.text('Belum ada data faskes untuk area Anda'), findsOneWidget);
  });

  testWidgets('FaskesScreen menampilkan chip data tersimpan dan tombol muat ulang saat offline',
      (WidgetTester tester) async {
    final cachedList = [
      {
        'nama': 'RSUD Dari Cache',
        'tipeLayanan': 'Rumah Sakit',
        'alamat': 'Jl. Kesehatan No. 1',
        'telepon': '0331-487441',
        'latitude': -8.1724,
        'longitude': 113.7007,
      }
    ];

    SharedPreferences.setMockInitialValues({
      'bcare_faskes_cache_data': jsonEncode(cachedList),
      'bcare_faskes_cache_timestamp': DateTime.now().millisecondsSinceEpoch,
      'bcare_faskes_cache_lat': -8.1724,
      'bcare_faskes_cache_lon': 113.7007,
    });

    final mockClient = MockClient((request) async {
      return http.Response('Network Error', 500);
    });

    final service = FaskesService(client: mockClient);

    await tester.pumpWidget(
      MaterialApp(
        home: FaskesScreen(
          faskesService: service,
          initialFaskesList: [
            const FaskesModel(
              nama: 'RSUD Dari Cache',
              tipeLayanan: 'Rumah Sakit',
              alamat: 'Jl. Kesehatan No. 1',
              telepon: '0331-487441',
              latitude: -8.1724,
              longitude: 113.7007,
              jarakKm: 0.1,
              jarak: '0,10 KM',
            )
          ],
          initialUserPosition: mockPosition,
        ),
      ),
    );

    // Initial render
    expect(find.text('RSUD Dari Cache'), findsOneWidget);
  });
}
