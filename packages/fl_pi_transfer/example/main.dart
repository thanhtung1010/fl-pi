import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_transfer/fl_pi_transfer.dart';
import 'package:flutter/widgets.dart';

void main() {
  runApp(const FlPiTransferExampleApp());
}

/// Minimal example demonstrating dual-list `PiTransfer` from `fl_pi_transfer`.
class FlPiTransferExampleApp extends StatefulWidget {
  const FlPiTransferExampleApp({super.key});

  @override
  State<FlPiTransferExampleApp> createState() => _FlPiTransferExampleAppState();
}

class _FlPiTransferExampleAppState extends State<FlPiTransferExampleApp> {
  List<String> _targetKeys = const <String>['read'];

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
              constraints: const BoxConstraints(maxWidth: 640),
              child: PiTransfer(
                dataSource: const <PiTransferItem>[
                  PiTransferItem(key: 'read', title: 'Read Access'),
                  PiTransferItem(key: 'write', title: 'Write Access'),
                  PiTransferItem(key: 'deploy', title: 'Deploy Access'),
                ],
                targetKeys: _targetKeys,
                onChanged: (List<String> next) {
                  setState(() => _targetKeys = next);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
