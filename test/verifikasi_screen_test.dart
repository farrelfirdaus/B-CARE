import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:b_care/screens/verifikasi_screen.dart';

void main() {
  testWidgets(
      'VerifikasiScreen renders leaf pattern background and all UI elements',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: VerifikasiScreen(email: 'user@example.com'),
      ),
    );

    // Verify title and email
    expect(find.text('Verifikasi Email'), findsOneWidget);
    expect(
      find.textContaining('user@example.com', findRichText: true),
      findsOneWidget,
    );

    // Verify OTP boxes (6 text fields)
    expect(find.byType(TextField), findsNWidgets(6));

    // Verify Konfirmasi button and Kirim lagi
    expect(find.text('Konfirmasi'), findsOneWidget);
    expect(find.text('Kirim lagi'), findsOneWidget);

    // Verify background image asset
    final imageFinder = find.byWidgetPredicate((widget) {
      if (widget is Image && widget.image is AssetImage) {
        final asset = widget.image as AssetImage;
        return asset.assetName.contains('bg_leaf_pattern');
      }
      return false;
    });
    expect(imageFinder, findsOneWidget);

    // Verify Image has BoxFit.cover
    final imageWidget = tester.widget<Image>(imageFinder);
    expect(imageWidget.fit, BoxFit.cover);

    // Let the OTP notification timers complete to cleanly finish the test
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });
}
