import 'package:flutter/widgets.dart';

/// Visual aesthetic preset for the fl-pi design system.
///
/// Mirrors `@ng-pi` `PI_THEME_PRESET` (`modern` and `pixel`).
enum PiPreset {
  /// Clean rounded surfaces, 1px hairline borders, and soft elevation shadows.
  modern('Modern'),

  /// Retro 8-bit/arcade aesthetic with 0px radii, 2px crisp borders, monospace
  /// typography, and hard offset shadows.
  pixel('Pixel');

  /// Creates a [PiPreset].
  const PiPreset(this.label);

  /// Human-readable display label for UI controls.
  final String label;
}

/// Interactive density scale for controls and spacing.
///
/// Mirrors `@ng-pi` `PI_THEME_DENSITY` (`compact`, `default`, `comfortable`).
/// Named [standard] instead of `default` because `default` is a Dart keyword.
enum PiDensity {
  /// Tight spacing (3.5px base unit, 32px standard control height).
  compact('Compact'),

  /// Default 4px grid (4.0px base unit, 40px standard control height).
  standard('Default'),

  /// Generous spacing (4.5px base unit, 48px standard control height).
  comfortable('Comfortable');

  /// Creates a [PiDensity].
  const PiDensity(this.label);

  /// Human-readable display label for UI controls.
  final String label;
}

/// Canonical 4px spacing scale tokens.
abstract final class PiSpacing {
  /// Zero spacing token.
  static const double none = 0;

  /// Extra-small scale token.
  static const double xs = 4;

  /// Small scale token.
  static const double sm = 8;

  /// Medium (default) scale token.
  static const double md = 12;

  /// Large scale token.
  static const double lg = 16;

  /// Default constant for x20.
  static const double x20 = 20;

  /// Extra-large scale token.
  static const double xl = 24;

  /// Double extra-large scale token.
  static const double xxl = 32;

  /// Default constant for x40.
  static const double x40 = 40;

  /// Default constant for x48.
  static const double x48 = 48;

  /// Default constant for x64.
  static const double x64 = 64;
}

/// Normalized [TextHeightBehavior] eliminating vertical ascent/descent drift
/// so icons and text align optically on the 4px grid.
const TextHeightBehavior piNormalizedTextHeightBehavior = TextHeightBehavior(
  applyHeightToFirstAscent: false,
  applyHeightToLastDescent: false,
);

/// Preset-aware motion durations, easing curves, and tactile transform offsets.
@immutable
class PiMotionTokens {
  /// Creates a [PiMotionTokens].
  const PiMotionTokens({
    required this.fast,
    required this.normal,
    required this.slow,
    required this.easeOut,
    required this.easeInOut,
    required this.overlayEnterScale,
    required this.buttonPressScale,
    required this.pixelPressOffset,
  });

  /// Fast micro-interaction duration (hover, press, focus).
  final Duration fast;

  /// Standard transition duration for panels and popovers.
  final Duration normal;

  /// Slower transition duration for larger layout or modal animations.
  final Duration slow;

  /// Deceleration curve used for entering transitions.
  final Curve easeOut;

  /// Symmetric easing curve used for continuous state transitions.
  final Curve easeInOut;

  /// Initial scale factor for entering overlays and modals.
  final double overlayEnterScale;

  /// Target scale factor applied while pressing buttons in Modern mode.
  final double buttonPressScale;

  /// Tactile pixel shift applied while pressing controls in Pixel mode.
  final Offset pixelPressOffset;

  /// Linearly interpolates between two [PiMotionTokens].
  static PiMotionTokens lerp(PiMotionTokens a, PiMotionTokens b, double t) {
    Duration lerpDuration(Duration x, Duration y) {
      final int ms =
          (x.inMilliseconds + (y.inMilliseconds - x.inMilliseconds) * t)
              .round();
      return Duration(milliseconds: ms);
    }

    double lerpDouble(double x, double y) => x + (y - x) * t;

    return PiMotionTokens(
      fast: lerpDuration(a.fast, b.fast),
      normal: lerpDuration(a.normal, b.normal),
      slow: lerpDuration(a.slow, b.slow),
      easeOut: t < 0.5 ? a.easeOut : b.easeOut,
      easeInOut: t < 0.5 ? a.easeInOut : b.easeInOut,
      overlayEnterScale: lerpDouble(a.overlayEnterScale, b.overlayEnterScale),
      buttonPressScale: lerpDouble(a.buttonPressScale, b.buttonPressScale),
      pixelPressOffset:
          Offset.lerp(a.pixelPressOffset, b.pixelPressOffset, t) ??
          b.pixelPressOffset,
    );
  }

  /// Resolves [duration] to [Duration.zero] when reduced motion is active.
  Duration resolve(BuildContext context, Duration duration) =>
      PiMotion.resolve(context, duration);

  /// Returns a reduced-motion-aware copy of these tokens for [context].
  PiMotionTokens resolved(BuildContext context) {
    if (!PiMotion.isReducedMotion(context)) {
      return this;
    }
    return PiMotionTokens(
      fast: Duration.zero,
      normal: Duration.zero,
      slow: Duration.zero,
      easeOut: easeOut,
      easeInOut: easeInOut,
      overlayEnterScale: 1.0,
      buttonPressScale: 1.0,
      pixelPressOffset: Offset.zero,
    );
  }
}

/// Motion tokens for [PiPreset.modern].
const PiMotionTokens piModernMotion = PiMotionTokens(
  fast: Duration(milliseconds: 120),
  normal: Duration(milliseconds: 200),
  slow: Duration(milliseconds: 280),
  easeOut: PiMotion.easeEnter,
  easeInOut: PiMotion.easeStandard,
  overlayEnterScale: 0.96,
  buttonPressScale: 0.98,
  pixelPressOffset: Offset.zero,
);

/// Motion tokens for [PiPreset.pixel].
const PiMotionTokens piPixelMotion = PiMotionTokens(
  fast: Duration(milliseconds: 70),
  normal: Duration(milliseconds: 110),
  slow: Duration(milliseconds: 150),
  easeOut: Curves.easeOut,
  easeInOut: Curves.linear,
  overlayEnterScale: 0.96,
  buttonPressScale: 1.0,
  pixelPressOffset: Offset(2, 2),
);

/// Default static motion duration and curve tokens shared across primitives.
///
/// Automatically respects `MediaQuery.disableAnimationsOf(context)` via
/// [resolve], [fastOf], [normalOf], and [slowOf].
abstract final class PiMotion {
  /// Fast micro-interaction duration (hover, press, focus): `120ms`.
  static const Duration fast = Duration(milliseconds: 120);

  /// Standard transition duration for panels and popovers: `200ms`.
  static const Duration normal = Duration(milliseconds: 200);

  /// Slower transition duration for larger layout or modal animations: `280ms`.
  static const Duration slow = Duration(milliseconds: 280);

  /// Symmetric standard easing curve (`cubic-bezier(0.2, 0, 0, 1)`).
  static const Curve easeStandard = Cubic(0.2, 0.0, 0.0, 1.0);

  /// Deceleration easing curve for entering overlays/panels (`cubic-bezier(0.16, 1, 0.3, 1)`).
  static const Curve easeEnter = Cubic(0.16, 1.0, 0.3, 1.0);

  /// Acceleration easing curve for exiting overlays/panels (`cubic-bezier(0.4, 0, 1, 1)`).
  static const Curve easeExit = Cubic(0.4, 0.0, 1.0, 1.0);

  /// Alias for [easeEnter].
  static const Curve standardCurve = easeEnter;

  /// Alias for [easeEnter].
  static const Curve easeOut = easeEnter;

  /// Alias for [easeStandard].
  static const Curve easeInOut = easeStandard;

  /// Initial scale factor for entering overlays and modals.
  static const double overlayEnterScale = 0.96;

  /// Target scale factor applied while pressing buttons in Modern mode.
  static const double buttonPressScale = 0.98;

  /// Tactile pixel shift applied while pressing controls in Pixel mode.
  static const Offset pixelPressOffset = Offset(2, 2);

  /// Returns whether reduced motion is enabled in the ambient [MediaQuery].
  static bool isReducedMotion(BuildContext context) {
    return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  /// Collapses [duration] to [Duration.zero] when reduced motion is enabled.
  static Duration resolve(BuildContext context, Duration duration) {
    return isReducedMotion(context) ? Duration.zero : duration;
  }

  /// Resolves [fast] respecting `MediaQuery.disableAnimationsOf(context)`.
  static Duration fastOf(BuildContext context) => resolve(context, fast);

  /// Resolves [normal] respecting `MediaQuery.disableAnimationsOf(context)`.
  static Duration normalOf(BuildContext context) => resolve(context, normal);

  /// Resolves [slow] respecting `MediaQuery.disableAnimationsOf(context)`.
  static Duration slowOf(BuildContext context) => resolve(context, slow);
}

/// Font family constants matching `@ng-pi`.
abstract final class PiFontFamilies {
  /// Default constant for sans.
  static const String sans = 'Inter';

  /// Default constant for mono.
  static const String mono = 'JetBrains Mono';

  /// Default constant for sans fallback.
  static const List<String> sansFallback = <String>[
    'SF Pro Text',
    'Segoe UI',
    'Roboto',
    'sans-serif',
  ];

  /// Default constant for mono fallback.
  static const List<String> monoFallback = <String>[
    'SF Mono',
    'Menlo',
    'Monaco',
    'Consolas',
    'monospace',
  ];
}

/// Density-specific control heights and padding metrics.
@immutable
class PiDensityMetrics {
  /// Creates a [PiDensityMetrics].
  const PiDensityMetrics({
    required this.spacingUnit,
    required this.controlSm,
    required this.controlMd,
    required this.controlLg,
    required this.inputHeight,
    required this.buttonPaddingSm,
    required this.buttonPaddingMd,
    required this.buttonPaddingLg,
    required this.cardPadding,
    required this.cardHeaderVertical,
    required this.cardFooterVertical,
  });

  /// Base spacing multiplier unit in logical pixels.
  final double spacingUnit;

  /// Small control height in logical pixels.
  final double controlSm;

  /// Standard control height in logical pixels.
  final double controlMd;

  /// Large control height in logical pixels.
  final double controlLg;

  /// Default height for text inputs and select triggers.
  final double inputHeight;

  /// Horizontal padding for small buttons.
  final double buttonPaddingSm;

  /// Horizontal padding for medium buttons.
  final double buttonPaddingMd;

  /// Horizontal padding for large buttons.
  final double buttonPaddingLg;

  /// Default interior padding for cards.
  final double cardPadding;

  /// Vertical padding applied to card headers.
  final double cardHeaderVertical;

  /// Vertical padding applied to card footers.
  final double cardFooterVertical;

  /// Canonical control height (`compact`: 32, `standard`: 40, `comfortable`: 48)
  /// shared by default-sized buttons, inputs, selects, and tabs.
  double get controlHeight => controlMd;

  /// Linearly interpolates between two [PiDensityMetrics].
  static PiDensityMetrics lerp(
    PiDensityMetrics a,
    PiDensityMetrics b,
    double t,
  ) {
    double lerpDouble(double x, double y) => x + (y - x) * t;
    return PiDensityMetrics(
      spacingUnit: lerpDouble(a.spacingUnit, b.spacingUnit),
      controlSm: lerpDouble(a.controlSm, b.controlSm),
      controlMd: lerpDouble(a.controlMd, b.controlMd),
      controlLg: lerpDouble(a.controlLg, b.controlLg),
      inputHeight: lerpDouble(a.inputHeight, b.inputHeight),
      buttonPaddingSm: lerpDouble(a.buttonPaddingSm, b.buttonPaddingSm),
      buttonPaddingMd: lerpDouble(a.buttonPaddingMd, b.buttonPaddingMd),
      buttonPaddingLg: lerpDouble(a.buttonPaddingLg, b.buttonPaddingLg),
      cardPadding: lerpDouble(a.cardPadding, b.cardPadding),
      cardHeaderVertical: lerpDouble(
        a.cardHeaderVertical,
        b.cardHeaderVertical,
      ),
      cardFooterVertical: lerpDouble(
        a.cardFooterVertical,
        b.cardFooterVertical,
      ),
    );
  }
}

/// Density metrics lookup table ensuring horizontal control alignment across
/// buttons, inputs, selects, and tabs (`compact`: 32, `standard`: 40,
/// `comfortable`: 48).
const Map<PiDensity, PiDensityMetrics> piDensityMetricsMap =
    <PiDensity, PiDensityMetrics>{
      PiDensity.compact: PiDensityMetrics(
        spacingUnit: 3.5,
        controlSm: 28,
        controlMd: 32,
        controlLg: 36,
        inputHeight: 32,
        buttonPaddingSm: 10,
        buttonPaddingMd: 14,
        buttonPaddingLg: 18,
        cardPadding: 12,
        cardHeaderVertical: 12,
        cardFooterVertical: 12,
      ),
      PiDensity.standard: PiDensityMetrics(
        spacingUnit: 4.0,
        controlSm: 32,
        controlMd: 40,
        controlLg: 44,
        inputHeight: 40,
        buttonPaddingSm: 12,
        buttonPaddingMd: 16,
        buttonPaddingLg: 20,
        cardPadding: 12,
        cardHeaderVertical: 12,
        cardFooterVertical: 12,
      ),
      PiDensity.comfortable: PiDensityMetrics(
        spacingUnit: 4.5,
        controlSm: 36,
        controlMd: 48,
        controlLg: 52,
        inputHeight: 48,
        buttonPaddingSm: 16,
        buttonPaddingMd: 22,
        buttonPaddingLg: 26,
        cardPadding: 16,
        cardHeaderVertical: 14,
        cardFooterVertical: 14,
      ),
    };

/// Border radius tokens for a preset.
@immutable
class PiRadii {
  /// Creates a set of border radius tokens.
  const PiRadii({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.full,
  });

  /// Derives a proportional border radius scale from a base [md] corner radius.
  ///
  /// Passing `0` yields sharp pixel-style corners across every token.
  factory PiRadii.scaled(double md) {
    final double clamped = md.clamp(0.0, 24.0);
    if (clamped == 0) {
      return piPixelRadii;
    }
    return PiRadii(
      xs: (clamped * 0.5).clamp(2.0, 12.0),
      sm: (clamped * 0.75).clamp(2.0, 18.0),
      md: clamped,
      lg: (clamped * 1.25).clamp(4.0, 28.0),
      xl: (clamped * 1.75).clamp(6.0, 32.0),
      full: 9999,
    );
  }

  /// Extra-small corner radius.
  final double xs;

  /// Small corner radius.
  final double sm;

  /// Medium (default control) corner radius.
  final double md;

  /// Large container corner radius.
  final double lg;

  /// Extra-large modal/overlay corner radius.
  final double xl;

  /// Full pill/circle corner radius.
  final double full;

  /// Returns a copy of these radii with selected tokens overridden.
  PiRadii copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? full,
  }) {
    return PiRadii(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      full: full ?? this.full,
    );
  }

  /// Linearly interpolates between two [PiRadii] scales.
  static PiRadii lerp(PiRadii a, PiRadii b, double t) {
    double lerpDouble(double x, double y) => x + (y - x) * t;
    return PiRadii(
      xs: lerpDouble(a.xs, b.xs),
      sm: lerpDouble(a.sm, b.sm),
      md: lerpDouble(a.md, b.md),
      lg: lerpDouble(a.lg, b.lg),
      xl: lerpDouble(a.xl, b.xl),
      full: lerpDouble(a.full, b.full),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is PiRadii &&
        other.xs == xs &&
        other.sm == sm &&
        other.md == md &&
        other.lg == lg &&
        other.xl == xl &&
        other.full == full;
  }

  @override
  int get hashCode => Object.hash(xs, sm, md, lg, xl, full);
}

/// Modern preset border radii matching `@ng-pi`.
const PiRadii piModernRadii = PiRadii(
  xs: 4,
  sm: 6,
  md: 8,
  lg: 10,
  xl: 14,
  full: 9999,
);

/// Pixel preset border radii (0px sharp edges).
const PiRadii piPixelRadii = PiRadii(
  xs: 0,
  sm: 0,
  md: 0,
  lg: 0,
  xl: 0,
  full: 0,
);

/// Border width & focus ring tokens for a preset.
@immutable
class PiBorders {
  /// Creates a [PiBorders].
  const PiBorders({
    required this.thin,
    required this.strong,
    required this.focusRingWidth,
    required this.focusRingOffset,
  });

  /// Standard 1px (Modern) or 2px (Pixel) hairline border width.
  final double thin;

  /// Emphasized border width for framed containers and active controls.
  final double strong;

  /// Stroke width of keyboard focus indicators.
  final double focusRingWidth;

  /// Offset between a control edge and its focus indicator.
  final double focusRingOffset;

  /// Default constant for lerp.
  static PiBorders lerp(PiBorders a, PiBorders b, double t) {
    double lerpDouble(double x, double y) => x + (y - x) * t;
    return PiBorders(
      thin: lerpDouble(a.thin, b.thin),
      strong: lerpDouble(a.strong, b.strong),
      focusRingWidth: lerpDouble(a.focusRingWidth, b.focusRingWidth),
      focusRingOffset: lerpDouble(a.focusRingOffset, b.focusRingOffset),
    );
  }
}

/// Modern preset border widths.
const PiBorders piModernBorders = PiBorders(
  thin: 1,
  strong: 1.5,
  focusRingWidth: 2,
  focusRingOffset: 2,
);

/// Pixel preset border widths (crisp 2px strokes).
const PiBorders piPixelBorders = PiBorders(
  thin: 2,
  strong: 2,
  focusRingWidth: 2,
  focusRingOffset: 2,
);

/// Elevation shadow tokens for a preset and brightness.
@immutable
class PiShadows {
  /// Creates a [PiShadows].
  const PiShadows({required this.sm, required this.md, required this.lg});

  /// Small scale token.
  final List<BoxShadow> sm;

  /// Medium (default) scale token.
  final List<BoxShadow> md;

  /// Large scale token.
  final List<BoxShadow> lg;

  /// Default constant for lerp.
  static PiShadows lerp(PiShadows a, PiShadows b, double t) {
    return PiShadows(
      sm: BoxShadow.lerpList(a.sm, b.sm, t) ?? const <BoxShadow>[],
      md: BoxShadow.lerpList(a.md, b.md, t) ?? const <BoxShadow>[],
      lg: BoxShadow.lerpList(a.lg, b.lg, t) ?? const <BoxShadow>[],
    );
  }
}

/// Default constant definition for modern light shadows.
const PiShadows piModernLightShadows = PiShadows(
  sm: <BoxShadow>[
    BoxShadow(color: Color(0x0F131A22), offset: Offset(0, 1), blurRadius: 2),
  ],
  md: <BoxShadow>[
    BoxShadow(
      color: Color(0x14131A22),
      offset: Offset(0, 4),
      blurRadius: 12,
      spreadRadius: -2,
    ),
  ],
  lg: <BoxShadow>[
    BoxShadow(
      color: Color(0x1F131A22),
      offset: Offset(0, 10),
      blurRadius: 24,
      spreadRadius: -4,
    ),
  ],
);

/// Default constant definition for modern dark shadows.
const PiShadows piModernDarkShadows = PiShadows(
  sm: <BoxShadow>[
    BoxShadow(color: Color(0x40000000), offset: Offset(0, 1), blurRadius: 2),
  ],
  md: <BoxShadow>[
    BoxShadow(
      color: Color(0x5C000000),
      offset: Offset(0, 4),
      blurRadius: 14,
      spreadRadius: -2,
    ),
  ],
  lg: <BoxShadow>[
    BoxShadow(
      color: Color(0x7A000000),
      offset: Offset(0, 12),
      blurRadius: 28,
      spreadRadius: -4,
    ),
  ],
);

/// Default constant definition for pixel light shadows.
const PiShadows piPixelLightShadows = PiShadows(
  sm: <BoxShadow>[
    BoxShadow(color: Color(0xFF18181B), offset: Offset(2, 2), blurRadius: 0),
  ],
  md: <BoxShadow>[
    BoxShadow(color: Color(0xFF18181B), offset: Offset(3, 3), blurRadius: 0),
  ],
  lg: <BoxShadow>[
    BoxShadow(color: Color(0xFF18181B), offset: Offset(4, 4), blurRadius: 0),
  ],
);

/// Default constant definition for pixel dark shadows.
const PiShadows piPixelDarkShadows = PiShadows(
  sm: <BoxShadow>[
    BoxShadow(color: Color(0xFF000000), offset: Offset(2, 2), blurRadius: 0),
  ],
  md: <BoxShadow>[
    BoxShadow(color: Color(0xFF000000), offset: Offset(3, 3), blurRadius: 0),
  ],
  lg: <BoxShadow>[
    BoxShadow(color: Color(0xFF000000), offset: Offset(4, 4), blurRadius: 0),
  ],
);

/// Semantic typography scale tokens on the 4px grid.
@immutable
class PiTypography {
  /// Creates a [PiTypography].
  const PiTypography({
    required this.h1,
    required this.h2,
    required this.h3,
    required this.body,
    required this.caption,
    required this.code,
  });

  /// Top-level display heading text style.
  final TextStyle h1;

  /// Section heading text style.
  final TextStyle h2;

  /// Subsection heading text style.
  final TextStyle h3;

  /// Main body content widget.
  final TextStyle body;

  /// Compact caption and metadata text style.
  final TextStyle caption;

  /// Unique administrative or identifier code.
  final TextStyle code;

  /// Default constant for for preset.
  static PiTypography forPreset(PiPreset preset) {
    return preset == PiPreset.pixel ? piPixelTypography : piModernTypography;
  }

  /// Default constant for lerp.
  static PiTypography lerp(PiTypography a, PiTypography b, double t) {
    return PiTypography(
      h1: TextStyle.lerp(a.h1, b.h1, t) ?? b.h1,
      h2: TextStyle.lerp(a.h2, b.h2, t) ?? b.h2,
      h3: TextStyle.lerp(a.h3, b.h3, t) ?? b.h3,
      body: TextStyle.lerp(a.body, b.body, t) ?? b.body,
      caption: TextStyle.lerp(a.caption, b.caption, t) ?? b.caption,
      code: TextStyle.lerp(a.code, b.code, t) ?? b.code,
    );
  }
}

/// Const Modern typography ramp on the 4px grid.
const PiTypography piModernTypography = PiTypography(
  h1: TextStyle(
    fontFamily: PiFontFamilies.sans,
    fontFamilyFallback: PiFontFamilies.sansFallback,
    fontSize: 36,
    height: 44 / 36,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.72,
  ),
  h2: TextStyle(
    fontFamily: PiFontFamilies.sans,
    fontFamilyFallback: PiFontFamilies.sansFallback,
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.42,
  ),
  h3: TextStyle(
    fontFamily: PiFontFamilies.sans,
    fontFamilyFallback: PiFontFamilies.sansFallback,
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  ),
  body: TextStyle(
    fontFamily: PiFontFamilies.sans,
    fontFamilyFallback: PiFontFamilies.sansFallback,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
  ),
  caption: TextStyle(
    fontFamily: PiFontFamilies.sans,
    fontFamilyFallback: PiFontFamilies.sansFallback,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.12,
  ),
  code: TextStyle(
    fontFamily: PiFontFamilies.mono,
    fontFamilyFallback: PiFontFamilies.monoFallback,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
  ),
);

/// Const Pixel monospace typography ramp on the 4px grid.
const PiTypography piPixelTypography = PiTypography(
  h1: TextStyle(
    fontFamily: PiFontFamilies.mono,
    fontFamilyFallback: PiFontFamilies.monoFallback,
    fontSize: 36,
    height: 44 / 36,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.72,
  ),
  h2: TextStyle(
    fontFamily: PiFontFamilies.mono,
    fontFamilyFallback: PiFontFamilies.monoFallback,
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.42,
  ),
  h3: TextStyle(
    fontFamily: PiFontFamilies.mono,
    fontFamilyFallback: PiFontFamilies.monoFallback,
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  ),
  body: TextStyle(
    fontFamily: PiFontFamilies.mono,
    fontFamilyFallback: PiFontFamilies.monoFallback,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
  ),
  caption: TextStyle(
    fontFamily: PiFontFamilies.mono,
    fontFamilyFallback: PiFontFamilies.monoFallback,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.12,
  ),
  code: TextStyle(
    fontFamily: PiFontFamilies.mono,
    fontFamilyFallback: PiFontFamilies.monoFallback,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
  ),
);

/// Complete semantic color palette matching `@ng-pi` `theme.css`.
@immutable
class PiColorPalette {
  /// Creates a [PiColorPalette].
  const PiColorPalette({
    required this.bg,
    required this.surface,
    required this.bgSubtle,
    required this.bgMuted,
    required this.surfaceHover,
    required this.bgSelected,
    required this.bgPressed,
    required this.bgDisabled,
    required this.primary,
    required this.primaryHover,
    required this.primaryActive,
    required this.primarySubtle,
    required this.primaryFg,
    required this.sweet,
    required this.sweetHover,
    required this.sweetPressed,
    required this.sweetBorder,
    required this.onSweet,
    required this.highlight,
    required this.text,
    required this.textSecondary,
    required this.textMuted,
    required this.textDisabled,
    required this.border,
    required this.borderStrong,
    required this.borderHover,
    required this.borderSubtle,
    required this.success,
    required this.successText,
    required this.successBg,
    required this.successBorder,
    required this.warning,
    required this.warningText,
    required this.warningBg,
    required this.warningBorder,
    required this.error,
    required this.errorHover,
    required this.errorActive,
    required this.errorText,
    required this.errorBg,
    required this.errorBorder,
    required this.info,
    required this.infoText,
    required this.infoBg,
    required this.infoBorder,
    required this.tooltipBg,
    required this.tooltipFg,
    this.skeletonBase = const Color(0xFFE2E8F0),
    this.skeletonHighlight = const Color(0xFFF8FAFC),
    this.scrim = const Color(0x73131A22),
  });

  /// Primary page canvas background color.
  final Color bg;

  /// Elevated card and control surface background color.
  final Color surface;

  /// Subtle recessed surface tint for headers and stripes.
  final Color bgSubtle;

  /// Muted background color for tracks and neutral pills.
  final Color bgMuted;

  /// Surface tint applied on pointer hover.
  final Color surfaceHover;

  /// Highlight background applied to selected rows and options.
  final Color bgSelected;

  /// Surface tint applied during active pointer press.
  final Color bgPressed;

  /// Muted background applied to disabled controls.
  final Color bgDisabled;

  /// Brand accent color for primary actions and active states.
  final Color primary;

  /// Primary accent color on hover.
  final Color primaryHover;

  /// Primary accent color while pressed.
  final Color primaryActive;

  /// Soft primary-tinted background for badges and active chips.
  final Color primarySubtle;

  /// High-contrast foreground color rendered on top of `primary`.
  final Color primaryFg;

  /// Soft tonal brand surface used for secondary accents.
  final Color sweet;

  /// Hover tint for `sweet` tonal surfaces.
  final Color sweetHover;

  /// Pressed tint for `sweet` tonal surfaces.
  final Color sweetPressed;

  /// Border color paired with `sweet` tonal surfaces.
  final Color sweetBorder;

  /// Foreground text and icon color rendered on `sweet` surfaces.
  final Color onSweet;

  /// Accent highlight color for active navigation and focus states.
  final Color highlight;

  /// Primary high-contrast foreground text color.
  final Color text;

  /// Secondary body and supporting text color.
  final Color textSecondary;

  /// Muted placeholder and metadata text color.
  final Color textMuted;

  /// Low-contrast text color for disabled controls.
  final Color textDisabled;

  /// Default hairline divider and container border color.
  final Color border;

  /// High-contrast control and pixel-frame border color.
  final Color borderStrong;

  /// Border color applied when an input or control is hovered.
  final Color borderHover;

  /// Subtle separator border color for recessed sections.
  final Color borderSubtle;

  /// Semantic success accent color.
  final Color success;

  /// Foreground text color for success banners and badges.
  final Color successText;

  /// Soft background tint for success banners and badges.
  final Color successBg;

  /// Border color for success banners and badges.
  final Color successBorder;

  /// Semantic warning accent color.
  final Color warning;

  /// Foreground text color for warning banners and badges.
  final Color warningText;

  /// Soft background tint for warning banners and badges.
  final Color warningBg;

  /// Border color for warning banners and badges.
  final Color warningBorder;

  /// Semantic error and destructive accent color.
  final Color error;

  /// Error accent color on hover.
  final Color errorHover;

  /// Error accent color while pressed.
  final Color errorActive;

  /// Optional validation error message shown below the control.
  final Color errorText;

  /// Soft background tint for error banners and badges.
  final Color errorBg;

  /// Border color for error banners and badges.
  final Color errorBorder;

  /// Semantic informational accent color.
  final Color info;

  /// Foreground text color for info banners and badges.
  final Color infoText;

  /// Soft background tint for info banners and badges.
  final Color infoBg;

  /// Border color for info banners and badges.
  final Color infoBorder;

  /// High-contrast background color for floating tooltips.
  final Color tooltipBg;

  /// Foreground text color rendered inside floating tooltips.
  final Color tooltipFg;

  /// Base fill color for animated skeleton placeholders.
  final Color skeletonBase;

  /// Shimmer highlight color for animated skeleton placeholders.
  final Color skeletonHighlight;

  /// Translucent backdrop overlay color behind modals and drawers.
  final Color scrim;

  /// Returns a copy of this palette with selected semantic colors overridden.
  PiColorPalette copyWith({
    Color? bg,
    Color? surface,
    Color? bgSubtle,
    Color? bgMuted,
    Color? surfaceHover,
    Color? bgSelected,
    Color? bgPressed,
    Color? bgDisabled,
    Color? primary,
    Color? primaryHover,
    Color? primaryActive,
    Color? primarySubtle,
    Color? primaryFg,
    Color? sweet,
    Color? sweetHover,
    Color? sweetPressed,
    Color? sweetBorder,
    Color? onSweet,
    Color? highlight,
    Color? text,
    Color? textSecondary,
    Color? textMuted,
    Color? textDisabled,
    Color? border,
    Color? borderStrong,
    Color? borderHover,
    Color? borderSubtle,
    Color? success,
    Color? successText,
    Color? successBg,
    Color? successBorder,
    Color? warning,
    Color? warningText,
    Color? warningBg,
    Color? warningBorder,
    Color? error,
    Color? errorHover,
    Color? errorActive,
    Color? errorText,
    Color? errorBg,
    Color? errorBorder,
    Color? info,
    Color? infoText,
    Color? infoBg,
    Color? infoBorder,
    Color? tooltipBg,
    Color? tooltipFg,
    Color? skeletonBase,
    Color? skeletonHighlight,
    Color? scrim,
  }) {
    return PiColorPalette(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      bgSubtle: bgSubtle ?? this.bgSubtle,
      bgMuted: bgMuted ?? this.bgMuted,
      surfaceHover: surfaceHover ?? this.surfaceHover,
      bgSelected: bgSelected ?? this.bgSelected,
      bgPressed: bgPressed ?? this.bgPressed,
      bgDisabled: bgDisabled ?? this.bgDisabled,
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      primaryActive: primaryActive ?? this.primaryActive,
      primarySubtle: primarySubtle ?? this.primarySubtle,
      primaryFg: primaryFg ?? this.primaryFg,
      sweet: sweet ?? this.sweet,
      sweetHover: sweetHover ?? this.sweetHover,
      sweetPressed: sweetPressed ?? this.sweetPressed,
      sweetBorder: sweetBorder ?? this.sweetBorder,
      onSweet: onSweet ?? this.onSweet,
      highlight: highlight ?? this.highlight,
      text: text ?? this.text,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textDisabled: textDisabled ?? this.textDisabled,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      borderHover: borderHover ?? this.borderHover,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      success: success ?? this.success,
      successText: successText ?? this.successText,
      successBg: successBg ?? this.successBg,
      successBorder: successBorder ?? this.successBorder,
      warning: warning ?? this.warning,
      warningText: warningText ?? this.warningText,
      warningBg: warningBg ?? this.warningBg,
      warningBorder: warningBorder ?? this.warningBorder,
      error: error ?? this.error,
      errorHover: errorHover ?? this.errorHover,
      errorActive: errorActive ?? this.errorActive,
      errorText: errorText ?? this.errorText,
      errorBg: errorBg ?? this.errorBg,
      errorBorder: errorBorder ?? this.errorBorder,
      info: info ?? this.info,
      infoText: infoText ?? this.infoText,
      infoBg: infoBg ?? this.infoBg,
      infoBorder: infoBorder ?? this.infoBorder,
      tooltipBg: tooltipBg ?? this.tooltipBg,
      tooltipFg: tooltipFg ?? this.tooltipFg,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
      scrim: scrim ?? this.scrim,
    );
  }

  /// Derives a harmonious semantic palette from optional [primary] and
  /// [surface] seed colors while preserving contrast for [brightness].
  PiColorPalette withSeed({
    Color? primary,
    Color? surface,
    Brightness brightness = Brightness.light,
  }) {
    final bool isDark = brightness == Brightness.dark;
    final Color nextSurface = surface ?? this.surface;
    final Color nextBg = surface == null
        ? bg
        : (Color.lerp(
                nextSurface,
                isDark ? const Color(0xFF000000) : const Color(0xFF0F172A),
                isDark ? 0.24 : 0.04,
              ) ??
              bg);
    final Color nextBgSubtle = surface == null
        ? bgSubtle
        : (Color.lerp(
                nextSurface,
                isDark ? const Color(0xFFFFFFFF) : const Color(0xFF0F172A),
                isDark ? 0.06 : 0.05,
              ) ??
              bgSubtle);
    final Color nextSurfaceHover = surface == null
        ? surfaceHover
        : (Color.lerp(
                nextSurface,
                isDark ? const Color(0xFFFFFFFF) : const Color(0xFF0F172A),
                isDark ? 0.1 : 0.07,
              ) ??
              surfaceHover);

    if (primary == null) {
      return copyWith(
        bg: nextBg,
        surface: nextSurface,
        bgSubtle: nextBgSubtle,
        surfaceHover: nextSurfaceHover,
      );
    }

    final Color mixTarget = isDark
        ? const Color(0xFFFFFFFF)
        : const Color(0xFF000000);
    final Color nextPrimaryHover =
        Color.lerp(primary, mixTarget, isDark ? 0.14 : 0.12) ?? primary;
    final Color nextPrimaryActive =
        Color.lerp(primary, mixTarget, isDark ? 0.24 : 0.22) ?? primary;
    final Color nextPrimarySubtle =
        Color.lerp(nextSurface, primary, isDark ? 0.2 : 0.12) ?? primarySubtle;
    final Color nextSweet =
        Color.lerp(nextSurface, primary, isDark ? 0.16 : 0.1) ?? sweet;
    final Color nextSweetHover =
        Color.lerp(nextSurface, primary, isDark ? 0.24 : 0.16) ?? sweetHover;
    final Color nextSweetPressed =
        Color.lerp(nextSurface, primary, isDark ? 0.32 : 0.22) ?? sweetPressed;
    final Color nextSweetBorder =
        Color.lerp(nextSurface, primary, isDark ? 0.42 : 0.34) ?? sweetBorder;
    final Color nextPrimaryFg = primary.computeLuminance() > 0.55
        ? const Color(0xFF0F172A)
        : const Color(0xFFFFFFFF);
    final Color nextOnSweet = isDark
        ? (Color.lerp(primary, const Color(0xFFFFFFFF), 0.35) ?? primary)
        : (Color.lerp(primary, const Color(0xFF000000), 0.2) ?? primary);

    return copyWith(
      bg: nextBg,
      surface: nextSurface,
      bgSubtle: nextBgSubtle,
      surfaceHover: nextSurfaceHover,
      bgSelected: nextPrimarySubtle,
      primary: primary,
      primaryHover: nextPrimaryHover,
      primaryActive: nextPrimaryActive,
      primarySubtle: nextPrimarySubtle,
      primaryFg: nextPrimaryFg,
      sweet: nextSweet,
      sweetHover: nextSweetHover,
      sweetPressed: nextSweetPressed,
      sweetBorder: nextSweetBorder,
      onSweet: nextOnSweet,
      highlight: primary,
    );
  }

  /// Linearly interpolates between two [PiColorPalette] instances.
  static PiColorPalette lerp(PiColorPalette a, PiColorPalette b, double t) {
    Color c(Color x, Color y) => Color.lerp(x, y, t) ?? y;
    return PiColorPalette(
      bg: c(a.bg, b.bg),
      surface: c(a.surface, b.surface),
      bgSubtle: c(a.bgSubtle, b.bgSubtle),
      bgMuted: c(a.bgMuted, b.bgMuted),
      surfaceHover: c(a.surfaceHover, b.surfaceHover),
      bgSelected: c(a.bgSelected, b.bgSelected),
      bgPressed: c(a.bgPressed, b.bgPressed),
      bgDisabled: c(a.bgDisabled, b.bgDisabled),
      primary: c(a.primary, b.primary),
      primaryHover: c(a.primaryHover, b.primaryHover),
      primaryActive: c(a.primaryActive, b.primaryActive),
      primarySubtle: c(a.primarySubtle, b.primarySubtle),
      primaryFg: c(a.primaryFg, b.primaryFg),
      sweet: c(a.sweet, b.sweet),
      sweetHover: c(a.sweetHover, b.sweetHover),
      sweetPressed: c(a.sweetPressed, b.sweetPressed),
      sweetBorder: c(a.sweetBorder, b.sweetBorder),
      onSweet: c(a.onSweet, b.onSweet),
      highlight: c(a.highlight, b.highlight),
      text: c(a.text, b.text),
      textSecondary: c(a.textSecondary, b.textSecondary),
      textMuted: c(a.textMuted, b.textMuted),
      textDisabled: c(a.textDisabled, b.textDisabled),
      border: c(a.border, b.border),
      borderStrong: c(a.borderStrong, b.borderStrong),
      borderHover: c(a.borderHover, b.borderHover),
      borderSubtle: c(a.borderSubtle, b.borderSubtle),
      success: c(a.success, b.success),
      successText: c(a.successText, b.successText),
      successBg: c(a.successBg, b.successBg),
      successBorder: c(a.successBorder, b.successBorder),
      warning: c(a.warning, b.warning),
      warningText: c(a.warningText, b.warningText),
      warningBg: c(a.warningBg, b.warningBg),
      warningBorder: c(a.warningBorder, b.warningBorder),
      error: c(a.error, b.error),
      errorHover: c(a.errorHover, b.errorHover),
      errorActive: c(a.errorActive, b.errorActive),
      errorText: c(a.errorText, b.errorText),
      errorBg: c(a.errorBg, b.errorBg),
      errorBorder: c(a.errorBorder, b.errorBorder),
      info: c(a.info, b.info),
      infoText: c(a.infoText, b.infoText),
      infoBg: c(a.infoBg, b.infoBg),
      infoBorder: c(a.infoBorder, b.infoBorder),
      tooltipBg: c(a.tooltipBg, b.tooltipBg),
      tooltipFg: c(a.tooltipFg, b.tooltipFg),
      skeletonBase: c(a.skeletonBase, b.skeletonBase),
      skeletonHighlight: c(a.skeletonHighlight, b.skeletonHighlight),
      scrim: c(a.scrim, b.scrim),
    );
  }
}

/// Light mode + Modern preset semantic palette (`@ng-pi` default).
const PiColorPalette piLightModernColors = PiColorPalette(
  bg: Color(0xFFF8F9FA),
  surface: Color(0xFFFFFFFF),
  bgSubtle: Color(0xFFF3F4F6),
  bgMuted: Color(0xFFE5E7EB),
  surfaceHover: Color(0xFFECEEF2),
  bgSelected: Color(0xFFF4EEFD),
  bgPressed: Color(0xFFE3D4FA),
  bgDisabled: Color(0xFFF1F3F5),
  primary: Color(0xFF6622CC),
  primaryHover: Color(0xFF571BB3),
  primaryActive: Color(0xFF471699),
  primarySubtle: Color(0xFFF4EEFD),
  primaryFg: Color(0xFFFFFFFF),
  sweet: Color(0xFFF4EEFD),
  sweetHover: Color(0xFFE3D4FA),
  sweetPressed: Color(0xFFC5A6F4),
  sweetBorder: Color(0xFFE3D4FA),
  onSweet: Color(0xFF6622CC),
  highlight: Color(0xFF6622CC),
  text: Color(0xFF131A22),
  textSecondary: Color(0xFF4B5563),
  textMuted: Color(0xFF6B7280),
  textDisabled: Color(0xFF9CA3AF),
  border: Color(0xFFE5E7EB),
  borderStrong: Color(0xFFD1D5DB),
  borderHover: Color(0xFF8547E0),
  borderSubtle: Color(0xFFE5E7EB),
  success: Color(0xFF059669),
  successText: Color(0xFF065F46),
  successBg: Color(0xFFECFDF5),
  successBorder: Color(0xFFA7F3D0),
  warning: Color(0xFFEA580C),
  warningText: Color(0xFF9A3412),
  warningBg: Color(0xFFFFF7ED),
  warningBorder: Color(0xFFFED7AA),
  error: Color(0xFFDC2626),
  errorHover: Color(0xFFB91C1C),
  errorActive: Color(0xFF991B1B),
  errorText: Color(0xFF991B1B),
  errorBg: Color(0xFFFEF2F2),
  errorBorder: Color(0xFFFECACA),
  info: Color(0xFF2563EB),
  infoText: Color(0xFF1E40AF),
  infoBg: Color(0xFFEFF6FF),
  infoBorder: Color(0xFFBFDBFE),
  tooltipBg: Color(0xFF131A22),
  tooltipFg: Color(0xFFFFFFFF),
);

/// Dark mode + Modern preset semantic palette (`@ng-pi` dark).
const PiColorPalette piDarkModernColors = PiColorPalette(
  bg: Color(0xFF09090B),
  surface: Color(0xFF141418),
  bgSubtle: Color(0xFF18181D),
  bgMuted: Color(0xFF22222A),
  surfaceHover: Color(0xFF282833),
  bgSelected: Color(0xFF241342),
  bgPressed: Color(0xFF2F1957),
  bgDisabled: Color(0xFF1A1A20),
  primary: Color(0xFF7C3AED),
  primaryHover: Color(0xFF8B5CF6),
  primaryActive: Color(0xFF6D28D9),
  primarySubtle: Color(0xFF21123B),
  primaryFg: Color(0xFFFFFFFF),
  sweet: Color(0xFF21123B),
  sweetHover: Color(0xFF2D1852),
  sweetPressed: Color(0xFF3B1F6B),
  sweetBorder: Color(0xFF361073),
  onSweet: Color(0xFFC5A6F4),
  highlight: Color(0xFFA475EB),
  text: Color(0xFFF8F9FA),
  textSecondary: Color(0xFFD1D5DB),
  textMuted: Color(0xFF9CA3AF),
  textDisabled: Color(0xFF4B5563),
  border: Color(0xFF27272A),
  borderStrong: Color(0xFF374151),
  borderHover: Color(0xFF8B5CF6),
  borderSubtle: Color(0xFF27272A),
  success: Color(0xFF34D399),
  successText: Color(0xFF6EE7B7),
  successBg: Color(0xFF06281E),
  successBorder: Color(0xFF065F46),
  warning: Color(0xFFFB923C),
  warningText: Color(0xFFFDBA74),
  warningBg: Color(0xFF2B1608),
  warningBorder: Color(0xFF7C2D12),
  error: Color(0xFFF87171),
  errorHover: Color(0xFFFCA5A5),
  errorActive: Color(0xFFEF4444),
  errorText: Color(0xFFFCA5A5),
  errorBg: Color(0xFF2C1014),
  errorBorder: Color(0xFF7F1D1D),
  info: Color(0xFF60A5FA),
  infoText: Color(0xFF93C5FD),
  infoBg: Color(0xFF0C1E3A),
  infoBorder: Color(0xFF1E3A8A),
  tooltipBg: Color(0xFF27272A),
  tooltipFg: Color(0xFFF8F9FA),
  skeletonBase: Color(0x1FFFFFFF),
  skeletonHighlight: Color(0x38FFFFFF),
  scrim: Color(0x9E000000),
);

/// Light mode + Pixel preset semantic palette (`@ng-pi` `[data-theme-preset="pixel"]`).
const PiColorPalette piLightPixelColors = PiColorPalette(
  bg: Color(0xFFF8F9FA),
  surface: Color(0xFFFFFFFF),
  bgSubtle: Color(0xFFF3F4F6),
  bgMuted: Color(0xFFE5E7EB),
  surfaceHover: Color(0xFFECEEF2),
  bgSelected: Color(0xFFEEF2FF),
  bgPressed: Color(0xFFE0E7FF),
  bgDisabled: Color(0xFFF1F3F5),
  primary: Color(0xFF4F46E5),
  primaryHover: Color(0xFF4338CA),
  primaryActive: Color(0xFF3730A3),
  primarySubtle: Color(0xFFEEF2FF),
  primaryFg: Color(0xFFFFFFFF),
  sweet: Color(0xFFEEF2FF),
  sweetHover: Color(0xFFE0E7FF),
  sweetPressed: Color(0xFFC7D2FE),
  sweetBorder: Color(0xFFC7D2FE),
  onSweet: Color(0xFF3730A3),
  highlight: Color(0xFF4F46E5),
  text: Color(0xFF131A22),
  textSecondary: Color(0xFF4B5563),
  textMuted: Color(0xFF6B7280),
  textDisabled: Color(0xFF9CA3AF),
  border: Color(0xFF18181B),
  borderStrong: Color(0xFF18181B),
  borderHover: Color(0xFF4F46E5),
  borderSubtle: Color(0xFF18181B),
  success: Color(0xFF059669),
  successText: Color(0xFF065F46),
  successBg: Color(0xFFECFDF5),
  successBorder: Color(0xFFA7F3D0),
  warning: Color(0xFFEA580C),
  warningText: Color(0xFF9A3412),
  warningBg: Color(0xFFFFF7ED),
  warningBorder: Color(0xFFFED7AA),
  error: Color(0xFFDC2626),
  errorHover: Color(0xFFB91C1C),
  errorActive: Color(0xFF991B1B),
  errorText: Color(0xFF991B1B),
  errorBg: Color(0xFFFEF2F2),
  errorBorder: Color(0xFFFECACA),
  info: Color(0xFF2563EB),
  infoText: Color(0xFF1E40AF),
  infoBg: Color(0xFFEFF6FF),
  infoBorder: Color(0xFFBFDBFE),
  tooltipBg: Color(0xFF18181B),
  tooltipFg: Color(0xFFFFFFFF),
);

/// Dark mode + Pixel preset semantic palette (`@ng-pi` `[data-theme-preset="pixel"][data-theme="dark"]`).
const PiColorPalette piDarkPixelColors = PiColorPalette(
  bg: Color(0xFF09090B),
  surface: Color(0xFF141418),
  bgSubtle: Color(0xFF18181D),
  bgMuted: Color(0xFF22222A),
  surfaceHover: Color(0xFF282833),
  bgSelected: Color(0xFF1E1B4B),
  bgPressed: Color(0xFF312E81),
  bgDisabled: Color(0xFF1A1A20),
  primary: Color(0xFF818CF8),
  primaryHover: Color(0xFFA5B4FC),
  primaryActive: Color(0xFF6366F1),
  primarySubtle: Color(0xFF1E1B4B),
  primaryFg: Color(0xFF09090B),
  sweet: Color(0xFF1E1B4B),
  sweetHover: Color(0xFF312E81),
  sweetPressed: Color(0xFF4338CA),
  sweetBorder: Color(0xFF4338CA),
  onSweet: Color(0xFFC7D2FE),
  highlight: Color(0xFF818CF8),
  text: Color(0xFFF8F9FA),
  textSecondary: Color(0xFFD1D5DB),
  textMuted: Color(0xFF9CA3AF),
  textDisabled: Color(0xFF4B5563),
  border: Color(0xFFE4E4E7),
  borderStrong: Color(0xFFE4E4E7),
  borderHover: Color(0xFF818CF8),
  borderSubtle: Color(0xFFE4E4E7),
  success: Color(0xFF34D399),
  successText: Color(0xFF6EE7B7),
  successBg: Color(0xFF06281E),
  successBorder: Color(0xFF065F46),
  warning: Color(0xFFFB923C),
  warningText: Color(0xFFFDBA74),
  warningBg: Color(0xFF2B1608),
  warningBorder: Color(0xFF7C2D12),
  error: Color(0xFFF87171),
  errorHover: Color(0xFFFCA5A5),
  errorActive: Color(0xFFEF4444),
  errorText: Color(0xFFFCA5A5),
  errorBg: Color(0xFF2C1014),
  errorBorder: Color(0xFF7F1D1D),
  info: Color(0xFF60A5FA),
  infoText: Color(0xFF93C5FD),
  infoBg: Color(0xFF0C1E3A),
  infoBorder: Color(0xFF1E3A8A),
  tooltipBg: Color(0xFF27272A),
  tooltipFg: Color(0xFFF8F9FA),
  skeletonBase: Color(0x1FFFFFFF),
  skeletonHighlight: Color(0x38FFFFFF),
  scrim: Color(0x9E000000),
);
