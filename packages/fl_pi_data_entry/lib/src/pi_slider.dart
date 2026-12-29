import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Tick mark descriptor for [PiSlider].
@immutable
class PiSliderMark {
  /// Creates a [PiSliderMark].
  const PiSliderMark({required this.value, required this.label});

  /// Current value represented by this control or item.
  final double value;

  /// Display text label.
  final String label;
}

/// Interactive single or dual-thumb range slider with floating value tooltip,
/// step snapping, marks, and keyboard arrow support.
class PiSlider extends StatefulWidget {
  /// Creates a [PiSlider].
  const PiSlider({
    super.key,
    this.value = 0,
    this.onChanged,
    this.range = false,
    this.rangeValues = const (20, 80),
    this.onRangeChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.disabled = false,
    this.showTooltip = true,
    this.marks = const <PiSliderMark>[],
    this.label,
  }) : assert(max > min, 'PiSlider max must be greater than min.');

  /// Current value represented by this control or item.
  final double value;

  /// Callback invoked whenever the value changes.
  final ValueChanged<double>? onChanged;

  /// Whether range is enabled.
  final bool range;

  /// The range values configuration value.
  final (double, double) rangeValues;

  /// Callback invoked when range changed occurs.
  final ValueChanged<(double, double)>? onRangeChanged;

  /// Minimum allowed numeric value.
  final double min;

  /// Maximum allowed numeric value or visible item count.
  final double max;

  /// Increment step size.
  final double step;

  /// Whether disabled is enabled.
  final bool disabled;

  /// Whether to show tooltip.
  final bool showTooltip;

  /// The marks configuration value.
  final List<PiSliderMark> marks;

  /// Display text label.
  final String? label;

  @override
  State<PiSlider> createState() => _PiSliderState();
}

class _PiSliderState extends State<PiSlider> {
  final FocusNode _focusNode = FocusNode();
  int? _activeThumb; // 0 = single/start, 1 = end
  bool _isDragging = false;
  bool _hovered = false;
  bool _focused = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  double _snap(double raw) {
    final double clamped = raw.clamp(widget.min, widget.max);
    if (widget.step <= 0) {
      return clamped;
    }
    final double steps = ((clamped - widget.min) / widget.step).roundToDouble();
    return (widget.min + steps * widget.step).clamp(widget.min, widget.max);
  }

  double _fractionOf(double v) =>
      ((v - widget.min) / (widget.max - widget.min)).clamp(0.0, 1.0);

  double _valueFromLocalX(double dx, double width) {
    if (width <= 0) {
      return widget.min;
    }
    final double ratio = (dx / width).clamp(0.0, 1.0);
    return _snap(widget.min + ratio * (widget.max - widget.min));
  }

  void _updateAtX(double dx, double width, {bool pickNearest = false}) {
    if (widget.disabled) {
      return;
    }
    final double next = _valueFromLocalX(dx, width);
    if (!widget.range) {
      _activeThumb = 0;
      widget.onChanged?.call(next);
      return;
    }

    final (double start, double end) = widget.rangeValues;
    if (pickNearest || _activeThumb == null) {
      final double dStart = (next - start).abs();
      final double dEnd = (next - end).abs();
      _activeThumb = dStart <= dEnd ? 0 : 1;
    }

    if (_activeThumb == 0) {
      widget.onRangeChanged?.call((next <= end ? next : end, end));
    } else {
      widget.onRangeChanged?.call((start, next >= start ? next : start));
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || widget.disabled) {
      return KeyEventResult.ignored;
    }
    double delta = 0;
    if (event.logicalKey == LogicalKeyboardKey.arrowRight ||
        event.logicalKey == LogicalKeyboardKey.arrowUp) {
      delta = widget.step;
    } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
        event.logicalKey == LogicalKeyboardKey.arrowDown) {
      delta = -widget.step;
    } else if (event.logicalKey == LogicalKeyboardKey.home) {
      if (!widget.range) {
        widget.onChanged?.call(widget.min);
      } else {
        widget.onRangeChanged?.call((widget.min, widget.rangeValues.$2));
      }
      return KeyEventResult.handled;
    } else if (event.logicalKey == LogicalKeyboardKey.end) {
      if (!widget.range) {
        widget.onChanged?.call(widget.max);
      } else {
        widget.onRangeChanged?.call((widget.rangeValues.$1, widget.max));
      }
      return KeyEventResult.handled;
    } else {
      return KeyEventResult.ignored;
    }

    if (!widget.range) {
      widget.onChanged?.call(_snap(widget.value + delta));
    } else {
      final int thumb = _activeThumb ?? 1;
      final (double start, double end) = widget.rangeValues;
      if (thumb == 0) {
        final double next = _snap(start + delta);
        widget.onRangeChanged?.call((next <= end ? next : end, end));
      } else {
        final double next = _snap(end + delta);
        widget.onRangeChanged?.call((start, next >= start ? next : start));
      }
    }
    return KeyEventResult.handled;
  }

  String _formatValue(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    const double thumbSize = 18;
    const double trackHeight = 6;

    final double startFraction = widget.range
        ? _fractionOf(widget.rangeValues.$1)
        : 0.0;
    final double endFraction = widget.range
        ? _fractionOf(widget.rangeValues.$2)
        : _fractionOf(widget.value);

    final bool showTip =
        widget.showTooltip &&
        !widget.disabled &&
        (_hovered || _focused || _activeThumb != null);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.label != null && widget.label!.isNotEmpty) ...<Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                widget.label!,
                style: theme.typography.caption.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: c.text,
                ),
              ),
              Text(
                widget.range
                    ? '${_formatValue(widget.rangeValues.$1)} – ${_formatValue(widget.rangeValues.$2)}'
                    : _formatValue(widget.value),
                style: theme.typography.code.copyWith(color: c.primary),
              ),
            ],
          ),
          SizedBox(height: theme.spacing(2)),
        ],
        Focus(
          focusNode: _focusNode,
          canRequestFocus: !widget.disabled,
          onFocusChange: (bool v) => setState(() => _focused = v),
          onKeyEvent: _handleKeyEvent,
          child: MouseRegion(
            cursor: widget.disabled
                ? SystemMouseCursors.forbidden
                : SystemMouseCursors.click,
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double totalWidth = constraints.maxWidth.isFinite
                    ? constraints.maxWidth
                    : 240;
                final double usableWidth = (totalWidth - thumbSize).clamp(
                  1.0,
                  double.infinity,
                );

                final double startX = startFraction * usableWidth;
                final double endX = endFraction * usableWidth;

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: widget.disabled
                      ? null
                      : (TapDownDetails d) {
                          _focusNode.requestFocus();
                          setState(() {
                            _isDragging = false;
                            _updateAtX(
                              d.localPosition.dx - thumbSize / 2,
                              usableWidth,
                              pickNearest: true,
                            );
                          });
                        },
                  onTapUp: (_) => setState(() => _activeThumb = null),
                  onHorizontalDragStart: widget.disabled
                      ? null
                      : (DragStartDetails d) {
                          _focusNode.requestFocus();
                          setState(() {
                            _isDragging = true;
                            _updateAtX(
                              d.localPosition.dx - thumbSize / 2,
                              usableWidth,
                              pickNearest: true,
                            );
                          });
                        },
                  onHorizontalDragUpdate: widget.disabled
                      ? null
                      : (DragUpdateDetails d) {
                          setState(() {
                            _isDragging = true;
                            _updateAtX(
                              d.localPosition.dx - thumbSize / 2,
                              usableWidth,
                            );
                          });
                        },
                  onHorizontalDragEnd: (_) => setState(() {
                    _isDragging = false;
                    _activeThumb = null;
                  }),
                  onHorizontalDragCancel: () => setState(() {
                    _isDragging = false;
                    _activeThumb = null;
                  }),
                  child: SizedBox(
                    height: 36,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.centerLeft,
                      children: <Widget>[
                        // Background track
                        Positioned(
                          left: thumbSize / 2,
                          right: thumbSize / 2,
                          child: AnimatedContainer(
                            duration: theme.motion.fast,
                            curve: theme.motion.easeOut,
                            height: trackHeight,
                            decoration: BoxDecoration(
                              color: _hovered && !widget.disabled
                                  ? c.borderStrong
                                  : c.border,
                              borderRadius: BorderRadius.circular(
                                theme.isPixel ? 0 : theme.radii.full,
                              ),
                            ),
                          ),
                        ),
                        // Active fill
                        AnimatedPositioned(
                          duration: _isDragging
                              ? Duration.zero
                              : theme.motion.fast,
                          curve: theme.motion.easeOut,
                          left: thumbSize / 2 + startX,
                          width: (endX - startX).clamp(0.0, usableWidth),
                          child: AnimatedContainer(
                            duration: theme.motion.fast,
                            curve: theme.motion.easeOut,
                            height: trackHeight,
                            decoration: BoxDecoration(
                              color: widget.disabled
                                  ? c.textDisabled
                                  : (_hovered ? c.primaryHover : c.primary),
                              borderRadius: BorderRadius.circular(
                                theme.isPixel ? 0 : theme.radii.full,
                              ),
                            ),
                          ),
                        ),
                        if (widget.range)
                          _buildThumb(
                            theme: theme,
                            left: startX,
                            thumbSize: thumbSize,
                            value: widget.rangeValues.$1,
                            isActive: _activeThumb == 0,
                            showTip: showTip,
                          ),
                        _buildThumb(
                          theme: theme,
                          left: endX,
                          thumbSize: thumbSize,
                          value: widget.range
                              ? widget.rangeValues.$2
                              : widget.value,
                          isActive: _activeThumb == (widget.range ? 1 : 0),
                          showTip: showTip,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (widget.marks.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double width = constraints.maxWidth.isFinite
                    ? constraints.maxWidth
                    : 240;
                final double usable = (width - thumbSize).clamp(
                  1.0,
                  double.infinity,
                );
                return SizedBox(
                  height: 20,
                  width: width,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      for (final PiSliderMark mark in widget.marks)
                        Positioned(
                          left:
                              (thumbSize / 2 + _fractionOf(mark.value) * usable)
                                  .clamp(0.0, width),
                          child: FractionalTranslation(
                            translation: Offset(
                              _fractionOf(mark.value) <= 0.05
                                  ? 0
                                  : (_fractionOf(mark.value) >= 0.95
                                        ? -1.0
                                        : -0.5),
                              0,
                            ),
                            child: MouseRegion(
                              cursor: widget.disabled
                                  ? SystemMouseCursors.forbidden
                                  : SystemMouseCursors.click,
                              child: GestureDetector(
                                onTap: widget.disabled
                                    ? null
                                    : () {
                                        final double snapped = _snap(
                                          mark.value,
                                        );
                                        if (!widget.range) {
                                          widget.onChanged?.call(snapped);
                                        } else {
                                          final (double s, double e) =
                                              widget.rangeValues;
                                          if ((snapped - s).abs() <=
                                              (snapped - e).abs()) {
                                            widget.onRangeChanged?.call((
                                              snapped <= e ? snapped : e,
                                              e,
                                            ));
                                          } else {
                                            widget.onRangeChanged?.call((
                                              s,
                                              snapped >= s ? snapped : s,
                                            ));
                                          }
                                        }
                                      },
                                child: Text(
                                  mark.label,
                                  style: theme.typography.caption.copyWith(
                                    color: c.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildThumb({
    required PiTheme theme,
    required double left,
    required double thumbSize,
    required double value,
    required bool isActive,
    required bool showTip,
  }) {
    final PiColorPalette c = theme.colors;
    final double radius = theme.isPixel ? 0 : theme.radii.full;
    final double thumbScale = isActive
        ? (theme.isPixel ? 1.08 : 1.18)
        : (_hovered && !widget.disabled ? 1.08 : 1.0);

    return AnimatedPositioned(
      duration: _isDragging ? Duration.zero : theme.motion.fast,
      curve: theme.motion.easeOut,
      left: left,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            bottom: thumbSize + 6,
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: showTip ? 1.0 : 0.0,
                duration: theme.motion.fast,
                curve: theme.motion.easeOut,
                child: AnimatedScale(
                  scale: showTip ? 1.0 : 0.85,
                  alignment: Alignment.bottomCenter,
                  duration: theme.motion.fast,
                  curve: theme.motion.easeOut,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.tooltipBg,
                      borderRadius: BorderRadius.circular(theme.radii.xs),
                      boxShadow: theme.shadows.sm,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      child: Text(
                        _formatValue(value),
                        style: theme.typography.caption.copyWith(
                          fontSize: 11,
                          color: c.tooltipFg,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          AnimatedScale(
            scale: thumbScale,
            duration: theme.motion.fast,
            curve: theme.motion.easeOut,
            child: AnimatedContainer(
              duration: theme.motion.fast,
              curve: theme.motion.easeOut,
              width: thumbSize,
              height: thumbSize,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(
                  color: widget.disabled ? c.textDisabled : c.primary,
                  width: 2,
                ),
                boxShadow: _focused || isActive
                    ? <BoxShadow>[
                        BoxShadow(
                          color: c.primary.withValues(alpha: 0.25),
                          spreadRadius: 3,
                        ),
                      ]
                    : theme.shadows.sm,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
