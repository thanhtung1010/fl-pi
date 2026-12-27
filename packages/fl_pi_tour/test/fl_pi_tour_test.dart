import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_tour/fl_pi_tour.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('PiTour highlights target GlobalKey and steps through finish', (
    WidgetTester tester,
  ) async {
    final GlobalKey targetKey = GlobalKey();
    bool open = true;
    int step = 0;
    bool finished = false;

    await tester.pumpWidget(
      WidgetsApp(
        color: piLightModernColors.primary,
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
          return PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (ctx, a, b) => builder(ctx),
          );
        },
        home: PiThemeScope(
          theme: PiTheme.light(),
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return PiTour(
                open: open,
                currentStep: step,
                onStepChanged: (int next) => setState(() => step = next),
                onFinish: () => finished = true,
                onClose: () => setState(() => open = false),
                steps: <PiTourStep>[
                  PiTourStep(
                    title: 'Welcome',
                    description: 'Spotlight on primary button.',
                    targetKey: targetKey,
                  ),
                  const PiTourStep(
                    title: 'All Done',
                    description: 'Final centered tour card.',
                  ),
                ],
                child: Center(
                  child: PiButton(
                    key: targetKey,
                    label: 'Target Button',
                    onPressed: () {},
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('All Done'), findsOneWidget);
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();

    expect(finished, isTrue);
    expect(open, isFalse);
  });
}
