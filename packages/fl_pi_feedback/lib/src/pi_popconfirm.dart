import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Anchored inline confirmation popover backed by [PiOverlay].
class PiPopconfirm extends StatefulWidget {
  /// Creates a [PiPopconfirm].
  const PiPopconfirm({
    super.key,
    required this.child,
    this.title = 'Are you sure?',
    this.description,
    this.okText = 'Confirm',
    this.cancelText = 'Cancel',
    this.danger = false,
    this.placement = PiOverlayPlacement.top,
    this.onConfirm,
    this.onCancel,
  });

  /// Primary child widget rendered inside this widget.
  final Widget child;

  /// Primary heading text.
  final String title;

  /// Supporting descriptive copy.
  final String? description;

  /// The ok text configuration value.
  final String okText;

  /// The cancel text configuration value.
  final String cancelText;

  /// Whether danger is enabled.
  final bool danger;

  /// Preferred anchor placement for the overlay.
  final PiOverlayPlacement placement;

  /// Callback invoked when the action is confirmed.
  final VoidCallback? onConfirm;

  /// Callback invoked when the action is cancelled.
  final VoidCallback? onCancel;

  @override
  State<PiPopconfirm> createState() => _PiPopconfirmState();
}

class _PiPopconfirmState extends State<PiPopconfirm> {
  bool _open = false;

  void _toggle() => setState(() => _open = !_open);

  void _close({bool cancelled = false}) {
    if (_open) {
      setState(() => _open = false);
      if (cancelled) {
        widget.onCancel?.call();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PiOverlay(
      open: _open,
      onDismiss: () => _close(cancelled: true),
      placement: widget.placement,
      offset: 8,
      overlayBuilder:
          (BuildContext overlayContext, PiOverlayPlacement resolved) {
            final PiTheme theme = overlayContext.piTheme;
            final PiColorPalette c = theme.colors;

            return Container(
              width: 280,
              padding: const EdgeInsets.all(14),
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
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: PiIcon(
                          PiIcons.circleAlert,
                          size: 16,
                          color: widget.danger ? c.error : c.warning,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              widget.title,
                              style: theme.typography.body.copyWith(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: c.text,
                              ),
                            ),
                            if (widget.description != null &&
                                widget.description!.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 4),
                              Text(
                                widget.description!,
                                style: theme.typography.caption.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 6,
                    runSpacing: 6,
                    children: <Widget>[
                      PiButton(
                        label: widget.cancelText,
                        size: PiButtonSize.sm,
                        variant: PiButtonVariant.outline,
                        onPressed: () => _close(cancelled: true),
                      ),
                      PiButton(
                        label: widget.okText,
                        size: PiButtonSize.sm,
                        variant: widget.danger
                            ? PiButtonVariant.danger
                            : PiButtonVariant.primary,
                        onPressed: () {
                          setState(() => _open = false);
                          widget.onConfirm?.call();
                        },
                      ),
                    ],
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
