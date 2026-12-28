import 'package:flutter/widgets.dart';

import '../theme/pi_theme.dart';
import '../theme/pi_theme_constants.dart';

/// Orientation for [PiDivider].
enum PiDividerOrientation {
  horizontal,
  vertical,
}

/// Alignment for an optional horizontal [PiDivider] label.
enum PiDividerLabelAlignment {
  start,
  center,
  end,
}

/// Line style variants for [PiDivider].
enum PiDividerVariant {
  solid,
  dashed,
  dotted,
}

/// Horizontal or vertical divider primitive with optional centered/aligned label
/// and solid/dashed/dotted stroke styles.
class PiDivider extends StatelessWidget {
  const PiDivider({
    super.key,
    this.orientation = PiDividerOrientation.horizontal,
    this.variant = PiDividerVariant.solid,
    this.label,
    this.labelWidget,
    this.labelAlignment = PiDividerLabelAlignment.center,
    this.thickness,
    this.verticalLength = 16,
    this.color,
  });

  final PiDividerOrientation orientation;
  final PiDividerVariant variant;
  final String? label;
  final Widget? labelWidget;
  final PiDividerLabelAlignment labelAlignment;
  final double? thickness;
  final double verticalLength;
  final Color? color;

  Widget _buildRule({
    required Color lineColor,
    required double lineThickness,
    required Axis axis,
    double? width,
    double? height,
  }) {
    if (variant == PiDividerVariant.solid) {
      return SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(color: lineColor),
        ),
      );
    }
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _PiDividerPainter(
          color: lineColor,
          thickness: lineThickness,
          variant: variant,
          axis: axis,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final Color lineColor = color ?? theme.colors.borderStrong;
    final double lineThickness = thickness ?? theme.borders.thin;

    if (orientation == PiDividerOrientation.vertical) {
      return _buildRule(
        lineColor: lineColor,
        lineThickness: lineThickness,
        axis: Axis.vertical,
        width: lineThickness,
        height: verticalLength,
      );
    }

    final bool hasLabel = labelWidget != null ||
        (label != null && label!.trim().isNotEmpty);

    if (!hasLabel) {
      return _buildRule(
        lineColor: lineColor,
        lineThickness: lineThickness,
        axis: Axis.horizontal,
        width: double.infinity,
        height: lineThickness,
      );
    }

    final Widget resolvedLabel = labelWidget ??
        Text(
          label!,
          textHeightBehavior: piNormalizedTextHeightBehavior,
          style: theme.typography.caption.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: theme.colors.textSecondary,
          ),
        );

    final double shortSegmentWidth = theme.spacing(12);
    final double gap = theme.spacing(3);

    Widget buildLine({required bool isShort}) {
      final Widget rule = _buildRule(
        lineColor: lineColor,
        lineThickness: lineThickness,
        axis: Axis.horizontal,
        width: isShort ? shortSegmentWidth : double.infinity,
        height: lineThickness,
      );
      return isShort ? rule : Expanded(child: rule);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        buildLine(isShort: labelAlignment == PiDividerLabelAlignment.start),
        SizedBox(width: gap),
        resolvedLabel,
        SizedBox(width: gap),
        buildLine(isShort: labelAlignment == PiDividerLabelAlignment.end),
      ],
    );
  }
}

class _PiDividerPainter extends CustomPainter {
  const _PiDividerPainter({
    required this.color,
    required this.thickness,
    required this.variant,
    required this.axis,
  });

  final Color color;
  final double thickness;
  final PiDividerVariant variant;
  final Axis axis;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..strokeCap = variant == PiDividerVariant.dotted
          ? StrokeCap.round
          : StrokeCap.butt;

    final double dash = variant == PiDividerVariant.dotted ? thickness : 5;
    final double gap = variant == PiDividerVariant.dotted ? thickness * 2.5 : 4;

    if (axis == Axis.horizontal) {
      final double y = size.height / 2;
      double x = 0;
      while (x < size.width) {
        final double end = (x + dash).clamp(0, size.width);
        canvas.drawLine(Offset(x, y), Offset(end, y), paint);
        x += dash + gap;
      }
    } else {
      final double x = size.width / 2;
      double y = 0;
      while (y < size.height) {
        final double end = (y + dash).clamp(0, size.height);
        canvas.drawLine(Offset(x, y), Offset(x, end), paint);
        y += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_PiDividerPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.thickness != thickness ||
        oldDelegate.variant != variant ||
        oldDelegate.axis != axis;
  }
}
