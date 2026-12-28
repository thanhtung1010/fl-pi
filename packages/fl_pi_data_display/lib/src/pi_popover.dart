import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Click-triggered anchored popover surface backed by [PiOverlay].
class PiPopover extends StatefulWidget {
  const PiPopover({
    super.key,
    required this.child,
    this.title,
    this.content,
    this.body,
    this.footer,
    this.placement = PiOverlayPlacement.bottom,
    this.width = 280,
    this.open,
    this.onOpenChanged,
  });

  final Widget child;
  final String? title;
  final String? content;
  final Widget? body;
  final Widget? footer;
  final PiOverlayPlacement placement;
  final double width;
  final bool? open;
  final ValueChanged<bool>? onOpenChanged;

  @override
  State<PiPopover> createState() => _PiPopoverState();
}

class _PiPopoverState extends State<PiPopover> {
  bool _internalOpen = false;

  bool get _isControlled => widget.open != null;
  bool get _isOpen => widget.open ?? _internalOpen;

  void _setOpen(bool next) {
    if (_isControlled) {
      if (widget.open != next) {
        widget.onOpenChanged?.call(next);
      }
      return;
    }
    if (_internalOpen != next) {
      setState(() => _internalOpen = next);
      widget.onOpenChanged?.call(next);
    }
  }

  void _toggle() => _setOpen(!_isOpen);

  void _close() => _setOpen(false);

  @override
  Widget build(BuildContext context) {
    return PiOverlay(
      open: _isOpen,
      onDismiss: _close,
      placement: widget.placement,
      offset: 8,
      overlayBuilder: (
        BuildContext overlayContext,
        PiOverlayPlacement resolved,
      ) {
        final PiTheme theme = overlayContext.piTheme;
        final PiColorPalette c = theme.colors;

        return Container(
          width: widget.width,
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
              if (widget.title != null && widget.title!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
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
                          textHeightBehavior: piNormalizedTextHeightBehavior,
                          style: theme.typography.body.copyWith(
                            fontWeight: FontWeight.w600,
                            color: c.text,
                          ),
                        ),
                      ),
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _close,
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: PiIcon(
                              PiIcons.close,
                              size: 14,
                              color: c.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: widget.body ??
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
                    horizontal: 14,
                    vertical: 10,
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
        );
      },
      child: _isControlled
          ? widget.child
          : Listener(
              behavior: HitTestBehavior.translucent,
              onPointerUp: (_) => _toggle(),
              child: widget.child,
            ),
    );
  }
}
