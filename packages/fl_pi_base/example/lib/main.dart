import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

void main() {
  runApp(const FlPiBaseExampleApp());
}

/// Minimal example demonstrating `PiThemeScope`, `PiCard`, `PiText`, `PiBadge`,
/// and `PiButton` from `fl_pi_base`.
class FlPiBaseExampleApp extends StatelessWidget {
  const FlPiBaseExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = PiTheme.light(
      preset: PiPreset.modern,
      density: PiDensity.standard,
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: PiThemeScope(
        theme: theme,
        child: ColoredBox(
          color: theme.colors.bg,
          child: Center(
            child: PiCard(
              title: 'fl_pi_base',
              extra: const PiBadge(
                label: 'Modern',
                variant: PiBadgeVariant.primary,
              ),
              body: PiSpace(
                direction: Axis.vertical,
                children: <Widget>[
                  const PiText(
                    'Core theme engine, 4px tokens, and UI primitives.',
                  ),
                  PiButton(
                    label: 'Primary Action',
                    leadingIcon: const PiIcon(PiIcons.check),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
