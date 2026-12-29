/// Size presets for [PiRate], matching `@ng-pi/rate`.
enum PiRateSize {
  /// The sm option for [PiRateSize].
  sm(16, 4),

  /// The md option for [PiRateSize].
  md(22, 6),

  /// The lg option for [PiRateSize].
  lg(28, 8);

  /// Creates a [PiRateSize].
  const PiRateSize(this.iconSize, this.gap);

  /// The icon size configuration value.
  final double iconSize;

  /// Density-scaled spacing multiplier between adjacent children.
  final double gap;
}

/// Bounds and defaults for [PiRate].
abstract final class PiRateConstants {
  /// Default constant for min count.
  static const int minCount = 1;

  /// Default constant for max count.
  static const int maxCount = 20;

  /// Default constant for default count.
  static const int defaultCount = 5;
}
