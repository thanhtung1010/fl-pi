/// Constants and syntax tokenizer rules for [PiDemoBox] and [PiCodeBlock].
abstract final class PiDemoBoxConstants {
  static const Duration copyFeedbackDuration = Duration(milliseconds: 1800);
  static const double codeFontSize = 12.5;
  static const double codeLineHeight = 1.55;
  static const String copyToastMessage = 'Code copied to clipboard';
}

/// Dart language keywords highlighted in [PiDemoBox] code panels.
const Set<String> piDartSyntaxKeywords = <String>{
  'abstract',
  'as',
  'assert',
  'async',
  'await',
  'bool',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'default',
  'do',
  'double',
  'dynamic',
  'else',
  'enum',
  'extends',
  'extension',
  'false',
  'final',
  'finally',
  'for',
  'if',
  'implements',
  'import',
  'in',
  'int',
  'is',
  'late',
  'mixin',
  'new',
  'null',
  'num',
  'on',
  'override',
  'required',
  'return',
  'set',
  'show',
  'static',
  'super',
  'switch',
  'this',
  'throw',
  'true',
  'try',
  'typedef',
  'var',
  'void',
  'while',
  'with',
};

/// Single-pass Dart/YAML syntax token matcher for lightweight code coloring.
final RegExp piDartSyntaxTokenPattern = RegExp(
  r'''(//[^\n]*|'(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*"|@[A-Za-z_]\w*|\b\d+(?:\.\d+)?\b|\b[A-Z][A-Za-z0-9_]*\b|\b[a-z_][A-Za-z0-9_]*\b)''',
);
