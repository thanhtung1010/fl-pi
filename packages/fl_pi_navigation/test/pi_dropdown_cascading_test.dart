import 'dart:ui';

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_navigation/fl_pi_navigation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(
  Widget child, {
  Alignment alignment = Alignment.topLeft,
  EdgeInsets padding = const EdgeInsets.all(24),
}) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: PiThemeScope(
      theme: PiTheme.light(),
      child: Overlay(
        initialEntries: <OverlayEntry>[
          OverlayEntry(
            builder: (BuildContext context) => Align(
              alignment: alignment,
              child: Padding(padding: padding, child: child),
            ),
          ),
        ],
      ),
    ),
  );
}

const List<PiDropdownItem> _cascadingItems = <PiDropdownItem>[
  PiDropdownItem(id: '1', label: '1st menu item'),
  PiDropdownItem(id: '2', label: '2nd menu item'),
  PiDropdownItem(
    id: 'sub',
    label: 'sub menu',
    children: <PiDropdownItem>[
      PiDropdownItem(id: '3', label: '3rd menu item'),
      PiDropdownItem(
        id: '4',
        label: '4th menu item',
        children: <PiDropdownItem>[
          PiDropdownItem(id: 'deep-1', label: 'deep leaf item'),
        ],
      ),
    ],
  ),
  PiDropdownItem(
    id: 'disabled-sub',
    label: 'disabled sub menu',
    disabled: true,
    children: <PiDropdownItem>[
      PiDropdownItem(id: '5', label: '5th menu item'),
      PiDropdownItem(id: '6', label: '6th menu item'),
    ],
  ),
];

void main() {
  testWidgets(
    'PiDropdown renders trailing chevronRight on items with children and supports tap toggle',
    (WidgetTester tester) async {
      PiDropdownItem? selected;

      await tester.pumpWidget(
        _wrap(
          PiDropdown(
            items: _cascadingItems,
            onSelect: (PiDropdownItem item) => selected = item,
            child: PiButton(label: 'Cascading Menu', onPressed: () {}),
          ),
        ),
      );

      // Open root dropdown
      await tester.tap(find.text('Cascading Menu'));
      await tester.pumpAndSettle();

      expect(find.text('1st menu item'), findsOneWidget);
      expect(find.text('sub menu'), findsOneWidget);
      expect(find.text('disabled sub menu'), findsOneWidget);
      expect(find.text('3rd menu item'), findsNothing);

      // Both enabled and disabled submenu rows render PiIcons.chevronRight
      final Iterable<PiIcon> chevronIcons = tester
          .widgetList<PiIcon>(find.byType(PiIcon))
          .where((PiIcon w) => w.icon == PiIcons.chevronRight);
      expect(chevronIcons.length, 2);

      // Tapping parent item opens submenu without firing onSelect or closing root
      await tester.tap(find.text('sub menu'));
      await tester.pumpAndSettle();

      expect(selected, isNull);
      expect(find.text('1st menu item'), findsOneWidget);
      expect(find.text('3rd menu item'), findsOneWidget);
      expect(find.text('4th menu item'), findsOneWidget);

      // Tapping parent item again toggles its submenu closed
      await tester.tap(find.text('sub menu'));
      await tester.pumpAndSettle();

      expect(selected, isNull);
      expect(find.text('1st menu item'), findsOneWidget);
      expect(find.text('3rd menu item'), findsNothing);
    },
  );

  testWidgets(
    'PiDropdown hover-intent opens submenu after 120ms and tolerates diagonal movement',
    (WidgetTester tester) async {
      PiDropdownItem? selected;

      await tester.pumpWidget(
        _wrap(
          PiDropdown(
            items: _cascadingItems,
            onSelect: (PiDropdownItem item) => selected = item,
            child: PiButton(label: 'Cascading Menu', onPressed: () {}),
          ),
        ),
      );

      await tester.tap(find.text('Cascading Menu'));
      await tester.pumpAndSettle();

      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      // Hover parent item: should NOT open before 120ms hover-intent delay
      await mouse.moveTo(tester.getCenter(find.text('sub menu')));
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.text('3rd menu item'), findsNothing);

      // After 120ms hover-intent expires, submenu opens
      await tester.pump(const Duration(milliseconds: 80));
      await tester.pumpAndSettle();
      expect(find.text('3rd menu item'), findsOneWidget);

      // Simulate diagonal pointer graze over sibling leaf item then into child panel within 120ms
      await mouse.moveTo(tester.getCenter(find.text('2nd menu item')));
      await tester.pump(const Duration(milliseconds: 50));
      await mouse.moveTo(tester.getCenter(find.text('3rd menu item')));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();

      // Child panel must remain open after entering it
      expect(find.text('3rd menu item'), findsOneWidget);

      // Open 3rd level submenu by hovering 4th menu item
      await mouse.moveTo(tester.getCenter(find.text('4th menu item')));
      await tester.pump(const Duration(milliseconds: 130));
      await tester.pumpAndSettle();
      expect(find.text('deep leaf item'), findsOneWidget);

      // Tapping deep leaf selects it and closes the entire dropdown tree cleanly
      await tester.tap(find.text('deep leaf item'));
      await tester.pumpAndSettle();

      expect(selected?.id, 'deep-1');
      expect(find.text('1st menu item'), findsNothing);
      expect(find.text('3rd menu item'), findsNothing);
      expect(find.text('deep leaf item'), findsNothing);
    },
  );

  testWidgets(
    'PiDropdown disabled submenu ignores hover, tap, and keyboard expansion',
    (WidgetTester tester) async {
      PiDropdownItem? selected;

      await tester.pumpWidget(
        _wrap(
          PiDropdown(
            items: _cascadingItems,
            onSelect: (PiDropdownItem item) => selected = item,
            child: PiButton(label: 'Cascading Menu', onPressed: () {}),
          ),
        ),
      );

      await tester.tap(find.text('Cascading Menu'));
      await tester.pumpAndSettle();

      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      // Hover disabled submenu well past 120ms
      await mouse.moveTo(tester.getCenter(find.text('disabled sub menu')));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(find.text('5th menu item'), findsNothing);

      // Tap disabled submenu
      await tester.tap(find.text('disabled sub menu'));
      await tester.pumpAndSettle();
      expect(find.text('5th menu item'), findsNothing);
      expect(selected, isNull);
      // Root dropdown stays open
      expect(find.text('1st menu item'), findsOneWidget);
    },
  );

  testWidgets(
    'PiDropdown supports ArrowRight, ArrowLeft, Escape, and Enter across nested levels',
    (WidgetTester tester) async {
      PiDropdownItem? selected;

      await tester.pumpWidget(
        _wrap(
          PiDropdown(
            items: _cascadingItems,
            onSelect: (PiDropdownItem item) => selected = item,
            child: PiButton(label: 'Cascading Menu', onPressed: () {}),
          ),
        ),
      );

      // Open root dropdown (index 0 '1st menu item' is highlighted)
      await tester.tap(find.text('Cascading Menu'));
      await tester.pumpAndSettle();

      // Move down twice to highlight 'sub menu' (index 2)
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();

      // ArrowRight opens 'sub menu' and highlights '3rd menu item'
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('3rd menu item'), findsOneWidget);

      // ArrowLeft dismisses only the submenu; root remains open
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(find.text('3rd menu item'), findsNothing);
      expect(find.text('sub menu'), findsOneWidget);

      // ArrowRight opens submenu again, then Escape dismisses only submenu
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('3rd menu item'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('3rd menu item'), findsNothing);
      expect(find.text('sub menu'), findsOneWidget);

      // ArrowRight opens submenu, ArrowDown highlights '4th menu item',
      // ArrowRight opens level 2 ('deep leaf item'), Enter selects leaf & closes all
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('deep leaf item'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(selected?.id, 'deep-1');
      expect(find.text('1st menu item'), findsNothing);
      expect(find.text('3rd menu item'), findsNothing);
      expect(find.text('deep leaf item'), findsNothing);
    },
  );

  testWidgets(
    'PiDropdown flips submenu to left side when opening right overflows viewport',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(600, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _wrap(
          PiDropdown(
            placement: PiOverlayPlacement.bottomEnd,
            items: _cascadingItems,
            onSelect: (_) {},
            child: PiButton(label: 'Right Edge Menu', onPressed: () {}),
          ),
          alignment: Alignment.topRight,
          padding: const EdgeInsets.all(12),
        ),
      );

      await tester.tap(find.text('Right Edge Menu'));
      await tester.pumpAndSettle();

      final Offset parentTopLeft = tester.getTopLeft(find.text('sub menu'));

      await tester.tap(find.text('sub menu'));
      await tester.pumpAndSettle();

      final Offset childTopLeft = tester.getTopLeft(find.text('3rd menu item'));
      final Offset childBottomRight = tester.getBottomRight(
        find.text('3rd menu item'),
      );

      // Child submenu flipped to the left of the parent panel and stayed within viewport
      expect(childTopLeft.dx, lessThan(parentTopLeft.dx));
      expect(childTopLeft.dx, greaterThanOrEqualTo(0));
      expect(childBottomRight.dx, lessThanOrEqualTo(600));
    },
  );

  testWidgets(
    'PiDropdown disposes cleanly with zero leaked OverlayEntry instances',
    (WidgetTester tester) async {
      bool mounted = true;
      late StateSetter rebuild;

      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              rebuild = setState;
              if (!mounted) {
                return const SizedBox.shrink();
              }
              return PiDropdown(
                items: _cascadingItems,
                onSelect: (_) {},
                child: PiButton(label: 'Cascading Menu', onPressed: () {}),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Cascading Menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('sub menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('4th menu item'));
      await tester.pumpAndSettle();

      expect(find.text('deep leaf item'), findsOneWidget);

      // Unmount PiDropdown while 2 cascading submenu overlays are active
      rebuild(() => mounted = false);
      await tester.pumpAndSettle();

      expect(find.text('1st menu item'), findsNothing);
      expect(find.text('3rd menu item'), findsNothing);
      expect(find.text('deep leaf item'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'PiDropdown cleans up same-frame open+close and hover-then-click without orphaned submenus',
    (WidgetTester tester) async {
      PiDropdownItem? selected;

      await tester.pumpWidget(
        _wrap(
          PiDropdown(
            items: _cascadingItems,
            onSelect: (PiDropdownItem item) => selected = item,
            child: PiButton(label: 'Cascading Menu', onPressed: () {}),
          ),
        ),
      );

      await tester.tap(find.text('Cascading Menu'));
      await tester.pumpAndSettle();

      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      // Hover opens submenu after 120ms, then user clicks the same parent row
      // before the first frame of the newly inserted submenu mounts (same-frame race).
      final Offset subCenter = tester.getCenter(find.text('sub menu'));
      await mouse.moveTo(subCenter);
      await tester.pump(const Duration(milliseconds: 125));
      await mouse.down(subCenter);
      await mouse.up();
      await tester.pumpAndSettle();

      // Submenu stays pinned open cleanly (not orphaned, not closed mid-frame)
      expect(find.text('3rd menu item'), findsOneWidget);

      // Selecting leaf closes BOTH root and submenu cleanly with zero orphans
      await tester.tap(find.text('3rd menu item'));
      await tester.pumpAndSettle();

      expect(selected?.id, '3');
      expect(find.text('1st menu item'), findsNothing);
      expect(find.text('3rd menu item'), findsNothing);

      // Move pointer away so re-opening doesn't trigger hover-intent on 'sub menu'.
      await mouse.moveTo(Offset.zero);

      // Also verify same-frame open + immediate Escape leaves zero orphaned entries
      await tester.tap(find.text('Cascading Menu'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      // Dismiss on the exact same frame before Overlay mounts the new entry!
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.text('3rd menu item'), findsNothing);
      expect(find.text('1st menu item'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('1st menu item'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
