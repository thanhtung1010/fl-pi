import 'dart:math' as math;

import 'pi_calculator_constants.dart';

/// Evaluates an arithmetic or scientific math expression safely via a pure
/// recursive-descent parser (zero `eval`, explicit divide-by-zero & domain
/// guards).
PiCalcEvalResult evaluatePiExpression(String raw) {
  final String source = raw
      .replaceAll('×', '*')
      .replaceAll('÷', '/')
      .replaceAll('−', '-')
      .replaceAll('π', 'pi')
      .trim();

  if (source.isEmpty) {
    return const PiCalcEvalResult.ok(0);
  }

  final _PiExprParser parser = _PiExprParser(source);
  try {
    final double value = parser.parse();
    if (value.isNaN || value.isInfinite) {
      return const PiCalcEvalResult.err(PiCalculatorConstants.errorOverflow);
    }
    return PiCalcEvalResult.ok(value);
  } on _PiCalcException catch (e) {
    return PiCalcEvalResult.err(e.message);
  }
}

/// Formats a numeric result concisely without floating-point noise.
String formatPiCalcNumber(double value) {
  if (value == 0) {
    return '0';
  }
  final double cleaned = value.abs() < 1e-12 ? 0 : value;
  if (cleaned == cleaned.roundToDouble() && cleaned.abs() < 1e12) {
    return cleaned.round().toString();
  }
  final String fixed = cleaned.toStringAsPrecision(10);
  if (fixed.contains('e')) {
    return fixed;
  }
  return fixed.replaceFirst(
    PiCalculatorConstants.trailingZeroDecimalPattern,
    '',
  );
}

class _PiCalcException implements Exception {
  const _PiCalcException(this.message);

  final String message;
}

class _PiExprParser {
  _PiExprParser(this.input);

  final String input;
  int _pos = 0;

  double parse() {
    final double value = _parseExpression();
    _skipWhitespace();
    if (_pos < input.length) {
      throw const _PiCalcException(PiCalculatorConstants.errorSyntax);
    }
    return value;
  }

  void _skipWhitespace() {
    while (_pos < input.length && input[_pos] == ' ') {
      _pos++;
    }
  }

  String? _peek() {
    _skipWhitespace();
    return _pos < input.length ? input[_pos] : null;
  }

  double _parseExpression() {
    double left = _parseTerm();
    while (true) {
      final String? ch = _peek();
      if (ch == '+') {
        _pos++;
        left += _parseTerm();
      } else if (ch == '-') {
        _pos++;
        left -= _parseTerm();
      } else {
        break;
      }
    }
    return left;
  }

  double _parseTerm() {
    double left = _parseUnary();
    while (true) {
      final String? ch = _peek();
      if (ch == '*') {
        _pos++;
        left *= _parseUnary();
      } else if (ch == '/') {
        _pos++;
        final double right = _parseUnary();
        if (right == 0) {
          throw const _PiCalcException(PiCalculatorConstants.errorDivByZero);
        }
        left /= right;
      } else if (ch == '%') {
        _pos++;
        final double right = _parseUnary();
        if (right == 0) {
          throw const _PiCalcException(PiCalculatorConstants.errorDivByZero);
        }
        left %= right;
      } else {
        break;
      }
    }
    return left;
  }

  double _parsePower() {
    final double base = _parsePrimary();
    if (_peek() == '^') {
      _pos++;
      final double exponent = _parseUnary();
      final num result = math.pow(base, exponent);
      if (result.isNaN || result.isInfinite) {
        throw const _PiCalcException(PiCalculatorConstants.errorDomain);
      }
      return result.toDouble();
    }
    return base;
  }

  double _parseUnary() {
    final String? ch = _peek();
    if (ch == '+') {
      _pos++;
      return _parseUnary();
    }
    if (ch == '-') {
      _pos++;
      return -_parseUnary();
    }
    return _parsePower();
  }

  double _parsePrimary() {
    final String? ch = _peek();
    if (ch == null) {
      throw const _PiCalcException(PiCalculatorConstants.errorSyntax);
    }

    if (ch == '(') {
      _pos++;
      final double inner = _parseExpression();
      if (_peek() != ')') {
        throw const _PiCalcException(PiCalculatorConstants.errorSyntax);
      }
      _pos++;
      return inner;
    }

    if (_isDigit(ch) || ch == '.') {
      return _parseNumber();
    }

    if (_isLetter(ch)) {
      return _parseIdentifier();
    }

    throw const _PiCalcException(PiCalculatorConstants.errorSyntax);
  }

  double _parseNumber() {
    final int start = _pos;
    bool hasDot = false;
    while (_pos < input.length) {
      final String c = input[_pos];
      if (_isDigit(c)) {
        _pos++;
      } else if (c == '.' && !hasDot) {
        hasDot = true;
        _pos++;
      } else {
        break;
      }
    }
    final double? parsed = double.tryParse(input.substring(start, _pos));
    if (parsed == null) {
      throw const _PiCalcException(PiCalculatorConstants.errorSyntax);
    }
    return parsed;
  }

  double _parseIdentifier() {
    final int start = _pos;
    while (_pos < input.length && _isLetter(input[_pos])) {
      _pos++;
    }
    final String name = input.substring(start, _pos).toLowerCase();
    if (name == 'pi') {
      return math.pi;
    }
    if (name == 'e') {
      return math.e;
    }
    if (_peek() != '(') {
      throw const _PiCalcException(PiCalculatorConstants.errorSyntax);
    }
    _pos++;
    final double arg = _parseExpression();
    if (_peek() != ')') {
      throw const _PiCalcException(PiCalculatorConstants.errorSyntax);
    }
    _pos++;

    return switch (name) {
      'sin' => math.sin(arg),
      'cos' => math.cos(arg),
      'tan' => math.tan(arg),
      'abs' => arg.abs(),
      'sqrt' => arg < 0
          ? throw const _PiCalcException(PiCalculatorConstants.errorDomain)
          : math.sqrt(arg),
      'ln' => arg <= 0
          ? throw const _PiCalcException(PiCalculatorConstants.errorDomain)
          : math.log(arg),
      'log' => arg <= 0
          ? throw const _PiCalcException(PiCalculatorConstants.errorDomain)
          : math.log(arg) / math.ln10,
      _ => throw const _PiCalcException(PiCalculatorConstants.errorSyntax),
    };
  }

  bool _isDigit(String c) {
    final int code = c.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }

  bool _isLetter(String c) {
    final int code = c.codeUnitAt(0);
    return (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
  }
}
