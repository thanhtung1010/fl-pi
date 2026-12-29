import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Visual style variants for [PiTabs].
enum PiTabsVariant {
  /// The underline option for [PiTabsVariant].
  underline,

  /// The pill option for [PiTabsVariant].
  pill,
}

/// Control sizes for [PiTabs].
enum PiTabsSize {
  /// The sm option for [PiTabsSize].
  sm,

  /// The md option for [PiTabsSize].
  md,

  /// The lg option for [PiTabsSize].
  lg,
}

/// Descriptor for a single tab inside [PiTabs].
@immutable
class PiTabItem {
  /// Creates a [PiTabItem].
  const PiTabItem({
    required this.id,
    required this.label,
    this.icon,
    this.badge,
    this.disabled = false,
    this.content,
  });

  /// Unique identifier for this item.
  final String id;

  /// Display text label.
  final String label;

  /// Vector icon data rendered by this widget or entry.
  final PiIconData? icon;

  /// Optional badge text displayed beside the item.
  final String? badge;

  /// Whether disabled is enabled.
  final bool disabled;

  /// Optional panel content rendered when active.
  final Widget? content;
}

/// Accessible tab bar and optional tab content container with underline and
/// pill/segmented variants, animated indicator, disabled tabs, and arrow-key
/// keyboard navigation.
class PiTabs extends StatefulWidget {
  /// Creates a [PiTabs].
  const PiTabs({
    super.key,
    required this.items,
    required this.activeId,
    required this.onChanged,
    this.variant = PiTabsVariant.underline,
    this.size = PiTabsSize.md,
    this.orientation = Axis.horizontal,
    this.contentPadding,
    this.showTrackBorder = true,
  });

  /// Ordered list of item descriptors.
  final List<PiTabItem> items;

  /// Identifier of the currently active item.
  final String activeId;

  /// Callback invoked whenever the value changes.
  final ValueChanged<String> onChanged;

  /// Visual style variant.
  final PiTabsVariant variant;

  /// Visual control size variant.
  final PiTabsSize size;

  /// Horizontal or vertical orientation.
  final Axis orientation;

  /// The content padding configuration value.
  final EdgeInsetsGeometry? contentPadding;

  /// Whether to show track border.
  final bool showTrackBorder;

  @override
  State<PiTabs> createState() => _PiTabsState();
}

class _PiTabsState extends State<PiTabs> {
  final GlobalKey _rowKey = GlobalKey();
  final List<FocusNode> _focusNodes = <FocusNode>[];
  final List<GlobalKey> _tabKeys = <GlobalKey>[];
  String? _hoveredId;
  String? _pressedId;
  String? _focusedId;
  double? _indicatorLeft;
  double? _indicatorWidth;
  bool _indicatorAnimated = false;

  @override
  void initState() {
    super.initState();
    _syncPerTabState();
    _scheduleIndicatorMeasure(animate: false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scheduleIndicatorMeasure(animate: false);
  }

  @override
  void didUpdateWidget(PiTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) {
      _syncPerTabState();
    }
    final bool activeChanged = oldWidget.activeId != widget.activeId;
    final bool layoutChanged =
        oldWidget.variant != widget.variant ||
        oldWidget.size != widget.size ||
        oldWidget.items.length != widget.items.length;
    if (activeChanged || layoutChanged) {
      _scheduleIndicatorMeasure(animate: activeChanged && !layoutChanged);
    }
  }

  @override
  void dispose() {
    for (final FocusNode node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _syncPerTabState() {
    while (_focusNodes.length < widget.items.length) {
      _focusNodes.add(FocusNode());
    }
    while (_focusNodes.length > widget.items.length) {
      _focusNodes.removeLast().dispose();
    }
    while (_tabKeys.length < widget.items.length) {
      _tabKeys.add(GlobalKey());
    }
    while (_tabKeys.length > widget.items.length) {
      _tabKeys.removeLast();
    }
  }

  void _scheduleIndicatorMeasure({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _measureActiveIndicator(animate: animate);
    });
  }

  void _measureActiveIndicator({required bool animate}) {
    final int activeIndex = widget.items.indexWhere(
      (PiTabItem item) => item.id == widget.activeId,
    );
    if (activeIndex < 0 || activeIndex >= _tabKeys.length) {
      if (_indicatorLeft != null || _indicatorWidth != null) {
        setState(() {
          _indicatorLeft = null;
          _indicatorWidth = null;
        });
      }
      return;
    }

    final RenderObject? rowRo = _rowKey.currentContext?.findRenderObject();
    final RenderObject? tabRo = _tabKeys[activeIndex].currentContext
        ?.findRenderObject();
    if (rowRo is! RenderBox ||
        tabRo is! RenderBox ||
        !rowRo.hasSize ||
        !tabRo.hasSize) {
      return;
    }

    final Offset tabOrigin = tabRo.localToGlobal(Offset.zero, ancestor: rowRo);
    final double nextLeft = tabOrigin.dx;
    final double nextWidth = tabRo.size.width;

    if (_indicatorLeft != nextLeft ||
        _indicatorWidth != nextWidth ||
        _indicatorAnimated != animate) {
      setState(() {
        _indicatorLeft = nextLeft;
        _indicatorWidth = nextWidth;
        _indicatorAnimated = animate;
      });
    }
  }

  void _moveSelection(int currentIndex, int delta) {
    final int len = widget.items.length;
    if (len == 0) {
      return;
    }
    for (int step = 1; step <= len; step++) {
      final int nextIndex = (currentIndex + delta * step) % len;
      final int wrapped = nextIndex < 0 ? nextIndex + len : nextIndex;
      final PiTabItem candidate = widget.items[wrapped];
      if (!candidate.disabled) {
        _focusNodes[wrapped].requestFocus();
        widget.onChanged(candidate.id);
        return;
      }
    }
  }

  void _selectEdge({required bool first}) {
    final Iterable<int> indices = first
        ? List<int>.generate(widget.items.length, (int i) => i)
        : List<int>.generate(
            widget.items.length,
            (int i) => widget.items.length - 1 - i,
          );
    for (final int idx in indices) {
      if (!widget.items[idx].disabled) {
        _focusNodes[idx].requestFocus();
        widget.onChanged(widget.items[idx].id);
        return;
      }
    }
  }

  KeyEventResult _handleKeyEvent(int index, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowRight ||
        (widget.orientation == Axis.vertical &&
            event.logicalKey == LogicalKeyboardKey.arrowDown)) {
      _moveSelection(index, 1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
        (widget.orientation == Axis.vertical &&
            event.logicalKey == LogicalKeyboardKey.arrowUp)) {
      _moveSelection(index, -1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.home) {
      _selectEdge(first: true);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.end) {
      _selectEdge(first: false);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.space) {
      final PiTabItem item = widget.items[index];
      if (!item.disabled) {
        widget.onChanged(item.id);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiMotionTokens motion = theme.motion;
    final bool isPill = widget.variant == PiTabsVariant.pill;

    final double controlHeight = switch (widget.size) {
      PiTabsSize.sm => theme.densityMetrics.controlSm,
      PiTabsSize.md => theme.densityMetrics.controlMd,
      PiTabsSize.lg => theme.densityMetrics.controlLg,
    };

    const double pillInset = 2;
    final double tabHeight = isPill
        ? (controlHeight - pillInset * 2 - theme.borders.thin * 2).clamp(
            24.0,
            double.infinity,
          )
        : controlHeight;

    final double hPad = switch (widget.size) {
      PiTabsSize.sm => PiSpacing.sm,
      PiTabsSize.md => PiSpacing.md,
      PiTabsSize.lg => PiSpacing.lg,
    };

    final double fontSize = switch (widget.size) {
      PiTabsSize.sm => 12,
      PiTabsSize.md => 13,
      PiTabsSize.lg => 14,
    };

    final PiTabItem? activeTab = widget.items
        .where((PiTabItem e) => e.id == widget.activeId)
        .cast<PiTabItem?>()
        .firstOrNull;

    final bool hasMeasuredIndicator =
        _indicatorLeft != null && _indicatorWidth != null;

    final Widget tabRow = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Stack(
        key: _rowKey,
        clipBehavior: Clip.none,
        children: <Widget>[
          if (isPill && hasMeasuredIndicator)
            AnimatedPositioned(
              duration: _indicatorAnimated ? motion.normal : Duration.zero,
              curve: motion.easeOut,
              left: _indicatorLeft!,
              top: 0,
              bottom: 0,
              width: _indicatorWidth!,
              child: IgnorePointer(
                child: AnimatedContainer(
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
                ),
              ),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              for (int i = 0; i < widget.items.length; i++)
                _buildTab(
                  context: context,
                  theme: theme,
                  item: widget.items[i],
                  index: i,
                  tabHeight: tabHeight,
                  hPad: hPad,
                  fontSize: fontSize,
                  hasMeasuredIndicator: hasMeasuredIndicator,
                ),
            ],
          ),
          if (!isPill && hasMeasuredIndicator)
            AnimatedPositioned(
              duration: _indicatorAnimated ? motion.normal : Duration.zero,
              curve: motion.easeOut,
              left: _indicatorLeft!,
              bottom: 0,
              width: _indicatorWidth!,
              height: 2,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.primary,
                    borderRadius: BorderRadius.circular(
                      theme.isPixel ? 0 : theme.radii.full,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    final Widget pillHeader = Container(
      height: controlHeight,
      padding: const EdgeInsets.all(pillInset),
      decoration: BoxDecoration(
        color: c.bgSubtle,
        borderRadius: BorderRadius.circular(theme.radii.md),
        border: Border.all(color: c.border, width: theme.borders.thin),
      ),
      child: tabRow,
    );

    final Widget underlineHeader = widget.showTrackBorder
        ? DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: c.border, width: theme.borders.thin),
              ),
            ),
            child: tabRow,
          )
        : tabRow;

    if (widget.orientation == Axis.vertical) {
      final Widget verticalRail = Container(
        decoration: isPill
            ? BoxDecoration(
                color: c.bgSubtle,
                borderRadius: BorderRadius.circular(theme.radii.md),
                border: Border.all(color: c.border, width: theme.borders.thin),
              )
            : BoxDecoration(
                border: Border(
                  right: BorderSide(color: c.border, width: theme.borders.thin),
                ),
              ),
        padding: isPill ? const EdgeInsets.all(pillInset) : EdgeInsets.zero,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < widget.items.length; i++)
              _buildTab(
                context: context,
                theme: theme,
                item: widget.items[i],
                index: i,
                tabHeight: tabHeight,
                hPad: hPad,
                fontSize: fontSize,
                hasMeasuredIndicator: false,
              ),
          ],
        ),
      );

      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          IntrinsicWidth(child: verticalRail),
          if (activeTab?.content != null)
            Expanded(
              child: Padding(
                padding:
                    widget.contentPadding ??
                    EdgeInsets.only(left: theme.spacing(4)),
                child: AnimatedSwitcher(
                  duration: motion.normal,
                  switchInCurve: motion.easeOut,
                  switchOutCurve: motion.easeInOut,
                  child: KeyedSubtree(
                    key: ValueKey<String>(activeTab!.id),
                    child: activeTab.content!,
                  ),
                ),
              ),
            ),
        ],
      );
    }

    if (activeTab?.content == null) {
      return isPill ? pillHeader : underlineHeader;
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool hasBoundedWidth = constraints.hasBoundedWidth;
        final Widget header = isPill
            ? (hasBoundedWidth
                  ? Align(alignment: Alignment.centerLeft, child: pillHeader)
                  : pillHeader)
            : underlineHeader;
        return Column(
          crossAxisAlignment: hasBoundedWidth
              ? CrossAxisAlignment.stretch
              : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            header,
            Padding(
              padding:
                  widget.contentPadding ??
                  EdgeInsets.only(top: theme.spacing(4)),
              child: AnimatedSwitcher(
                duration: motion.normal,
                switchInCurve: motion.easeOut,
                switchOutCurve: motion.easeInOut,
                child: KeyedSubtree(
                  key: ValueKey<String>(activeTab!.id),
                  child: activeTab.content!,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTab({
    required BuildContext context,
    required PiTheme theme,
    required PiTabItem item,
    required int index,
    required double tabHeight,
    required double hPad,
    required double fontSize,
    required bool hasMeasuredIndicator,
  }) {
    final PiColorPalette c = theme.colors;
    final PiMotionTokens motion = theme.motion;
    final bool isActive = item.id == widget.activeId;
    final bool isHovered = _hoveredId == item.id && !item.disabled;
    final bool isPressed = _pressedId == item.id && !item.disabled;
    final bool isFocused = _focusedId == item.id && !item.disabled;
    final bool isPill = widget.variant == PiTabsVariant.pill;

    final Color textColor = item.disabled
        ? c.textDisabled
        : (isActive ? c.primary : (isHovered ? c.text : c.textSecondary));

    final bool showFallbackPill = isPill && isActive && !hasMeasuredIndicator;
    final Color tabBg = showFallbackPill
        ? c.surface
        : (isPressed && !isActive
              ? c.bgPressed.withValues(alpha: 0.7)
              : (isHovered && !isActive
                    ? c.surfaceHover.withValues(alpha: isPill ? 0.65 : 0.5)
                    : c.surface.withValues(alpha: 0)));

    final Border? tabBorder = isFocused
        ? Border.all(color: c.primary, width: theme.borders.focusRingWidth)
        : (showFallbackPill
              ? Border.all(
                  color: theme.isPixel ? c.borderStrong : c.border,
                  width: theme.borders.thin,
                )
              : null);

    return KeyedSubtree(
      key: _tabKeys[index],
      child: Semantics(
        button: true,
        selected: isActive,
        enabled: !item.disabled,
        label: item.badge != null
            ? '${item.label} (${item.badge})'
            : item.label,
        child: Focus(
          focusNode: _focusNodes[index],
          canRequestFocus: !item.disabled,
          onFocusChange: (bool focused) {
            setState(() {
              _focusedId = focused
                  ? item.id
                  : (_focusedId == item.id ? null : _focusedId);
            });
          },
          onKeyEvent: (FocusNode node, KeyEvent event) =>
              _handleKeyEvent(index, event),
          child: MouseRegion(
            cursor: item.disabled
                ? SystemMouseCursors.forbidden
                : SystemMouseCursors.click,
            onEnter: (_) => setState(() => _hoveredId = item.id),
            onExit: (_) => setState(() {
              if (_hoveredId == item.id) {
                _hoveredId = null;
              }
            }),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: item.disabled ? null : () => widget.onChanged(item.id),
              onTapDown: item.disabled
                  ? null
                  : (_) => setState(() => _pressedId = item.id),
              onTapUp: item.disabled
                  ? null
                  : (_) => setState(() => _pressedId = null),
              onTapCancel: item.disabled
                  ? null
                  : () => setState(() => _pressedId = null),
              child: AnimatedScale(
                scale: isPressed && !theme.isPixel ? 0.98 : 1.0,
                duration: motion.fast,
                curve: motion.easeOut,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    AnimatedContainer(
                      duration: motion.fast,
                      curve: motion.easeOut,
                      height: tabHeight,
                      padding: EdgeInsets.symmetric(horizontal: hPad),
                      decoration: BoxDecoration(
                        color: tabBg,
                        borderRadius: BorderRadius.circular(
                          isPill ? theme.radii.sm : theme.radii.xs,
                        ),
                        border: tabBorder,
                        boxShadow: showFallbackPill
                            ? theme.shadows.sm
                            : const <BoxShadow>[],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          if (item.icon != null) ...<Widget>[
                            PiIcon(item.icon!, size: 15, color: textColor),
                            const SizedBox(width: PiSpacing.sm),
                          ],
                          Text(
                            item.label,
                            textHeightBehavior: piNormalizedTextHeightBehavior,
                            style: theme.typography.body.copyWith(
                              fontSize: fontSize,
                              fontWeight: isActive
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: textColor,
                            ),
                          ),
                          if (item.badge != null) ...<Widget>[
                            const SizedBox(width: PiSpacing.xs),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: isActive ? c.primarySubtle : c.bgMuted,
                                borderRadius: BorderRadius.circular(
                                  theme.isPixel ? 0 : theme.radii.full,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                child: Text(
                                  item.badge!,
                                  textHeightBehavior:
                                      piNormalizedTextHeightBehavior,
                                  style: theme.typography.caption.copyWith(
                                    fontSize: 11,
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                    color: isActive ? c.primary : c.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (!isPill && isActive && !hasMeasuredIndicator)
                      widget.orientation == Axis.vertical
                          ? Positioned(
                              top: 0,
                              bottom: 0,
                              right: 0,
                              child: Container(width: 2, color: c.primary),
                            )
                          : Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: Container(height: 2, color: c.primary),
                            ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
