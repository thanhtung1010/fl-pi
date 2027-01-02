import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/pi_theme.dart';
import '../theme/pi_theme_constants.dart';

/// Standard size presets for [PiSpinner], matching `@ng-pi` `SPIN_PIXEL_SIZES`.
enum PiSpinnerSize {
  /// The sm option for [PiSpinnerSize].
  sm(16),

  /// The md option for [PiSpinnerSize].
  md(24),

  /// The lg option for [PiSpinnerSize].
  lg(36);

  /// Creates a [PiSpinnerSize].
  const PiSpinnerSize(this.pixels);

  /// The pixels configuration value.
  final double pixels;
}

/// Animated circular loading indicator built purely on `flutter/widgets.dart`.
///
/// Can be rendered standalone or as a translucent loading overlay wrapping
/// [child] when [child] is provided.
class PiSpinner extends StatefulWidget {
  /// Creates a [PiSpinner].
  const PiSpinner({
    super.key,
    this.size = PiSpinnerSize.md,
    this.pixelSize,
    this.color,
    this.strokeWidth,
    this.tip,
    this.loading = true,
    this.spinning,
    this.child,
    this.semanticLabel = 'Loading',
  });

  /// Visual control size variant.
  final PiSpinnerSize size;

  /// The pixel size configuration value.
  final double? pixelSize;

  /// Optional foreground or accent color override.
  final Color? color;

  /// The stroke width configuration value.
  final double? strokeWidth;

  /// The tip configuration value.
  final String? tip;

  /// Whether loading is enabled.
  final bool loading;

  /// Optional alias for [loading] mirroring `@ng-pi` `PiSpin.spinning`.
  /// When provided, takes precedence over [loading].
  final bool? spinning;

  /// Primary child widget rendered inside this widget.
  final Widget? child;

  /// Accessibility label announced by screen readers.
  final String semanticLabel;

  /// Effective spinning state (`spinning ?? loading`).
  bool get isSpinning => spinning ?? loading;

  @override
  State<PiSpinner> createState() => _PiSpinnerState();
}

/// Alias for [PiSpinner] mirroring `@ng-pi`'s `PiSpin`.
typedef PiSpin = PiSpinner;

class _PiSpinnerState extends State<PiSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.isSpinning) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(PiSpinner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSpinning && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isSpinning && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final double resolvedSize = widget.pixelSize ?? widget.size.pixels;
    final Color resolvedColor = widget.color ?? theme.colors.primary;

    final Widget indicator = Semantics(
      label: widget.semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          RepaintBoundary(
            child: SizedBox(
              width: resolvedSize,
              height: resolvedSize,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (BuildContext context, Widget? child) {
                  return CustomPaint(
                    painter: _PiSpinnerArcPainter(
                      progress: _controller.value,
                      color: resolvedColor,
                      strokeWidth: widget.strokeWidth,
                      isPixel: theme.isPixel,
                    ),
                  );
                },
              ),
            ),
          ),
          if (widget.tip != null && widget.tip!.isNotEmpty) ...<Widget>[
            SizedBox(height: theme.spacing(2)),
            Text(
              widget.tip!,
              textHeightBehavior: piNormalizedTextHeightBehavior,
              style: theme.typography.caption.copyWith(
                color: theme.colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );

    final bool active = widget.isSpinning;
    final PiMotionTokens motion = theme.motion.resolved(context);

    if (widget.child == null) {
      return IgnorePointer(
        ignoring: !active,
        child: AnimatedOpacity(
          duration: motion.normal,
          curve: PiMotion.easeStandard,
          opacity: active ? 1.0 : 0.0,
          child: indicator,
        ),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        IgnorePointer(
          ignoring: active,
          child: AnimatedOpacity(
            duration: motion.normal,
            curve: PiMotion.easeStandard,
            opacity: active ? 0.55 : 1.0,
            child: widget.child!,
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !active,
            child: AnimatedOpacity(
              duration: motion.normal,
              curve: PiMotion.easeStandard,
              opacity: active ? 1.0 : 0.0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colors.surface.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(theme.radii.md),
                ),
                child: Center(child: indicator),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PiSpinnerArcPainter extends CustomPainter {
  const _PiSpinnerArcPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
    required this.isPixel,
  });

  final double progress;
  final Color color;
  final double? strokeWidth;
  final bool isPixel;

  @override
  void paint(Canvas canvas, Size size) {
    final double width = strokeWidth ?? math.max(1.8, size.width * 0.12);
    final Rect arcRect = (Offset.zero & size).deflate(width / 2);

    final Paint trackPaint = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;

    final Paint activePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = isPixel ? StrokeCap.square : StrokeCap.round
      ..strokeWidth = width;

    canvas.drawOval(arcRect, trackPaint);
    canvas.drawArc(
      arcRect,
      progress * math.pi * 2 - math.pi / 2,
      math.pi * 1.4,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(_PiSpinnerArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.isPixel != isPixel;
  }
}
