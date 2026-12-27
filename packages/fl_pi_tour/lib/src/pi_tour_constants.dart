import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Descriptor for a single onboarding step inside [PiTour].
@immutable
class PiTourStep {
  const PiTourStep({
    required this.title,
    required this.description,
    this.targetKey,
    this.placement = PiOverlayPlacement.bottom,
    this.prevText,
    this.nextText,
  });

  final String title;
  final String description;
  final GlobalKey? targetKey;
  final PiOverlayPlacement placement;
  final String? prevText;
  final String? nextText;
}

/// Default layout and copy constants for [PiTour], mirroring `@ng-pi/tour`.
abstract final class PiTourConstants {
  static const double defaultSpotlightPadding = 8;
  static const double cardWidth = 336;
  static const double estimatedCardHeight = 190;
  static const double viewportPadding = 16;
  static const String defaultPrevText = 'Previous';
  static const String defaultNextText = 'Next';
  static const String defaultFinishText = 'Finish';
}
