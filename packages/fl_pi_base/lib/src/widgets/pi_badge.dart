import 'package:flutter/widgets.dart';

import '../theme/pi_theme.dart';
import '../theme/pi_theme_constants.dart';

/// Semantic variants for [PiBadge].
///
/// Named [standard] instead of `default` because `default` is a Dart keyword.
enum PiBadgeVariant {
  standard,
  primary,
  success,
  warning,
  danger,
  outline,
}

/// Compact semantic status pill / badge built on `package:flutter/widgets.dart`.
class PiBadge extends StatelessWidget {
  const PiBadge({
    super.key,
    required this.label,
    this.variant = PiBadgeVariant.standard,
    this.showDot = false,
  });

  final String label;
  final PiBadgeVariant variant;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final _PiBadgeVisuals visuals = _resolveVisuals(theme.colors);
    final BorderRadius radius = BorderRadius.circular(
      theme.isPixel ? theme.radii.xs : theme.radii.full,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: visuals.background,
        borderRadius: radius,
        border: Border.all(
          color: visuals.border,
          width: theme.borders.thin,
        ),
        boxShadow: theme.isPixel ? theme.shadows.sm : const <BoxShadow>[],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing(2.5),
          vertical: theme.spacing(1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (showDot) ...<Widget>[
              Container(
                width: theme.spacing(1.5),
                height: theme.spacing(1.5),
                decoration: BoxDecoration(
                  color: visuals.dotColor,
                  borderRadius: BorderRadius.circular(
                    theme.isPixel ? 0 : theme.radii.full,
                  ),
                ),
              ),
              SizedBox(width: theme.spacing(1.5)),
            ],
            Text(
              label,
              style: theme.typography.caption.copyWith(
                color: visuals.foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  _PiBadgeVisuals _resolveVisuals(PiColorPalette c) {
    return switch (variant) {
      PiBadgeVariant.standard => _PiBadgeVisuals(
          background: c.bgMuted,
          border: c.border,
          foreground: c.text,
          dotColor: c.textMuted,
        ),
      PiBadgeVariant.primary => _PiBadgeVisuals(
          background: c.primary,
          border: c.primary,
          foreground: c.primaryFg,
          dotColor: c.primaryFg,
        ),
      PiBadgeVariant.success => _PiBadgeVisuals(
          background: c.successBg,
          border: c.successBorder,
          foreground: c.successText,
          dotColor: c.success,
        ),
      PiBadgeVariant.warning => _PiBadgeVisuals(
          background: c.warningBg,
          border: c.warningBorder,
          foreground: c.warningText,
          dotColor: c.warning,
        ),
      PiBadgeVariant.danger => _PiBadgeVisuals(
          background: c.errorBg,
          border: c.errorBorder,
          foreground: c.errorText,
          dotColor: c.error,
        ),
      PiBadgeVariant.outline => _PiBadgeVisuals(
          background: c.surface,
          border: c.borderStrong,
          foreground: c.text,
          dotColor: c.primary,
        ),
    };
  }
}

@immutable
class _PiBadgeVisuals {
  const _PiBadgeVisuals({
    required this.background,
    required this.border,
    required this.foreground,
    required this.dotColor,
  });

  final Color background;
  final Color border;
  final Color foreground;
  final Color dotColor;
}
