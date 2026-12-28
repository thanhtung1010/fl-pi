/// Size presets for [PiRate], matching `@ng-pi/rate`.
enum PiRateSize {
  sm(16, 4),
  md(22, 6),
  lg(28, 8);

  const PiRateSize(this.iconSize, this.gap);

  final double iconSize;
  final double gap;
}

/// Bounds and defaults for [PiRate].
abstract final class PiRateConstants {
  static const int minCount = 1;
  static const int maxCount = 20;
  static const int defaultCount = 5;
}
