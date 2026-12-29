import 'dart:math' as math;

import 'pi_currency_constants.dart';

/// Resolves preset metadata for [currencyCode] (case-insensitive), falling back
/// to a generic preset when unknown.
PiCurrencyPreset resolvePiCurrencyPreset(String currencyCode) {
  final String normalized = currencyCode.trim().toUpperCase();
  final PiCurrencyPreset? preset = piCurrencyPresets[normalized];
  if (preset != null) {
    return preset;
  }
  final String code = normalized.isEmpty ? piDefaultCurrencyCode : normalized;
  return PiCurrencyPreset(
    code: code,
    locale: piDefaultCurrencyLocale,
    symbol: code,
    name: code,
    precision: piCurrencyFallbackPrecision,
    separators: piCurrencyFallbackSeparators,
    prefix: '$code\u00a0',
    suffix: '',
  );
}

/// Resolves group and decimal separators for [locale] or currency preset.
PiCurrencySeparators resolvePiCurrencySeparators({
  String currency = piDefaultCurrencyCode,
  String? locale,
}) {
  if (locale != null && piCurrencyLocaleSeparators.containsKey(locale)) {
    return piCurrencyLocaleSeparators[locale]!;
  }
  return resolvePiCurrencyPreset(currency).separators;
}

/// Resolves effective decimal precision for [currency] and optional override.
int resolvePiCurrencyPrecision({
  String currency = piDefaultCurrencyCode,
  int? precision,
}) {
  if (precision != null) {
    return precision.clamp(0, 8);
  }
  return resolvePiCurrencyPreset(currency).precision;
}

/// Resolves prefix and suffix affixes for a currency configuration.
({String prefix, String suffix}) resolvePiCurrencyAffixes({
  String currency = piDefaultCurrencyCode,
  PiCurrencyDisplay display = PiCurrencyDisplay.symbol,
  bool showSymbol = true,
}) {
  if (!showSymbol || display == PiCurrencyDisplay.none) {
    return (prefix: '', suffix: '');
  }
  final PiCurrencyPreset preset = resolvePiCurrencyPreset(currency);
  return switch (display) {
    PiCurrencyDisplay.symbol || PiCurrencyDisplay.narrowSymbol => (
      prefix: preset.prefix,
      suffix: preset.suffix,
    ),
    PiCurrencyDisplay.code =>
      preset.suffix.isNotEmpty
          ? (prefix: '', suffix: '\u00a0${preset.code}')
          : (prefix: '${preset.code}\u00a0', suffix: ''),
    PiCurrencyDisplay.name => (prefix: '', suffix: '\u00a0${preset.name}'),
    PiCurrencyDisplay.none => (prefix: '', suffix: ''),
  };
}

/// Inserts locale thousand [groupSeparator] into an integer digit string.
String applyPiCurrencyGrouping(String integerDigits, String groupSeparator) {
  if (integerDigits.isEmpty || groupSeparator.isEmpty) {
    return integerDigits;
  }
  return integerDigits.replaceAll(
    piCurrencyThousandGroupPattern,
    groupSeparator,
  );
}

/// Rounds [value] to [precision] decimal places and normalizes `-0.0` to `0.0`.
double normalizePiCurrencyNumber(
  double value, {
  required int precision,
  bool allowNegative = true,
  double? min,
  double? max,
}) {
  double next = value;
  if (!allowNegative && next < 0) {
    next = 0;
  }
  if (min != null && next < min) {
    next = min;
  }
  if (max != null && next > max) {
    next = max;
  }
  final num factor = math.pow(10, precision);
  next = (next * factor).round() / factor;
  if (next == 0) {
    return 0;
  }
  return next;
}

/// Formats a numeric [value] into a localized currency string mirroring
/// `@ng-pi/data-entry/currency` (`formatCurrency`).
String formatPiCurrency(
  double? value, {
  String currency = piDefaultCurrencyCode,
  String? locale,
  int? precision,
  PiCurrencyDisplay display = PiCurrencyDisplay.symbol,
  PiCurrencyNotation notation = PiCurrencyNotation.standard,
  bool showSymbol = true,
  String emptyFallback = '',
}) {
  if (value == null || !value.isFinite) {
    return emptyFallback;
  }

  final int resolvedPrecision = resolvePiCurrencyPrecision(
    currency: currency,
    precision: precision,
  );
  final PiCurrencySeparators sep = resolvePiCurrencySeparators(
    currency: currency,
    locale: locale,
  );
  final ({String prefix, String suffix}) affixes = resolvePiCurrencyAffixes(
    currency: currency,
    display: display,
    showSymbol: showSymbol,
  );

  final double normalized = value == 0 ? 0 : value;
  final bool isNegative = normalized < 0;
  final double absVal = normalized.abs();

  String unsignedFormatted;
  if (notation == PiCurrencyNotation.compact) {
    final int compactDigits = precision != null
        ? resolvedPrecision
        : math.max(resolvedPrecision, 1);
    String? compactText;
    for (final ({double threshold, String suffix}) scale
        in piCurrencyCompactScales) {
      if (absVal >= scale.threshold) {
        final double scaled = absVal / scale.threshold;
        final String fixed = scaled
            .toStringAsFixed(compactDigits)
            .replaceFirst(piCurrencyTrailingZeroDecimalPattern, '');
        final List<String> parts = fixed.split('.');
        final String intPart = applyPiCurrencyGrouping(parts[0], sep.group);
        compactText = parts.length > 1
            ? '$intPart${sep.decimal}${parts[1]}${scale.suffix}'
            : '$intPart${scale.suffix}';
        break;
      }
    }
    unsignedFormatted =
        compactText ??
        _formatUnsignedStandard(
          absVal,
          precision: resolvedPrecision,
          separators: sep,
        );
  } else {
    unsignedFormatted = _formatUnsignedStandard(
      absVal,
      precision: resolvedPrecision,
      separators: sep,
    );
  }

  final String sign = isNegative ? '-' : '';
  return '$sign${affixes.prefix}$unsignedFormatted${affixes.suffix}';
}

String _formatUnsignedStandard(
  double absVal, {
  required int precision,
  required PiCurrencySeparators separators,
}) {
  final String fixed = absVal.toStringAsFixed(precision);
  final List<String> parts = fixed.split('.');
  final String groupedInt = applyPiCurrencyGrouping(parts[0], separators.group);
  if (precision == 0 || parts.length == 1) {
    return groupedInt;
  }
  return '$groupedInt${separators.decimal}${parts[1]}';
}

/// Formats a plain editable numeric string (no group separators or affixes)
/// used when focusing a `formatOn: blur` currency input.
String formatPiEditableCurrencyNumber(
  double? value, {
  String currency = piDefaultCurrencyCode,
  String? locale,
  int? precision,
}) {
  if (value == null || !value.isFinite) {
    return '';
  }
  final int resolvedPrecision = resolvePiCurrencyPrecision(
    currency: currency,
    precision: precision,
  );
  final PiCurrencySeparators sep = resolvePiCurrencySeparators(
    currency: currency,
    locale: locale,
  );
  final double normalized = value == 0 ? 0 : value;
  final String fixed = normalized.toStringAsFixed(resolvedPrecision);
  if (resolvedPrecision == 0) {
    return fixed;
  }
  final String trimmed = fixed.replaceFirst(
    piCurrencyTrailingZeroDecimalPattern,
    '',
  );
  return trimmed.replaceAll('.', sep.decimal);
}

/// Sanitizes raw user input into a canonical numeric string (optional leading
/// `-`, integer digits, optional `.` + fractional digits up to [precision]).
String sanitizePiCurrencyInput(
  String raw, {
  String currency = piDefaultCurrencyCode,
  String? locale,
  int? precision,
  bool allowNegative = true,
}) {
  if (raw.isEmpty) {
    return '';
  }
  final int resolvedPrecision = resolvePiCurrencyPrecision(
    currency: currency,
    precision: precision,
  );
  final PiCurrencySeparators sep = resolvePiCurrencySeparators(
    currency: currency,
    locale: locale,
  );

  String text = raw
      .replaceAll(piCurrencyUnicodeDashPattern, '-')
      .replaceAll(piCurrencyWhitespacePattern, '');

  final bool wantsNegative = allowNegative && text.contains('-');
  if (sep.group.isNotEmpty) {
    text = text.replaceAll(sep.group, '');
  }
  if (sep.decimal != '.' && sep.decimal.isNotEmpty) {
    text = text.replaceAll(sep.decimal, '.');
  }
  text = text.replaceAll(piCurrencyNonNumericPattern, '');
  text = text.replaceAll('-', '');

  final int dotIdx = text.indexOf('.');
  String intPart;
  String fracPart = '';
  bool hasDot = false;

  if (dotIdx >= 0 && resolvedPrecision > 0) {
    hasDot = true;
    intPart = text.substring(0, dotIdx);
    fracPart = text.substring(dotIdx + 1).replaceAll('.', '');
    if (fracPart.length > resolvedPrecision) {
      fracPart = fracPart.substring(0, resolvedPrecision);
    }
  } else {
    intPart = text.replaceAll('.', '');
  }

  // Strip redundant leading zeros while keeping a single '0' when appropriate.
  if (intPart.length > 1) {
    int firstNonZero = 0;
    while (firstNonZero < intPart.length - 1 && intPart[firstNonZero] == '0') {
      firstNonZero++;
    }
    intPart = intPart.substring(firstNonZero);
  }

  final StringBuffer out = StringBuffer();
  if (wantsNegative) {
    out.write('-');
  }
  out.write(intPart);
  if (hasDot) {
    if (intPart.isEmpty) {
      out.write('0');
    }
    out.write('.');
    out.write(fracPart);
  }
  return out.toString();
}

/// Parses a formatted or raw currency string into a `double?`.
double? parsePiCurrencyValue(
  String raw, {
  String currency = piDefaultCurrencyCode,
  String? locale,
  int? precision,
  bool allowNegative = true,
  double? min,
  double? max,
  bool clampBounds = false,
}) {
  final String sanitized = sanitizePiCurrencyInput(
    raw,
    currency: currency,
    locale: locale,
    precision: precision,
    allowNegative: allowNegative,
  );
  if (sanitized.isEmpty ||
      sanitized == '-' ||
      sanitized == '.' ||
      sanitized == '-.') {
    return null;
  }
  final double? parsed = double.tryParse(sanitized);
  if (parsed == null || !parsed.isFinite) {
    return null;
  }
  final int resolvedPrecision = resolvePiCurrencyPrecision(
    currency: currency,
    precision: precision,
  );
  return normalizePiCurrencyNumber(
    parsed,
    precision: resolvedPrecision,
    allowNegative: allowNegative,
    min: clampBounds ? min : null,
    max: clampBounds ? max : null,
  );
}

/// Formats an in-progress sanitized string with live grouping and affixes for
/// `formatOn: input` mode.
String formatPiCurrencyInputMask(
  String sanitized, {
  String currency = piDefaultCurrencyCode,
  String? locale,
  PiCurrencyDisplay display = PiCurrencyDisplay.symbol,
  bool showSymbol = true,
}) {
  if (sanitized.isEmpty) {
    return '';
  }
  final PiCurrencySeparators sep = resolvePiCurrencySeparators(
    currency: currency,
    locale: locale,
  );
  final ({String prefix, String suffix}) affixes = resolvePiCurrencyAffixes(
    currency: currency,
    display: display,
    showSymbol: showSymbol,
  );

  final bool isNegative = sanitized.startsWith('-');
  final String unsigned = isNegative ? sanitized.substring(1) : sanitized;
  if (unsigned.isEmpty) {
    return isNegative ? '-' : '';
  }

  final int dotIdx = unsigned.indexOf('.');
  final String intPart = dotIdx >= 0 ? unsigned.substring(0, dotIdx) : unsigned;
  final String? fracPart = dotIdx >= 0 ? unsigned.substring(dotIdx + 1) : null;
  final String groupedInt = applyPiCurrencyGrouping(intPart, sep.group);
  final String body = fracPart != null
      ? '$groupedInt${sep.decimal}$fracPart'
      : groupedInt;

  final String sign = isNegative ? '-' : '';
  return '$sign${affixes.prefix}$body${affixes.suffix}';
}

/// Counts numeric characters (digits, decimal separator, minus sign) before
/// [caretIndex] so live formatting preserves caret placement accurately.
int countPiNumericCharsBeforeCaret(
  String text,
  int caretIndex, {
  String decimalSeparator = '.',
}) {
  final int clamped = caretIndex.clamp(0, text.length);
  int count = 0;
  for (int i = 0; i < clamped; i++) {
    final String ch = text[i];
    if (piCurrencyDigitOrSignPattern.hasMatch(ch) || ch == decimalSeparator) {
      count++;
    }
  }
  return count;
}

/// Computes the caret offset inside [formatted] after [numericCount] numeric
/// characters (clamped before any trailing suffix).
int computePiCurrencyCaretIndex(
  String formatted,
  int numericCount, {
  String decimalSeparator = '.',
  String suffix = '',
}) {
  final int maxEditable = suffix.isNotEmpty && formatted.endsWith(suffix)
      ? formatted.length - suffix.length
      : formatted.length;
  if (numericCount <= 0) {
    return 0;
  }
  int seen = 0;
  for (int i = 0; i < maxEditable; i++) {
    final String ch = formatted[i];
    if (piCurrencyDigitOrSignPattern.hasMatch(ch) || ch == decimalSeparator) {
      seen++;
      if (seen == numericCount) {
        return i + 1;
      }
    }
  }
  return maxEditable;
}
