import 'dart:async';
import 'dart:math' as math;

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pi_dropdown_constants.dart';

/// Menu item descriptor for [PiDropdown].
@immutable
class PiDropdownItem {
  /// Creates a [PiDropdownItem].
  const PiDropdownItem({
    required this.id,
    required this.label,
    this.icon,
    this.shortcut,
    this.disabled = false,
    this.danger = false,
    this.dividerBefore = false,
    this.children,
  });

  /// Unique identifier for this item.
  final String id;

  /// Display text label.
  final String label;

  /// Vector icon data rendered by this widget or entry.
  final PiIconData? icon;

  /// Optional keyboard shortcut display label.
  final String? shortcut;

  /// Whether disabled is enabled.
  final bool disabled;

  /// Whether danger is enabled.
  final bool danger;

  /// Whether divider before is enabled.
  final bool dividerBefore;

  /// Optional nested submenu items for multi-level cascading menus.
  final List<PiDropdownItem>? children;

  /// Whether this item opens a cascading submenu instead of acting as a leaf.
  bool get hasChildren => children != null && children!.isNotEmpty;
}

/// Anchored dropdown menu backed by [PiOverlay] with recursive cascading
/// submenus, keyboard navigation, dividers, icons, shortcuts, and danger items.
class PiDropdown extends StatefulWidget {
  /// Creates a [PiDropdown].
  const PiDropdown({
    super.key,
    required this.items,
    required this.onSelect,
    required this.child,
    this.placement = PiOverlayPlacement.bottomStart,
    this.menuWidth = 224,
    this.closeOnSelect = true,
    this.disabled = false,
  });

  /// Ordered list of item descriptors.
  final List<PiDropdownItem> items;

  /// Callback invoked when an enabled leaf item is selected.
  final ValueChanged<PiDropdownItem> onSelect;

  /// Primary child widget rendered inside this widget.
  final Widget child;

  /// Preferred anchor placement for the overlay.
  final PiOverlayPlacement placement;

  /// The menu width configuration value.
  final double menuWidth;

  /// Whether close on select is enabled.
  final bool closeOnSelect;

  /// Whether disabled is enabled.
  final bool disabled;

  /// Returns whether the nearest enclosing [PiDropdown] is currently open.
  static bool isOpenOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<_PiDropdownScope>()
            ?.isOpen ??
        false;
  }

  @override
  State<PiDropdown> createState() => _PiDropdownState();
}

/// Rotating chevron icon that automatically animates (`0` to `0.5` turns) when
/// placed inside a [PiDropdown] trigger.
class PiDropdownChevron extends StatelessWidget {
  /// Creates a [PiDropdownChevron].
  const PiDropdownChevron({super.key, this.size, this.color});

  /// Visual control size variant.
  final double? size;

  /// Optional foreground or accent color override.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final bool isOpen = PiDropdown.isOpenOf(context);
    return AnimatedRotation(
      duration: theme.motion.fast,
      curve: theme.motion.easeOut,
      turns: isOpen ? 0.5 : 0.0,
      child: PiIcon(PiIcons.chevronDown, size: size, color: color),
    );
  }
}

class _PiDropdownScope extends InheritedWidget {
  const _PiDropdownScope({required this.isOpen, required super.child});

  final bool isOpen;

  @override
  bool updateShouldNotify(_PiDropdownScope oldWidget) =>
      isOpen != oldWidget.isOpen;
}

class _PiSubmenuEntryHandle {
  _PiSubmenuEntryHandle({
    required this.depth,
    required this.parentIndex,
    required this.parentItem,
    required this.parentPanelRect,
    required this.parentItemRect,
    required this.panelKey,
    required this.hostKey,
    required this.openedByHover,
  });

  final int depth;
  final int parentIndex;
  final PiDropdownItem parentItem;
  final Rect parentPanelRect;
  final Rect parentItemRect;
  final GlobalKey panelKey;
  final GlobalKey<_PiSubmenuOverlayHostState> hostKey;
  late OverlayEntry overlayEntry;
  int highlightedIndex = -1;
  int? pressedIndex;
  bool openedByHover;
  bool isClosing = false;
  bool isInserted = false;
  bool isRemoved = false;
  final Map<int, GlobalKey> itemKeys = <int, GlobalKey>{};

  GlobalKey itemKeyFor(int index) =>
      itemKeys.putIfAbsent(index, GlobalKey.new);

  void removeEntrySafely() {
    if (!isInserted || isRemoved) {
      return;
    }
    isRemoved = true;
    overlayEntry.remove();
  }
}

class _PiDropdownState extends State<PiDropdown> {
  final FocusNode _triggerFocusNode = FocusNode();
  final GlobalKey _rootPanelKey = GlobalKey();
  final Map<int, GlobalKey> _rootItemKeys = <int, GlobalKey>{};

  final List<_PiSubmenuEntryHandle> _activeSubmenus = <_PiSubmenuEntryHandle>[];
  final Set<_PiSubmenuEntryHandle> _closingHandles = <_PiSubmenuEntryHandle>{};

  Timer? _hoverIntentTimer;
  int? _pendingHoverDepth;
  int? _pendingHoverIndex;

  bool _open = false;
  int _highlightedIndex = -1;
  int? _pressedIndex;

  @override
  void didUpdateWidget(PiDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.disabled && _open) {
      _close();
    } else if (_open && !identical(widget.items, oldWidget.items)) {
      _closeSubmenusFromDepth(1);
    }
  }

  @override
  void dispose() {
    _removeAllSubmenusImmediately();
    _triggerFocusNode.dispose();
    super.dispose();
  }

  GlobalKey _rootItemKeyFor(int index) =>
      _rootItemKeys.putIfAbsent(index, GlobalKey.new);

  GlobalKey _panelKeyForDepth(int depth) {
    if (depth == 0) {
      return _rootPanelKey;
    }
    return _activeSubmenus[depth - 1].panelKey;
  }

  GlobalKey _itemKeyFor(int depth, int index) {
    if (depth == 0) {
      return _rootItemKeyFor(index);
    }
    if (depth - 1 >= _activeSubmenus.length) {
      return GlobalKey();
    }
    return _activeSubmenus[depth - 1].itemKeyFor(index);
  }

  List<PiDropdownItem> _itemsAtDepth(int depth) {
    if (depth == 0) {
      return widget.items;
    }
    if (depth - 1 >= _activeSubmenus.length) {
      return const <PiDropdownItem>[];
    }
    return _activeSubmenus[depth - 1].parentItem.children ??
        const <PiDropdownItem>[];
  }

  int _highlightedIndexAt(int depth) {
    if (depth == 0) {
      return _highlightedIndex;
    }
    if (depth - 1 >= _activeSubmenus.length) {
      return -1;
    }
    return _activeSubmenus[depth - 1].highlightedIndex;
  }

  void _setHighlightedIndex(int depth, int index) {
    if (depth == 0) {
      if (_highlightedIndex != index) {
        setState(() => _highlightedIndex = index);
      }
      return;
    }
    if (depth - 1 >= _activeSubmenus.length) {
      return;
    }
    final _PiSubmenuEntryHandle handle = _activeSubmenus[depth - 1];
    if (handle.highlightedIndex != index) {
      handle.highlightedIndex = index;
      handle.overlayEntry.markNeedsBuild();
    }
  }

  void _setPressedIndex(int depth, int? index) {
    if (depth == 0) {
      if (_pressedIndex != index) {
        setState(() => _pressedIndex = index);
      }
      return;
    }
    if (depth - 1 >= _activeSubmenus.length) {
      return;
    }
    final _PiSubmenuEntryHandle handle = _activeSubmenus[depth - 1];
    if (handle.pressedIndex != index) {
      handle.pressedIndex = index;
      handle.overlayEntry.markNeedsBuild();
    }
  }

  void _markLevelNeedsBuild(int depth) {
    if (depth == 0) {
      if (mounted) {
        setState(() {});
      }
      return;
    }
    if (depth - 1 < _activeSubmenus.length) {
      _activeSubmenus[depth - 1].overlayEntry.markNeedsBuild();
    }
  }

  void _cancelHoverIntent() {
    _hoverIntentTimer?.cancel();
    _hoverIntentTimer = null;
    _pendingHoverDepth = null;
    _pendingHoverIndex = null;
  }

  Rect? _measureRect(GlobalKey key) {
    final BuildContext? ctx = key.currentContext;
    if (ctx == null) {
      return null;
    }
    final RenderObject? renderObject = ctx.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return null;
    }
    final Offset topLeft = renderObject.localToGlobal(Offset.zero);
    return topLeft & renderObject.size;
  }

  void _toggle() {
    if (widget.disabled) {
      return;
    }
    if (_open) {
      _close();
      return;
    }
    setState(() {
      _open = true;
      _highlightedIndex = _firstEnabledIndex(widget.items);
      _pressedIndex = null;
    });
    _triggerFocusNode.requestFocus();
  }

  void _close() {
    _cancelHoverIntent();
    _closeSubmenusFromDepth(1);
    if (_open) {
      setState(() {
        _open = false;
        _highlightedIndex = -1;
        _pressedIndex = null;
      });
    }
  }

  void _removeAllSubmenusImmediately() {
    _cancelHoverIntent();
    for (final _PiSubmenuEntryHandle handle in _activeSubmenus) {
      handle.isClosing = true;
      handle.removeEntrySafely();
    }
    _activeSubmenus.clear();
    for (final _PiSubmenuEntryHandle handle in _closingHandles.toList()) {
      handle.removeEntrySafely();
    }
    _closingHandles.clear();
  }

  void _closeSubmenusFromDepth(int startDepth) {
    final int startIndex = startDepth - 1;
    if (startIndex < 0 || startIndex >= _activeSubmenus.length) {
      return;
    }

    final List<_PiSubmenuEntryHandle> toClose = _activeSubmenus.sublist(
      startIndex,
    );
    _activeSubmenus.removeRange(startIndex, _activeSubmenus.length);

    for (final _PiSubmenuEntryHandle handle in toClose) {
      handle.isClosing = true;
      final _PiSubmenuOverlayHostState? hostState = handle.hostKey.currentState;
      if (hostState != null && hostState.mounted) {
        _closingHandles.add(handle);
        hostState.beginClose();
      } else {
        // Entry was inserted this frame and has not mounted its host yet;
        // remove it immediately via handle.removeEntrySafely() even though
        // OverlayEntry.mounted is still false before the next frame.
        handle.removeEntrySafely();
      }
    }

    // Repaint the parent level so its open-parent highlight clears cleanly.
    final int parentDepth = startDepth - 1;
    if (parentDepth >= 0 && _open) {
      _markLevelNeedsBuild(parentDepth);
    }
  }

  void _openSubmenu({
    required int parentDepth,
    required int parentIndex,
    required PiDropdownItem item,
    bool highlightFirstChild = false,
    bool openedByHover = false,
  }) {
    if (!mounted || !_open || item.disabled || !item.hasChildren) {
      return;
    }
    final int targetDepth = parentDepth + 1;

    // If this exact submenu is already open at targetDepth, just prune deeper levels.
    if (_activeSubmenus.length >= targetDepth &&
        _activeSubmenus[targetDepth - 1].parentIndex == parentIndex &&
        identical(_activeSubmenus[targetDepth - 1].parentItem, item)) {
      _closeSubmenusFromDepth(targetDepth + 1);
      if (highlightFirstChild) {
        _setHighlightedIndex(targetDepth, _firstEnabledIndex(item.children!));
      }
      return;
    }

    final OverlayState? overlayState = Overlay.maybeOf(
      context,
      rootOverlay: true,
    );
    if (overlayState == null) {
      return;
    }

    final Rect? parentPanelRect = _measureRect(_panelKeyForDepth(parentDepth));
    final Rect? parentItemRect = _measureRect(
      _itemKeyFor(parentDepth, parentIndex),
    );
    if (parentPanelRect == null || parentItemRect == null) {
      return;
    }

    // Close any sibling or deeper submenus at or below targetDepth.
    _closeSubmenusFromDepth(targetDepth);

    final PiTheme theme = context.piTheme;
    final GlobalKey panelKey = GlobalKey();
    final GlobalKey<_PiSubmenuOverlayHostState> hostKey =
        GlobalKey<_PiSubmenuOverlayHostState>();

    final _PiSubmenuEntryHandle handle = _PiSubmenuEntryHandle(
      depth: targetDepth,
      parentIndex: parentIndex,
      parentItem: item,
      parentPanelRect: parentPanelRect,
      parentItemRect: parentItemRect,
      panelKey: panelKey,
      hostKey: hostKey,
      openedByHover: openedByHover,
    );

    if (highlightFirstChild) {
      handle.highlightedIndex = _firstEnabledIndex(item.children!);
    }

    handle.overlayEntry = OverlayEntry(
      builder: (BuildContext overlayContext) {
        return _PiSubmenuOverlayHost(
          key: hostKey,
          theme: theme,
          parentPanelRect: handle.parentPanelRect,
          parentItemRect: handle.parentItemRect,
          menuWidth: widget.menuWidth,
          itemCount: item.children!.length,
          panelKey: handle.panelKey,
          onPanelEnter: () => _handleSubmenuPanelEnter(handle.depth),
          onRemoved: () {
            _closingHandles.remove(handle);
            handle.removeEntrySafely();
          },
          contentBuilder: (BuildContext contentContext) {
            return _buildMenuList(
              theme: contentContext.piTheme,
              items: item.children!,
              depth: handle.depth,
              submenuHandle: handle,
            );
          },
        );
      },
    );

    _activeSubmenus.add(handle);
    handle.isInserted = true;
    overlayState.insert(handle.overlayEntry);
    _setHighlightedIndex(parentDepth, parentIndex);
    _markLevelNeedsBuild(parentDepth);
  }

  void _handleSubmenuPanelEnter(int depth) {
    _cancelHoverIntent();
    if (depth - 1 < _activeSubmenus.length) {
      final int parentIndex = _activeSubmenus[depth - 1].parentIndex;
      _setHighlightedIndex(depth - 1, parentIndex);
    }
  }

  void _handleItemHoverEnter({
    required int depth,
    required int index,
    required PiDropdownItem item,
  }) {
    if (item.disabled || !_open) {
      return;
    }

    _setHighlightedIndex(depth, index);

    if (item.hasChildren) {
      final bool alreadyOpen =
          _activeSubmenus.length > depth &&
          _activeSubmenus[depth].parentIndex == index &&
          identical(_activeSubmenus[depth].parentItem, item);
      if (alreadyOpen) {
        _cancelHoverIntent();
        return;
      }

      _cancelHoverIntent();
      _pendingHoverDepth = depth;
      _pendingHoverIndex = index;
      _hoverIntentTimer = Timer(PiDropdownConstants.hoverIntentDelay, () {
        if (!mounted || !_open) {
          return;
        }
        _pendingHoverDepth = null;
        _pendingHoverIndex = null;
        _openSubmenu(
          parentDepth: depth,
          parentIndex: index,
          item: item,
          openedByHover: true,
        );
      });
      return;
    }

    // Hovering a leaf item: if deeper submenus are open, schedule hover-intent
    // dismissal so diagonal pointer movement into a child panel doesn't close it.
    _cancelHoverIntent();
    if (_activeSubmenus.length > depth) {
      _pendingHoverDepth = depth;
      _pendingHoverIndex = index;
      _hoverIntentTimer = Timer(PiDropdownConstants.hoverIntentDelay, () {
        if (!mounted || !_open) {
          return;
        }
        _pendingHoverDepth = null;
        _pendingHoverIndex = null;
        _closeSubmenusFromDepth(depth + 1);
      });
    }
  }

  void _handleItemHoverExit({
    required int depth,
    required int index,
    required PiDropdownItem item,
  }) {
    if (item.disabled) {
      return;
    }
    if (item.hasChildren &&
        _pendingHoverDepth == depth &&
        _pendingHoverIndex == index) {
      _cancelHoverIntent();
    }
  }

  void _handleItemTap({
    required int depth,
    required int index,
    required PiDropdownItem item,
  }) {
    if (item.disabled) {
      return;
    }
    _cancelHoverIntent();

    if (item.hasChildren) {
      _setHighlightedIndex(depth, index);
      final bool alreadyOpen =
          _activeSubmenus.length > depth &&
          _activeSubmenus[depth].parentIndex == index &&
          identical(_activeSubmenus[depth].parentItem, item);
      if (alreadyOpen) {
        final _PiSubmenuEntryHandle openHandle = _activeSubmenus[depth];
        if (openHandle.openedByHover) {
          // Clicking a parent row right after hover opened it pins the submenu
          // open instead of immediately toggling it shut on the same click.
          openHandle.openedByHover = false;
        } else {
          _closeSubmenusFromDepth(depth + 1);
        }
      } else {
        _openSubmenu(parentDepth: depth, parentIndex: index, item: item);
      }
      return;
    }

    if (widget.closeOnSelect) {
      _close();
    }
    widget.onSelect(item);
  }

  int _firstEnabledIndex(List<PiDropdownItem> items) {
    for (int i = 0; i < items.length; i++) {
      if (!items[i].disabled) {
        return i;
      }
    }
    return -1;
  }

  void _moveHighlight(int depth, int delta) {
    final List<PiDropdownItem> items = _itemsAtDepth(depth);
    final int len = items.length;
    if (len == 0) {
      return;
    }
    final int current = _highlightedIndexAt(depth);
    final int base = current < 0 ? (delta > 0 ? -1 : len) : current;
    for (int step = 1; step <= len; step++) {
      final int idx = (base + delta * step) % len;
      final int wrapped = idx < 0 ? idx + len : idx;
      if (!items[wrapped].disabled) {
        _setHighlightedIndex(depth, wrapped);
        return;
      }
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    if (!_open) {
      if (event.logicalKey == LogicalKeyboardKey.arrowDown ||
          event.logicalKey == LogicalKeyboardKey.enter ||
          event.logicalKey == LogicalKeyboardKey.space) {
        _toggle();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    final int activeDepth = _activeSubmenus.length;
    final List<PiDropdownItem> activeItems = _itemsAtDepth(activeDepth);
    final int activeIndex = _highlightedIndexAt(activeDepth);

    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _moveHighlight(activeDepth, 1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _moveHighlight(activeDepth, -1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      if (activeIndex >= 0 && activeIndex < activeItems.length) {
        final PiDropdownItem item = activeItems[activeIndex];
        if (!item.disabled && item.hasChildren) {
          _cancelHoverIntent();
          _openSubmenu(
            parentDepth: activeDepth,
            parentIndex: activeIndex,
            item: item,
            highlightFirstChild: true,
          );
        }
      }
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      if (_activeSubmenus.isNotEmpty) {
        _cancelHoverIntent();
        _closeSubmenusFromDepth(_activeSubmenus.length);
      }
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.space) {
      if (activeIndex >= 0 && activeIndex < activeItems.length) {
        final PiDropdownItem item = activeItems[activeIndex];
        if (!item.disabled) {
          if (item.hasChildren) {
            _cancelHoverIntent();
            _openSubmenu(
              parentDepth: activeDepth,
              parentIndex: activeIndex,
              item: item,
              highlightFirstChild: true,
            );
          } else {
            _handleItemTap(depth: activeDepth, index: activeIndex, item: item);
          }
        }
      }
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      if (_activeSubmenus.isNotEmpty) {
        _cancelHoverIntent();
        _closeSubmenusFromDepth(_activeSubmenus.length);
      } else {
        _close();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return PiOverlay(
      open: _open,
      onDismiss: _close,
      dismissOnEscape: false,
      placement: widget.placement,
      offset: 6,
      overlayBuilder:
          (BuildContext overlayContext, PiOverlayPlacement resolvedPlacement) {
            final PiTheme theme = overlayContext.piTheme;
            return _buildPanelContainer(
              theme: theme,
              panelKey: _rootPanelKey,
              child: _buildMenuList(
                theme: theme,
                items: widget.items,
                depth: 0,
              ),
            );
          },
      child: _PiDropdownScope(
        isOpen: _open,
        child: Focus(
          focusNode: _triggerFocusNode,
          canRequestFocus: !widget.disabled,
          onKeyEvent: _handleKeyEvent,
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerUp: (PointerUpEvent event) {
              if (!widget.disabled && event.buttons == 0) {
                _toggle();
              }
            },
            child: widget.child,
          ),
        ),
      ),
    );
  }

  Widget _buildPanelContainer({
    required PiTheme theme,
    required GlobalKey panelKey,
    required Widget child,
  }) {
    final PiColorPalette c = theme.colors;
    return Container(
      key: panelKey,
      width: widget.menuWidth,
      padding: const EdgeInsets.all(PiDropdownConstants.panelPadding),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(theme.radii.lg),
        border: Border.all(
          color: c.borderStrong,
          width: theme.borders.thin,
        ),
        boxShadow: theme.shadows.lg,
      ),
      child: child,
    );
  }

  Widget _buildMenuList({
    required PiTheme theme,
    required List<PiDropdownItem> items,
    required int depth,
    _PiSubmenuEntryHandle? submenuHandle,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < items.length; i++) ...<Widget>[
          if (items[i].dividerBefore && i > 0)
            Padding(
              padding: EdgeInsets.symmetric(vertical: theme.spacing(1)),
              child: const PiDivider(),
            ),
          _buildMenuItem(
            theme: theme,
            item: items[i],
            depth: depth,
            index: i,
            submenuHandle: submenuHandle,
          ),
        ],
      ],
    );
  }

  Widget _buildMenuItem({
    required PiTheme theme,
    required PiDropdownItem item,
    required int depth,
    required int index,
    _PiSubmenuEntryHandle? submenuHandle,
  }) {
    final PiColorPalette c = theme.colors;
    final bool isClosingSubmenu = submenuHandle?.isClosing ?? false;
    final bool isOpenParent =
        !isClosingSubmenu &&
        depth < _activeSubmenus.length &&
        _activeSubmenus[depth].parentIndex == index &&
        identical(_activeSubmenus[depth].parentItem, item);
    final int currentHighlight = submenuHandle != null
        ? submenuHandle.highlightedIndex
        : _highlightedIndex;
    final int? currentPressed = submenuHandle != null
        ? submenuHandle.pressedIndex
        : _pressedIndex;
    final bool highlighted =
        (currentHighlight == index || isOpenParent) && !item.disabled;
    final bool pressed = currentPressed == index && !item.disabled;

    final Color bg = pressed
        ? (item.danger ? c.errorBg : c.bgPressed)
        : (highlighted
              ? (item.danger ? c.errorBg : c.surfaceHover)
              : c.surface.withValues(alpha: 0));
    final Color fg = item.disabled
        ? c.textDisabled
        : (item.danger ? c.error : c.text);

    return KeyedSubtree(
      key: submenuHandle != null
          ? submenuHandle.itemKeyFor(index)
          : _rootItemKeyFor(index),
      child: MouseRegion(
        cursor: item.disabled
            ? SystemMouseCursors.forbidden
            : SystemMouseCursors.click,
        onEnter: item.disabled
            ? null
            : (_) => _handleItemHoverEnter(
                depth: depth,
                index: index,
                item: item,
              ),
        onExit: item.disabled
            ? null
            : (_) => _handleItemHoverExit(
                depth: depth,
                index: index,
                item: item,
              ),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: item.disabled
              ? null
              : () => _handleItemTap(depth: depth, index: index, item: item),
          onTapDown: item.disabled
              ? null
              : (_) => _setPressedIndex(depth, index),
          onTapUp: item.disabled ? null : (_) => _setPressedIndex(depth, null),
          onTapCancel: item.disabled
              ? null
              : () => _setPressedIndex(depth, null),
          child: AnimatedContainer(
            duration: theme.motion.fast,
            curve: theme.motion.easeOut,
            height: PiDropdownConstants.itemHeight,
            margin: const EdgeInsets.symmetric(vertical: 1),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(theme.radii.sm),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                if (item.icon != null) ...<Widget>[
                  PiIcon(item.icon!, size: 14, color: fg),
                  const SizedBox(width: PiSpacing.sm),
                ],
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: piNormalizedTextHeightBehavior,
                    style: theme.typography.body.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: fg,
                    ),
                  ),
                ),
                if (item.shortcut != null) ...<Widget>[
                  const SizedBox(width: PiSpacing.sm),
                  Text(
                    item.shortcut!,
                    textHeightBehavior: piNormalizedTextHeightBehavior,
                    style: theme.typography.code.copyWith(
                      fontSize: 11,
                      color: fg.withValues(alpha: 0.7),
                    ),
                  ),
                ],
                if (item.hasChildren) ...<Widget>[
                  const SizedBox(width: PiSpacing.sm),
                  PiIcon(
                    PiIcons.chevronRight,
                    size: 14,
                    color: item.disabled
                        ? c.textDisabled
                        : fg.withValues(alpha: 0.7),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PiSubmenuOverlayHost extends StatefulWidget {
  const _PiSubmenuOverlayHost({
    super.key,
    required this.theme,
    required this.parentPanelRect,
    required this.parentItemRect,
    required this.menuWidth,
    required this.itemCount,
    required this.panelKey,
    required this.onPanelEnter,
    required this.onRemoved,
    required this.contentBuilder,
  });

  final PiTheme theme;
  final Rect parentPanelRect;
  final Rect parentItemRect;
  final double menuWidth;
  final int itemCount;
  final GlobalKey panelKey;
  final VoidCallback onPanelEnter;
  final VoidCallback onRemoved;
  final WidgetBuilder contentBuilder;

  @override
  State<_PiSubmenuOverlayHost> createState() => _PiSubmenuOverlayHostState();
}

class _PiSubmenuOverlayHostState extends State<_PiSubmenuOverlayHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _closing = false;
  Size _measuredSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: PiMotion.fast,
      reverseDuration: PiMotion.fast,
    );
    _controller.addStatusListener(_handleStatus);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _closing) {
        return;
      }
      _syncMeasuredSize();
      final Duration dur = widget.theme.motion.resolved(context).fast;
      _controller.duration = dur;
      _controller.reverseDuration = dur;
      if (dur == Duration.zero) {
        _controller.value = 1.0;
      } else {
        _controller.forward(from: 0);
      }
    });
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && _closing) {
      widget.onRemoved();
    }
  }

  void _syncMeasuredSize() {
    final BuildContext? ctx = widget.panelKey.currentContext;
    if (ctx == null) {
      return;
    }
    final RenderObject? renderObject = ctx.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return;
    }
    if (renderObject.size != _measuredSize) {
      setState(() => _measuredSize = renderObject.size);
    }
  }

  void beginClose() {
    if (_closing) {
      return;
    }
    setState(() => _closing = true);
    final Duration dur = widget.theme.motion.resolved(context).fast;
    _controller.reverseDuration = dur;
    if (dur == Duration.zero ||
        _controller.status == AnimationStatus.dismissed) {
      widget.onRemoved();
    } else {
      _controller.reverse().whenCompleteOrCancel(() {
        if (_closing) {
          widget.onRemoved();
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = widget.theme;
    final PiColorPalette c = theme.colors;
    final PiMotionTokens motion = theme.motion.resolved(context);
    final Size viewport = MediaQuery.sizeOf(context);
    const double pad = PiDropdownConstants.viewportPadding;

    final double maxPanelWidth = (viewport.width - pad * 2).clamp(
      120.0,
      double.infinity,
    );
    final double panelWidth =
        (_measuredSize.width > 0 ? _measuredSize.width : widget.menuWidth)
            .clamp(0.0, maxPanelWidth);
    final double panelHeight = _measuredSize.height > 0
        ? _measuredSize.height
        : widget.itemCount * (PiDropdownConstants.itemHeight + 2) +
              PiDropdownConstants.panelPadding * 2;

    final double rightX =
        widget.parentPanelRect.left +
        widget.parentPanelRect.width +
        PiDropdownConstants.submenuHorizontalGap;
    final bool flipLeft = rightX + panelWidth > viewport.width - pad;
    final double rawX = flipLeft
        ? widget.parentPanelRect.left -
              panelWidth -
              PiDropdownConstants.submenuHorizontalGap
        : rightX;
    final double left = rawX.clamp(
      pad,
      math.max(pad, viewport.width - panelWidth - pad),
    );
    final double rawY =
        widget.parentItemRect.top + PiDropdownConstants.submenuVerticalOffset;
    final double top = rawY.clamp(
      pad,
      math.max(pad, viewport.height - panelHeight - pad),
    );

    final double slideDist = theme.isPixel ? 2.0 : 5.0;
    final Offset enterSlide = flipLeft
        ? Offset(slideDist, 0)
        : Offset(-slideDist, 0);
    final Alignment scaleAlignment = flipLeft
        ? Alignment.topRight
        : Alignment.topLeft;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _syncMeasuredSize();
      }
    });

    return PiThemeScope(
      theme: theme,
      child: DefaultTextStyle(
        style: theme.typography.body.copyWith(color: c.text),
        textHeightBehavior: piNormalizedTextHeightBehavior,
        child: Stack(
          children: <Widget>[
            Positioned(
              left: left,
              top: top,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (BuildContext ctx, Widget? child) {
                  final Curve curve = _closing
                      ? PiMotion.easeExit
                      : PiMotion.easeEnter;
                  final double t = curve.transform(_controller.value);
                  final double scale =
                      motion.overlayEnterScale +
                      (1.0 - motion.overlayEnterScale) * t;
                  final Offset offset =
                      Offset.lerp(enterSlide, Offset.zero, t) ?? Offset.zero;
                  return Opacity(
                    opacity: t.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: offset,
                      child: Transform.scale(
                        scale: scale,
                        alignment: scaleAlignment,
                        child: child,
                      ),
                    ),
                  );
                },
                child: IgnorePointer(
                  ignoring: _closing,
                  child: MouseRegion(
                    onEnter: (_) => widget.onPanelEnter(),
                    child: Listener(
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: (_) {},
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: maxPanelWidth,
                          maxHeight: (viewport.height - pad * 2).clamp(
                            120.0,
                            double.infinity,
                          ),
                        ),
                        child: Container(
                          key: widget.panelKey,
                          width: widget.menuWidth,
                          padding: const EdgeInsets.all(
                            PiDropdownConstants.panelPadding,
                          ),
                          decoration: BoxDecoration(
                            color: c.surface,
                            borderRadius: BorderRadius.circular(theme.radii.lg),
                            border: Border.all(
                              color: c.borderStrong,
                              width: theme.borders.thin,
                            ),
                            boxShadow: theme.shadows.lg,
                          ),
                          child: SingleChildScrollView(
                            child: Builder(builder: widget.contentBuilder),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
