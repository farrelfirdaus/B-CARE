import 'package:b_care/widgets/dialog_lengkapi_identitas.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Dialog Lengkapi Identitas Tests', () {
    testWidgets('renders properly without overflow on narrow 360dp screen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showDialogLengkapiIdentitas(context),
                child: const Text('Open Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Lengkapi identitas terlebih dahulu'), findsOneWidget);
      expect(
        find.text(
          'Untuk dapat melanjutkan skrining risiko kanker payudara, Anda wajib melengkapi data identitas (NIK, tanggal lahir, jenis kelamin, alamat, dan nomor handphone).',
        ),
        findsOneWidget,
      );
      expect(find.text('Lengkapi sekarang'), findsOneWidget);
      expect(find.byTooltip('Tutup'), findsOneWidget);

      // Verify no RenderFlex overflow
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders properly with large text scale factor 1.3 without overflow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              textScaler: TextScaler.linear(1.3),
            ),
            child: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => showDialogLengkapiIdentitas(context),
                  child: const Text('Open Dialog'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Lengkapi identitas terlebih dahulu'), findsOneWidget);
      expect(find.text('Lengkapi sekarang'), findsOneWidget);
      expect(find.byTooltip('Tutup'), findsOneWidget);

      // No overflow exception
      expect(tester.takeException(), isNull);
    });

    testWidgets('tapping close X button dismisses the dialog',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showDialogLengkapiIdentitas(context),
                child: const Text('Open Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Lengkapi identitas terlebih dahulu'), findsOneWidget);

      // Tap close button
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();

      // Dialog dismissed
      expect(find.text('Lengkapi identitas terlebih dahulu'), findsNothing);
    });
  });
}
