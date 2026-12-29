import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Click-triggered anchored popover surface backed by [PiOverlay].
class PiPopover extends StatefulWidget {
  /// Creates a [PiPopover].
  const PiPopover({
    super.key,
    required this.child,
    this.title,
    this.content,
    this.body,
    this.footer,
    this.placement = PiOverlayPlacement.bottom,
    this.width = 280,
    this.offset = 8,
    this.padding,
    this.showCloseButton = true,
    this.open,
    this.onOpenChanged,
    this.triggerOnTap,
  });

  /// Primary child widget rendered inside this widget.
  final Widget child;

  /// Primary heading text.
  final String? title;

  /// Optional panel content rendered when active.
  final String? content;

  /// Main body content widget.
  final Widget? body;

  /// Optional custom footer widget.
  final Widget? footer;

  /// Preferred anchor placement for the overlay.
  final PiOverlayPlacement placement;

  /// Explicit width in logical pixels.
  final double width;

  /// Pixel gap between anchor and overlay.
  final double offset;

  /// Interior padding around the content.
  final EdgeInsetsGeometry? padding;

  /// Whether to show close button.
  final bool showCloseButton;

  /// Whether open is enabled.
  final bool? open;

  /// Callback invoked when open/closed visibility changes.
  final ValueChanged<bool>? onOpenChanged;

  /// Whether trigger on tap is enabled.
  final bool? triggerOnTap;

  @override
  State<PiPopover> createState() => _PiPopoverState();
}

class _PiPopoverState extends State<PiPopover> {
  bool _internalOpen = false;
  bool _closeHovered = false;

  bool get _isControlled => widget.open != null;
  bool get _isOpen => widget.open ?? _internalOpen;

  void _setOpen(bool next) {
    if (_isOpen == next) {
      return;
    }
    if (!_isControlled) {
      setState(() => _internalOpen = next);
    }
    widget.onOpenChanged?.call(next);
  }

  void _toggle() => _setOpen(!_isOpen);

  void _close() => _setOpen(false);

  @override
  Widget build(BuildContext context) {
    return PiOverlay(
      open: _isOpen,
      onDismiss: _close,
      placement: widget.placement,
      offset: widget.offset,
      overlayBuilder:
          (BuildContext overlayContext, PiOverlayPlacement resolved) {
            final PiTheme theme = overlayContext.piTheme;
            final PiColorPalette c = theme.colors;
            final BorderRadius radius = BorderRadius.circular(theme.radii.lg);

            return Container(
              width: widget.width,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: radius,
                border: Border.all(
                  color: c.borderStrong,
                  width: theme.borders.thin,
                ),
                boxShadow: theme.shadows.lg,
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (widget.title != null && widget.title!.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: c.border,
                              width: theme.borders.thin,
                            ),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                widget.title!,
                                textHeightBehavior:
                                    piNormalizedTextHeightBehavior,
                                style: theme.typography.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: c.text,
                                ),
                              ),
                            ),
                            if (widget.showCloseButton)
                              MouseRegion(
                                cursor: SystemMouseCursors.click,
                                onEnter: (_) =>
                                    setState(() => _closeHovered = true),
                                onExit: (_) =>
                                    setState(() => _closeHovered = false),
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: _close,
                                  child: AnimatedContainer(
                                    duration: theme.motion.fast,
                                    curve: theme.motion.easeOut,
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: _closeHovered
                                          ? c.surfaceHover
                                          : c.surface.withValues(alpha: 0),
                                      borderRadius: BorderRadius.circular(
                                        theme.radii.sm,
                                      ),
                                    ),
                                    child: PiIcon(
                                      PiIcons.close,
                                      size: 14,
                                      color: _closeHovered
                                          ? c.text
                                          : c.textMuted,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    Padding(
                      padding: widget.padding ?? const EdgeInsets.all(16),
                      child:
                          widget.body ??
                          Text(
                            widget.content ?? '',
                            textHeightBehavior: piNormalizedTextHeightBehavior,
                            style: theme.typography.body.copyWith(
                              fontSize: 13.5,
                              color: c.textSecondary,
                            ),
                          ),
                    ),
                    if (widget.footer != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: c.bgSubtle,
                          border: Border(
                            top: BorderSide(
                              color: c.border,
                              width: theme.borders.thin,
                            ),
                          ),
                        ),
                        child: widget.footer,
                      ),
                  ],
                ),
              ),
            );
          },
      child: (widget.triggerOnTap ?? !_isControlled)
          ? Listener(
              behavior: HitTestBehavior.translucent,
              onPointerUp: (_) => _toggle(),
              child: widget.child,
            )
          : widget.child,
    );
  }
}
