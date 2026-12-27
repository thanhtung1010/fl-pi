import 'package:flutter/widgets.dart';

import '../theme/pi_theme.dart';
import '../theme/pi_theme_constants.dart';

/// Surface container with optional header, body, and footer slots.
///
/// Automatically adapts border radius, border stroke, and shadows between
/// [PiPreset.modern] and [PiPreset.pixel].
class PiCard extends StatelessWidget {
  const PiCard({
    super.key,
    required this.body,
    this.header,
    this.title,
    this.extra,
    this.footer,
    this.bordered = true,
    this.elevated = false,
    this.padding,
  });

  final Widget body;
  final Widget? header;
  final String? title;
  final Widget? extra;
  final Widget? footer;
  final bool bordered;
  final bool elevated;
  final EdgeInsetsGeometry? padding;

  bool get _hasHeader => header != null || title != null || extra != null;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette colors = theme.colors;
    final PiDensityMetrics metrics = theme.densityMetrics;
    final BorderRadius borderRadius = BorderRadius.circular(theme.radii.lg);
    final List<BoxShadow> boxShadows = theme.isPixel
        ? theme.shadows.md
        : (elevated ? theme.shadows.md : theme.shadows.sm);

    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (_hasHeader)
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: metrics.cardPadding,
              vertical: metrics.cardHeaderVertical,
            ),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: colors.border,
                  width: theme.borders.thin,
                ),
              ),
            ),
            child: header ??
                Row(
                  children: <Widget>[
                    if (title != null)
                      Expanded(
                        child: Text(
                          title!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.body.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: colors.text,
                          ),
                        ),
                      ),
                    if (extra != null) ...<Widget>[
                      SizedBox(width: theme.spacing(3)),
                      extra!,
                    ],
                  ],
                ),
          ),
        Padding(
          padding: padding ?? EdgeInsets.all(metrics.cardPadding),
          child: DefaultTextStyle.merge(
            style: theme.typography.body.copyWith(color: colors.textSecondary),
            child: body,
          ),
        ),
        if (footer != null)
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: metrics.cardPadding,
              vertical: metrics.cardFooterVertical,
            ),
            decoration: BoxDecoration(
              color: colors.bgSubtle,
              border: Border(
                top: BorderSide(
                  color: colors.border,
                  width: theme.borders.thin,
                ),
              ),
            ),
            child: footer,
          ),
      ],
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: borderRadius,
        border: bordered
            ? Border.all(
                color: theme.isPixel ? colors.borderStrong : colors.border,
                width: theme.borders.thin,
              )
            : null,
        boxShadow: boxShadows,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: content,
      ),
    );
  }
}
