import 'package:flutter/widgets.dart';

/// Calculator keypad mode.
enum PiCalculatorMode {
  standard('Standard'),
  scientific('Scientific');

  const PiCalculatorMode(this.label);

  final String label;
}

/// A single completed calculation stored in the history strip.
@immutable
class PiCalcHistoryEntry {
  const PiCalcHistoryEntry({
    required this.expression,
    required this.result,
  });

  final String expression;
  final String result;
}

/// Evaluation outcome from the safe recursive-descent expression parser.
@immutable
class PiCalcEvalResult {
  const PiCalcEvalResult.ok(this.value) : error = null;

  const PiCalcEvalResult.err(this.error) : value = null;

  final double? value;
  final String? error;

  bool get isOk => error == null && value != null;
}

/// Constants and keypad layouts for [PiCalculator].
abstract final class PiCalculatorConstants {
  static const int maxHistory = 16;
  static const String errorDivByZero = 'Cannot divide by zero';
  static const String errorDomain = 'Math domain error';
  static const String errorSyntax = 'Invalid expression';
  static const String errorOverflow = 'Result out of range';

  /// Regex stripping trailing decimal zeros after formatting precision numbers.
  static final RegExp trailingZeroDecimalPattern = RegExp(r'\.?0+$');

  static const List<List<String>> scientificRows = <List<String>>[
    <String>['sin(', 'cos(', 'tan(', 'sqrt('],
    <String>['ln(', 'log(', '^', 'π'],
    <String>['(', ')', '%', 'e'],
  ];

  static const List<List<String>> standardRows = <List<String>>[
    <String>['C', '⌫', '(', '÷'],
    <String>['7', '8', '9', '×'],
    <String>['4', '5', '6', '-'],
    <String>['1', '2', '3', '+'],
    <String>['0', '.', ')', '='],
  ];
}
