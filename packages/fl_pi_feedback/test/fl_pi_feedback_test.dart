import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_feedback/fl_pi_feedback.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrapApp(Widget child) {
  return WidgetsApp(
    color: piLightModernColors.primary,
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
      return PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (
          BuildContext ctx,
          Animation<double> a,
          Animation<double> b,
        ) => builder(ctx),
      );
    },
    home: PiThemeScope(theme: PiTheme.light(), child: child),
  );
}

void main() {
  testWidgets('PiAlert, PiProgress, and PiPopconfirm render and interact', (
    WidgetTester tester,
  ) async {
    bool confirmed = false;

    await tester.pumpWidget(
      _wrapApp(
        SingleChildScrollView(
          child: Column(
            children: <Widget>[
              const PiAlert(
                title: 'System Ready',
                description: 'All nodes healthy',
                type: PiAlertType.success,
                closable: true,
              ),
              const PiProgress(percent: 65, label: 'Upload'),
              const PiProgress(
                percent: 100,
                type: PiProgressType.circular,
                status: PiProgressStatus.success,
              ),
              PiPopconfirm(
                title: 'Delete record?',
                danger: true,
                onConfirm: () => confirmed = true,
                child: PiButton(
                  label: 'Delete',
                  variant: PiButtonVariant.danger,
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('System Ready'), findsOneWidget);
    expect(find.text('65%'), findsOneWidget);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete record?'), findsOneWidget);

    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(confirmed, isTrue);
  });

  testWidgets('PiToast displays and cleans up via dismissAll', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrapApp(
        Builder(
          builder: (BuildContext context) {
            return PiButton(
              label: 'Show Toast',
              onPressed: () => PiToast.success(context, 'Saved successfully'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Show Toast'));
    await tester.pump();
    expect(find.text('Saved successfully'), findsOneWidget);

    PiToast.dismissAll();
    await tester.pump();
    expect(find.text('Saved successfully'), findsNothing);
  });
}
