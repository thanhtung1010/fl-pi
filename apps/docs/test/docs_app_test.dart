import 'package:fl_pi_docs/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'PiDocsApp supports Docs & Components tabs, individual pages, PiDemoBox, and Cmd+K',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const PiDocsApp());
      await tester.pumpAndSettle();

      // Default lands on Docs > Overview
      expect(find.text('Overview'), findsAtLeastNWidgets(1));
      expect(find.text('Getting Started'), findsAtLeastNWidgets(1));
      expect(find.text('Docs'), findsOneWidget);
      expect(find.text('Components'), findsOneWidget);

      // Switch to Dark & Pixel
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pixel'));
      await tester.pumpAndSettle();

      // Navigate Docs pages
      await tester.tap(find.text('Theme & Density').first);
      await tester.pumpAndSettle();
      expect(find.text('Live Theme & Density Playground'), findsOneWidget);

      await tester.tap(find.text('Localization (i18n)').first);
      await tester.pumpAndSettle();
      expect(find.text('Live Language & Currency Locale Preview'), findsOneWidget);

      await tester.tap(find.text('Changelog').first);
      await tester.pumpAndSettle();
      expect(find.text('v0.1.0'), findsAtLeastNWidgets(1));

      // Switch to Components top-level tab
      await tester.tap(find.text('Components'));
      await tester.pumpAndSettle();
      expect(find.text('Semantic Variants'), findsOneWidget);

      // Expand Dart Code inside PiDemoBox on Button page
      await tester.tap(find.text('Dart Code').first);
      await tester.pumpAndSettle();
      expect(find.text('Hide Code'), findsAtLeastNWidgets(1));

      // Navigate to Currency Input individual page via sidebar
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
      await tester.tap(find.text('⌘K'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).last, 'QR Code');
      await tester.pumpAndSettle();
      await tester.tap(find.text('QR Code').last);
      await tester.pumpAndSettle();
      expect(find.text('Interactive QR Matrix & Status Overlays'), findsOneWidget);
    },
  );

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

    // Open mobile drawer and switch to Components tab
    await tester.tap(find.bySemanticsLabel('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Components'));
    await tester.pumpAndSettle();
    expect(find.text('Semantic Variants'), findsOneWidget);
  });
}
