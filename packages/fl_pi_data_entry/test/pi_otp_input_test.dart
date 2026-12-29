import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'sanitizePiOtpText strips invalid characters for numeric and alphanumeric',
    () {
      expect(sanitizePiOtpText('12-a3 4b', PiOtpInputType.numeric), '1234');
      expect(sanitizePiOtpText('A1-b2!#', PiOtpInputType.alphanumeric), 'A1b2');
      expect(clampPiOtpLength(20), 12);
      expect(clampPiOtpLength(0), 1);
    },
  );

  testWidgets('PiOtpInput distributes full pasted code and fires onCompleted', (
    WidgetTester tester,
  ) async {
    String completedCode = '';

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: PiThemeScope(
          theme: PiTheme.light(),
          child: PiOtpInput(
            length: 4,
            onCompleted: (String code) => completedCode = code,
          ),
        ),
      ),
    );

    final Finder firstInput = find.byType(EditableText).first;
    await tester.enterText(firstInput, '9482');
    await tester.pump();
    expect(completedCode, '9482');
  });
}
