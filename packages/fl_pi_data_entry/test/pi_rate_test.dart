import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('quantizePiRatePointer supports half and full precision', () {
    expect(
      quantizePiRatePointer(
        index: 2,
        localDx: 4,
        cellWidth: 20,
        allowHalf: true,
      ),
      2.5,
    );
    expect(
      quantizePiRatePointer(
        index: 2,
        localDx: 16,
        cellWidth: 20,
        allowHalf: true,
      ),
      3.0,
    );
  });

  testWidgets('PiRate updates rating on tap and clears on repeat tap', (
    WidgetTester tester,
  ) async {
    double rating = 0;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: PiThemeScope(
          theme: PiTheme.light(),
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return PiRate(
                value: rating,
                showLabel: true,
                onChanged: (double v) => setState(() => rating = v),
              );
            },
          ),
        ),
      ),
    );

    final Finder thirdStar = find.byType(GestureDetector).at(2);
    await tester.tap(thirdStar);
    await tester.pump();
    expect(rating, 3.0);

    await tester.tap(thirdStar);
    await tester.pump();
    expect(rating, 0.0);
  });
}
