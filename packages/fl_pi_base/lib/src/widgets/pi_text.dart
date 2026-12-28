import 'package:flutter/widgets.dart';

import '../theme/pi_theme.dart';
import '../theme/pi_theme_constants.dart';

/// Semantic typography variants for [PiText].
enum PiTextVariant {
  h1,
  h2,
  h3,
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
      PiTextVariant.body => theme.typography.body,
      PiTextVariant.caption => theme.typography.caption,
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
