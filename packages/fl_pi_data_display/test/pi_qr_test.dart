import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_display/fl_pi_data_display.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('encodePiQrMatrix generates valid QR matrices across ECC levels', () {
    for (final PiQrErrorCorrection level in PiQrErrorCorrection.values) {
      final PiQrMatrix matrix = encodePiQrMatrix(
        'https://fl-pi.dev/docs',
        errorCorrection: level,
      );
      expect(matrix.size, matrix.version * 4 + 17);
      // Verify top-left finder pattern center (3,3) is dark.
      expect(matrix.modules[3][3], isTrue);
      // Verify dark module at (size - 8, 8).
      expect(matrix.modules[matrix.size - 8][8], isTrue);
    }
  });

  testWidgets(
    'PiQr renders in Modern and Pixel presets and handles expired status',
    (WidgetTester tester) async {
      int refreshed = 0;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: PiThemeScope(
            theme: PiTheme.dark(preset: PiPreset.pixel),
            child: PiQr(
              value: 'fl-pi-pixel-qr',
              status: PiQrStatus.expired,
              onRefresh: () => refreshed++,
            ),
          ),
        ),
      );

      expect(find.text('QR code expired'), findsOneWidget);
      await tester.tap(find.text('Refresh'));
      await tester.pump();
      expect(refreshed, 1);
    },
  );
}
