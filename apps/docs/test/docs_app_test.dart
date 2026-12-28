import 'package:fl_pi_docs/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('PiDocsApp navigates all core + 11 standalone views and Cmd+K', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PiDocsApp());
    await tester.pumpAndSettle();

    expect(find.text('Foundations & Design Tokens'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pixel'));
    await tester.pumpAndSettle();

    // Navigate core views
    await tester.tap(find.text('Data Entry'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('PiCurrencyInput & PiCurrencyFormatter'), findsOneWidget);

    await tester.tap(find.text('Data Display'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('PiCollapse / Accordion'), findsOneWidget);
    expect(find.text('PiTimeline'), findsOneWidget);

    // Navigate all 11 standalone views individually
    final List<(String, String)> standaloneChecks = <(String, String)>[
      ('Command', 'PiCommandPalette'),
      ('Editor', 'PiEditor'),
      ('OTP Input', 'PiOtpInput'),
      ('Rate', 'PiRate'),
      ('Transfer', 'PiTransfer'),
      ('QR', 'PiQr'),
      ('Calendar', 'PiCalendar'),
      ('Schedule', 'PiSchedule'),
      ('Tour', 'PiTour'),
      ('Watermark', 'PiWatermark'),
      ('Calculator', 'PiCalculator'),
    ];

    for (final (String navLabel, String expectedHeading) in standaloneChecks) {
      final Finder navItem = find.text(navLabel).first;
      await tester.ensureVisible(navItem);
      await tester.tap(navItem);
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text(expectedHeading), findsAtLeastNWidgets(1));
    }

    // Open global Command Palette via Cmd+K button
    await tester.tap(find.text('⌘K'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Switch to Light Mode'), findsOneWidget);
  });
}
