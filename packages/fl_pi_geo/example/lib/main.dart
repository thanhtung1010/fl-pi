import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_geo/fl_pi_geo.dart';
import 'package:flutter/widgets.dart';

void main() {
  runApp(const FlPiGeoExampleApp());
}

/// Minimal example demonstrating Vietnam post-2025 2-tier `PiAddressPicker`
/// from `fl_pi_geo`.
class FlPiGeoExampleApp extends StatefulWidget {
  const FlPiGeoExampleApp({super.key});

  @override
  State<FlPiGeoExampleApp> createState() => _FlPiGeoExampleAppState();
}

class _FlPiGeoExampleAppState extends State<FlPiGeoExampleApp> {
  PiAddressValue _address = const PiAddressValue();

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = PiTheme.light();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: PiThemeScope(
        theme: theme,
        child: ColoredBox(
          color: theme.colors.bg,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: PiAddressPicker(
                value: _address,
                locale: PiGeoLocale.vi,
                onChanged: (PiAddressValue next) {
                  setState(() => _address = next);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
