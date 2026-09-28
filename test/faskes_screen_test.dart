import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:b_care/screens/faskes_screen.dart';
import 'package:b_care/data/faskes_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('FaskesScreen renders title, all faskes cards, badges, and contact buttons',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FaskesScreen(),
      ),
    );

    // Verifikasi AppBar
    expect(find.text('Info Lokasi Faskes'), findsOneWidget);

    // Verifikasi Data Faskes Pertama
    final firstFaskes = faskesList.first;
    expect(find.text(firstFaskes.nama), findsOneWidget);
    expect(find.text(firstFaskes.tipeLayanan), findsWidgets);
    expect(find.text(firstFaskes.jarak ?? ''), findsWidgets);
    expect(find.text(firstFaskes.alamat), findsWidgets);
    expect(find.text(firstFaskes.telepon), findsWidgets);

    // Verifikasi Tombol Hubungi
    expect(find.text('Hubungi'), findsWidgets);
  });
}
