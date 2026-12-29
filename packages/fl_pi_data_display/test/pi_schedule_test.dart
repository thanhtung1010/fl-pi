import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_display/fl_pi_data_display.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'piLayoutDayEvents packs overlapping events into side-by-side columns',
    () {
      final DateTime day = DateTime(2026, 12, 27);
      final List<PiScheduleEventLayout> layouts = piLayoutDayEvents(
        day: day,
        startHour: 8,
        endHour: 18,
        events: <PiScheduleEvent>[
          PiScheduleEvent(
            id: '1',
            title: 'Design Sync',
            start: DateTime(2026, 12, 27, 9, 0),
            end: DateTime(2026, 12, 27, 11, 0),
          ),
          PiScheduleEvent(
            id: '2',
            title: 'Token Review',
            start: DateTime(2026, 12, 27, 10, 0),
            end: DateTime(2026, 12, 27, 11, 30),
          ),
        ],
      );

      expect(layouts.length, 2);
      expect(layouts[0].totalColumns, 2);
      expect(layouts[0].column, 0);
      expect(layouts[1].column, 1);
    },
  );

  testWidgets('PiSchedule renders events and invokes onEventTap', (
    WidgetTester tester,
  ) async {
    PiScheduleEvent? tapped;
    final DateTime day = DateTime(2026, 12, 27);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: PiThemeScope(
          theme: PiTheme.light(),
          child: PiSchedule(
            initialDate: day,
            initialView: PiScheduleView.day,
            showCurrentTime: false,
            onEventTap: (PiScheduleEvent ev) => tapped = ev,
            events: <PiScheduleEvent>[
              PiScheduleEvent(
                id: 'a',
                title: 'Sprint Kickoff',
                start: DateTime(2026, 12, 27, 9, 0),
                end: DateTime(2026, 12, 27, 10, 0),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Sprint Kickoff'));
    await tester.pump();
    expect(tapped?.id, 'a');
  });
}
