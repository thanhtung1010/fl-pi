import 'package:fl_pi_docs/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('PiDocsApp navigates core + standalone views and opens Cmd+K', (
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

    // Navigate standalone views
    await tester.tap(find.text('Command & Tour'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('PiCommandPalette & PiTour'), findsOneWidget);

    await tester.tap(find.text('OTP, Rate & Transfer'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('PiOtpInput'), findsOneWidget);
    expect(find.text('PiRate'), findsOneWidget);
    expect(find.text('PiTransfer'), findsOneWidget);

    await tester.tap(find.text('QR & Watermark'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('PiWatermark'), findsOneWidget);

    await tester.tap(find.text('Calculator'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('PiCalculator'), findsOneWidget);

    await tester.tap(find.text('Calendar & Schedule'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('PiCalendar'), findsOneWidget);
    expect(find.text('PiSchedule'), findsOneWidget);

    await tester.tap(find.text('Rich Text Editor'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('PiEditor'), findsOneWidget);

    // Open global Command Palette via Cmd+K button
    await tester.tap(find.text('⌘K'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Switch to Light Mode'), findsOneWidget);
  });
}
