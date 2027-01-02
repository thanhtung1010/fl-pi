import 'dart:math' as math;

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pi_dropdown.dart';

/// Item descriptor alias for [PiContextMenu].
typedef PiContextMenuItem = PiDropdownItem;

/// Opens a floating context menu anchored at global [position] inside the root
/// [Overlay], with symmetric float-in and float-out exit animation before
/// removing the overlay entry.
void showPiContextMenu({
  required BuildContext context,
  required Offset position,
  required List<PiDropdownItem> items,
  required ValueChanged<PiDropdownItem> onSelect,
  double menuWidth = 220,
}) {
  final OverlayState? overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) {
    return;
  }
  final PiTheme theme = context.piTheme;
  late OverlayEntry entry;

  entry = OverlayEntry(
    builder: (BuildContext overlayContext) {
      return _PiContextMenuOverlayHost(
        theme: theme,
        position: position,
        items: items,
        menuWidth: menuWidth,
        onSelect: onSelect,
        onRemoved: () {
          if (entry.mounted) {
            entry.remove();
          }
        },
      );
    },
  );

  overlay.insert(entry);
}

/// Right-click (secondary tap) and long-press context menu wrapper built purely
/// on `package:flutter/widgets.dart` with symmetric float-in/float-out motion.
class PiContextMenu extends StatelessWidget {
  /// Creates a [PiContextMenu].
  const PiContextMenu({
    super.key,
    required this.items,
    required this.onSelect,
    required this.child,
    this.menuWidth = 220,
    this.disabled = false,
  });

  /// Menu items rendered inside the context menu.
  final List<PiDropdownItem> items;

  /// Callback invoked when an enabled item is selected.
  final ValueChanged<PiDropdownItem> onSelect;

  /// Target region wrapped by this context menu trigger.
  final Widget child;

  /// Menu panel width in logical pixels.
  final double menuWidth;

  /// Whether context menu activation is disabled.
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onSecondaryTapDown: disabled
          ? null
          : (TapDownDetails details) {
              showPiContextMenu(
                context: context,
                position: details.globalPosition,
                items: items,
                onSelect: onSelect,
                menuWidth: menuWidth,
              );
            },
      onLongPressStart: disabled
          ? null
          : (LongPressStartDetails details) {
              showPiContextMenu(
                context: context,
                position: details.globalPosition,
                items: items,
                onSelect: onSelect,
                menuWidth: menuWidth,
              );
            },
      child: child,
    );
  }
}

class _PiContextMenuOverlayHost extends StatefulWidget {
  const _PiContextMenuOverlayHost({
    required this.theme,
    required this.position,
    required this.items,
    required this.menuWidth,
    required this.onSelect,
    required this.onRemoved,
  });

  final PiTheme theme;
  final Offset position;
  final List<PiDropdownItem> items;
  final double menuWidth;
  final ValueChanged<PiDropdownItem> onSelect;
  final VoidCallback onRemoved;

  @override
  State<_PiContextMenuOverlayHost> createState() =>
      _PiContextMenuOverlayHostState();
}

class _PiContextMenuOverlayHostState extends State<_PiContextMenuOverlayHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _closing = false;
  int? _hoveredIndex;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: PiMotion.fast,
      reverseDuration: PiMotion.fast,
    );
    _controller.addStatusListener(_handleStatus);
    HardwareKeyboard.instance.addHandler(_handleKey);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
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

  bool _handleKey(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      _dismiss();
      return true;
    }
    return false;
  }

  void _dismiss() {
    if (_closing) {
      return;
    }
    _closing = true;
    final Duration dur = widget.theme.motion.resolved(context).fast;
    _controller.reverseDuration = dur;
    if (dur == Duration.zero ||
        _controller.status == AnimationStatus.dismissed) {
      widget.onRemoved();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKey);
    _controller.removeStatusListener(_handleStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = widget.theme;
    final PiColorPalette c = theme.colors;
    final Size viewport = MediaQuery.sizeOf(context);
    final double estimatedHeight = widget.items.length * 38.0 + 16.0;
    const double pad = 8.0;

    final double left = widget.position.dx.clamp(
      pad,
      math.max(pad, viewport.width - widget.menuWidth - pad),
    );
    final double top = widget.position.dy.clamp(
      pad,
      math.max(pad, viewport.height - estimatedHeight - pad),
    );

    return PiThemeScope(
      theme: theme,
      child: DefaultTextStyle(
        style: theme.typography.body.copyWith(color: c.text),
        textHeightBehavior: piNormalizedTextHeightBehavior,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _dismiss,
                onSecondaryTap: _dismiss,
                child: const SizedBox.expand(),
              ),
            ),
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
                  final double scale = 0.96 + 0.04 * t;
                  final double dy = -4.0 * (1.0 - t);
                  return Opacity(
                    opacity: t.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(0, dy),
                      child: Transform.scale(
                        scale: scale,
                        alignment: Alignment.topLeft,
                        child: child,
                      ),
                    ),
                  );
                },
                child: IgnorePointer(
                  ignoring: _closing,
                  child: Container(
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
                        for (
                          int i = 0;
                          i < widget.items.length;
                          i++
                        ) ...<Widget>[
                          if (widget.items[i].dividerBefore && i > 0)
                            Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: theme.spacing(1),
                              ),
                              child: const PiDivider(),
                            ),
                          _buildItem(theme, widget.items[i], i),
                        ],
                      ],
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

  Widget _buildItem(PiTheme theme, PiDropdownItem item, int index) {
    final PiColorPalette c = theme.colors;
    final bool hovered = _hoveredIndex == index && !item.disabled;
    final Color bg = hovered
        ? (item.danger ? c.errorBg : c.surfaceHover)
        : c.surface.withValues(alpha: 0);
    final Color fg = item.disabled
        ? c.textDisabled
        : (item.danger ? c.error : c.text);

    return MouseRegion(
      cursor: item.disabled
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
        onTap: item.disabled
            ? null
            : () {
                widget.onSelect(item);
                _dismiss();
              },
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 10),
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
