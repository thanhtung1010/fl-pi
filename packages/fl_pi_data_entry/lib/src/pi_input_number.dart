import 'dart:math' as math;

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pi_input.dart';

/// Stepper button layout for [PiInputNumber].
enum PiInputNumberControls {
  /// The stacked option for [PiInputNumberControls].
  stacked,

  /// The split option for [PiInputNumberControls].
  split,

  /// The none option for [PiInputNumberControls].
  none,
}

/// Numeric input with step up/down controls, keyboard arrow stepping, and
/// min/max/step clamping.
class PiInputNumber extends StatefulWidget {
  /// Creates a [PiInputNumber].
  const PiInputNumber({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.precision = 0,
    this.size = PiInputSize.md,
    this.controls = PiInputNumberControls.stacked,
    this.prefix,
    this.suffix,
    this.label,
    this.hintText,
    this.errorText,
    this.disabled = false,
  });

  /// Current value represented by this control or item.
  final double value;

  /// Callback invoked whenever the value changes.
  final ValueChanged<double> onChanged;

  /// Minimum allowed numeric value.
  final double? min;

  /// Maximum allowed numeric value or visible item count.
  final double? max;

  /// Increment step size.
  final double step;

  /// The precision configuration value.
  final int precision;

  /// Visual control size variant.
  final PiInputSize size;

  /// The controls configuration value.
  final PiInputNumberControls controls;

  /// The prefix configuration value.
  final String? prefix;

  /// The suffix configuration value.
  final String? suffix;

  /// Display text label.
  final String? label;

  /// Optional helper text shown below the control.
  final String? hintText;

  /// Optional validation error message shown below the control.
  final String? errorText;

  /// Whether disabled is enabled.
  final bool disabled;

  @override
  State<PiInputNumber> createState() => _PiInputNumberState();
}

class _PiInputNumberState extends State<PiInputNumber> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _format(widget.value));
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(PiInputNumber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_focused) {
      _controller.text = _format(widget.value);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  String _format(double v) => widget.precision > 0
      ? v.toStringAsFixed(widget.precision)
      : v.round().toString();

  double _clampAndRound(double v) {
    double clamped = v;
    if (widget.min != null) {
      clamped = math.max(widget.min!, clamped);
    }
    if (widget.max != null) {
      clamped = math.min(widget.max!, clamped);
    }
    final num factor = math.pow(10, widget.precision);
    return (clamped * factor).round() / factor;
  }

  void _commitText(String raw) {
    final double? parsed = double.tryParse(raw.trim());
    final double resolved = _clampAndRound(parsed ?? widget.value);
    _controller.text = _format(resolved);
    if (resolved != widget.value) {
      widget.onChanged(resolved);
    }
  }

  void _stepBy(double delta) {
    if (widget.disabled) {
      return;
    }
    final double next = _clampAndRound(widget.value + delta);
    _controller.text = _format(next);
    widget.onChanged(next);
  }

  void _handleFocusChange() {
    final bool hasFocus = _focusNode.hasFocus;
    if (!hasFocus && _focused) {
      _commitText(_controller.text);
    }
    if (_focused != hasFocus) {
      setState(() => _focused = hasFocus);
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || widget.disabled) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _stepBy(widget.step);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _stepBy(-widget.step);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    final double height = switch (widget.size) {
      PiInputSize.sm => theme.densityMetrics.controlSm,
      PiInputSize.md => theme.densityMetrics.inputHeight,
      PiInputSize.lg => theme.densityMetrics.controlLg,
    };

    final bool hasError =
        widget.errorText != null && widget.errorText!.isNotEmpty;
    final bool canDecrement =
        !widget.disabled && (widget.min == null || widget.value > widget.min!);
    final bool canIncrement =
        !widget.disabled && (widget.max == null || widget.value < widget.max!);

    final Color focusColor = hasError ? c.error : c.primary;
    final Color borderColor = widget.disabled
        ? c.border
        : (hasError
              ? c.error
              : (_focused
                    ? c.primary
                    : (_hovered ? c.borderHover : c.borderStrong)));

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.label != null && widget.label!.isNotEmpty) ...<Widget>[
          Text(
            widget.label!,
            textHeightBehavior: piNormalizedTextHeightBehavior,
            style: theme.typography.caption.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.text,
            ),
          ),
          SizedBox(height: theme.spacing(1.5)),
        ],
        MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: Focus(
            onKeyEvent: _handleKeyEvent,
            child: AnimatedContainer(
              duration: theme.motion.resolved(context).fast,
              curve: PiMotion.easeStandard,
              constraints: BoxConstraints(
                minHeight: height,
                maxHeight: height,
              ),
              height: height,
              decoration: BoxDecoration(
                color: widget.disabled ? c.bgDisabled : c.surface,
                borderRadius: BorderRadius.circular(theme.radii.md),
                border: Border.all(
                  color: borderColor,
                  width: theme.borders.thin,
                ),
                boxShadow: _focused && !widget.disabled
                    ? <BoxShadow>[
                        BoxShadow(
                          color: focusColor.withValues(alpha: 0.22),
                          spreadRadius: 2,
                        ),
                      ]
                    : const <BoxShadow>[],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(theme.radii.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    if (widget.controls == PiInputNumberControls.split)
                      _buildSplitButton(
                        theme: theme,
                        icon: PiIcons.minus,
                        enabled: canDecrement,
                        height: height,
                        borderSide: Border(
                          right: BorderSide(
                            color: c.border,
                            width: theme.borders.thin,
                          ),
                        ),
                        onTap: () => _stepBy(-widget.step),
                      ),
                    if (widget.prefix != null)
                      Padding(
                        padding: const EdgeInsets.only(left: PiSpacing.md),
                        child: Text(
                          widget.prefix!,
                          textHeightBehavior: piNormalizedTextHeightBehavior,
                          style: theme.typography.caption.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: PiSpacing.md,
                        ),
                        child: EditableText(
                          controller: _controller,
                          focusNode: _focusNode,
                          textAlign:
                              widget.controls == PiInputNumberControls.split
                              ? TextAlign.center
                              : TextAlign.start,
                          style: theme.typography.code.copyWith(
                            fontSize: widget.size == PiInputSize.sm ? 13 : 14,
                            height: 1.25,
                            color: widget.disabled ? c.textDisabled : c.text,
                          ),
                          cursorColor: c.primary,
                          backgroundCursorColor: c.bgMuted,
                          selectionColor: c.primary.withValues(alpha: 0.22),
                          readOnly: widget.disabled,
                          keyboardType: const TextInputType.numberWithOptions(
                            signed: true,
                            decimal: true,
                          ),
                          onSubmitted: _commitText,
                        ),
                      ),
                    ),
                    if (widget.suffix != null)
                      Padding(
                        padding: const EdgeInsets.only(right: PiSpacing.md),
                        child: Text(
                          widget.suffix!,
                          textHeightBehavior: piNormalizedTextHeightBehavior,
                          style: theme.typography.caption.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ),
                    if (widget.controls == PiInputNumberControls.stacked)
                      Container(
                        width: 28,
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              color: c.border,
                              width: theme.borders.thin,
                            ),
                          ),
                        ),
                        child: Column(
                          children: <Widget>[
                            Expanded(
                              child: _buildStackedStep(
                                theme: theme,
                                icon: PiIcons.chevronUp,
                                enabled: canIncrement,
                                onTap: () => _stepBy(widget.step),
                              ),
                            ),
                            Container(
                              height: theme.borders.thin,
                              color: c.border,
                            ),
                            Expanded(
                              child: _buildStackedStep(
                                theme: theme,
                                icon: PiIcons.chevronDown,
                                enabled: canDecrement,
                                onTap: () => _stepBy(-widget.step),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (widget.controls == PiInputNumberControls.split)
                      _buildSplitButton(
                        theme: theme,
                        icon: PiIcons.plus,
                        enabled: canIncrement,
                        height: height,
                        borderSide: Border(
                          left: BorderSide(
                            color: c.border,
                            width: theme.borders.thin,
                          ),
                        ),
                        onTap: () => _stepBy(widget.step),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (hasError ||
            (widget.hintText != null &&
                widget.hintText!.isNotEmpty)) ...<Widget>[
          SizedBox(height: theme.spacing(1)),
          Text(
            hasError ? widget.errorText! : widget.hintText!,
            textHeightBehavior: piNormalizedTextHeightBehavior,
            style: theme.typography.caption.copyWith(
              color: hasError ? c.errorText : c.textMuted,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStackedStep({
    required PiTheme theme,
    required PiIconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    final PiColorPalette c = theme.colors;
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: ColoredBox(
          color: c.bgSubtle,
          child: Center(
            child: PiIcon(
              icon,
              size: 12,
              color: enabled ? c.textSecondary : c.textDisabled,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSplitButton({
    required PiTheme theme,
    required PiIconData icon,
    required bool enabled,
    required double height,
    required Border borderSide,
    required VoidCallback onTap,
  }) {
    final PiColorPalette c = theme.colors;
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: Container(
          width: height,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c.bgSubtle, border: borderSide),
          child: PiIcon(
            icon,
            size: 14,
            color: enabled ? c.text : c.textDisabled,
          ),
        ),
      ),
    );
  }
}
