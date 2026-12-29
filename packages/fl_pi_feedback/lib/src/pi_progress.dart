import 'dart:math' as math;

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Visual geometry for [PiProgress].
enum PiProgressType {
  /// The linear option for [PiProgressType].
  linear,

  /// The circular option for [PiProgressType].
  circular,
}

/// Semantic status tone for [PiProgress].
enum PiProgressStatus {
  /// The standard option for [PiProgressStatus].
  standard,

  /// The success option for [PiProgressStatus].
  success,

  /// The warning option for [PiProgressStatus].
  warning,

  /// The danger option for [PiProgressStatus].
  danger,
}

/// Sizes for [PiProgress].
enum PiProgressSize {
  /// The sm option for [PiProgressSize].
  sm,

  /// The md option for [PiProgressSize].
  md,

  /// The lg option for [PiProgressSize].
  lg,
}

/// Linear and circular progress indicator supporting both determinate (0..100)
/// and animated indeterminate modes.
class PiProgress extends StatefulWidget {
  /// Creates a [PiProgress].
  const PiProgress({
    super.key,
    this.percent = 0,
    this.type = PiProgressType.linear,
    this.status = PiProgressStatus.standard,
    this.size = PiProgressSize.md,
    this.indeterminate = false,
    this.showInfo = true,
    this.label,
  });

  /// Completion percentage in the range `0` to `100`.
  final double percent;

  /// Structural or semantic variant type.
  final PiProgressType type;

  /// Current semantic status state.
  final PiProgressStatus status;

  /// Visual control size variant.
  final PiProgressSize size;

  /// Whether indeterminate is enabled.
  final bool indeterminate;

  /// Whether to show info.
  final bool showInfo;

  /// Display text label.
  final String? label;

  @override
  State<PiProgress> createState() => _PiProgressState();
}

class _PiProgressState extends State<PiProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.indeterminate) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(PiProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.indeterminate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.indeterminate && _controller.isAnimating) {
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
    final PiColorPalette c = theme.colors;
    final double clamped = widget.percent.clamp(0, 100);

    final Color fillColor = switch (widget.status) {
      PiProgressStatus.standard => c.primary,
      PiProgressStatus.success => c.success,
      PiProgressStatus.warning => c.warning,
      PiProgressStatus.danger => c.error,
    };

    if (widget.type == PiProgressType.circular) {
      return _buildCircular(
        theme: theme,
        colors: c,
        fillColor: fillColor,
        clamped: clamped,
      );
    }

    return _buildLinear(
      theme: theme,
      colors: c,
      fillColor: fillColor,
      clamped: clamped,
    );
  }

  Widget _buildLinear({
    required PiTheme theme,
    required PiColorPalette colors,
    required Color fillColor,
    required double clamped,
  }) {
    final double height = switch (widget.size) {
      PiProgressSize.sm => 6,
      PiProgressSize.md => 8,
      PiProgressSize.lg => 12,
    };
    final double radius = theme.isPixel ? 0 : theme.radii.full;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.label != null && widget.label!.isNotEmpty) ...<Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Text(
                widget.label!,
                textHeightBehavior: piNormalizedTextHeightBehavior,
                style: theme.typography.caption.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (widget.showInfo && !widget.indeterminate)
                Text(
                  '${clamped.round()}%',
                  textHeightBehavior: piNormalizedTextHeightBehavior,
                  style: theme.typography.code.copyWith(color: fillColor),
                ),
            ],
          ),
          const SizedBox(height: PiSpacing.sm),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: Container(
                  height: height,
                  decoration: BoxDecoration(
                    color: colors.bgMuted,
                    borderRadius: BorderRadius.circular(radius),
                  ),
                  child: LayoutBuilder(
                    builder: (BuildContext ctx, BoxConstraints constraints) {
                      final double maxW = constraints.maxWidth.isFinite
                          ? constraints.maxWidth
                          : 200;
                      if (widget.indeterminate) {
                        return AnimatedBuilder(
                          animation: _controller,
                          builder: (BuildContext context, Widget? child) {
                            final double barW = maxW * 0.36;
                            final double left =
                                -barW + _controller.value * (maxW + barW);
                            return Stack(
                              children: <Widget>[
                                Positioned(
                                  left: left,
                                  top: 0,
                                  bottom: 0,
                                  width: barW,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: fillColor,
                                      borderRadius: BorderRadius.circular(
                                        radius,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      }
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: AnimatedContainer(
                          duration: theme.motion.slow,
                          curve: theme.motion.easeOut,
                          width: maxW * (clamped / 100),
                          height: height,
                          decoration: BoxDecoration(
                            color: fillColor,
                            borderRadius: BorderRadius.circular(radius),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            if (widget.showInfo &&
                (widget.label == null || widget.label!.isEmpty) &&
                !widget.indeterminate) ...<Widget>[
              const SizedBox(width: PiSpacing.sm),
              SizedBox(
                width: 40,
                child: Text(
                  '${clamped.round()}%',
                  textAlign: TextAlign.right,
                  textHeightBehavior: piNormalizedTextHeightBehavior,
                  style: theme.typography.code.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildCircular({
    required PiTheme theme,
    required PiColorPalette colors,
    required Color fillColor,
    required double clamped,
  }) {
    final (
      double diameter,
      double strokeWidth,
      double iconSize,
    ) = switch (widget.size) {
      PiProgressSize.sm => (64.0, 5.0, 18.0),
      PiProgressSize.md => (92.0, 7.0, 22.0),
      PiProgressSize.lg => (116.0, 9.0, 26.0),
    };

    return SizedBox(
      width: diameter,
      height: diameter,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: clamped),
        duration: theme.motion.slow,
        curve: theme.motion.easeOut,
        builder: (BuildContext context, double animatedPercent, Widget? child) {
          Widget centerInfo;
          if (widget.indeterminate) {
            centerInfo = Text(
              '...',
              textAlign: TextAlign.center,
              textHeightBehavior: piNormalizedTextHeightBehavior,
              style: theme.typography.caption.copyWith(color: colors.textMuted),
            );
          } else if (widget.status == PiProgressStatus.success) {
            centerInfo = PiIcon(
              PiIcons.check,
              size: iconSize,
              color: fillColor,
            );
          } else if (widget.status == PiProgressStatus.danger) {
            centerInfo = PiIcon(
              PiIcons.close,
              size: iconSize,
              color: fillColor,
            );
          } else {
            centerInfo = Text(
              '${animatedPercent.round()}%',
              textAlign: TextAlign.center,
              textHeightBehavior: piNormalizedTextHeightBehavior,
              style: theme.typography.code.copyWith(
                fontSize: diameter * 0.19,
                height: 1.0,
                fontWeight: FontWeight.w700,
                color: colors.text,
              ),
            );
          }

          return RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (BuildContext context, Widget? child) {
                return CustomPaint(
                  painter: _PiCircularProgressPainter(
                    percent: animatedPercent,
                    indeterminate: widget.indeterminate,
                    animationValue: _controller.value,
                    trackColor: colors.bgMuted,
                    fillColor: fillColor,
                    strokeWidth: strokeWidth,
                    isPixel: theme.isPixel,
                  ),
                  child: widget.showInfo ? Center(child: centerInfo) : null,
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _PiCircularProgressPainter extends CustomPainter {
  const _PiCircularProgressPainter({
    required this.percent,
    required this.indeterminate,
    required this.animationValue,
    required this.trackColor,
    required this.fillColor,
    required this.strokeWidth,
    required this.isPixel,
  });

  final double percent;
  final bool indeterminate;
  final double animationValue;
  final Color trackColor;
  final Color fillColor;
  final double strokeWidth;
  final bool isPixel;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(strokeWidth / 2);

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final Paint fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.stroke
      ..strokeCap = isPixel ? StrokeCap.square : StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawOval(rect, trackPaint);

    if (indeterminate) {
      canvas.drawArc(
        rect,
        animationValue * math.pi * 2 - math.pi / 2,
        math.pi * 0.8,
        false,
        fillPaint,
      );
    } else if (percent > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * (percent / 100),
        false,
        fillPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_PiCircularProgressPainter oldDelegate) {
    return oldDelegate.percent != percent ||
        oldDelegate.indeterminate != indeterminate ||
        (indeterminate && oldDelegate.animationValue != animationValue) ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.isPixel != isPixel;
  }
}
