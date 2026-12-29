import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_feedback/fl_pi_feedback.dart';
import 'package:flutter/widgets.dart';

void main() {
  runApp(const FlPiFeedbackExampleApp());
}

/// Minimal example demonstrating `PiAlert`, `PiProgress`, and `PiToast` from
/// `fl_pi_feedback`.
class FlPiFeedbackExampleApp extends StatelessWidget {
  const FlPiFeedbackExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = PiTheme.light();
    return WidgetsApp(
      title: 'fl_pi_feedback Example',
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
      home: Builder(
        builder: (BuildContext context) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: PiSpace(
                direction: Axis.vertical,
                gap: 4,
                children: <Widget>[
                  const PiAlert(
                    title: 'Deployment Ready',
                    description: 'All checks passed across workspace packages.',
                    type: PiAlertType.success,
                  ),
                  const PiProgress(
                    percent: 72,
                    status: PiProgressStatus.standard,
                  ),
                  PiButton(
                    label: 'Show Toast',
                    onPressed: () {
                      PiToast.success(
                        context,
                        'Saved',
                        description: 'Changes persisted successfully.',
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
