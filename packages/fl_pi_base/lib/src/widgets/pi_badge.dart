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

    return AnimatedContainer(
      duration: theme.motion.fast,
      curve: theme.motion.easeOut,
      decoration: BoxDecoration(
        color: visuals.background,
        borderRadius: radius,
        border: Border.all(
          color: visuals.border,
          width: theme.borders.thin,
        ),
        boxShadow: theme.isPixel ? theme.shadows.sm : const <BoxShadow>[],
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: PiSpacing.sm,
        vertical: PiSpacing.xs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          if (showDot) ...<Widget>[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: visuals.dotColor,
                borderRadius: BorderRadius.circular(
                  theme.isPixel ? 0 : theme.radii.full,
                ),
              ),
            ),
            const SizedBox(width: PiSpacing.xs),
          ],
          Text(
            label,
            textHeightBehavior: piNormalizedTextHeightBehavior,
            style: theme.typography.caption.copyWith(
              color: visuals.foreground,
              fontWeight: FontWeight.w600,
              height: 1.15,
            ),
          ),
        ],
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
