import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_tour/fl_pi_tour.dart';
import 'package:flutter/widgets.dart';

void main() {
  runApp(const FlPiTourExampleApp());
}

/// Minimal example demonstrating spotlight onboarding `PiTour` from
/// `fl_pi_tour`.
class FlPiTourExampleApp extends StatefulWidget {
  const FlPiTourExampleApp({super.key});

  @override
  State<FlPiTourExampleApp> createState() => _FlPiTourExampleAppState();
}

class _FlPiTourExampleAppState extends State<FlPiTourExampleApp> {
  final GlobalKey _actionKey = GlobalKey();
  bool _open = false;
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = PiTheme.light();
    return WidgetsApp(
      title: 'fl_pi_tour Example',
      color: theme.colors.primary,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
        return PageRouteBuilder<T>(
          settings: settings,
          pageBuilder:
              (
                BuildContext ctx,
                Animation<double> anim,
                Animation<double> secondary,
              ) {
                return builder(ctx);
              },
        );
      },
      builder: (BuildContext context, Widget? child) {
        return PiThemeScope(
          theme: theme,
          child: ColoredBox(
            color: theme.colors.bg,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: PiTour(
        open: _open,
        currentStep: _step,
        onStepChanged: (int next) => setState(() => _step = next),
        onClose: () => setState(() => _open = false),
        onFinish: () => setState(() => _open = false),
        steps: <PiTourStep>[
          PiTourStep(
            title: 'Start Here',
            description: 'Tap this button anytime to replay the walkthrough.',
            targetKey: _actionKey,
          ),
        ],
        child: Center(
          child: PiButton(
            key: _actionKey,
            label: 'Start Onboarding Tour',
            onPressed: () => setState(() {
              _step = 0;
              _open = true;
            }),
          ),
        ),
      ),
    );
  }
}
