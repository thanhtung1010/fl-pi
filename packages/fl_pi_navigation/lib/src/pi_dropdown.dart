import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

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
}

/// Anchored dropdown menu backed by [PiOverlay] with keyboard navigation,
/// dividers, icons, shortcuts, and danger items.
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

  /// Callback invoked when an item is selected.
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

class _PiDropdownState extends State<PiDropdown> {
  final FocusNode _triggerFocusNode = FocusNode();
  bool _open = false;
  int _highlightedIndex = -1;
  int? _pressedIndex;

  @override
  void dispose() {
    _triggerFocusNode.dispose();
    super.dispose();
  }

  void _toggle() {
    if (widget.disabled) {
      return;
    }
    setState(() {
      _open = !_open;
      _highlightedIndex = _open ? _firstEnabledIndex() : -1;
    });
    if (_open) {
      _triggerFocusNode.requestFocus();
    }
  }

  void _close() {
    if (_open) {
      setState(() {
        _open = false;
        _highlightedIndex = -1;
      });
    }
  }

  int _firstEnabledIndex() {
    for (int i = 0; i < widget.items.length; i++) {
      if (!widget.items[i].disabled) {
        return i;
      }
    }
    return -1;
  }

  void _moveHighlight(int delta) {
    final int len = widget.items.length;
    if (len == 0) {
      return;
    }
    final int base = _highlightedIndex < 0
        ? (delta > 0 ? -1 : len)
        : _highlightedIndex;
    for (int step = 1; step <= len; step++) {
      final int idx = (base + delta * step) % len;
      final int wrapped = idx < 0 ? idx + len : idx;
      if (!widget.items[wrapped].disabled) {
        setState(() => _highlightedIndex = wrapped);
        return;
      }
    }
  }

  void _selectItem(PiDropdownItem item) {
    if (item.disabled) {
      return;
    }
    widget.onSelect(item);
    if (widget.closeOnSelect) {
      _close();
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

    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _moveHighlight(1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _moveHighlight(-1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.space) {
      if (_highlightedIndex >= 0 && _highlightedIndex < widget.items.length) {
        _selectItem(widget.items[_highlightedIndex]);
      }
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _close();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return PiOverlay(
      open: _open,
      onDismiss: _close,
      placement: widget.placement,
      offset: 6,
      overlayBuilder:
          (BuildContext overlayContext, PiOverlayPlacement resolvedPlacement) {
            final PiTheme theme = overlayContext.piTheme;
            final PiColorPalette c = theme.colors;

            return Container(
              width: widget.menuWidth,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(theme.radii.lg),
                border: Border.all(
                  color: c.borderStrong,
                  width: theme.borders.thin,
                ),
                boxShadow: theme.shadows.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (int i = 0; i < widget.items.length; i++) ...<Widget>[
                    if (widget.items[i].dividerBefore && i > 0)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: theme.spacing(1),
                        ),
                        child: const PiDivider(),
                      ),
                    _buildMenuItem(
                      theme: theme,
                      item: widget.items[i],
                      index: i,
                    ),
                  ],
                ],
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

  Widget _buildMenuItem({
    required PiTheme theme,
    required PiDropdownItem item,
    required int index,
  }) {
    final PiColorPalette c = theme.colors;
    final bool highlighted = _highlightedIndex == index && !item.disabled;
    final bool pressed = _pressedIndex == index && !item.disabled;

    final Color bg = pressed
        ? (item.danger ? c.errorBg : c.bgPressed)
        : (highlighted
              ? (item.danger ? c.errorBg : c.surfaceHover)
              : c.surface.withValues(alpha: 0));
    final Color fg = item.disabled
        ? c.textDisabled
        : (item.danger ? c.error : c.text);

    return MouseRegion(
      cursor: item.disabled
          ? SystemMouseCursors.forbidden
          : SystemMouseCursors.click,
      onEnter: (_) {
        if (!item.disabled) {
          setState(() => _highlightedIndex = index);
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: item.disabled ? null : () => _selectItem(item),
        onTapDown: item.disabled
            ? null
            : (_) => setState(() => _pressedIndex = index),
        onTapUp: item.disabled
            ? null
            : (_) => setState(() => _pressedIndex = null),
        onTapCancel: item.disabled
            ? null
            : () => setState(() => _pressedIndex = null),
        child: AnimatedContainer(
          duration: theme.motion.fast,
          curve: theme.motion.easeOut,
          height: 36,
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
            ],
          ),
        ),
      ),
    );
  }
}
