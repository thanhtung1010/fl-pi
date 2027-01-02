import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_display/fl_pi_data_display.dart';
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
          key: UniqueKey(),
          initialEntries: <OverlayEntry>[
            OverlayEntry(
              builder: (BuildContext context) => Align(
                alignment: Alignment.topLeft,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: child,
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
  testWidgets('PiCarousel defaults transitionDuration to 450ms and navigates', (
    WidgetTester tester,
  ) async {
    int active = 0;
    const PiCarousel carousel = PiCarousel(
      items: <Widget>[Text('Slide 1'), Text('Slide 2')],
    );
    expect(carousel.transitionDuration, const Duration(milliseconds: 450));

    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 500,
          child: PiCarousel(
            items: const <Widget>[Text('Slide 1'), Text('Slide 2')],
            onPageChanged: (int i) => active = i,
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Next slide'));
    await tester.pumpAndSettle();
    expect(active, 1);
  });

  testWidgets(
    'PiTree suppresses single-row selection highlight when checkable is true',
    (WidgetTester tester) async {
      Set<String> checked = <String>{};
      Set<String> selected = <String>{'leaf'};

      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 360,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return PiTree(
                  checkable: true,
                  defaultExpandAll: true,
                  selectedKeys: selected,
                  checkedKeys: checked,
                  onSelect: (Set<String> s) => setState(() => selected = s),
                  onCheck: (Set<String> c) => setState(() => checked = c),
                  nodes: const <PiTreeNode>[
                    PiTreeNode(
                      key: 'root',
                      label: 'Root',
                      children: <PiTreeNode>[
                        PiTreeNode(key: 'leaf', label: 'Leaf Item'),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );

      final Semantics leafSemantics = tester.widget<Semantics>(
        find
            .ancestor(
              of: find.text('Leaf Item'),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(leafSemantics.properties.selected, isNull);

      await tester.tap(find.text('Leaf Item'));
      await tester.pumpAndSettle();
      expect(checked.contains('leaf'), isTrue);
    },
  );

  testWidgets(
    'PiPagination adapts across lg, md, and sm while keeping total info visible',
    (WidgetTester tester) async {
      // md breakpoint (760px): < Prev 2/10 Next >
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 760,
            child: PiPagination(
              currentPage: 2,
              totalItems: 100,
              pageSize: 10,
              onPageChanged: (_) {},
            ),
          ),
          viewport: const Size(800, 600),
        ),
      );
      expect(find.text('Showing 11–20 of 100'), findsOneWidget);
      expect(find.text('Prev'), findsOneWidget);
      expect(find.text('2/10'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);

      // sm breakpoint (340px): < 2/10 > (no Prev/Next words) + total still visible
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 340,
            child: PiPagination(
              currentPage: 2,
              totalItems: 100,
              pageSize: 10,
              onPageChanged: (_) {},
            ),
          ),
          viewport: const Size(375, 812),
        ),
      );
      expect(find.text('Showing 11–20 of 100'), findsOneWidget);
      expect(find.text('Prev'), findsNothing);
      expect(find.text('2/10'), findsOneWidget);
      expect(find.text('Next'), findsNothing);
    },
  );

  testWidgets('PiSchedule emits full ISO 8601 strings by default on navigation', (
    WidgetTester tester,
  ) async {
    String? emittedDate;
    final RegExp isoRegex = RegExp(
      r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}[+-]\d{2}:\d{2}$',
    );

    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 760,
          child: PiSchedule(
            events: const <PiScheduleEvent>[],
            initialDateString: '2026-05-10',
            gridHeight: 280,
            onDateChanged: (String iso) => emittedDate = iso,
          ),
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('Next'));
    await tester.pumpAndSettle();

    expect(emittedDate, isNotNull);
    expect(isoRegex.hasMatch(emittedDate!), isTrue);
  });
}
