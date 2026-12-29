import 'package:fl_pi/fl_pi.dart';
import 'package:fl_pi_docs/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'PiDocsApp supports Docs & Widgets tabs, Settings popover, PiMenu sidebar, PiDemoBox, and Cmd+K',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const PiDocsApp());
      await tester.pumpAndSettle();

      // Default lands on Docs > Overview with Widget terminology
      expect(find.text('Overview'), findsAtLeastNWidgets(1));
      expect(find.text('Getting Started'), findsAtLeastNWidgets(1));
      expect(find.text('Docs'), findsOneWidget);
      expect(find.text('Widgets'), findsOneWidget);
      expect(find.text('Explore Widgets'), findsOneWidget);
      expect(find.text('Widget Catalog'), findsOneWidget);
      expect(find.byType(PiMenu), findsOneWidget);

      // Verify old Component labels & top sidebar summary header are removed
      expect(find.text('Components'), findsNothing);
      expect(find.text('COMPONENTS (53)'), findsNothing);
      expect(find.text('WIDGETS (53)'), findsNothing);

      // Open Settings popover and switch to Dark, Compact, and Pixel
      await tester.tap(find.bySemanticsLabel('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('THEME'), findsOneWidget);
      expect(find.text('DENSITY'), findsOneWidget);
      expect(find.text('PRESET'), findsOneWidget);

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Compact'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pixel'));
      await tester.pumpAndSettle();

      // Switch back to Light + Default, then close Settings popover
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Default'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Settings').first);
      await tester.pumpAndSettle();

      // Collapse desktop sidebar to icon rail and expand back
      await tester.tap(find.bySemanticsLabel('Toggle navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Toggle navigation menu'));
      await tester.pumpAndSettle();

      // Navigate Docs pages via PiMenu
      await tester.tap(find.text('Theme & Density').first);
      await tester.pumpAndSettle();
      expect(find.text('Live Theme & Density Playground'), findsOneWidget);

      await tester.tap(find.text('Localization (i18n)').first);
      await tester.pumpAndSettle();
      expect(
        find.text('Live Language & Currency Locale Preview'),
        findsOneWidget,
      );

      await tester.tap(find.text('Changelog').first);
      await tester.pumpAndSettle();
      expect(find.text('v0.1.0'), findsAtLeastNWidgets(1));

      // Switch to Widgets top-level tab
      await tester.tap(find.text('Widgets'));
      await tester.pumpAndSettle();
      expect(find.text('Semantic Variants'), findsOneWidget);
      expect(find.text('COMPONENTS (53)'), findsNothing);
      expect(find.text('WIDGETS (53)'), findsNothing);

      // Expand Dart Code inside PiDemoBox on Button page
      await tester.tap(find.text('Dart Code').first);
      await tester.pumpAndSettle();
      expect(find.text('Hide Code'), findsAtLeastNWidgets(1));

      // Navigate to Currency Input individual page via PiMenu sidebar
      final Finder currencyNav = find.text('Currency Input').first;
      await tester.scrollUntilVisible(
        currencyNav,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(currencyNav);
      await tester.pumpAndSettle();
      expect(
        find.text('VND, USD & EUR Presets (Input vs Blur Formatting)'),
        findsOneWidget,
      );

      // Open global Cmd+K palette and search for QR Code
      await tester.tap(find.text('⌘K').first);
      await tester.pumpAndSettle();
      expect(find.text('Search docs & widgets...'), findsOneWidget);
      await tester.enterText(find.byType(EditableText).last, 'QR Code');
      await tester.pumpAndSettle();
      await tester.tap(find.text('QR Code').last);
      await tester.pumpAndSettle();
      expect(
        find.text('Interactive QR Matrix & Status Overlays'),
        findsOneWidget,
      );
    },
  );

  testWidgets('PiDocsApp renders cleanly in all 4 Light/Dark × Modern/Pixel modes', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PiDocsApp());
    await tester.pumpAndSettle();

    // Open Settings popover and cycle all 4 theme combinations
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();

    // 1. Light + Modern (initial) -> Dark + Modern
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    // 2. Dark + Pixel
    await tester.tap(find.text('Pixel'));
    await tester.pumpAndSettle();

    // 3. Light + Pixel
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();

    // 4. Light + Modern via Reset
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('PiDocsApp renders cleanly at Mobile 390x844 with zero overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PiDocsApp());
    await tester.pumpAndSettle();

    expect(find.text('fl-pi'), findsOneWidget);

    // Open mobile drawer and switch to Widgets tab via PiSegmented
    await tester.tap(find.bySemanticsLabel('Toggle navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Widgets'));
    await tester.pumpAndSettle();
    expect(find.text('Semantic Variants'), findsOneWidget);

    // Open Settings popover on mobile and toggle Dark + Pixel
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pixel'));
    await tester.pumpAndSettle();
  });
}
