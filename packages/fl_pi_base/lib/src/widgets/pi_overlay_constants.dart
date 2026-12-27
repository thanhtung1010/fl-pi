/// Anchored placement options for [PiOverlay] and [PiPortal], mirroring
/// `@ng-pi` `PI_OVERLAY_PLACEMENT`.
enum PiOverlayPlacement {
  top,
  topStart,
  topEnd,
  bottom,
  bottomStart,
  bottomEnd,
  left,
  leftStart,
  leftEnd,
  right,
  rightStart,
  rightEnd,
}

/// Default spacing and clamping metrics for anchored overlays.
abstract final class PiOverlayConstants {
  static const double defaultOffset = 8;
  static const double defaultViewportPadding = 8;
  static const double estimatedWidth = 220;
  static const double estimatedHeight = 160;
}
