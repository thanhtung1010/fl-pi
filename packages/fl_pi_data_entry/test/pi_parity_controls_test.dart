import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, {Size viewport = const Size(1280, 800)}) {
  return MediaQuery(
    data: MediaQueryData(size: viewport),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: PiThemeScope(
        theme: PiTheme.light(),
        child: Overlay(
          initialEntries: <OverlayEntry>[
            OverlayEntry(
              builder: (BuildContext context) => Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(width: 360, child: child),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  group('Exact 40.0px md Control Heights', () {
    testWidgets('single-line controls measure exactly 40.0px for md', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const PiInput(key: Key('h-input'), placeholder: 'Input'),
                PiInputNumber(
                  key: const Key('h-number'),
                  value: 1,
                  onChanged: (_) {},
                ),
                const PiCurrencyInput(key: Key('h-currency'), value: 1000),
                PiSelect<String>(
                  key: const Key('h-select'),
                  options: const <PiSelectOption<String>>[
                    PiSelectOption<String>(value: 'a', label: 'Alpha'),
                  ],
                  onChanged: (_) {},
                ),
                const PiAutocomplete(
                  key: Key('h-auto'),
                  options: <PiAutocompleteOption>[
                    PiAutocompleteOption(value: 'one'),
                  ],
                ),
                const PiTreeSelect(
                  key: Key('h-tree-select'),
                  nodes: <PiTreeSelectNode>[
                    PiTreeSelectNode(key: 'n1', label: 'Node 1'),
                  ],
                ),
                const PiDatePicker(key: Key('h-date')),
                const PiDateRangePicker(key: Key('h-range')),
                const PiTimePicker(key: Key('h-time')),
                PiColorPicker(
                  key: const Key('h-color'),
                  value: const Color(0xFF6622CC),
                  onChanged: (_) {},
                ),
                PiTagInput(
                  key: const Key('h-tags'),
                  values: const <String>['fl-pi'],
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      );

      for (final String k in const <String>[
        'h-input',
        'h-number',
        'h-currency',
        'h-select',
        'h-auto',
        'h-tree-select',
        'h-date',
        'h-range',
        'h-time',
        'h-color',
      ]) {
        expect(
          tester.getSize(find.byKey(Key(k))).height,
          40.0,
          reason: '$k must measure exactly 40.0px in md size',
        );
      }
      expect(
        tester.getSize(find.byKey(const Key('h-tags'))).height,
        greaterThanOrEqualTo(40.0),
      );
    });
  });

  group('ISO 8601 Date, DateRange & Time Pickers', () {
    final RegExp isoRegex = RegExp(
      r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}[+-]\d{2}:\d{2}$',
    );

    testWidgets('PiDatePicker emits full ISO 8601 by default and displays YYYY-MM-DD', (
      WidgetTester tester,
    ) async {
      String? emitted;
      await tester.pumpWidget(
        _wrap(
          PiDatePicker(
            value: '2026-05-10',
            onChanged: (String? v) => emitted = v,
          ),
        ),
      );

      final EditableText field = tester.widget<EditableText>(
        find.byType(EditableText),
      );
      expect(field.controller.text, '2026-05-10');

      await tester.tap(find.byType(PiDatePicker));
      await tester.pumpAndSettle();

      await tester.tap(find.text('15').first);
      await tester.pumpAndSettle();

      expect(emitted, isNotNull);
      expect(isoRegex.hasMatch(emitted!), isTrue);
      expect(emitted!.startsWith('2026-05-15T'), isTrue);
    });

    testWidgets(
      'PiDateRangePicker renders 2 calendar icons on >= md, 1 on < md, arrow-right icon, and auto-closes on range complete',
      (WidgetTester tester) async {
        PiDateRangeValue? lastRange;

        // Desktop (>= 768px): 2 calendar icons + arrow-right separator
        await tester.pumpWidget(
          _wrap(
            PiDateRangePicker(
              value: const PiDateRangeValue(
                start: '2026-05-01',
                end: '2026-06-05',
              ),
              onChanged: (PiDateRangeValue r) => lastRange = r,
            ),
            viewport: const Size(1280, 800),
          ),
        );

        final Iterable<PiIcon> desktopIcons = tester.widgetList<PiIcon>(
          find.byType(PiIcon),
        );
        expect(
          desktopIcons.where((PiIcon i) => i.icon == PiIcons.calendar).length,
          2,
        );
        expect(
          desktopIcons.where((PiIcon i) => i.icon == PiIcons.arrowRight).length,
          1,
        );

        // Open dual calendar and complete a range selection -> auto-closes
        await tester.tap(find.byType(PiDateRangePicker));
        await tester.pumpAndSettle();
        expect(find.text('May 2026'), findsOneWidget);
        expect(find.text('Jun 2026'), findsOneWidget);

        // Select start (10) then end (14) -> auto-closes and emits ISO 8601
        await tester.tap(find.text('10').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('14').first);
        await tester.pumpAndSettle();

        expect(lastRange, isNotNull);
        expect(isoRegex.hasMatch(lastRange!.start!), isTrue);
        expect(isoRegex.hasMatch(lastRange!.end!), isTrue);
        expect(find.text('May 2026'), findsNothing);

        // Mobile (< 768px): only 1 leading calendar icon
        await tester.pumpWidget(
          _wrap(
            const PiDateRangePicker(),
            viewport: const Size(375, 812),
          ),
        );
        final Iterable<PiIcon> mobileIcons = tester.widgetList<PiIcon>(
          find.byType(PiIcon),
        );
        expect(
          mobileIcons.where((PiIcon i) => i.icon == PiIcons.calendar).length,
          1,
        );
      },
    );

    testWidgets('PiTimePicker emits full ISO 8601 by default with readable HH:mm display', (
      WidgetTester tester,
    ) async {
      final String initialIso = formatIsoWithOffset(
        DateTime(2026, 5, 10, 9, 15),
      );
      String? emitted;
      await tester.pumpWidget(
        _wrap(
          PiTimePicker(
            value: initialIso,
            onChanged: (String? v) => emitted = v,
          ),
        ),
      );

      expect(find.text('09:15'), findsOneWidget);

      await tester.tap(find.byType(PiTimePicker));
      await tester.pumpAndSettle();

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(emitted, isNotNull);
      expect(isoRegex.hasMatch(emitted!), isTrue);
      expect(emitted!.startsWith('2026-05-10T09:15:00'), isTrue);
    });
  });

  group('PiTreeSelect allowSelectParent & Collapse Stability', () {
    const List<PiTreeSelectNode> tree = <PiTreeSelectNode>[
      PiTreeSelectNode(
        key: 'parent',
        label: 'Parent Group',
        children: <PiTreeSelectNode>[
          PiTreeSelectNode(key: 'child-1', label: 'Child Leaf'),
        ],
      ),
    ];

    testWidgets(
      'default allowSelectParent: false toggles parent collapse/expand instead of selecting',
      (WidgetTester tester) async {
        String? selected;
        await tester.pumpWidget(
          _wrap(
            PiTreeSelect(
              nodes: tree,
              defaultExpandAll: true,
              value: selected,
              onChanged: (String? k) => selected = k,
            ),
          ),
        );

        await tester.tap(find.byType(PiTreeSelect));
        await tester.pumpAndSettle();

        // Initially expanded via defaultExpandAll
        expect(find.text('Child Leaf'), findsOneWidget);

        // Tapping parent node collapses it and does NOT select 'parent'
        await tester.tap(find.text('Parent Group'));
        await tester.pumpAndSettle();
        expect(selected, isNull);
        expect(find.text('Child Leaf'), findsNothing);

        // Tapping parent again expands it back
        await tester.tap(find.text('Parent Group'));
        await tester.pumpAndSettle();
        expect(find.text('Child Leaf'), findsOneWidget);

        // Tapping leaf selects it
        await tester.tap(find.text('Child Leaf'));
        await tester.pumpAndSettle();
        expect(selected, 'child-1');
      },
    );

    testWidgets('allowSelectParent: true allows selecting parent node', (
      WidgetTester tester,
    ) async {
      String? selected;
      await tester.pumpWidget(
        _wrap(
          PiTreeSelect(
            nodes: tree,
            allowSelectParent: true,
            value: selected,
            onChanged: (String? k) => selected = k,
          ),
        ),
      );

      await tester.tap(find.byType(PiTreeSelect));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Parent Group'));
      await tester.pumpAndSettle();
      expect(selected, 'parent');
    });
  });
}
