// ignore: deprecated_member_use
import 'package:flutter/material.dart' show Theme, ThemeExtension;
import 'package:flutter/widgets.dart';

import 'pi_theme_constants.dart';

/// Complete design-system theme for `fl-pi`.
///
/// Extends [ThemeExtension] for seamless interoperability with Material
/// `ThemeData(extensions: [PiTheme.light()])`, while also supporting pure
/// `WidgetsApp` trees via [PiThemeScope].
@immutable
class PiTheme extends ThemeExtension<PiTheme> {
  /// Creates a [PiTheme].
  const PiTheme({
    required this.brightness,
    required this.preset,
    required this.density,
    required this.colors,
    required this.radii,
    required this.borders,
    required this.shadows,
    required this.densityMetrics,
    required this.typography,
    this.motion = piModernMotion,
  });

  /// Creates a Light [PiTheme] for the requested [preset] and [density].
  factory PiTheme.light({
    PiPreset preset = PiPreset.modern,
    PiDensity density = PiDensity.standard,
  }) {
    final bool isPixel = preset == PiPreset.pixel;
    return PiTheme(
      brightness: Brightness.light,
      preset: preset,
      density: density,
      colors: isPixel ? piLightPixelColors : piLightModernColors,
      radii: isPixel ? piPixelRadii : piModernRadii,
      borders: isPixel ? piPixelBorders : piModernBorders,
      shadows: isPixel ? piPixelLightShadows : piModernLightShadows,
      densityMetrics: piDensityMetricsMap[density]!,
      typography: PiTypography.forPreset(preset),
      motion: isPixel ? piPixelMotion : piModernMotion,
    );
  }

  /// Creates a Dark [PiTheme] for the requested [preset] and [density].
  factory PiTheme.dark({
    PiPreset preset = PiPreset.modern,
    PiDensity density = PiDensity.standard,
  }) {
    final bool isPixel = preset == PiPreset.pixel;
    return PiTheme(
      brightness: Brightness.dark,
      preset: preset,
      density: density,
      colors: isPixel ? piDarkPixelColors : piDarkModernColors,
      radii: isPixel ? piPixelRadii : piModernRadii,
      borders: isPixel ? piPixelBorders : piModernBorders,
      shadows: isPixel ? piPixelDarkShadows : piModernDarkShadows,
      densityMetrics: piDensityMetricsMap[density]!,
      typography: PiTypography.forPreset(preset),
      motion: isPixel ? piPixelMotion : piModernMotion,
    );
  }

  /// Creates a customized [PiTheme] seeded from optional [primaryColor],
  /// [surfaceColor], and [borderRadius] overrides on top of [brightness],
  /// [preset], and [density].
  factory PiTheme.fromSeed({
    Brightness brightness = Brightness.light,
    PiPreset preset = PiPreset.modern,
    PiDensity density = PiDensity.standard,
    Color? primaryColor,
    Color? surfaceColor,
    double? borderRadius,
  }) {
    final PiTheme base = brightness == Brightness.dark
        ? PiTheme.dark(preset: preset, density: density)
        : PiTheme.light(preset: preset, density: density);
    return base.copyWith(
      colors: (primaryColor != null || surfaceColor != null)
          ? base.colors.withSeed(
              primary: primaryColor,
              surface: surfaceColor,
              brightness: brightness,
            )
          : base.colors,
      radii: borderRadius != null ? PiRadii.scaled(borderRadius) : base.radii,
    );
  }

  /// Color brightness mode (`Brightness.light` or `Brightness.dark`).
  final Brightness brightness;

  /// Visual aesthetic preset (`PiPreset.modern` or `PiPreset.pixel`).
  final PiPreset preset;

  /// Interactive density scale controlling heights and spacing.
  final PiDensity density;

  /// Semantic color palette for surfaces, text, borders, and statuses.
  final PiColorPalette colors;

  /// Border radius scale tokens for controls and surfaces.
  final PiRadii radii;

  /// Stroke width and focus ring tokens.
  final PiBorders borders;

  /// Elevation shadow tokens for surfaces and overlays.
  final PiShadows shadows;

  /// Resolved control heights and padding metrics for the active density.
  final PiDensityMetrics densityMetrics;

  /// Semantic typography scale on the 4px grid.
  final PiTypography typography;

  /// Preset-aware animation durations, curves, and press transforms.
  final PiMotionTokens motion;

  /// Whether the active theme uses dark brightness.
  bool get isDark => brightness == Brightness.dark;

  /// Whether the active theme uses the retro `pixel` preset.
  bool get isPixel => preset == PiPreset.pixel;

  /// Computes a density-scaled spacing value (`spacingUnit * multiplier`).
  double spacing(double multiplier) => densityMetrics.spacingUnit * multiplier;

  @override
  PiTheme copyWith({
    Brightness? brightness,
    PiPreset? preset,
    PiDensity? density,
    PiColorPalette? colors,
    PiRadii? radii,
    PiBorders? borders,
    PiShadows? shadows,
    PiDensityMetrics? densityMetrics,
    PiTypography? typography,
    PiMotionTokens? motion,
  }) {
    return PiTheme(
      brightness: brightness ?? this.brightness,
      preset: preset ?? this.preset,
      density: density ?? this.density,
      colors: colors ?? this.colors,
      radii: radii ?? this.radii,
      borders: borders ?? this.borders,
      shadows: shadows ?? this.shadows,
      densityMetrics: densityMetrics ?? this.densityMetrics,
      typography: typography ?? this.typography,
      motion: motion ?? this.motion,
    );
  }

  @override
  PiTheme lerp(covariant ThemeExtension<PiTheme>? other, double t) {
    if (other is! PiTheme) {
      return this;
    }
    return PiTheme(
      brightness: t < 0.5 ? brightness : other.brightness,
      preset: t < 0.5 ? preset : other.preset,
      density: t < 0.5 ? density : other.density,
      colors: PiColorPalette.lerp(colors, other.colors, t),
      radii: PiRadii.lerp(radii, other.radii, t),
      borders: PiBorders.lerp(borders, other.borders, t),
      shadows: PiShadows.lerp(shadows, other.shadows, t),
      densityMetrics: PiDensityMetrics.lerp(
        densityMetrics,
        other.densityMetrics,
        t,
      ),
      typography: PiTypography.lerp(typography, other.typography, t),
      motion: PiMotionTokens.lerp(motion, other.motion, t),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is PiTheme &&
        other.brightness == brightness &&
        other.preset == preset &&
        other.density == density &&
        other.colors == colors &&
        other.radii == radii &&
        other.borders == borders &&
        other.shadows == shadows &&
        other.densityMetrics == densityMetrics &&
        other.typography == typography &&
        other.motion == motion;
  }

  @override
  int get hashCode => Object.hash(
    brightness,
    preset,
    density,
    colors,
    radii,
    borders,
    shadows,
    densityMetrics,
    typography,
    motion,
  );
}

/// Convenience alias for [PiTheme] matching Flutter's `*ThemeData` naming.
typedef PiThemeData = PiTheme;

/// Provides a [PiTheme] down the widget tree without requiring Material.
class PiThemeScope extends InheritedWidget {
  /// Creates a [PiThemeScope].
  const PiThemeScope({required this.theme, required super.child, super.key});

  /// The theme configuration value.
  final PiTheme theme;

  /// Returns the nearest [PiTheme] from [PiThemeScope], or `null` if absent.
  static PiTheme? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<PiThemeScope>()?.theme;
  }

  /// Returns the nearest [PiTheme] from [PiThemeScope], falling back to
  /// `Theme.of(context).extension<PiTheme>()` or [PiTheme.light].
  static PiTheme of(BuildContext context) {
    final PiTheme? scoped = maybeOf(context);
    if (scoped != null) {
      return scoped;
    }
    final PiTheme? materialExtension = Theme.of(context).extension<PiTheme>();
    return materialExtension ?? PiTheme.light();
  }

  @override
  bool updateShouldNotify(PiThemeScope oldWidget) => theme != oldWidget.theme;
}

/// Ergonomic `context.piTheme` accessor for all fl-pi widgets and consumers.
extension PiThemeContextExtension on BuildContext {
  /// Resolves the active [PiTheme] for this [BuildContext].
  PiTheme get piTheme => PiThemeScope.of(this);
}
