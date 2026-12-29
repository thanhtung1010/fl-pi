import 'package:flutter/widgets.dart';

import '../theme/pi_theme.dart';
import '../theme/pi_theme_constants.dart';

/// Semantic variants for [PiBadge].
///
/// Named [standard] instead of `default` because `default` is a Dart keyword.
enum PiBadgeVariant {
  /// The standard option for [PiBadgeVariant].
  standard,

  /// The primary option for [PiBadgeVariant].
  primary,

  /// The success option for [PiBadgeVariant].
  success,

  /// The warning option for [PiBadgeVariant].
  warning,

  /// The danger option for [PiBadgeVariant].
  danger,

  /// The outline option for [PiBadgeVariant].
  outline,
}

/// Compact semantic status pill, numeric counter, or attached corner badge
/// built on `package:flutter/widgets.dart`.
class PiBadge extends StatelessWidget {
  /// Creates a [PiBadge].
  const PiBadge({
    super.key,
    this.label,
    this.count,
    this.overflowCount = 99,
    this.showZero = false,
    this.dotOnly = false,
    this.child,
    this.variant = PiBadgeVariant.standard,
    this.showDot = false,
  }) : assert(
         label != null || count != null || dotOnly,
         'PiBadge requires label, count, or dotOnly: true.',
       );

  /// Display text label.
  final String? label;

  /// Numeric counter value.
  final int? count;

  /// The overflow count configuration value.
  final int overflowCount;

  /// Whether to show zero.
  final bool showZero;

  /// Whether dot only is enabled.
  final bool dotOnly;

  /// Primary child widget rendered inside this widget.
  final Widget? child;

  /// Visual style variant.
  final PiBadgeVariant variant;

  /// Whether to show dot.
  final bool showDot;

  String? get _resolvedLabel {
    if (dotOnly) {
      return null;
    }
    if (label != null) {
      return label;
    }
    if (count != null) {
      if (count! <= 0 && !showZero) {
        return null;
      }
      return count! > overflowCount ? '$overflowCount+' : '$count';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final _PiBadgeVisuals visuals = _resolveVisuals(theme.colors);
    final String? text = _resolvedLabel;
    final bool hidden = !dotOnly && text == null;

    if (hidden) {
      return child ?? const SizedBox.shrink();
    }

    final Widget badgeWidget;
    if (dotOnly) {
      badgeWidget = Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: visuals.dotColor,
          borderRadius: BorderRadius.circular(
            theme.isPixel ? 0 : theme.radii.full,
          ),
          border: Border.all(color: theme.colors.surface, width: 1.5),
        ),
      );
    } else {
      final BorderRadius radius = BorderRadius.circular(
        theme.isPixel ? theme.radii.xs : theme.radii.full,
      );
      badgeWidget = AnimatedContainer(
        duration: theme.motion.fast,
        curve: theme.motion.easeOut,
        decoration: BoxDecoration(
          color: visuals.background,
          borderRadius: radius,
          border: Border.all(color: visuals.border, width: theme.borders.thin),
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
            Flexible(
              child: Text(
                text!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textHeightBehavior: piNormalizedTextHeightBehavior,
                style: theme.typography.caption.copyWith(
                  color: visuals.foreground,
                  fontWeight: FontWeight.w600,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (child == null) {
      return badgeWidget;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        child!,
        Positioned(
          top: dotOnly ? -3 : -8,
          right: dotOnly ? -3 : -8,
          child: badgeWidget,
        ),
      ],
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
