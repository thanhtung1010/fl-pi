import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Size options for [PiSegmented], scaled by active [PiDensity].
enum PiSegmentedSize {
  /// The sm option for [PiSegmentedSize].
  sm,

  /// The md option for [PiSegmentedSize].
  md,

  /// The lg option for [PiSegmentedSize].
  lg,
}

/// Option descriptor for [PiSegmented].
@immutable
class PiSegmentedOption<T> {
  /// Creates a [PiSegmentedOption].
  const PiSegmentedOption({
    required this.value,
    required this.label,
    this.icon,
    this.disabled = false,
  });

  /// Current value represented by this control or item.
  final T value;

  /// Display text label.
  final String label;

  /// Vector icon data rendered by this widget or entry.
  final PiIconData? icon;

  /// Whether disabled is enabled.
  final bool disabled;
}

/// Segmented control with a smooth, preset-aware sliding active thumb,
/// hover/focus/press feedback, and keyboard arrow navigation.
class PiSegmented<T> extends StatefulWidget {
  /// Creates a [PiSegmented].
  const PiSegmented({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.size = PiSegmentedSize.md,
    this.expanded = false,
    this.block = false,
    this.disabled = false,
  });

  /// Selectable option descriptors.
  final List<PiSegmentedOption<T>> options;

  /// Current value represented by this control or item.
  final T? value;

  /// Callback invoked whenever the value changes.
  final ValueChanged<T> onChanged;

  /// Visual control size variant.
  final PiSegmentedSize size;

  /// Whether expanded is enabled.
  final bool expanded;

  /// Whether block is enabled.
  final bool block;

  /// Whether disabled is enabled.
  final bool disabled;

  bool get _isExpanded => expanded || block;

  @override
  State<PiSegmented<T>> createState() => _PiSegmentedState<T>();
}

class _PiSegmentedState<T> extends State<PiSegmented<T>> {
  final GlobalKey _rowKey = GlobalKey();
  final List<GlobalKey> _itemKeys = <GlobalKey>[];
  final List<FocusNode> _focusNodes = <FocusNode>[];
  int? _hoveredIndex;
  int? _pressedIndex;
  int? _focusedIndex;
  double? _thumbLeft;
  double? _thumbWidth;
  bool _thumbAnimated = false;

  @override
  void initState() {
    super.initState();
    _syncPerItemState();
    if (!widget._isExpanded) {
      _scheduleMeasure(animate: false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget._isExpanded) {
      _scheduleMeasure(animate: false);
    }
  }

  @override
  void didUpdateWidget(PiSegmented<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.options.length != widget.options.length) {
      _syncPerItemState();
    }
    if (!widget._isExpanded) {
      final bool valueChanged = oldWidget.value != widget.value;
      final bool layoutChanged =
          oldWidget.size != widget.size ||
          oldWidget.options.length != widget.options.length ||
          oldWidget._isExpanded != widget._isExpanded;
      if (valueChanged || layoutChanged) {
        _scheduleMeasure(animate: valueChanged && !layoutChanged);
      }
    }
  }

  @override
  void dispose() {
    for (final FocusNode node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _syncPerItemState() {
    while (_focusNodes.length < widget.options.length) {
      _focusNodes.add(FocusNode());
    }
    while (_focusNodes.length > widget.options.length) {
      _focusNodes.removeLast().dispose();
    }
    while (_itemKeys.length < widget.options.length) {
      _itemKeys.add(GlobalKey());
    }
    while (_itemKeys.length > widget.options.length) {
      _itemKeys.removeLast();
    }
  }

  void _scheduleMeasure({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget._isExpanded) {
        return;
      }
      _measureActive(animate: animate);
    });
  }

  void _measureActive({required bool animate}) {
    final int activeIndex = widget.options.indexWhere(
      (PiSegmentedOption<T> opt) => opt.value == widget.value,
    );
    if (activeIndex < 0 || activeIndex >= _itemKeys.length) {
      if (_thumbLeft != null || _thumbWidth != null) {
        setState(() {
          _thumbLeft = null;
          _thumbWidth = null;
        });
      }
      return;
    }

    final RenderObject? rowRo = _rowKey.currentContext?.findRenderObject();
    final RenderObject? itemRo = _itemKeys[activeIndex].currentContext
        ?.findRenderObject();
    if (rowRo is! RenderBox ||
        itemRo is! RenderBox ||
        !rowRo.hasSize ||
        !itemRo.hasSize) {
      return;
    }

    final Offset origin = itemRo.localToGlobal(Offset.zero, ancestor: rowRo);
    final double nextLeft = origin.dx;
    final double nextWidth = itemRo.size.width;
    if (_thumbLeft != nextLeft ||
        _thumbWidth != nextWidth ||
        _thumbAnimated != animate) {
      setState(() {
        _thumbLeft = nextLeft;
        _thumbWidth = nextWidth;
        _thumbAnimated = animate;
      });
    }
  }

  void _selectIndex(int index) {
    if (widget.disabled || index < 0 || index >= widget.options.length) {
      return;
    }
    final PiSegmentedOption<T> opt = widget.options[index];
    if (!opt.disabled) {
      widget.onChanged(opt.value);
    }
  }

  void _moveSelection(int currentIndex, int delta) {
    final int len = widget.options.length;
    if (len == 0) {
      return;
    }
    for (int step = 1; step <= len; step++) {
      final int raw = (currentIndex + delta * step) % len;
      final int idx = raw < 0 ? raw + len : raw;
      if (!widget.options[idx].disabled) {
        _focusNodes[idx].requestFocus();
        widget.onChanged(widget.options[idx].value);
        return;
      }
    }
  }

  KeyEventResult _handleKeyEvent(int index, KeyEvent event) {
    if (event is! KeyDownEvent || widget.disabled) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowRight) {
      _moveSelection(index, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      _moveSelection(index, -1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      for (int i = 0; i < widget.options.length; i++) {
        if (!widget.options[i].disabled) {
          _focusNodes[i].requestFocus();
          widget.onChanged(widget.options[i].value);
          return KeyEventResult.handled;
        }
      }
    }
    if (key == LogicalKeyboardKey.end) {
      for (int i = widget.options.length - 1; i >= 0; i--) {
        if (!widget.options[i].disabled) {
          _focusNodes[i].requestFocus();
          widget.onChanged(widget.options[i].value);
          return KeyEventResult.handled;
        }
      }
    }
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space) {
      _selectIndex(index);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiMotionTokens motion = theme.motion;

    final double height = switch (widget.size) {
      PiSegmentedSize.sm => theme.densityMetrics.controlSm,
      PiSegmentedSize.md => theme.densityMetrics.controlMd,
      PiSegmentedSize.lg => theme.densityMetrics.controlLg,
    };

    const double inset = 3;
    final double innerHeight = (height - inset * 2 - theme.borders.thin * 2)
        .clamp(24.0, double.infinity);

    final double hPad = switch (widget.size) {
      PiSegmentedSize.sm => 10,
      PiSegmentedSize.md => 14,
      PiSegmentedSize.lg => 18,
    };

    final double fontSize = switch (widget.size) {
      PiSegmentedSize.sm => 12.5,
      PiSegmentedSize.md => 13.5,
      PiSegmentedSize.lg => 14,
    };

    final double iconSize = switch (widget.size) {
      PiSegmentedSize.sm => 13,
      PiSegmentedSize.md => 15,
      PiSegmentedSize.lg => 16,
    };

    final int activeIndex = widget.options.indexWhere(
      (PiSegmentedOption<T> opt) => opt.value == widget.value,
    );
    final bool hasMeasuredThumb =
        !widget._isExpanded && _thumbLeft != null && _thumbWidth != null;

    final Widget thumbSurface = AnimatedContainer(
      duration: motion.fast,
      curve: motion.easeOut,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(theme.radii.sm),
        border: Border.all(
          color: theme.isPixel ? c.borderStrong : c.border,
          width: theme.borders.thin,
        ),
        boxShadow: theme.shadows.sm,
      ),
    );

    Widget buildSegment(int index) {
      final PiSegmentedOption<T> opt = widget.options[index];
      final bool isSelected = index == activeIndex;
      final bool isDisabled = widget.disabled || opt.disabled;
      final bool isHovered = _hoveredIndex == index && !isDisabled;
      final bool isPressed = _pressedIndex == index && !isDisabled;
      final bool isFocused = _focusedIndex == index && !isDisabled;
      final bool useFallbackBg =
          !widget._isExpanded && isSelected && !hasMeasuredThumb;

      final Color fg = isDisabled
          ? c.textDisabled
          : (isSelected ? c.primary : (isHovered ? c.text : c.textSecondary));

      final Color bg = useFallbackBg
          ? c.surface
          : (isHovered && !isSelected
                ? c.surfaceHover.withValues(alpha: 0.7)
                : c.surface.withValues(alpha: 0));

      Widget itemWidget = KeyedSubtree(
        key: _itemKeys[index],
        child: Focus(
          focusNode: _focusNodes[index],
          canRequestFocus: !isDisabled,
          onFocusChange: (bool focused) {
            setState(() {
              _focusedIndex = focused
                  ? index
                  : (_focusedIndex == index ? null : _focusedIndex);
            });
          },
          onKeyEvent: (FocusNode node, KeyEvent event) =>
              _handleKeyEvent(index, event),
          child: Semantics(
            selected: isSelected,
            button: true,
            enabled: !isDisabled,
            label: opt.label,
            child: MouseRegion(
              cursor: isDisabled
                  ? SystemMouseCursors.forbidden
                  : SystemMouseCursors.click,
              onEnter: (_) => setState(() => _hoveredIndex = index),
              onExit: (_) => setState(() {
                if (_hoveredIndex == index) {
                  _hoveredIndex = null;
                }
              }),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: isDisabled ? null : () => _selectIndex(index),
                onTapDown: isDisabled
                    ? null
                    : (_) => setState(() => _pressedIndex = index),
                onTapUp: isDisabled
                    ? null
                    : (_) => setState(() => _pressedIndex = null),
                onTapCancel: isDisabled
                    ? null
                    : () => setState(() => _pressedIndex = null),
                child: AnimatedScale(
                  scale: isPressed && !theme.isPixel ? 0.97 : 1.0,
                  duration: motion.fast,
                  curve: motion.easeOut,
                  child: AnimatedContainer(
                    duration: motion.fast,
                    curve: motion.easeOut,
                    height: innerHeight,
                    padding: EdgeInsets.symmetric(
                      horizontal: widget._isExpanded ? PiSpacing.sm : hPad,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(theme.radii.sm),
                      border: isFocused
                          ? Border.all(
                              color: c.primary,
                              width: theme.borders.focusRingWidth,
                            )
                          : (useFallbackBg
                                ? Border.all(
                                    color: theme.isPixel
                                        ? c.borderStrong
                                        : c.border,
                                    width: theme.borders.thin,
                                  )
                                : null),
                      boxShadow: useFallbackBg
                          ? theme.shadows.sm
                          : const <BoxShadow>[],
                    ),
                    child: Row(
                      mainAxisSize: widget._isExpanded
                          ? MainAxisSize.max
                          : MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        if (opt.icon != null) ...<Widget>[
                          PiIcon(opt.icon!, size: iconSize, color: fg),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            opt.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textHeightBehavior: piNormalizedTextHeightBehavior,
                            style: theme.typography.body.copyWith(
                              fontSize: fontSize,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: fg,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      if (widget._isExpanded) {
        itemWidget = Expanded(child: itemWidget);
      }
      return itemWidget;
    }

    final int count = widget.options.length;
    final double expandedAlignX = count <= 1 || activeIndex < 0
        ? 0.0
        : -1.0 + (2.0 * activeIndex / (count - 1));

    final Widget trackBody = Stack(
      key: _rowKey,
      clipBehavior: Clip.none,
      children: <Widget>[
        if (widget._isExpanded && activeIndex >= 0 && count > 0)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedAlign(
                duration: motion.normal,
                curve: motion.easeOut,
                alignment: Alignment(expandedAlignX, 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / count,
                  heightFactor: 1,
                  child: thumbSurface,
                ),
              ),
            ),
          )
        else if (hasMeasuredThumb)
          AnimatedPositioned(
            duration: _thumbAnimated ? motion.normal : Duration.zero,
            curve: motion.easeOut,
            left: _thumbLeft!,
            top: 0,
            bottom: 0,
            width: _thumbWidth!,
            child: IgnorePointer(child: thumbSurface),
          ),
        Row(
          mainAxisSize: widget._isExpanded
              ? MainAxisSize.max
              : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[for (int i = 0; i < count; i++) buildSegment(i)],
        ),
      ],
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: widget.disabled ? c.bgDisabled : c.bgSubtle,
        borderRadius: BorderRadius.circular(theme.radii.md),
        border: Border.all(
          color: theme.isPixel ? c.borderStrong : c.border,
          width: theme.borders.thin,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(inset),
        child: widget._isExpanded
            ? trackBody
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: trackBody,
              ),
      ),
    );
  }
}
