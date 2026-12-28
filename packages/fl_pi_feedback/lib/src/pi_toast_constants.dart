/// Severity variants for [PiToast] and [PiNotification].
enum PiToastType {
  info,
  success,
  warning,
  danger,
  loading,
}

/// Viewport corner/edge placement for toast and notification stacks.
enum PiToastPlacement {
  top,
  topLeft,
  topRight,
  bottom,
  bottomLeft,
  bottomRight,
}

/// Default durations and stack limits for [PiToast] / [PiNotification].
abstract final class PiToastConstants {
  static const Duration defaultToastDuration = Duration(milliseconds: 3200);
  static const Duration defaultNotificationDuration =
      Duration(milliseconds: 4500);
  static const int defaultMaxStack = 4;
  static const double maxWidth = 360;
  static const double edgeInset = 20;
}
