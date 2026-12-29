import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Descriptor for a single onboarding step inside [PiTour].
@immutable
class PiTourStep {
  /// Creates a [PiTourStep].
  const PiTourStep({
    required this.title,
    required this.description,
    this.targetKey,
    this.placement = PiOverlayPlacement.bottom,
    this.prevText,
    this.nextText,
  });

  /// Primary heading text.
  final String title;

  /// Supporting descriptive copy.
  final String description;

  /// Optional `GlobalKey` of the widget to spotlight.
  final GlobalKey? targetKey;

  /// Preferred anchor placement for the overlay.
  final PiOverlayPlacement placement;

  /// Optional custom label for the previous-step button.
  final String? prevText;

  /// Optional custom label for the next or finish button.
  final String? nextText;
}

/// Default layout and copy constants for [PiTour], mirroring `@ng-pi/tour`.
abstract final class PiTourConstants {
  /// Default constant for default spotlight padding.
  static const double defaultSpotlightPadding = 8;

  /// Default constant for card width.
  static const double cardWidth = 336;

  /// Default constant for estimated card height.
  static const double estimatedCardHeight = 190;

  /// Default constant for viewport padding.
  static const double viewportPadding = 16;

  /// Default constant for default prev text.
  static const String defaultPrevText = 'Previous';

  /// Default constant for default next text.
  static const String defaultNextText = 'Next';

  /// Default constant for default finish text.
  static const String defaultFinishText = 'Finish';
}
