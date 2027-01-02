import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Structural item kind for [PiMenuItem], mirroring `@ng-pi` `PI_MENU_ITEM_TYPES`.
enum PiMenuItemType {
  /// Standard interactive navigation item or expandable category parent.
  item,

  /// Non-collapsible section heading whose [PiMenuItem.children] render as
  /// top-level items underneath.
  group,

  /// Horizontal hairline separator between menu sections.
  divider,
}

/// Descriptor for an entry, section group, divider, or nested category inside
/// [PiMenu].
@immutable
class PiMenuItem {
  /// Creates a [PiMenuItem].
  const PiMenuItem({
    required this.id,
    required this.label,
    this.type = PiMenuItemType.item,
    this.icon,
    this.badge,
    this.disabled = false,
    this.children = const <PiMenuItem>[],
  });

  /// Unique identifier for this item.
  final String id;

  /// Display text label.
  final String label;

  /// Structural or semantic variant type.
  final PiMenuItemType type;

  /// Vector icon data rendered by this widget or entry.
  final PiIconData? icon;

  /// Optional badge text displayed beside the item.
  final String? badge;

  /// Whether disabled is enabled.
  final bool disabled;

  /// Child widgets arranged inside this container.
  final List<PiMenuItem> children;

  /// Whether this widget is divider.
  bool get isDivider => type == PiMenuItemType.divider;

  /// Whether this widget is group.
  bool get isGroup => type == PiMenuItemType.group;

  /// Whether this entry has children.
  bool get hasChildren => !isDivider && !isGroup && children.isNotEmpty;
}

/// Collapsible sidebar/tree navigation menu with clear category-vs-item
/// hierarchy, full-row keyboard-accessible hit targets, nested expandable
/// categories, section groups, dividers, and icon-rail collapsed mode.
class PiMenu extends StatefulWidget {
  /// Creates a [PiMenu].
  const PiMenu({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onSelect,
    this.collapsed = false,
    this.inline = false,
    this.expandedWidth = 240,
    this.collapsedWidth = 56,
    this.initialExpandedIds = const <String>{},
    this.expandedIds,
    this.onExpandedIdsChanged,
    this.onCollapsedParentTap,
    this.bordered = true,
    this.transparent = false,
    this.padding,
  });

  /// Ordered list of item descriptors.
  final List<PiMenuItem> items;

  /// Identifier of the currently selected item.
  final String selectedId;

  /// Callback invoked when an item is selected.
  final ValueChanged<String> onSelect;

  /// Whether collapsed is enabled.
  final bool collapsed;

  /// Whether inline is enabled.
  final bool inline;

  /// The expanded width configuration value.
  final double? expandedWidth;

  /// The collapsed width configuration value.
  final double collapsedWidth;

  /// The initial expanded ids configuration value.
  final Set<String> initialExpandedIds;

  /// The expanded ids configuration value.
  final Set<String>? expandedIds;

  /// Callback invoked when expanded ids changed occurs.
  final ValueChanged<Set<String>>? onExpandedIdsChanged;

  /// Callback invoked when collapsed parent tap occurs.
  final ValueChanged<PiMenuItem>? onCollapsedParentTap;

  /// Whether bordered is enabled.
  final bool bordered;

  /// Whether transparent is enabled.
  final bool transparent;

  /// Interior padding around the content.
  final EdgeInsetsGeometry? padding;

  @override
  State<PiMenu> createState() => _PiMenuState();
}

class _PiMenuState extends State<PiMenu> {
  late Set<String> _internalExpandedIds;
  final GlobalKey _stackKey = GlobalKey();
  final Map<String, GlobalKey> _itemKeys = <String, GlobalKey>{};
  Rect? _activeIndicatorRect;
  bool _indicatorAnimated = false;

  Set<String> get _effectiveExpandedIds =>
      widget.expandedIds ?? _internalExpandedIds;

  GlobalKey _keyForItem(String id) {
    return _itemKeys.putIfAbsent(id, GlobalKey.new);
  }

  void _scheduleIndicatorMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final BuildContext? stackCtx = _stackKey.currentContext;
      final BuildContext? itemCtx = _itemKeys[widget.selectedId]?.currentContext;
      if (stackCtx == null || itemCtx == null) {
        if (_activeIndicatorRect != null) {
          setState(() => _activeIndicatorRect = null);
        }
        return;
      }
      final RenderObject? stackBox = stackCtx.findRenderObject();
      final RenderObject? itemBox = itemCtx.findRenderObject();
      if (stackBox is! RenderBox ||
          itemBox is! RenderBox ||
          !stackBox.hasSize ||
          !itemBox.hasSize) {
        return;
      }
      final Offset offset = itemBox.localToGlobal(
        Offset.zero,
        ancestor: stackBox,
      );
      final Rect nextRect = offset & itemBox.size;
      if (_activeIndicatorRect != nextRect) {
        final bool hadPrevious = _activeIndicatorRect != null;
        setState(() {
          _activeIndicatorRect = nextRect;
          _indicatorAnimated = hadPrevious;
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _internalExpandedIds = Set<String>.from(widget.initialExpandedIds);
    _autoExpandActiveAncestors(_internalExpandedIds);
    _scheduleIndicatorMeasure();
  }

  @override
  void didUpdateWidget(PiMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedId != widget.selectedId ||
        oldWidget.items != widget.items ||
        oldWidget.collapsed != widget.collapsed ||
        oldWidget.expandedIds != widget.expandedIds) {
      if (widget.expandedIds == null) {
        _autoExpandActiveAncestors(_internalExpandedIds);
      } else {
        final Set<String> missing = <String>{};
        _collectActiveAncestors(widget.items, widget.selectedId, missing);
        if (missing.any((String id) => !widget.expandedIds!.contains(id))) {
          final Set<String> next = Set<String>.from(widget.expandedIds!)
            ..addAll(missing);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              widget.onExpandedIdsChanged?.call(next);
            }
          });
        }
      }
      _scheduleIndicatorMeasure();
    }
  }

  void _autoExpandActiveAncestors(Set<String> target) {
    _collectActiveAncestors(widget.items, widget.selectedId, target);
  }

  void _collectActiveAncestors(
    List<PiMenuItem> items,
    String selectedId,
    Set<String> out,
  ) {
    for (final PiMenuItem item in items) {
      if (item.isDivider) {
        continue;
      }
      if (item.isGroup) {
        _collectActiveAncestors(item.children, selectedId, out);
        continue;
      }
      if (item.hasChildren && _containsId(item, selectedId)) {
        out.add(item.id);
        _collectActiveAncestors(item.children, selectedId, out);
      }
    }
  }

  bool _containsId(PiMenuItem item, String target) {
    if (!item.isDivider && !item.isGroup && item.id == target) {
      return true;
    }
    for (final PiMenuItem child in item.children) {
      if (_containsId(child, target)) {
        return true;
      }
    }
    return false;
  }

  void _toggleGroup(String id) {
    final Set<String> next = Set<String>.from(_effectiveExpandedIds);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    if (widget.expandedIds == null) {
      setState(() => _internalExpandedIds = next);
    }
    widget.onExpandedIdsChanged?.call(next);
    _scheduleIndicatorMeasure();
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final Duration indicatorDuration = _indicatorAnimated
        ? PiMotion.normalOf(context)
        : Duration.zero;

    final Widget list = Stack(
      key: _stackKey,
      clipBehavior: Clip.none,
      children: <Widget>[
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < widget.items.length; i++)
              _buildEntry(
                theme: theme,
                item: widget.items[i],
                depth: 0,
                isFirst: i == 0,
              ),
          ],
        ),
        if (_activeIndicatorRect != null)
          AnimatedPositioned(
            duration: indicatorDuration,
            curve: PiMotion.easeStandard,
            left: _activeIndicatorRect!.left + (widget.collapsed ? 2 : 0),
            top: _activeIndicatorRect!.top + 7,
            height: (_activeIndicatorRect!.height - 14).clamp(12.0, 40.0),
            width: 3,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.primary,
                  borderRadius: BorderRadius.circular(theme.radii.full),
                ),
              ),
            ),
          ),
      ],
    );

    if (widget.inline) {
      return list;
    }

    return AnimatedContainer(
      duration: theme.motion.normal,
      curve: theme.motion.easeOut,
      width: widget.collapsed ? widget.collapsedWidth : widget.expandedWidth,
      padding:
          widget.padding ??
          (widget.transparent
              ? EdgeInsets.zero
              : EdgeInsets.all(widget.collapsed ? 6 : 8)),
      decoration: widget.transparent
          ? const BoxDecoration()
          : BoxDecoration(
              color: c.bgSubtle,
              borderRadius: BorderRadius.circular(theme.radii.xl),
              border: widget.bordered
                  ? Border.all(
                      color: theme.isPixel ? c.borderStrong : c.border,
                      width: theme.borders.thin,
                    )
                  : null,
            ),
      child: list,
    );
  }

  Widget _buildEntry({
    required PiTheme theme,
    required PiMenuItem item,
    required int depth,
    required bool isFirst,
  }) {
    final PiColorPalette c = theme.colors;
    if (item.isDivider) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: PiSpacing.sm),
        child: SizedBox(
          height: theme.borders.thin,
          child: ColoredBox(color: c.border),
        ),
      );
    }

    if (item.isGroup) {
      return Padding(
        padding: EdgeInsets.only(top: isFirst ? 0 : PiSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ClipRect(
              child: AnimatedSize(
                duration: theme.motion.normal,
                curve: theme.motion.easeOut,
                alignment: Alignment.topCenter,
                child: widget.collapsed
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(
                          10,
                          PiSpacing.xs,
                          10,
                          PiSpacing.xs,
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textHeightBehavior:
                                    piNormalizedTextHeightBehavior,
                                style: theme.typography.body.copyWith(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: c.text,
                                ),
                              ),
                            ),
                            if (item.badge != null) ...<Widget>[
                              const SizedBox(width: PiSpacing.xs),
                              _PiMenuBadge(label: item.badge!, selected: false),
                            ],
                          ],
                        ),
                      ),
              ),
            ),
            for (final PiMenuItem child in item.children)
              _buildEntry(theme: theme, item: child, depth: 0, isFirst: false),
          ],
        ),
      );
    }

    final bool isSelected = item.id == widget.selectedId;
    final bool isBranchActive =
        item.hasChildren && _containsId(item, widget.selectedId);
    final bool isExpanded =
        _effectiveExpandedIds.contains(item.id) && !widget.collapsed;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _PiMenuRow(
          key: _keyForItem(item.id),
          item: item,
          depth: depth,
          isFirst: isFirst,
          collapsed: widget.collapsed,
          isSelected: isSelected,
          isBranchActive: isBranchActive,
          isExpanded: isExpanded,
          onExpand: item.hasChildren && !widget.collapsed && !isExpanded
              ? () => _toggleGroup(item.id)
              : null,
          onCollapse: item.hasChildren && !widget.collapsed && isExpanded
              ? () => _toggleGroup(item.id)
              : null,
          onActivate: () {
            if (item.hasChildren) {
              if (widget.collapsed) {
                if (widget.onCollapsedParentTap != null) {
                  widget.onCollapsedParentTap!(item);
                } else {
                  widget.onSelect(item.id);
                }
              } else {
                _toggleGroup(item.id);
              }
            } else {
              widget.onSelect(item.id);
            }
          },
        ),
        if (item.hasChildren && !widget.collapsed)
          ClipRect(
            child: AnimatedSize(
              duration: theme.motion.normal,
              curve: theme.motion.easeOut,
              alignment: Alignment.topCenter,
              child: isExpanded
                  ? Padding(
                      padding: const EdgeInsets.only(
                        left: 18,
                        top: 2,
                        bottom: 6,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              color: c.border,
                              width: theme.borders.thin,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              for (final PiMenuItem child in item.children)
                                _buildEntry(
                                  theme: theme,
                                  item: child,
                                  depth: depth + 1,
                                  isFirst: false,
                                ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
      ],
    );
  }
}

class _PiMenuRow extends StatefulWidget {
  const _PiMenuRow({
    super.key,
    required this.item,
    required this.depth,
    required this.isFirst,
    required this.collapsed,
    required this.isSelected,
    required this.isBranchActive,
    required this.isExpanded,
    required this.onActivate,
    this.onExpand,
    this.onCollapse,
  });

  final PiMenuItem item;
  final int depth;
  final bool isFirst;
  final bool collapsed;
  final bool isSelected;
  final bool isBranchActive;
  final bool isExpanded;
  final VoidCallback onActivate;
  final VoidCallback? onExpand;
  final VoidCallback? onCollapse;

  @override
  State<_PiMenuRow> createState() => _PiMenuRowState();
}

class _PiMenuRowState extends State<_PiMenuRow> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiMotionTokens motion = theme.motion;
    final PiMenuItem item = widget.item;
    final bool interactive = !item.disabled;
    final bool isParent = widget.depth == 0 && item.hasChildren;
    final bool showSelectedBg =
        widget.isSelected || (widget.collapsed && widget.isBranchActive);

    final Color bg = showSelectedBg
        ? c.bgSelected
        : (_pressed && interactive
              ? c.bgPressed
              : (_hovered && interactive
                    ? c.surfaceHover
                    : c.surface.withValues(alpha: 0)));

    final Color fg = item.disabled
        ? c.textDisabled
        : (widget.isSelected || widget.isBranchActive
              ? c.primary
              : (isParent ? c.text : (_hovered ? c.text : c.textSecondary)));

    final double height = widget.depth == 0 ? 38 : 32;
    final double fontSize = isParent ? 14 : (widget.depth == 0 ? 13.5 : 13);
    final FontWeight fontWeight = isParent
        ? FontWeight.w600
        : (widget.isSelected
              ? FontWeight.w600
              : (widget.depth == 0 ? FontWeight.w500 : FontWeight.w400));

    return Padding(
      padding: EdgeInsets.only(
        top: isParent && !widget.isFirst ? 3 : 1,
        bottom: 1,
      ),
      child: Semantics(
        button: true,
        selected: widget.isSelected,
        enabled: interactive,
        expanded: item.hasChildren ? widget.isExpanded : null,
        label: item.badge != null
            ? '${item.label} (${item.badge})'
            : item.label,
        child: FocusableActionDetector(
          enabled: interactive,
          mouseCursor: interactive
              ? SystemMouseCursors.click
              : SystemMouseCursors.forbidden,
          onShowHoverHighlight: (bool hovered) {
            if (_hovered != hovered) {
              setState(() => _hovered = hovered);
            }
          },
          onShowFocusHighlight: (bool focused) {
            if (_focused != focused) {
              setState(() => _focused = focused);
            }
          },
          shortcuts: const <ShortcutActivator, Intent>{
            SingleActivator(LogicalKeyboardKey.arrowDown): NextFocusIntent(),
            SingleActivator(LogicalKeyboardKey.arrowUp): PreviousFocusIntent(),
            SingleActivator(LogicalKeyboardKey.arrowRight):
                _PiMenuExpandIntent(),
            SingleActivator(LogicalKeyboardKey.arrowLeft):
                _PiMenuCollapseIntent(),
          },
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                if (interactive) {
                  widget.onActivate();
                }
                return null;
              },
            ),
            ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
              onInvoke: (_) {
                if (interactive) {
                  widget.onActivate();
                }
                return null;
              },
            ),
            _PiMenuExpandIntent: CallbackAction<_PiMenuExpandIntent>(
              onInvoke: (_) {
                if (interactive) {
                  widget.onExpand?.call();
                }
                return null;
              },
            ),
            _PiMenuCollapseIntent: CallbackAction<_PiMenuCollapseIntent>(
              onInvoke: (_) {
                if (interactive) {
                  widget.onCollapse?.call();
                }
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: interactive ? widget.onActivate : null,
            onTapDown: interactive
                ? (_) => setState(() => _pressed = true)
                : null,
            onTapUp: interactive
                ? (_) => setState(() => _pressed = false)
                : null,
            onTapCancel: interactive
                ? () => setState(() => _pressed = false)
                : null,
            child: AnimatedScale(
              scale: _pressed && !theme.isPixel ? 0.985 : 1.0,
              duration: motion.fast,
              curve: motion.easeOut,
              child: AnimatedContainer(
                duration: motion.fast,
                curve: motion.easeOut,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(
                    widget.depth == 0 ? theme.radii.md : theme.radii.sm,
                  ),
                  border: _focused
                      ? Border.all(
                          color: c.primary,
                          width: theme.borders.focusRingWidth,
                        )
                      : null,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: height,
                  child: LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                          final bool iconOnly =
                              widget.collapsed || constraints.maxWidth < 88;
                          return Padding(
                            padding: EdgeInsets.only(
                              left: iconOnly
                                  ? 0
                                  : (widget.depth == 0 ? 12 : 10),
                              right: iconOnly ? 0 : 10,
                            ),
                            child: Row(
                              mainAxisAlignment: iconOnly
                                  ? MainAxisAlignment.center
                                  : MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                if (item.icon != null)
                                  Padding(
                                    padding: EdgeInsets.only(
                                      right: iconOnly ? 0 : PiSpacing.sm,
                                    ),
                                    child: PiIcon(
                                      item.icon!,
                                      size: widget.depth == 0 ? 16 : 14,
                                      color: fg,
                                    ),
                                  ),
                                if (!iconOnly) ...<Widget>[
                                  Expanded(
                                    child: Text(
                                      item.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textHeightBehavior:
                                          piNormalizedTextHeightBehavior,
                                      style: theme.typography.body.copyWith(
                                        fontSize: fontSize,
                                        fontWeight: fontWeight,
                                        color: fg,
                                      ),
                                    ),
                                  ),
                                  if (item.badge != null) ...<Widget>[
                                    const SizedBox(width: PiSpacing.xs),
                                    _PiMenuBadge(
                                      label: item.badge!,
                                      selected: widget.isSelected,
                                    ),
                                  ],
                                  if (item.hasChildren) ...<Widget>[
                                    const SizedBox(width: PiSpacing.xs),
                                    AnimatedRotation(
                                      duration: theme.motion
                                          .resolved(context)
                                          .normal,
                                      curve: PiMotion.easeStandard,
                                      turns: widget.isExpanded ? 0.25 : 0.0,
                                      child: PiIcon(
                                        PiIcons.chevronRight,
                                        size: 14,
                                        color: widget.isBranchActive
                                            ? c.primary
                                            : c.textMuted,
                                      ),
                                    ),
                                  ],
                                ],
                              ],
                            ),
                          );
                        },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PiMenuExpandIntent extends Intent {
  const _PiMenuExpandIntent();
}

class _PiMenuCollapseIntent extends Intent {
  const _PiMenuCollapseIntent();
}

class _PiMenuBadge extends StatelessWidget {
  const _PiMenuBadge({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected ? c.primary : c.sweet,
        borderRadius: BorderRadius.circular(theme.radii.sm),
        border: Border.all(
          color: selected ? c.primary : c.sweetBorder,
          width: theme.borders.thin,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          label,
          textHeightBehavior: piNormalizedTextHeightBehavior,
          style: theme.typography.code.copyWith(
            fontSize: 10.5,
            height: 1.0,
            fontWeight: FontWeight.w600,
            color: selected ? c.primaryFg : c.onSweet,
          ),
        ),
      ),
    );
  }
}
