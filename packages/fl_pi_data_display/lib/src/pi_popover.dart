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
  });

  final Widget child;
  final String? title;
  final String? content;
  final Widget? body;
  final Widget? footer;
  final PiOverlayPlacement placement;
  final double width;

  @override
  State<PiPopover> createState() => _PiPopoverState();
}

class _PiPopoverState extends State<PiPopover> {
  bool _open = false;

  void _toggle() => setState(() => _open = !_open);

  void _close() {
    if (_open) {
      setState(() => _open = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PiOverlay(
      open: _open,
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
                          onTap: _close,
                          child: PiIcon(
                            PiIcons.close,
                            size: 14,
                            color: c.textMuted,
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
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerUp: (_) => _toggle(),
        child: widget.child,
      ),
    );
  }
}
