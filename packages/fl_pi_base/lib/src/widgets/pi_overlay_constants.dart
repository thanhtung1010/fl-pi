/// Anchored placement options for [PiOverlay] and [PiPortal], mirroring
/// `@ng-pi` `PI_OVERLAY_PLACEMENT`.
enum PiOverlayPlacement {
  /// The top option for [PiOverlayPlacement].
  top,

  /// The top start option for [PiOverlayPlacement].
  topStart,

  /// The top end option for [PiOverlayPlacement].
  topEnd,

  /// The bottom option for [PiOverlayPlacement].
  bottom,

  /// The bottom start option for [PiOverlayPlacement].
  bottomStart,

  /// The bottom end option for [PiOverlayPlacement].
  bottomEnd,

  /// The left option for [PiOverlayPlacement].
  left,

  /// The left start option for [PiOverlayPlacement].
  leftStart,

  /// The left end option for [PiOverlayPlacement].
  leftEnd,

  /// The right option for [PiOverlayPlacement].
  right,

  /// The right start option for [PiOverlayPlacement].
  rightStart,

  /// The right end option for [PiOverlayPlacement].
  rightEnd,
}

/// Default spacing and clamping metrics for anchored overlays.
abstract final class PiOverlayConstants {
  /// Default constant for default offset.
  static const double defaultOffset = 8;

  /// Default constant for default viewport padding.
  static const double defaultViewportPadding = 8;

  /// Default constant for estimated width.
  static const double estimatedWidth = 220;

  /// Default constant for estimated height.
  static const double estimatedHeight = 160;
}
