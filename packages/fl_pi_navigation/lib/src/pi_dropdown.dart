import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Menu item descriptor for [PiDropdown].
@immutable
class PiDropdownItem {
  const PiDropdownItem({
    required this.id,
    required this.label,
    this.icon,
    this.shortcut,
    this.disabled = false,
    this.danger = false,
    this.dividerBefore = false,
  });

  final String id;
  final String label;
  final PiIconData? icon;
  final String? shortcut;
  final bool disabled;
  final bool danger;
  final bool dividerBefore;
}

/// Anchored dropdown menu backed by [PiOverlay] with keyboard navigation,
/// dividers, icons, shortcuts, and danger items.
class PiDropdown extends StatefulWidget {
  const PiDropdown({
    super.key,
    required this.items,
    required this.onSelect,
    required this.child,
    this.placement = PiOverlayPlacement.bottomStart,
    this.menuWidth = 224,
    this.closeOnSelect = true,
  });

  final List<PiDropdownItem> items;
  final ValueChanged<PiDropdownItem> onSelect;
  final Widget child;
  final PiOverlayPlacement placement;
  final double menuWidth;
  final bool closeOnSelect;

  @override
  State<PiDropdown> createState() => _PiDropdownState();
}

class _PiDropdownState extends State<PiDropdown> {
  final FocusNode _triggerFocusNode = FocusNode();
  bool _open = false;
  int _highlightedIndex = -1;

  @override
  void dispose() {
    _triggerFocusNode.dispose();
    super.dispose();
  }

  void _toggle() {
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
      overlayBuilder: (
        BuildContext overlayContext,
        PiOverlayPlacement resolvedPlacement,
      ) {
        final PiTheme theme = overlayContext.piTheme;
        final PiColorPalette c = theme.colors;

        return Container(
          width: widget.menuWidth,
          padding: const EdgeInsets.all(6),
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
                    padding: EdgeInsets.symmetric(vertical: theme.spacing(1)),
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
      child: Focus(
        focusNode: _triggerFocusNode,
        onKeyEvent: _handleKeyEvent,
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerUp: (_) => _toggle(),
          child: widget.child,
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

    final Color bg = highlighted
        ? (item.danger ? c.errorBg : c.surfaceHover)
        : c.surface.withValues(alpha: 0);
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
        child: AnimatedContainer(
          duration: PiMotion.fast,
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(theme.radii.sm),
          ),
          child: Row(
            children: <Widget>[
              if (item.icon != null) ...<Widget>[
                PiIcon(item.icon!, size: 14, color: fg),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: fg,
                  ),
                ),
              ),
              if (item.shortcut != null)
                Text(
                  item.shortcut!,
                  style: theme.typography.code.copyWith(
                    fontSize: 11,
                    color: fg.withValues(alpha: 0.7),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
