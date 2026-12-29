/// Geometric shapes for [PiSkeleton] blocks.
enum PiSkeletonShape {
  /// The rectangle option for [PiSkeletonShape].
  rectangle,

  /// The circle option for [PiSkeletonShape].
  circle,
}

/// Standard skeleton preset dimensions matching `@ng-pi`.
abstract final class PiSkeletonConstants {
  /// Default constant for shimmer duration.
  static const Duration shimmerDuration = Duration(milliseconds: 1400);

  /// Default constant for title height.
  static const double titleHeight = 16;

  /// Default constant for line height.
  static const double lineHeight = 14;

  /// Default constant for line gap.
  static const double lineGap = 12;

  /// Default constant for title width factor.
  static const double titleWidthFactor = 0.42;

  /// Default constant for last line width factor.
  static const double lastLineWidthFactor = 0.62;

  /// Default constant for avatar size sm.
  static const double avatarSizeSm = 32;

  /// Default constant for avatar size md.
  static const double avatarSizeMd = 40;

  /// Default constant for avatar size lg.
  static const double avatarSizeLg = 48;
}
