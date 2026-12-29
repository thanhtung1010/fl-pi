import 'package:flutter/foundation.dart';

/// Supported currency display modes matching `@ng-pi/data-entry/currency`.
enum PiCurrencyDisplay {
  /// The symbol option for [PiCurrencyDisplay].
  symbol,

  /// The narrow symbol option for [PiCurrencyDisplay].
  narrowSymbol,

  /// The code option for [PiCurrencyDisplay].
  code,

  /// The name option for [PiCurrencyDisplay].
  name,

  /// The none option for [PiCurrencyDisplay].
  none,
}

/// Supported numeric notation modes matching `@ng-pi/data-entry/currency`.
enum PiCurrencyNotation {
  /// The standard option for [PiCurrencyNotation].
  standard,

  /// The compact option for [PiCurrencyNotation].
  compact,
}

/// When [PiCurrencyInput] formats its display text.
enum PiCurrencyFormatOn {
  /// The input option for [PiCurrencyFormatOn].
  input,

  /// The blur option for [PiCurrencyFormatOn].
  blur,
}

/// Grouping and decimal separator pair for a locale.
@immutable
class PiCurrencySeparators {
  /// Creates a [PiCurrencySeparators].
  const PiCurrencySeparators({required this.group, required this.decimal});

  /// Optional section group heading name.
  final String group;

  /// The decimal configuration value.
  final String decimal;
}

/// Metadata preset for a currency code mirroring `PI_CURRENCY_PRESETS`.
@immutable
class PiCurrencyPreset {
  /// Creates a [PiCurrencyPreset].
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

  /// Unique administrative or identifier code.
  final String code;

  /// The locale configuration value.
  final String locale;

  /// The symbol configuration value.
  final String symbol;

  /// Display name.
  final String name;

  /// The precision configuration value.
  final int precision;

  /// The separators configuration value.
  final PiCurrencySeparators separators;

  /// The prefix configuration value.
  final String prefix;

  /// The suffix configuration value.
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

/// Default constant definition for currency whitespace pattern.
final RegExp piCurrencyWhitespacePattern = RegExp(r'[\s\u00a0\u202f]+');

/// Default constant definition for currency non numeric pattern.
final RegExp piCurrencyNonNumericPattern = RegExp(r'[^0-9.\-]');

/// Default constant definition for currency digit or sign pattern.
final RegExp piCurrencyDigitOrSignPattern = RegExp(r'[0-9\-]');

/// Default constant definition for currency thousand group pattern.
final RegExp piCurrencyThousandGroupPattern = RegExp(r'\B(?=(\d{3})+(?!\d))');

/// Default constant definition for currency trailing zero decimal pattern.
final RegExp piCurrencyTrailingZeroDecimalPattern = RegExp(r'\.?0+$');

/// Compact scale thresholds for compact currency notation.
const List<({double threshold, String suffix})> piCurrencyCompactScales =
    <({double threshold, String suffix})>[
      (threshold: 1e12, suffix: 'T'),
      (threshold: 1e9, suffix: 'B'),
      (threshold: 1e6, suffix: 'M'),
      (threshold: 1e3, suffix: 'K'),
    ];
