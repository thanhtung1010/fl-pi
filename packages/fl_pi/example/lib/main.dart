import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

void main() {
  runApp(const FlPiExampleApp());
}

/// Minimal showcase bootstrapping `fl_pi` with `WidgetsApp` and `PiThemeScope`.
class FlPiExampleApp extends StatelessWidget {
  const FlPiExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = PiTheme.light(
      preset: PiPreset.modern,
      density: PiDensity.standard,
    );
    return WidgetsApp(
      title: 'fl_pi Example',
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
      home: Center(
        child: PiCard(
          title: 'fl-pi Design System',
          body: PiSpace(
            direction: Axis.vertical,
            children: <Widget>[
              const PiText(
                'Platform-independent Flutter widgets on a 4px grid.',
              ),
              PiButton(
                label: 'Get Started',
                leadingIcon: const PiIcon(PiIcons.sparkles),
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
