import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:b_care/screens/sadari_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SadariScreen renders header, headline, description and video cards', (tester) async {
    // Set a phone-like viewport
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: SadariScreen(),
      ),
    );
    await tester.pump();

    // Verify header title
    expect(find.text('SADARI'), findsOneWidget);

    // Verify back icon (chevron_left_rounded dari EdukasiAppBar)
    expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);

    // Verify headline with exact spacing
    expect(find.text('Sayangi Dirimu dengan SADARI !'), findsOneWidget);

    // Verify description
    expect(
      find.text('Pelajari cara melakukan pemeriksaan payudara sendiri dengan benar lewat video panduan berikut'),
      findsOneWidget,
    );

    // Verify play icons in thumbnails
    expect(find.byIcon(Icons.play_arrow), findsNWidgets(2));
  });
}
