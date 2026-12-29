import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pi_rate_constants.dart';
import 'pi_rate_utils.dart';

/// Star/icon rating control supporting half-star precision, hover preview,
/// custom count, clear-on-reclick, read-only mode, tooltips, and keyboard arrow
/// navigation.
class PiRate extends StatefulWidget {
  /// Creates a [PiRate].
  const PiRate({
    super.key,
    required this.value,
    this.onChanged,
    this.count = PiRateConstants.defaultCount,
    this.allowHalf = false,
    this.allowClear = true,
    this.size = PiRateSize.md,
    this.icon = PiIcons.star,
    this.readOnly = false,
    this.disabled = false,
    this.tooltips = const <String>[],
    this.showLabel = false,
    this.onHoverChanged,
  });

  /// Current value represented by this control or item.
  final double value;

  /// Callback invoked whenever the value changes.
  final ValueChanged<double>? onChanged;

  /// Numeric counter value.
  final int count;

  /// Whether to allow half.
  final bool allowHalf;

  /// Whether to allow clear.
  final bool allowClear;

  /// Visual control size variant.
  final PiRateSize size;

  /// Vector icon data rendered by this widget or entry.
  final PiIconData icon;

  /// Whether read only is enabled.
  final bool readOnly;

  /// Whether disabled is enabled.
  final bool disabled;

  /// The tooltips configuration value.
  final List<String> tooltips;

  /// Whether to show label.
  final bool showLabel;

  /// Callback invoked when hover changed occurs.
  final ValueChanged<double?>? onHoverChanged;

  bool get _interactive => !disabled && !readOnly && onChanged != null;

  @override
  State<PiRate> createState() => _PiRateState();
}

class _PiRateState extends State<PiRate> {
  final FocusNode _focusNode = FocusNode();
  double? _hoverValue;
  bool _focused = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _commit(double candidate) {
    if (!widget._interactive) {
      return;
    }
    final int safeCount = clampPiRateCount(widget.count);
    final double clamped = clampPiRateValue(
      candidate,
      safeCount,
      allowHalf: widget.allowHalf,
    );
    if (widget.allowClear && clamped == widget.value) {
      widget.onChanged?.call(0);
    } else {
      widget.onChanged?.call(clamped);
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || !widget._interactive) {
      return KeyEventResult.ignored;
    }
    final int safeCount = clampPiRateCount(widget.count);
    final double step = widget.allowHalf ? 0.5 : 1.0;

    if (event.logicalKey == LogicalKeyboardKey.arrowRight ||
        event.logicalKey == LogicalKeyboardKey.arrowUp) {
      widget.onChanged?.call(
        clampPiRateValue(
          widget.value + step,
          safeCount,
          allowHalf: widget.allowHalf,
        ),
      );
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
        event.logicalKey == LogicalKeyboardKey.arrowDown) {
      if (!widget.allowClear && widget.value <= 0) {
        return KeyEventResult.handled;
      }
      final double minVal = widget.allowClear ? 0 : step;
      final double next = (widget.value - step).clamp(
        minVal,
        safeCount.toDouble(),
      );
      widget.onChanged?.call(next);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.backspace ||
        event.logicalKey == LogicalKeyboardKey.delete) {
      if (widget.allowClear) {
        widget.onChanged?.call(0);
      }
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.home) {
      widget.onChanged?.call(widget.allowClear ? 0 : step);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.end) {
      widget.onChanged?.call(safeCount.toDouble());
      return KeyEventResult.handled;
    }
    final String? ch = event.character;
    if (ch != null && ch.length == 1) {
      final int? digit = int.tryParse(ch);
      if (digit != null) {
        if (digit == 0 && widget.allowClear) {
          widget.onChanged?.call(0);
          return KeyEventResult.handled;
        }
        if (digit > 0 && digit <= safeCount) {
          widget.onChanged?.call(digit.toDouble());
          return KeyEventResult.handled;
        }
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final int safeCount = clampPiRateCount(widget.count);
    final double displayValue = clampPiRateValue(
      _hoverValue ?? widget.value,
      safeCount,
      allowHalf: widget.allowHalf,
    );

    final String? activeTooltip;
    if (widget.tooltips.isNotEmpty && displayValue > 0) {
      final int tipIdx = (displayValue.ceil() - 1).clamp(
        0,
        widget.tooltips.length - 1,
      );
      activeTooltip = widget.tooltips[tipIdx];
    } else {
      activeTooltip = null;
    }

    return Semantics(
      slider: true,
      enabled: widget._interactive,
      value: '$displayValue of $safeCount',
      child: Focus(
        focusNode: _focusNode,
        canRequestFocus: widget._interactive,
        onFocusChange: (bool v) => setState(() => _focused = v),
        onKeyEvent: _handleKeyEvent,
        child: Opacity(
          opacity: widget.disabled ? 0.55 : 1.0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              MouseRegion(
                onExit: (_) {
                  if (_hoverValue != null) {
                    setState(() => _hoverValue = null);
                    widget.onHoverChanged?.call(null);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(theme.radii.sm),
                    border: Border.all(
                      color: _focused
                          ? c.primary
                          : c.surface.withValues(alpha: 0),
                      width: theme.borders.focusRingWidth,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      for (int i = 0; i < safeCount; i++) ...<Widget>[
                        _buildStar(
                          theme: theme,
                          index: i,
                          displayValue: displayValue,
                        ),
                        if (i < safeCount - 1) SizedBox(width: widget.size.gap),
                      ],
                    ],
                  ),
                ),
              ),
              if (widget.showLabel &&
                  (activeTooltip != null || displayValue > 0)) ...<Widget>[
                const SizedBox(width: PiSpacing.sm),
                Text(
                  activeTooltip ??
                      (displayValue == displayValue.roundToDouble()
                          ? '${displayValue.round()} / $safeCount'
                          : '${displayValue.toStringAsFixed(1)} / $safeCount'),
                  textHeightBehavior: piNormalizedTextHeightBehavior,
                  style: theme.typography.body.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStar({
    required PiTheme theme,
    required int index,
    required double displayValue,
  }) {
    final PiColorPalette c = theme.colors;
    final double fillFraction = (displayValue - index).clamp(0.0, 1.0);
    final double iconDim = widget.size.iconSize;
    final bool isHoveredTarget =
        _hoverValue != null &&
        _hoverValue! > index &&
        _hoverValue! <= index + 1;

    final Widget starStack = SizedBox(
      width: iconDim,
      height: iconDim,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          PiIcon(
            widget.icon,
            size: iconDim,
            color: theme.isPixel ? c.textDisabled : c.borderStrong,
          ),
          if (fillFraction > 0)
            ClipRect(
              clipper: _PiRateClipper(fillFraction),
              child: PiIcon(
                widget.icon,
                size: iconDim,
                color: c.warning,
                strokeWidth: 2.3,
              ),
            ),
        ],
      ),
    );

    if (!widget._interactive) {
      return starStack;
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onHover: (PointerHoverEvent event) {
        final double next = quantizePiRatePointer(
          index: index,
          localDx: event.localPosition.dx,
          cellWidth: iconDim,
          allowHalf: widget.allowHalf,
        );
        if (_hoverValue != next) {
          setState(() => _hoverValue = next);
          widget.onHoverChanged?.call(next);
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (TapUpDetails details) {
          _focusNode.requestFocus();
          final double next = quantizePiRatePointer(
            index: index,
            localDx: details.localPosition.dx,
            cellWidth: iconDim,
            allowHalf: widget.allowHalf,
          );
          _commit(next);
        },
        child: AnimatedScale(
          scale: isHoveredTarget ? 1.15 : 1.0,
          duration: theme.motion.fast,
          curve: theme.motion.easeOut,
          child: starStack,
        ),
      ),
    );
  }
}

class _PiRateClipper extends CustomClipper<Rect> {
  const _PiRateClipper(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(_PiRateClipper oldClipper) =>
      oldClipper.fraction != fraction;
}
