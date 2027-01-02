import 'package:flutter/widgets.dart';

/// Shared default timing and motion constants for `PiCarousel`.
abstract final class PiCarouselConstants {
  /// Default slide transition duration (`450ms`), matching `@ng-pi`.
  static const Duration defaultTransitionDuration = Duration(milliseconds: 450);

  /// Default slide easing curve (`cubic-bezier(0.22, 1, 0.36, 1)`).
  static const Curve defaultCurve = Cubic(0.22, 1.0, 0.36, 1.0);

  /// Default autoplay interval (`4000ms`).
  static const Duration defaultAutoplaySpeed = Duration(milliseconds: 4000);
}
