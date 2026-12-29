import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/widgets.dart';

void main() {
  runApp(const FlPiDataEntryExampleApp());
}

/// Minimal example demonstrating `PiInput`, `PiOtpInput`, and `PiRate` from
/// `fl_pi_data_entry`.
class FlPiDataEntryExampleApp extends StatefulWidget {
  const FlPiDataEntryExampleApp({super.key});

  @override
  State<FlPiDataEntryExampleApp> createState() =>
      _FlPiDataEntryExampleAppState();
}

class _FlPiDataEntryExampleAppState extends State<FlPiDataEntryExampleApp> {
  String _otp = '';
  double _rating = 4.5;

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
              constraints: const BoxConstraints(maxWidth: 400),
              child: PiSpace(
                direction: Axis.vertical,
                gap: 4,
                children: <Widget>[
                  const PiInput(
                    label: 'Workspace Name',
                    placeholder: 'Enter workspace name...',
                  ),
                  PiOtpInput(
                    label: 'Verification Code',
                    length: 6,
                    separatorIndex: 3,
                    value: _otp,
                    onChanged: (String value) => setState(() => _otp = value),
                  ),
                  PiRate(
                    value: _rating,
                    allowHalf: true,
                    onChanged: (double value) =>
                        setState(() => _rating = value),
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
