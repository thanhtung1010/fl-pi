import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_calendar/fl_pi_calendar.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('piBuildMonthGrid always produces 42 cells starting on requested weekday', () {
    final List<DateTime> grid = piBuildMonthGrid(2026, 12);
    expect(grid.length, 42);
    expect(grid.first.weekday, DateTime.monday);
    expect(piFormatYmd(DateTime(2026, 12, 27)), '2026-12-27');
  });

  testWidgets('PiCalendar selects single dates and date ranges', (
    WidgetTester tester,
  ) async {
    PiDateRange range = const PiDateRange();

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: PiThemeScope(
          theme: PiTheme.light(),
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return PiCalendar(
                selectionMode: PiCalendarSelectionMode.range,
                selectedRange: range,
                onRangeSelected: (PiDateRange next) =>
                    setState(() => range = next),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('10').first);
    await tester.pump();
    expect(range.start?.day, 10);

    await tester.tap(find.text('15').first);
    await tester.pump();
    expect(range.end?.day, 15);
  });
}
