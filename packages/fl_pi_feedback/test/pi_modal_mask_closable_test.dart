import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_feedback/fl_pi_feedback.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrapApp(Widget home) {
  return WidgetsApp(
    color: const Color(0xFF6622CC),
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
      return PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (BuildContext ctx, _, _) => builder(ctx),
      );
    },
    builder: (BuildContext context, Widget? child) {
      return PiThemeScope(
        theme: PiTheme.light(),
        child: child ?? const SizedBox.shrink(),
      );
    },
    home: home,
  );
}

void main() {
  testWidgets('PiModal.maskClosable controls backdrop tap dismissal', (
    WidgetTester tester,
  ) async {
    // 1. maskClosable: false -> tapping backdrop keeps modal open
    await tester.pumpWidget(
      _wrapApp(
        Builder(
          builder: (BuildContext context) {
            return Center(
              child: PiButton(
                label: 'Open Locked',
                onPressed: () {
                  showPiModal<void>(
                    context: context,
                    builder: (BuildContext modalCtx) => PiModal(
                      title: 'Locked Modal',
                      maskClosable: false,
                      body: const Text('Must use explicit button'),
                      onCancel: () => Navigator.of(modalCtx).pop(),
                      onConfirm: () => Navigator.of(modalCtx).pop(),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open Locked'));
    await tester.pumpAndSettle();
    expect(find.text('Locked Modal'), findsOneWidget);

    // Tap top-left corner (backdrop scrim) -> should remain open
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Locked Modal'), findsOneWidget);

    // Close explicitly via Cancel button
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Locked Modal'), findsNothing);

    // 2. maskClosable: true (default) -> tapping backdrop dismisses modal
    await tester.pumpWidget(
      _wrapApp(
        Builder(
          builder: (BuildContext context) {
            return Center(
              child: PiButton(
                label: 'Open Closable',
                onPressed: () {
                  showPiModal<void>(
                    context: context,
                    builder: (BuildContext modalCtx) => PiModal(
                      title: 'Closable Modal',
                      body: const Text('Backdrop closes this'),
                      onCancel: () => Navigator.of(modalCtx).pop(),
                      onConfirm: () => Navigator.of(modalCtx).pop(),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open Closable'));
    await tester.pumpAndSettle();
    expect(find.text('Closable Modal'), findsOneWidget);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Closable Modal'), findsNothing);
  });

  testWidgets('PiMessage renders in root Overlay and dismisses cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrapApp(
        Builder(
          builder: (BuildContext context) {
            return Center(
              child: PiButton(
                label: 'Notify',
                onPressed: () => PiMessage.success(
                  context,
                  'Root overlay message',
                  duration: Duration.zero,
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Notify'));
    await tester.pumpAndSettle();
    expect(find.text('Root overlay message'), findsOneWidget);

    PiMessage.dismissAll();
    await tester.pumpAndSettle();
    expect(find.text('Root overlay message'), findsNothing);
  });
}
