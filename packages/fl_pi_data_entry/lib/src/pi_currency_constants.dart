import 'package:flutter/foundation.dart';

/// Supported currency display modes matching `@ng-pi/data-entry/currency`.
enum PiCurrencyDisplay {
  symbol,
  narrowSymbol,
  code,
  name,
  none,
}

/// Supported numeric notation modes matching `@ng-pi/data-entry/currency`.
enum PiCurrencyNotation {
  standard,
  compact,
}

/// When [PiCurrencyInput] formats its display text.
enum PiCurrencyFormatOn {
  input,
  blur,
}

/// Grouping and decimal separator pair for a locale.
@immutable
class PiCurrencySeparators {
  const PiCurrencySeparators({
    required this.group,
    required this.decimal,
  });

  final String group;
  final String decimal;
}

/// Metadata preset for a currency code mirroring `PI_CURRENCY_PRESETS`.
@immutable
class PiCurrencyPreset {
  const PiCurrencyPreset({
    required this.code,
    required this.locale,
    required this.symbol,
    required this.name,
    required this.precision,
    required this.separators,
    required this.prefix,
    required this.suffix,
  });

  final String code;
  final String locale;
  final String symbol;
  final String name;
  final int precision;
  final PiCurrencySeparators separators;
  final String prefix;
  final String suffix;
}

/// Default currency code (`VND`) matching `@ng-pi/data-entry/currency`.
const String piDefaultCurrencyCode = 'VND';

/// Default locale (`vi-VN`) matching `@ng-pi/data-entry/currency`.
const String piDefaultCurrencyLocale = 'vi-VN';

/// Fallback precision when currency is not in [piCurrencyPresets].
const int piCurrencyFallbackPrecision = 2;

/// Fallback separators when locale is not in [piCurrencyLocaleSeparators].
const PiCurrencySeparators piCurrencyFallbackSeparators = PiCurrencySeparators(
  group: ',',
  decimal: '.',
);

/// Built-in currency presets mirroring `PI_CURRENCY_PRESETS` in `@ng-pi`.
const Map<String, PiCurrencyPreset> piCurrencyPresets =
    <String, PiCurrencyPreset>{
  'VND': PiCurrencyPreset(
    code: 'VND',
    locale: 'vi-VN',
    symbol: '₫',
    name: 'Vietnamese dong',
    precision: 0,
    separators: PiCurrencySeparators(group: '.', decimal: ','),
    prefix: '',
    suffix: '\u00a0₫',
  ),
  'USD': PiCurrencyPreset(
    code: 'USD',
    locale: 'en-US',
    symbol: r'$',
    name: 'US dollars',
    precision: 2,
    separators: PiCurrencySeparators(group: ',', decimal: '.'),
    prefix: r'$',
    suffix: '',
  ),
  'EUR': PiCurrencyPreset(
    code: 'EUR',
    locale: 'de-DE',
    symbol: '€',
    name: 'euros',
    precision: 2,
    separators: PiCurrencySeparators(group: '.', decimal: ','),
    prefix: '',
    suffix: '\u00a0€',
  ),
  'JPY': PiCurrencyPreset(
    code: 'JPY',
    locale: 'ja-JP',
    symbol: '¥',
    name: 'Japanese yen',
    precision: 0,
    separators: PiCurrencySeparators(group: ',', decimal: '.'),
    prefix: '¥',
    suffix: '',
  ),
  'KRW': PiCurrencyPreset(
    code: 'KRW',
    locale: 'ko-KR',
    symbol: '₩',
    name: 'South Korean won',
    precision: 0,
    separators: PiCurrencySeparators(group: ',', decimal: '.'),
    prefix: '₩',
    suffix: '',
  ),
};

/// Locale-specific group & decimal separators matching `@ng-pi`.
const Map<String, PiCurrencySeparators> piCurrencyLocaleSeparators =
    <String, PiCurrencySeparators>{
  'vi-VN': PiCurrencySeparators(group: '.', decimal: ','),
  'en-US': PiCurrencySeparators(group: ',', decimal: '.'),
  'en-GB': PiCurrencySeparators(group: ',', decimal: '.'),
  'de-DE': PiCurrencySeparators(group: '.', decimal: ','),
  'fr-FR': PiCurrencySeparators(group: '\u202f', decimal: ','),
  'ja-JP': PiCurrencySeparators(group: ',', decimal: '.'),
  'ko-KR': PiCurrencySeparators(group: ',', decimal: '.'),
};

/// Regex patterns used by currency formatting & parsing utilities.
final RegExp piCurrencyUnicodeDashPattern = RegExp(r'[\u2212\u2013\u2014]');
final RegExp piCurrencyWhitespacePattern = RegExp(r'[\s\u00a0\u202f]+');
final RegExp piCurrencyNonNumericPattern = RegExp(r'[^0-9.\-]');
final RegExp piCurrencyDigitOrSignPattern = RegExp(r'[0-9\-]');
final RegExp piCurrencyThousandGroupPattern =
    RegExp(r'\B(?=(\d{3})+(?!\d))');
final RegExp piCurrencyTrailingZeroDecimalPattern = RegExp(r'\.?0+$');

/// Compact scale thresholds for compact currency notation.
const List<({double threshold, String suffix})> piCurrencyCompactScales =
    <({double threshold, String suffix})>[
  (threshold: 1e12, suffix: 'T'),
  (threshold: 1e9, suffix: 'B'),
  (threshold: 1e6, suffix: 'M'),
  (threshold: 1e3, suffix: 'K'),
];
