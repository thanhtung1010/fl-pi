import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Structured page header with optional breadcrumb, back button, title,
/// subtitle, tags, extra actions, and footer bar.
class PiPageHeader extends StatelessWidget {
  /// Creates a [PiPageHeader].
  const PiPageHeader({
    super.key,
    required this.title,
    this.subTitle,
    this.showBack = false,
    this.onBack,
    this.breadcrumb,
    this.tags,
    this.extra,
    this.footer,
    this.bordered = true,
  });

  /// Primary heading text.
  final String title;

  /// Secondary subtitle text rendered alongside the title.
  final String? subTitle;

  /// Whether to show back.
  final bool showBack;

  /// Callback invoked when back occurs.
  final VoidCallback? onBack;

  /// The breadcrumb configuration value.
  final Widget? breadcrumb;

  /// The tags configuration value.
  final Widget? tags;

  /// Optional trailing widget rendered opposite the header title.
  final Widget? extra;

  /// Optional custom footer widget.
  final Widget? footer;

  /// Whether bordered is enabled.
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(theme.radii.lg),
        border: bordered
            ? Border.all(
                color: theme.isPixel ? c.borderStrong : c.border,
                width: theme.borders.thin,
              )
            : null,
        boxShadow: theme.isPixel ? theme.shadows.sm : const <BoxShadow>[],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (breadcrumb != null) ...<Widget>[
                  breadcrumb!,
                  SizedBox(height: theme.spacing(3)),
                ],
                Wrap(
                  spacing: theme.spacing(3),
                  runSpacing: theme.spacing(3),
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        if (showBack) ...<Widget>[
                          PiButton(
                            variant: PiButtonVariant.outline,
                            size: PiButtonSize.sm,
                            shape: PiButtonShape.circle,
                            leadingIcon: const PiIcon(PiIcons.arrowLeft),
                            semanticLabel: 'Back',
                            onPressed: onBack ?? () {},
                          ),
                          SizedBox(width: theme.spacing(3)),
                        ],
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Wrap(
                                spacing: theme.spacing(2),
                                runSpacing: theme.spacing(1),
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: <Widget>[
                                  Text(
                                    title,
                                    style: theme.typography.h3.copyWith(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: c.text,
                                    ),
                                  ),
                                  if (tags != null) tags!,
                                ],
                              ),
                              if (subTitle != null &&
                                  subTitle!.isNotEmpty) ...<Widget>[
                                SizedBox(height: theme.spacing(0.5)),
                                Text(
                                  subTitle!,
                                  style: theme.typography.body.copyWith(
                                    fontSize: 13,
                                    color: c.textMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (extra != null) extra!,
                  ],
                ),
              ],
            ),
          ),
          if (footer != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: c.border, width: theme.borders.thin),
                ),
              ),
              child: footer,
            ),
        ],
      ),
    );
  }
}
