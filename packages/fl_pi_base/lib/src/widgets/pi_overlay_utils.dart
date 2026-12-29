import 'dart:ui';

import 'pi_overlay_constants.dart';

/// Computed screen coordinates and final placement after viewport flip/clamp.
class PiOverlayPositionResult {
  /// Creates a [PiOverlayPositionResult].
  const PiOverlayPositionResult({
    required this.offset,
    required this.placement,
    required this.flipped,
  });

  /// Pixel gap between anchor and overlay.
  final Offset offset;

  /// Preferred anchor placement for the overlay.
  final PiOverlayPlacement placement;

  /// Whether flipped is enabled.
  final bool flipped;
}

/// Computes an anchored overlay position with automatic viewport flip and clamp,
/// mirroring `@ng-pi` `computePositionFromRect`.
PiOverlayPositionResult computePiOverlayPosition({
  required Rect targetRect,
  required Size overlaySize,
  required Size viewportSize,
  required PiOverlayPlacement placement,
  double offset = PiOverlayConstants.defaultOffset,
  double viewportPadding = PiOverlayConstants.defaultViewportPadding,
}) {
  PiOverlayPlacement resolved = placement;
  bool flipped = false;

  Offset raw = _rawPosition(
    targetRect: targetRect,
    overlaySize: overlaySize,
    placement: resolved,
    offset: offset,
  );

  // Flip along the primary axis if overflowing and the opposite side fits better.
  if (_isTop(resolved) && raw.dy < viewportPadding) {
    final PiOverlayPlacement opposite = _flipPlacement(resolved);
    final Offset opp = _rawPosition(
      targetRect: targetRect,
      overlaySize: overlaySize,
      placement: opposite,
      offset: offset,
    );
    if (opp.dy + overlaySize.height <= viewportSize.height - viewportPadding ||
        (viewportSize.height - targetRect.bottom) > targetRect.top) {
      resolved = opposite;
      raw = opp;
      flipped = true;
    }
  } else if (_isBottom(resolved) &&
      raw.dy + overlaySize.height > viewportSize.height - viewportPadding) {
    final PiOverlayPlacement opposite = _flipPlacement(resolved);
    final Offset opp = _rawPosition(
      targetRect: targetRect,
      overlaySize: overlaySize,
      placement: opposite,
      offset: offset,
    );
    if (opp.dy >= viewportPadding ||
        targetRect.top > (viewportSize.height - targetRect.bottom)) {
      resolved = opposite;
      raw = opp;
      flipped = true;
    }
  } else if (_isLeft(resolved) && raw.dx < viewportPadding) {
    final PiOverlayPlacement opposite = _flipPlacement(resolved);
    final Offset opp = _rawPosition(
      targetRect: targetRect,
      overlaySize: overlaySize,
      placement: opposite,
      offset: offset,
    );
    if (opp.dx + overlaySize.width <= viewportSize.width - viewportPadding ||
        (viewportSize.width - targetRect.right) > targetRect.left) {
      resolved = opposite;
      raw = opp;
      flipped = true;
    }
  } else if (_isRight(resolved) &&
      raw.dx + overlaySize.width > viewportSize.width - viewportPadding) {
    final PiOverlayPlacement opposite = _flipPlacement(resolved);
    final Offset opp = _rawPosition(
      targetRect: targetRect,
      overlaySize: overlaySize,
      placement: opposite,
      offset: offset,
    );
    if (opp.dx >= viewportPadding ||
        targetRect.left > (viewportSize.width - targetRect.right)) {
      resolved = opposite;
      raw = opp;
      flipped = true;
    }
  }

  final double maxX = (viewportSize.width - overlaySize.width - viewportPadding)
      .clamp(viewportPadding, double.infinity);
  final double maxY =
      (viewportSize.height - overlaySize.height - viewportPadding).clamp(
        viewportPadding,
        double.infinity,
      );

  final double clampedX = raw.dx.clamp(viewportPadding, maxX);
  final double clampedY = raw.dy.clamp(viewportPadding, maxY);

  return PiOverlayPositionResult(
    offset: Offset(clampedX, clampedY),
    placement: resolved,
    flipped: flipped,
  );
}

Offset _rawPosition({
  required Rect targetRect,
  required Size overlaySize,
  required PiOverlayPlacement placement,
  required double offset,
}) {
  return switch (placement) {
    PiOverlayPlacement.top => Offset(
      targetRect.center.dx - overlaySize.width / 2,
      targetRect.top - overlaySize.height - offset,
    ),
    PiOverlayPlacement.topStart => Offset(
      targetRect.left,
      targetRect.top - overlaySize.height - offset,
    ),
    PiOverlayPlacement.topEnd => Offset(
      targetRect.right - overlaySize.width,
      targetRect.top - overlaySize.height - offset,
    ),
    PiOverlayPlacement.bottom => Offset(
      targetRect.center.dx - overlaySize.width / 2,
      targetRect.bottom + offset,
    ),
    PiOverlayPlacement.bottomStart => Offset(
      targetRect.left,
      targetRect.bottom + offset,
    ),
    PiOverlayPlacement.bottomEnd => Offset(
      targetRect.right - overlaySize.width,
      targetRect.bottom + offset,
    ),
    PiOverlayPlacement.left => Offset(
      targetRect.left - overlaySize.width - offset,
      targetRect.center.dy - overlaySize.height / 2,
    ),
    PiOverlayPlacement.leftStart => Offset(
      targetRect.left - overlaySize.width - offset,
      targetRect.top,
    ),
    PiOverlayPlacement.leftEnd => Offset(
      targetRect.left - overlaySize.width - offset,
      targetRect.bottom - overlaySize.height,
    ),
    PiOverlayPlacement.right => Offset(
      targetRect.right + offset,
      targetRect.center.dy - overlaySize.height / 2,
    ),
    PiOverlayPlacement.rightStart => Offset(
      targetRect.right + offset,
      targetRect.top,
    ),
    PiOverlayPlacement.rightEnd => Offset(
      targetRect.right + offset,
      targetRect.bottom - overlaySize.height,
    ),
  };
}

bool _isTop(PiOverlayPlacement p) =>
    p == PiOverlayPlacement.top ||
    p == PiOverlayPlacement.topStart ||
    p == PiOverlayPlacement.topEnd;

bool _isBottom(PiOverlayPlacement p) =>
    p == PiOverlayPlacement.bottom ||
    p == PiOverlayPlacement.bottomStart ||
    p == PiOverlayPlacement.bottomEnd;

bool _isLeft(PiOverlayPlacement p) =>
    p == PiOverlayPlacement.left ||
    p == PiOverlayPlacement.leftStart ||
    p == PiOverlayPlacement.leftEnd;

bool _isRight(PiOverlayPlacement p) =>
    p == PiOverlayPlacement.right ||
    p == PiOverlayPlacement.rightStart ||
    p == PiOverlayPlacement.rightEnd;

PiOverlayPlacement _flipPlacement(PiOverlayPlacement placement) {
  return switch (placement) {
    PiOverlayPlacement.top => PiOverlayPlacement.bottom,
    PiOverlayPlacement.topStart => PiOverlayPlacement.bottomStart,
    PiOverlayPlacement.topEnd => PiOverlayPlacement.bottomEnd,
    PiOverlayPlacement.bottom => PiOverlayPlacement.top,
    PiOverlayPlacement.bottomStart => PiOverlayPlacement.topStart,
    PiOverlayPlacement.bottomEnd => PiOverlayPlacement.topEnd,
    PiOverlayPlacement.left => PiOverlayPlacement.right,
    PiOverlayPlacement.leftStart => PiOverlayPlacement.rightStart,
    PiOverlayPlacement.leftEnd => PiOverlayPlacement.rightEnd,
    PiOverlayPlacement.right => PiOverlayPlacement.left,
    PiOverlayPlacement.rightStart => PiOverlayPlacement.leftStart,
    PiOverlayPlacement.rightEnd => PiOverlayPlacement.leftEnd,
  };
}
