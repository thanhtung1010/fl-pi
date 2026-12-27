import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_calculator/fl_pi_calculator.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('evaluatePiExpression handles precedence, functions, and divide-by-zero', () {
    expect(evaluatePiExpression('2 + 3 * 4').value, 14);
    expect(evaluatePiExpression('(2 + 3) * 4').value, 20);
    expect(evaluatePiExpression('2 ^ 3 ^ 2').value, 512);
    expect(evaluatePiExpression('sqrt(81) + log(100)').value, closeTo(11, 1e-9));
    expect(
      evaluatePiExpression('10 / 0').error,
      PiCalculatorConstants.errorDivByZero,
    );
    expect(
      evaluatePiExpression('sqrt(-4)').error,
      PiCalculatorConstants.errorDomain,
    );
  });

  testWidgets('PiCalculator evaluates keypad expression and records history', (
    WidgetTester tester,
  ) async {
    PiCalcHistoryEntry? latest;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: PiThemeScope(
          theme: PiTheme.light(),
          child: SingleChildScrollView(
            child: PiCalculator(
              onEvaluated: (PiCalcHistoryEntry e) => latest = e,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('7'));
    await tester.tap(find.text('×'));
    await tester.tap(find.text('6'));
    await tester.tap(find.text('='));
    await tester.pump();

    expect(latest?.result, '42');
    expect(find.text('7×6 = 42'), findsOneWidget);
  });
}
