import 'package:fl_pi_docs/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('PiDocsApp navigates all 7 categories and toggles Theme Bar', (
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

    await tester.tap(find.text('Compact'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Base'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('fl_pi_base Primitives'), findsOneWidget);

    await tester.tap(find.text('Navigation'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('fl_pi_navigation'), findsOneWidget);

    await tester.tap(find.text('Data Entry'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('fl_pi_data_entry'), findsOneWidget);

    await tester.tap(find.text('Data Display'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('fl_pi_data_display'), findsAtLeastNWidgets(1));

    await tester.tap(find.text('Feedback'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('fl_pi_feedback'), findsOneWidget);

    await tester.tap(find.text('Geo'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('fl_pi_geo'), findsOneWidget);
  });
}
