import 'package:flutter/widgets.dart';

import '../theme/pi_theme.dart';
import '../theme/pi_theme_constants.dart';

/// Semantic typography variants for [PiText] covering the `@ng-pi` 4px-grid
/// heading, subtitle (`s1..s3`), body (`b1..b3`), caption (`c1..c2`), and code
/// scale.
enum PiTextVariant {
  h1,
  h2,
  h3,
  h4,
  h5,
  s1,
  s2,
  s3,
  b1,
  b2,
  b3,
  c1,
  c2,
  body,
  caption,
  code,
}

/// Semantic text color tones resolved from [PiColorPalette].
enum PiTextTone {
  primary,
  secondary,
  muted,
  disabled,
  highlight,
  success,
  warning,
  danger,
}

/// Semantic typography primitive built directly on `package:flutter/widgets.dart`.
class PiText extends StatelessWidget {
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

  final String data;
  final PiTextVariant variant;
  final PiTextTone tone;
  final FontWeight? fontWeight;
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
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
