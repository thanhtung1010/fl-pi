import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pi_currency_constants.dart';
import 'pi_currency_utils.dart';
import 'pi_input.dart';

/// Stateless currency formatter helper & [TextInputFormatter] matching
/// `@ng-pi/data-entry/currency` (`PiCurrencyService` / `PiCurrencyPipe`).
class PiCurrencyFormatter extends TextInputFormatter {
  /// Creates a [PiCurrencyFormatter].
  const PiCurrencyFormatter({
    this.currency = piDefaultCurrencyCode,
    this.locale,
    this.precision,
    this.display = PiCurrencyDisplay.symbol,
    this.notation = PiCurrencyNotation.standard,
    this.showSymbol = true,
    this.allowNegative = true,
    this.emptyFallback = '',
  });

  /// The currency configuration value.
  final String currency;

  /// The locale configuration value.
  final String? locale;

  /// The precision configuration value.
  final int? precision;

  /// The display configuration value.
  final PiCurrencyDisplay display;

  /// The notation configuration value.
  final PiCurrencyNotation notation;

  /// Whether to show symbol.
  final bool showSymbol;

  /// Whether to allow negative.
  final bool allowNegative;

  /// The empty fallback configuration value.
  final String emptyFallback;

  /// Formats a numeric [value] using this formatter's currency configuration.
  String format(double? value) {
    return formatPiCurrency(
      value,
      currency: currency,
      locale: locale,
      precision: precision,
      display: display,
      notation: notation,
      showSymbol: showSymbol,
      emptyFallback: emptyFallback,
    );
  }

  /// Parses a formatted or raw string [raw] back into a `double?`.
  double? parse(
    String raw, {
    double? min,
    double? max,
    bool clampBounds = false,
  }) {
    return parsePiCurrencyValue(
      raw,
      currency: currency,
      locale: locale,
      precision: precision,
      allowNegative: allowNegative,
      min: min,
      max: max,
      clampBounds: clampBounds,
    );
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final PiCurrencySeparators sep = resolvePiCurrencySeparators(
      currency: currency,
      locale: locale,
    );
    final ({String prefix, String suffix}) affixes = resolvePiCurrencyAffixes(
      currency: currency,
      display: display,
      showSymbol: showSymbol,
    );
    final int numericBeforeCaret = countPiNumericCharsBeforeCaret(
      newValue.text,
      newValue.selection.baseOffset < 0
          ? newValue.text.length
          : newValue.selection.baseOffset,
      decimalSeparator: sep.decimal,
    );
    final String sanitized = sanitizePiCurrencyInput(
      newValue.text,
      currency: currency,
      locale: locale,
      precision: precision,
      allowNegative: allowNegative,
    );
    final String masked = formatPiCurrencyInputMask(
      sanitized,
      currency: currency,
      locale: locale,
      display: display,
      showSymbol: showSymbol,
    );
    final int nextCaret = computePiCurrencyCaretIndex(
      masked,
      numericBeforeCaret,
      decimalSeparator: sep.decimal,
      suffix: affixes.suffix,
    );
    return TextEditingValue(
      text: masked,
      selection: TextSelection.collapsed(offset: nextCaret),
    );
  }
}

/// Pure-Flutter currency input widget built on [PiInput] with locale-aware
/// formatting, `input` vs `blur` formatting modes, caret preservation,
/// negative/range guards, and preset support (`VND`, `USD`, `EUR`, `JPY`, `KRW`).
class PiCurrencyInput extends StatefulWidget {
  /// Creates a [PiCurrencyInput].
  const PiCurrencyInput({
    super.key,
    this.value,
    this.onChanged,
    this.onSubmitted,
    this.currency = piDefaultCurrencyCode,
    this.locale,
    this.precision,
    this.display = PiCurrencyDisplay.symbol,
    this.showSymbol = true,
    this.formatOn = PiCurrencyFormatOn.input,
    this.allowNegative = true,
    this.min,
    this.max,
    this.label,
    this.placeholder,
    this.hintText,
    this.errorText,
    this.size = PiInputSize.md,
    this.variant = PiInputVariant.outlined,
    this.status = PiInputStatus.standard,
    this.prefixIcon,
    this.allowClear = false,
    this.disabled = false,
    this.readOnly = false,
    this.autofocus = false,
  });

  /// Current value represented by this control or item.
  final double? value;

  /// Callback invoked whenever the value changes.
  final ValueChanged<double?>? onChanged;

  /// Callback invoked when the user submits the input.
  final ValueChanged<double?>? onSubmitted;

  /// The currency configuration value.
  final String currency;

  /// The locale configuration value.
  final String? locale;

  /// The precision configuration value.
  final int? precision;

  /// The display configuration value.
  final PiCurrencyDisplay display;

  /// Whether to show symbol.
  final bool showSymbol;

  /// The format on configuration value.
  final PiCurrencyFormatOn formatOn;

  /// Whether to allow negative.
  final bool allowNegative;

  /// Minimum allowed numeric value.
  final double? min;

  /// Maximum allowed numeric value or visible item count.
  final double? max;

  /// Display text label.
  final String? label;

  /// Hint text displayed when the field is empty.
  final String? placeholder;

  /// Optional helper text shown below the control.
  final String? hintText;

  /// Optional validation error message shown below the control.
  final String? errorText;

  /// Visual control size variant.
  final PiInputSize size;

  /// Visual style variant.
  final PiInputVariant variant;

  /// Current semantic status state.
  final PiInputStatus status;

  /// Optional leading vector icon.
  final PiIconData? prefixIcon;

  /// Whether to allow clear.
  final bool allowClear;

  /// Whether disabled is enabled.
  final bool disabled;

  /// Whether read only is enabled.
  final bool readOnly;

  /// Whether autofocus is enabled.
  final bool autofocus;

  @override
  State<PiCurrencyInput> createState() => _PiCurrencyInputState();
}

class _PiCurrencyInputState extends State<PiCurrencyInput> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  double? _lastEmittedValue;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _lastEmittedValue = widget.value;
    _controller = TextEditingController(text: _formatDisplay(widget.value));
    _focusNode = FocusNode()..addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(PiCurrencyInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool configChanged =
        oldWidget.currency != widget.currency ||
        oldWidget.locale != widget.locale ||
        oldWidget.precision != widget.precision ||
        oldWidget.display != widget.display ||
        oldWidget.showSymbol != widget.showSymbol ||
        oldWidget.formatOn != widget.formatOn;

    if (widget.value != _lastEmittedValue || (configChanged && !_focused)) {
      _lastEmittedValue = widget.value;
      final String formatted =
          _focused && widget.formatOn == PiCurrencyFormatOn.blur
          ? formatPiEditableCurrencyNumber(
              widget.value,
              currency: widget.currency,
              locale: widget.locale,
              precision: widget.precision,
            )
          : _formatDisplay(widget.value);
      if (_controller.text != formatted) {
        _controller.value = TextEditingValue(
          text: formatted,
          selection: TextSelection.collapsed(offset: formatted.length),
        );
      }
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChanged);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  String _formatDisplay(double? val) {
    return formatPiCurrency(
      val,
      currency: widget.currency,
      locale: widget.locale,
      precision: widget.precision,
      display: widget.display,
      showSymbol: widget.showSymbol,
    );
  }

  void _handleFocusChanged() {
    final bool hasFocus = _focusNode.hasFocus;
    if (_focused == hasFocus) {
      return;
    }
    _focused = hasFocus;

    if (hasFocus) {
      if (widget.formatOn == PiCurrencyFormatOn.blur) {
        final double? current = parsePiCurrencyValue(
          _controller.text,
          currency: widget.currency,
          locale: widget.locale,
          precision: widget.precision,
          allowNegative: widget.allowNegative,
        );
        final String editable = formatPiEditableCurrencyNumber(
          current ?? widget.value,
          currency: widget.currency,
          locale: widget.locale,
          precision: widget.precision,
        );
        _controller.value = TextEditingValue(
          text: editable,
          selection: TextSelection.collapsed(offset: editable.length),
        );
      }
    } else {
      _commitAndFormat();
    }
  }

  void _commitAndFormat() {
    final double? parsed = parsePiCurrencyValue(
      _controller.text,
      currency: widget.currency,
      locale: widget.locale,
      precision: widget.precision,
      allowNegative: widget.allowNegative,
      min: widget.min,
      max: widget.max,
      clampBounds: true,
    );
    final String formatted = _formatDisplay(parsed);
    if (_controller.text != formatted) {
      _controller.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
    if (parsed != _lastEmittedValue) {
      _lastEmittedValue = parsed;
      widget.onChanged?.call(parsed);
    }
  }

  void _handleChanged(String text) {
    final double? parsed = parsePiCurrencyValue(
      text,
      currency: widget.currency,
      locale: widget.locale,
      precision: widget.precision,
      allowNegative: widget.allowNegative,
      clampBounds: false,
    );
    _lastEmittedValue = parsed;
    widget.onChanged?.call(parsed);
  }

  void _handleSubmitted(String _) {
    _commitAndFormat();
    widget.onSubmitted?.call(_lastEmittedValue);
  }

  @override
  Widget build(BuildContext context) {
    final List<TextInputFormatter> formatters =
        widget.formatOn == PiCurrencyFormatOn.input
        ? <TextInputFormatter>[
            PiCurrencyFormatter(
              currency: widget.currency,
              locale: widget.locale,
              precision: widget.precision,
              display: widget.display,
              showSymbol: widget.showSymbol,
              allowNegative: widget.allowNegative,
            ),
          ]
        : const <TextInputFormatter>[];

    return PiInput(
      controller: _controller,
      focusNode: _focusNode,
      label: widget.label,
      placeholder: widget.placeholder,
      hintText: widget.hintText,
      errorText: widget.errorText,
      size: widget.size,
      variant: widget.variant,
      status: widget.status,
      prefixIcon: widget.prefixIcon,
      allowClear: widget.allowClear,
      disabled: widget.disabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      keyboardType: const TextInputType.numberWithOptions(
        signed: true,
        decimal: true,
      ),
      inputFormatters: formatters,
      onChanged: _handleChanged,
      onSubmitted: _handleSubmitted,
    );
  }
}
