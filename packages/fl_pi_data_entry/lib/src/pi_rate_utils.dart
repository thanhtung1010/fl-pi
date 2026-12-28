import 'pi_rate_constants.dart';

/// Clamps the star count into `[1, 20]`.
int clampPiRateCount(int count) =>
    count.clamp(PiRateConstants.minCount, PiRateConstants.maxCount);

/// Snaps and clamps a rating value to the nearest step in `[0, count]`.
double clampPiRateValue(double value, int count, {required bool allowHalf}) {
  if (!value.isFinite || value <= 0) {
    return 0;
  }
  final double step = allowHalf ? 0.5 : 1.0;
  final double snapped = (value / step).round() * step;
  return snapped.clamp(0.0, count.toDouble());
}

/// Quantizes pointer X ratio within a single star cell into a rating value.
double quantizePiRatePointer({
  required int index,
  required double localDx,
  required double cellWidth,
  required bool allowHalf,
}) {
  if (!allowHalf || cellWidth <= 0) {
    return (index + 1).toDouble();
  }
  final double ratio = (localDx / cellWidth).clamp(0.0, 1.0);
  return ratio <= 0.5 ? index + 0.5 : index + 1.0;
}
