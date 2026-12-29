import 'package:flutter/widgets.dart';

import '../theme/pi_theme.dart';
import 'pi_icon_constants.dart';
import 'pi_icon_utils.dart';

/// Pure-Flutter vector icon rendered via [CustomPainter] on a 24x24 grid.
///
/// Mirrors `@ng-pi`'s Lucide icon geometry (`strokeCap: round`, `strokeJoin:
/// round`, `strokeWidth: 2`). Inherits color and size from [IconTheme] when
/// not explicitly provided.
class PiIcon extends StatelessWidget {
  /// Creates a [PiIcon].
  const PiIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.strokeWidth,
    this.rotate = 0,
    this.semanticLabel,
  });

  /// Vector icon data rendered by this widget or entry.
  final PiIconData icon;

  /// Visual control size variant.
  final double? size;

  /// Optional foreground or accent color override.
  final Color? color;

  /// The stroke width configuration value.
  final double? strokeWidth;

  /// The rotate configuration value.
  final double rotate;

  /// Accessibility label announced by screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final IconThemeData iconTheme = IconTheme.of(context);
    final double resolvedSize = size ?? iconTheme.size ?? 16;
    final Color resolvedColor = color ?? iconTheme.color ?? theme.colors.text;
    final double resolvedStroke = strokeWidth ?? icon.defaultStrokeWidth;

    Widget painted = RepaintBoundary(
      child: SizedBox(
        width: resolvedSize,
        height: resolvedSize,
        child: CustomPaint(
          painter: _PiIconPainter(
            icon: icon,
            color: resolvedColor,
            strokeWidth: resolvedStroke,
          ),
        ),
      ),
    );

    if (rotate != 0) {
      painted = Transform.rotate(
        angle: piDegreesToRadians(rotate),
        child: painted,
      );
    }

    if (semanticLabel != null && semanticLabel!.isNotEmpty) {
      return Semantics(image: true, label: semanticLabel, child: painted);
    }

    return ExcludeSemantics(child: painted);
  }
}

class _PiIconPainter extends CustomPainter {
  const _PiIconPainter({
    required this.icon,
    required this.color,
    required this.strokeWidth,
  });

  static final Map<String, Path> _pathCache = <String, Path>{};

  final PiIconData icon;
  final Color color;
  final double strokeWidth;

  static Path _cachedPath(String pathData) {
    return _pathCache.putIfAbsent(pathData, () => parsePiSvgPath(pathData));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double scaleX = size.width / icon.viewBox;
    final double scaleY = size.height / icon.viewBox;

    canvas.save();
    canvas.scale(scaleX, scaleY);

    final Paint strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final Paint fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    for (final String pathData in icon.paths) {
      canvas.drawPath(_cachedPath(pathData), strokePaint);
    }

    for (final PiIconCircle circle in icon.circles) {
      canvas.drawCircle(
        Offset(circle.cx, circle.cy),
        circle.r,
        circle.filled ? fillPaint : strokePaint,
      );
    }

    for (final PiIconRect rect in icon.rects) {
      final RRect rRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(rect.x, rect.y, rect.width, rect.height),
        Radius.circular(rect.rx),
      );
      canvas.drawRRect(rRect, strokePaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_PiIconPainter oldDelegate) {
    return oldDelegate.icon != icon ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
