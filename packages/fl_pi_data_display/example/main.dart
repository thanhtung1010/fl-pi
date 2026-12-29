import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_display/fl_pi_data_display.dart';
import 'package:flutter/widgets.dart';

void main() {
  runApp(const FlPiDataDisplayExampleApp());
}

/// Minimal example demonstrating `PiWatermark`, `PiTag`, and `PiQr` from
/// `fl_pi_data_display`.
class FlPiDataDisplayExampleApp extends StatelessWidget {
  const FlPiDataDisplayExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = PiTheme.light();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: PiThemeScope(
        theme: theme,
        child: ColoredBox(
          color: theme.colors.bg,
          child: const PiWatermark(
            lines: <String>['fl-pi', 'Preview'],
            child: Center(
              child: PiCard(
                title: 'fl_pi_data_display',
                extra: PiTag(
                  label: 'ISO QR',
                  variant: PiTagVariant.primary,
                ),
                body: PiQr(
                  value: 'https://fl-pi.tfe.id.vn',
                  size: 160,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
