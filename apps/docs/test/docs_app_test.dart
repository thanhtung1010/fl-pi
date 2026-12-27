import 'package:fl_pi_docs/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('PiDocsApp switches theme bar controls and views', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PiDocsApp());
    await tester.pumpAndSettle();

    expect(find.text('Tokens & Foundations'), findsAtLeastNWidgets(1));

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pixel'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Compact'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('fl_pi_base Components'));
    await tester.pumpAndSettle();

    expect(find.text('PiButton'), findsOneWidget);
    expect(find.text('PiBadge'), findsOneWidget);
    expect(find.text('PiCard Slots'), findsOneWidget);
    expect(find.text('PiDivider'), findsOneWidget);
  });
}
