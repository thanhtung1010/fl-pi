import 'package:flutter/widgets.dart';

import '../theme/pi_theme.dart';
import '../theme/pi_theme_constants.dart';

/// Semantic typography variants for [PiText] covering the `@ng-pi` 4px-grid
/// heading, subtitle (`s1..s3`), body (`b1..b3`), caption (`c1..c2`), and code
/// scale.
enum PiTextVariant {
  /// The h1 option for [PiTextVariant].
  h1,

  /// The h2 option for [PiTextVariant].
  h2,

  /// The h3 option for [PiTextVariant].
  h3,

  /// The h4 option for [PiTextVariant].
  h4,

  /// The h5 option for [PiTextVariant].
  h5,

  /// The s1 option for [PiTextVariant].
  s1,

  /// The s2 option for [PiTextVariant].
  s2,

  /// The s3 option for [PiTextVariant].
  s3,

  /// The b1 option for [PiTextVariant].
  b1,

  /// The b2 option for [PiTextVariant].
  b2,

  /// The b3 option for [PiTextVariant].
  b3,

  /// The c1 option for [PiTextVariant].
  c1,

  /// The c2 option for [PiTextVariant].
  c2,

  /// The body option for [PiTextVariant].
  body,

  /// The caption option for [PiTextVariant].
  caption,

  /// The code option for [PiTextVariant].
  code,
}

/// Semantic text color tones resolved from [PiColorPalette].
enum PiTextTone {
  /// The primary option for [PiTextTone].
  primary,

  /// The secondary option for [PiTextTone].
  secondary,

  /// The muted option for [PiTextTone].
  muted,

  /// The disabled option for [PiTextTone].
  disabled,

  /// The highlight option for [PiTextTone].
  highlight,

  /// The success option for [PiTextTone].
  success,

  /// The warning option for [PiTextTone].
  warning,

  /// The danger option for [PiTextTone].
  danger,
}

/// Semantic typography primitive built directly on `package:flutter/widgets.dart`.
class PiText extends StatelessWidget {
  /// Creates a [PiText].
  const PiText(
    this.data, {
    super.key,
    this.variant = PiTextVariant.body,
    this.tone = PiTextTone.primary,
    this.fontWeight,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.textHeightBehavior = piNormalizedTextHeightBehavior,
  });

  /// The data configuration value.
  final String data;

  /// Visual style variant.
  final PiTextVariant variant;

  /// Semantic color tone.
  final PiTextTone tone;

  /// The font weight configuration value.
  final FontWeight? fontWeight;

  /// Optional foreground or accent color override.
  final Color? color;

  /// The text align configuration value.
  final TextAlign? textAlign;

  /// The max lines configuration value.
  final int? maxLines;

  /// The overflow configuration value.
  final TextOverflow? overflow;

  /// Whether soft wrap is enabled.
  final bool? softWrap;

  /// The text height behavior configuration value.
  final TextHeightBehavior textHeightBehavior;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final TextStyle baseStyle = _resolveStyle(theme);
    final Color resolvedColor = color ?? _resolveToneColor(theme.colors);
    final TextStyle effectiveStyle = baseStyle.copyWith(
      color: resolvedColor,
      fontWeight: fontWeight ?? baseStyle.fontWeight,
    );

    final Text textWidget = Text(
      data,
      style: effectiveStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      textHeightBehavior: textHeightBehavior,
    );

    if (variant == PiTextVariant.code) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.bgSubtle,
          borderRadius: BorderRadius.circular(theme.radii.sm),
          border: Border.all(
            color: theme.colors.border,
            width: theme.borders.thin,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacing(2),
            vertical: theme.spacing(0.5),
          ),
          child: textWidget,
        ),
      );
    }

    return textWidget;
  }

  TextStyle _resolveStyle(PiTheme theme) {
    return switch (variant) {
      PiTextVariant.h1 => theme.typography.h1,
      PiTextVariant.h2 => theme.typography.h2,
      PiTextVariant.h3 => theme.typography.h3,
      PiTextVariant.h4 => theme.typography.h3.copyWith(
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w600,
      ),
      PiTextVariant.h5 => theme.typography.body.copyWith(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w600,
      ),
      PiTextVariant.s1 => theme.typography.body.copyWith(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w600,
      ),
      PiTextVariant.s2 => theme.typography.body.copyWith(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
      ),
      PiTextVariant.s3 => theme.typography.caption.copyWith(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w600,
      ),
      PiTextVariant.b1 => theme.typography.body.copyWith(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
      ),
      PiTextVariant.b2 || PiTextVariant.body => theme.typography.body,
      PiTextVariant.b3 => theme.typography.caption.copyWith(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
      ),
      PiTextVariant.c1 || PiTextVariant.caption => theme.typography.caption,
      PiTextVariant.c2 => theme.typography.caption.copyWith(
        fontSize: 10,
        height: 14 / 10,
        fontWeight: FontWeight.w400,
      ),
      PiTextVariant.code => theme.typography.code,
    };
  }

  Color _resolveToneColor(PiColorPalette colors) {
    if (variant == PiTextVariant.code && tone == PiTextTone.primary) {
      return colors.highlight;
    }
    return switch (tone) {
      PiTextTone.primary => colors.text,
      PiTextTone.secondary => colors.textSecondary,
      PiTextTone.muted => colors.textMuted,
      PiTextTone.disabled => colors.textDisabled,
      PiTextTone.highlight => colors.highlight,
      PiTextTone.success => colors.successText,
      PiTextTone.warning => colors.warningText,
      PiTextTone.danger => colors.errorText,
    };
  }
}
