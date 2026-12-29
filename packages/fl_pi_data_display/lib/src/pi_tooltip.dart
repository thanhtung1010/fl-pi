import 'dart:async';

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Hover and keyboard-focus anchored tooltip with directional arrow pointer
/// and WCAG-friendly hide debounce.
class PiTooltip extends StatefulWidget {
  /// Creates a [PiTooltip].
  const PiTooltip({
    super.key,
    required this.message,
    required this.child,
    this.placement = PiOverlayPlacement.top,
  });

  /// The message configuration value.
  final String message;

  /// Primary child widget rendered inside this widget.
  final Widget child;

  /// Preferred anchor placement for the overlay.
  final PiOverlayPlacement placement;

  @override
  State<PiTooltip> createState() => _PiTooltipState();
}

class _PiTooltipState extends State<PiTooltip> {
  Timer? _hideTimer;
  bool _open = false;

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _show() {
    _hideTimer?.cancel();
    if (!_open) {
      setState(() => _open = true);
    }
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(milliseconds: 80), () {
      if (mounted && _open) {
        setState(() => _open = false);
      }
    });
  }

  void _hideNow() {
    _hideTimer?.cancel();
    if (_open) {
      setState(() => _open = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PiOverlay(
      open: _open && widget.message.isNotEmpty,
      onDismiss: _hideNow,
      placement: widget.placement,
      offset: 8,
      dismissOnOutsideTap: false,
      dismissOnEscape: true,
      overlayPointerPassThrough: true,
      overlayBuilder:
          (BuildContext overlayContext, PiOverlayPlacement resolved) {
            final PiTheme theme = overlayContext.piTheme;
            final PiColorPalette c = theme.colors;

            final Widget bubble = DecoratedBox(
              decoration: BoxDecoration(
                color: c.tooltipBg,
                borderRadius: BorderRadius.circular(theme.radii.sm),
                boxShadow: theme.shadows.md,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Text(
                  widget.message,
                  textHeightBehavior: piNormalizedTextHeightBehavior,
                  style: theme.typography.caption.copyWith(color: c.tooltipFg),
                ),
              ),
            );

            final _PiTooltipArrowSide arrowSide = switch (resolved) {
              PiOverlayPlacement.top ||
              PiOverlayPlacement.topStart ||
              PiOverlayPlacement.topEnd => _PiTooltipArrowSide.bottom,
              PiOverlayPlacement.bottom ||
              PiOverlayPlacement.bottomStart ||
              PiOverlayPlacement.bottomEnd => _PiTooltipArrowSide.top,
              PiOverlayPlacement.left ||
              PiOverlayPlacement.leftStart ||
              PiOverlayPlacement.leftEnd => _PiTooltipArrowSide.right,
              PiOverlayPlacement.right ||
              PiOverlayPlacement.rightStart ||
              PiOverlayPlacement.rightEnd => _PiTooltipArrowSide.left,
            };

            final Widget arrow = CustomPaint(
              size:
                  arrowSide == _PiTooltipArrowSide.top ||
                      arrowSide == _PiTooltipArrowSide.bottom
                  ? const Size(10, 5)
                  : const Size(5, 10),
              painter: _PiTooltipArrowPainter(
                color: c.tooltipBg,
                side: arrowSide,
              ),
            );

            return switch (arrowSide) {
              _PiTooltipArrowSide.bottom => Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[bubble, arrow],
              ),
              _PiTooltipArrowSide.top => Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[arrow, bubble],
              ),
              _PiTooltipArrowSide.right => Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[bubble, arrow],
              ),
              _PiTooltipArrowSide.left => Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[arrow, bubble],
              ),
            };
          },
      child: Focus(
        onFocusChange: (bool focused) {
          if (focused) {
            _show();
          } else {
            _scheduleHide();
          }
        },
        child: MouseRegion(
          onEnter: (_) => _show(),
          onExit: (_) => _scheduleHide(),
          child: widget.child,
        ),
      ),
    );
  }
}

enum _PiTooltipArrowSide { top, bottom, left, right }

class _PiTooltipArrowPainter extends CustomPainter {
  const _PiTooltipArrowPainter({required this.color, required this.side});

  final Color color;
  final _PiTooltipArrowSide side;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final Path path = Path();

    switch (side) {
      case _PiTooltipArrowSide.bottom:
        path
          ..moveTo(0, 0)
          ..lineTo(size.width, 0)
          ..lineTo(size.width / 2, size.height)
          ..close();
      case _PiTooltipArrowSide.top:
        path
          ..moveTo(size.width / 2, 0)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
      case _PiTooltipArrowSide.right:
        path
          ..moveTo(0, 0)
          ..lineTo(size.width, size.height / 2)
          ..lineTo(0, size.height)
          ..close();
      case _PiTooltipArrowSide.left:
        path
          ..moveTo(size.width, 0)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height / 2)
          ..close();
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_PiTooltipArrowPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.side != side;
}
