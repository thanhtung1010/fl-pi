import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_display/fl_pi_data_display.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('PiWatermark overlays child without blocking pointer events', (
    WidgetTester tester,
  ) async {
    int taps = 0;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: PiThemeScope(
          theme: PiTheme.light(),
          child: PiWatermark(
            lines: const <String>['fl-pi', 'Internal Draft'],
            child: SizedBox(
              width: 300,
              height: 160,
              child: Center(
                child: PiButton(
                  label: 'Clickable Underneath',
                  onPressed: () => taps++,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Clickable Underneath'));
    await tester.pump();
    expect(taps, 1);
  });
}
