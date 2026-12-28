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

/// Horizontal or vertical divider primitive with optional centered/aligned label.
class PiDivider extends StatelessWidget {
  const PiDivider({
    super.key,
    this.orientation = PiDividerOrientation.horizontal,
    this.label,
    this.labelWidget,
    this.labelAlignment = PiDividerLabelAlignment.center,
    this.thickness,
    this.verticalLength = 16,
    this.color,
  });

  final PiDividerOrientation orientation;
  final String? label;
  final Widget? labelWidget;
  final PiDividerLabelAlignment labelAlignment;
  final double? thickness;
  final double verticalLength;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final Color lineColor = color ?? theme.colors.borderStrong;
    final double lineThickness = thickness ?? theme.borders.thin;

    if (orientation == PiDividerOrientation.vertical) {
      return SizedBox(
        width: lineThickness,
        height: verticalLength,
        child: DecoratedBox(
          decoration: BoxDecoration(color: lineColor),
        ),
      );
    }

    final bool hasLabel = labelWidget != null ||
        (label != null && label!.trim().isNotEmpty);

    if (!hasLabel) {
      return SizedBox(
        width: double.infinity,
        height: lineThickness,
        child: DecoratedBox(
          decoration: BoxDecoration(color: lineColor),
        ),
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
      final Widget rule = SizedBox(
        width: isShort ? shortSegmentWidth : double.infinity,
        height: lineThickness,
        child: DecoratedBox(
          decoration: BoxDecoration(color: lineColor),
        ),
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
