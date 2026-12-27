import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Visual style variants for [PiTabs].
enum PiTabsVariant {
  underline,
  pill,
}

/// Control sizes for [PiTabs].
enum PiTabsSize {
  sm,
  md,
  lg,
}

/// Descriptor for a single tab inside [PiTabs].
@immutable
class PiTabItem {
  const PiTabItem({
    required this.id,
    required this.label,
    this.icon,
    this.badge,
    this.disabled = false,
    this.content,
  });

  final String id;
  final String label;
  final PiIconData? icon;
  final String? badge;
  final bool disabled;
  final Widget? content;
}

/// Accessible tab bar and optional tab content container with underline and
/// pill/segmented variants, animated indicator, disabled tabs, and arrow-key
/// keyboard navigation.
class PiTabs extends StatefulWidget {
  const PiTabs({
    super.key,
    required this.items,
    required this.activeId,
    required this.onChanged,
    this.variant = PiTabsVariant.underline,
    this.size = PiTabsSize.md,
    this.contentPadding,
  });

  final List<PiTabItem> items;
  final String activeId;
  final ValueChanged<String> onChanged;
  final PiTabsVariant variant;
  final PiTabsSize size;
  final EdgeInsetsGeometry? contentPadding;

  @override
  State<PiTabs> createState() => _PiTabsState();
}

class _PiTabsState extends State<PiTabs> {
  final List<FocusNode> _focusNodes = <FocusNode>[];
  String? _hoveredId;
  String? _focusedId;

  @override
  void initState() {
    super.initState();
    _syncFocusNodes();
  }

  @override
  void didUpdateWidget(PiTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) {
      _syncFocusNodes();
    }
  }

  @override
  void dispose() {
    for (final FocusNode node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _syncFocusNodes() {
    while (_focusNodes.length < widget.items.length) {
      _focusNodes.add(FocusNode());
    }
    while (_focusNodes.length > widget.items.length) {
      _focusNodes.removeLast().dispose();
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
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      _moveSelection(index, 1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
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

    final double tabHeight = switch (widget.size) {
      PiTabsSize.sm => theme.densityMetrics.controlSm,
      PiTabsSize.md => theme.densityMetrics.controlMd,
      PiTabsSize.lg => theme.densityMetrics.controlLg,
    };

    final double hPad = switch (widget.size) {
      PiTabsSize.sm => theme.spacing(2.5),
      PiTabsSize.md => theme.spacing(3.5),
      PiTabsSize.lg => theme.spacing(4),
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

    final Widget tabRow = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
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
            ),
        ],
      ),
    );

    final Widget header = widget.variant == PiTabsVariant.pill
        ? Align(
            alignment: Alignment.centerLeft,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.bgSubtle,
                borderRadius: BorderRadius.circular(theme.radii.md),
                border: Border.all(
                  color: c.border,
                  width: theme.borders.thin,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(theme.spacing(1)),
                child: tabRow,
              ),
            ),
          )
        : DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: c.border,
                  width: theme.borders.thin,
                ),
              ),
            ),
            child: tabRow,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        header,
        if (activeTab?.content != null)
          Padding(
            padding: widget.contentPadding ??
                EdgeInsets.only(top: theme.spacing(4)),
            child: AnimatedSwitcher(
              duration: PiMotion.normal,
              switchInCurve: PiMotion.standardCurve,
              child: KeyedSubtree(
                key: ValueKey<String>(activeTab!.id),
                child: activeTab.content!,
              ),
            ),
          ),
      ],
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
  }) {
    final PiColorPalette c = theme.colors;
    final bool isActive = item.id == widget.activeId;
    final bool isHovered = _hoveredId == item.id && !item.disabled;
    final bool isFocused = _focusedId == item.id && !item.disabled;
    final bool isPill = widget.variant == PiTabsVariant.pill;

    final Color textColor = item.disabled
        ? c.textDisabled
        : (isActive ? c.primary : (isHovered ? c.text : c.textSecondary));

    final Color pillBg = isPill
        ? (isActive
            ? c.surface
            : (isHovered
                ? c.surfaceHover.withValues(alpha: 0.7)
                : c.surface.withValues(alpha: 0)))
        : (isHovered ? c.surfaceHover.withValues(alpha: 0.5) : c.surface.withValues(alpha: 0));

    final Border? pillBorder = isPill
        ? Border.all(
            color: isActive
                ? (theme.isPixel ? c.borderStrong : c.border)
                : c.surface.withValues(alpha: 0),
            width: theme.borders.thin,
          )
        : null;

    return Focus(
      focusNode: _focusNodes[index],
      canRequestFocus: !item.disabled,
      onFocusChange: (bool focused) {
        setState(() {
          _focusedId = focused ? item.id : (_focusedId == item.id ? null : _focusedId);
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
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              AnimatedContainer(
                duration: PiMotion.fast,
                curve: PiMotion.standardCurve,
                height: tabHeight,
                padding: EdgeInsets.symmetric(horizontal: hPad),
                decoration: BoxDecoration(
                  color: pillBg,
                  borderRadius: BorderRadius.circular(
                    isPill ? theme.radii.sm : theme.radii.xs,
                  ),
                  border: isFocused
                      ? Border.all(
                          color: c.primary,
                          width: theme.borders.focusRingWidth,
                        )
                      : pillBorder,
                  boxShadow: isPill && isActive
                      ? theme.shadows.sm
                      : const <BoxShadow>[],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (item.icon != null) ...<Widget>[
                      PiIcon(
                        item.icon!,
                        size: 15,
                        color: textColor,
                      ),
                      SizedBox(width: theme.spacing(1.5)),
                    ],
                    Text(
                      item.label,
                      style: theme.typography.body.copyWith(
                        fontSize: fontSize,
                        fontWeight:
                            isActive ? FontWeight.w600 : FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                    if (item.badge != null) ...<Widget>[
                      SizedBox(width: theme.spacing(1.5)),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: isActive ? c.primarySubtle : c.bgMuted,
                          borderRadius: BorderRadius.circular(
                            theme.isPixel ? 0 : theme.radii.full,
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: theme.spacing(1.5),
                            vertical: 1,
                          ),
                          child: Text(
                            item.badge!,
                            style: theme.typography.caption.copyWith(
                              fontSize: 11,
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
              if (!isPill)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: AnimatedContainer(
                    duration: PiMotion.normal,
                    curve: PiMotion.standardCurve,
                    height: isActive ? 2 : 0,
                    color: isActive ? c.primary : c.surface.withValues(alpha: 0),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
