import 'dart:math' as math;

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_watermark_constants.dart';

/// Non-interactive multi-line diagonal repeating watermark overlay rendered
/// via [CustomPainter] with theme-aware ink color.
class PiWatermark extends StatelessWidget {
  /// Creates a [PiWatermark].
  const PiWatermark({
    super.key,
    required this.child,
    this.lines = const <String>['fl-pi Confidential'],
    this.angleDegrees = PiWatermarkConstants.defaultAngleDegrees,
    this.gapX = PiWatermarkConstants.defaultGapX,
    this.gapY = PiWatermarkConstants.defaultGapY,
    this.opacity = PiWatermarkConstants.defaultOpacity,
    this.fontSize = PiWatermarkConstants.defaultFontSize,
    this.fontWeight = FontWeight.w500,
    this.color,
  });

  /// Primary child widget rendered inside this widget.
  final Widget child;

  /// The lines configuration value.
  final List<String> lines;

  /// The angle degrees configuration value.
  final double angleDegrees;

  /// The gap x configuration value.
  final double gapX;

  /// The gap y configuration value.
  final double gapY;

  /// The opacity configuration value.
  final double opacity;

  /// The font size configuration value.
  final double fontSize;

  /// The font weight configuration value.
  final FontWeight fontWeight;

  /// Optional foreground or accent color override.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final List<String> nonEmpty = lines
        .where((String l) => l.trim().isNotEmpty)
        .toList(growable: false);

    if (nonEmpty.isEmpty) {
      return child;
    }

    final double rawOpacity = opacity.isFinite
        ? opacity
        : PiWatermarkConstants.defaultOpacity;
    final double safeOpacity = rawOpacity.clamp(
      PiWatermarkConstants.minOpacity,
      PiWatermarkConstants.maxOpacity,
    );
    final double rawFontSize = fontSize.isFinite
        ? fontSize
        : PiWatermarkConstants.defaultFontSize;
    final double safeFontSize = math.max(
      PiWatermarkConstants.minFontSize,
      rawFontSize,
    );
    final double safeAngle = angleDegrees.isFinite
        ? angleDegrees
        : PiWatermarkConstants.defaultAngleDegrees;
    final double safeGapX = math.max(
      24,
      gapX.isFinite ? gapX : PiWatermarkConstants.defaultGapX,
    );
    final double safeGapY = math.max(
      20,
      gapY.isFinite ? gapY : PiWatermarkConstants.defaultGapY,
    );
    final Color inkColor = (color ?? theme.colors.text).withValues(
      alpha: safeOpacity,
    );

    final TextStyle textStyle = theme.typography.body.copyWith(
      fontSize: safeFontSize,
      fontWeight: fontWeight,
      color: inkColor,
      height: 1.45,
    );

    return ClipRect(
      child: Stack(
        children: <Widget>[
          child,
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _PiWatermarkPainter(
                      text: nonEmpty.join('\n'),
                      textStyle: textStyle,
                      angleRadians: safeAngle * (math.pi / 180.0),
                      gapX: safeGapX,
                      gapY: safeGapY,
                      textDirection:
                          Directionality.maybeOf(context) ?? TextDirection.ltr,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PiWatermarkPainter extends CustomPainter {
  const _PiWatermarkPainter({
    required this.text,
    required this.textStyle,
    required this.angleRadians,
    required this.gapX,
    required this.gapY,
    required this.textDirection,
  });

  final String text;
  final TextStyle textStyle;
  final double angleRadians;
  final double gapX;
  final double gapY;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }

    final TextPainter tp = TextPainter(
      text: TextSpan(text: text, style: textStyle),
      textAlign: TextAlign.center,
      textDirection: textDirection,
    )..layout();

    try {
      final double stepX = tp.width + gapX;
      final double stepY = tp.height + gapY;
      if (stepX <= 0 || stepY <= 0) {
        return;
      }

      canvas.save();
      canvas.clipRect(Offset.zero & size);

      int rowIndex = 0;
      for (double y = -stepY; y < size.height + stepY; y += stepY) {
        final double staggerX = rowIndex.isOdd ? stepX / 2 : 0;
        for (double x = -stepX; x < size.width + stepX; x += stepX) {
          canvas.save();
          canvas.translate(x + staggerX + tp.width / 2, y + tp.height / 2);
          canvas.rotate(angleRadians);
          tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
          canvas.restore();
        }
        rowIndex++;
      }

      canvas.restore();
    } finally {
      tp.dispose();
    }
  }

  @override
  bool shouldRepaint(_PiWatermarkPainter oldDelegate) {
    return oldDelegate.text != text ||
        oldDelegate.textStyle != textStyle ||
        oldDelegate.angleRadians != angleRadians ||
        oldDelegate.gapX != gapX ||
        oldDelegate.gapY != gapY ||
        oldDelegate.textDirection != textDirection;
  }
}
