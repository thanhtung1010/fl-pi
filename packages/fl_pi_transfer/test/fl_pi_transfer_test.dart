import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_transfer/fl_pi_transfer.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('PiTransfer moves selected items from source to target', (
    WidgetTester tester,
  ) async {
    List<String> targetKeys = <String>['c'];

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: PiThemeScope(
          theme: PiTheme.light(),
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SizedBox(
                width: 720,
                child: PiTransfer(
                  targetKeys: targetKeys,
                  onChanged: (List<String> next) =>
                      setState(() => targetKeys = next),
                  dataSource: const <PiTransferItem>[
                    PiTransferItem(key: 'a', title: 'Tokens'),
                    PiTransferItem(key: 'b', title: 'Icons'),
                    PiTransferItem(key: 'c', title: 'Overlays'),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Tokens'));
    await tester.pump();

    await tester.tap(find.bySemanticsLabel('Move selected to target'));
    await tester.pump();

    expect(targetKeys, containsAll(<String>['c', 'a']));
  });
}
