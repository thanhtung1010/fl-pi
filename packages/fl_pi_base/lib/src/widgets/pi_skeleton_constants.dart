/// Geometric shapes for [PiSkeleton] blocks.
enum PiSkeletonShape {
  rectangle,
  circle,
}

/// Standard skeleton preset dimensions matching `@ng-pi`.
abstract final class PiSkeletonConstants {
  static const Duration shimmerDuration = Duration(milliseconds: 1400);
  static const double titleHeight = 16;
  static const double lineHeight = 14;
  static const double lineGap = 12;
  static const double titleWidthFactor = 0.42;
  static const double lastLineWidthFactor = 0.62;
  static const double avatarSizeSm = 32;
  static const double avatarSizeMd = 40;
  static const double avatarSizeLg = 48;
}
