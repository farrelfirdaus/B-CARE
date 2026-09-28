import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:b_care/screens/faskes_screen.dart';
import 'package:b_care/data/faskes_data.dart';

import 'package:geolocator/geolocator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('FaskesScreen renders title, all faskes cards, badges, and contact buttons',
      (WidgetTester tester) async {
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

    // Verifikasi Tombol Hubungi
    expect(find.text('Hubungi'), findsWidgets);
  });
}
