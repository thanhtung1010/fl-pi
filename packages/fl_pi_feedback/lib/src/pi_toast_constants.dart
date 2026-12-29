/// Severity variants for [PiToast] and [PiNotification].
enum PiToastType {
  /// The info option for [PiToastType].
  info,

  /// The success option for [PiToastType].
  success,

  /// The warning option for [PiToastType].
  warning,

  /// The danger option for [PiToastType].
  danger,

  /// The loading option for [PiToastType].
  loading,
}

/// Viewport corner/edge placement for toast and notification stacks.
enum PiToastPlacement {
  /// The top option for [PiToastPlacement].
  top,

  /// The top left option for [PiToastPlacement].
  topLeft,

  /// The top right option for [PiToastPlacement].
  topRight,

  /// The bottom option for [PiToastPlacement].
  bottom,

  /// The bottom left option for [PiToastPlacement].
  bottomLeft,

  /// The bottom right option for [PiToastPlacement].
  bottomRight,
}

/// Default durations and stack limits for [PiToast] / [PiNotification].
abstract final class PiToastConstants {
  /// Default constant for default toast duration.
  static const Duration defaultToastDuration = Duration(milliseconds: 3200);

  /// Default constant for default notification duration.
  static const Duration defaultNotificationDuration = Duration(
    milliseconds: 4500,
  );

  /// Default constant for default max stack.
  static const int defaultMaxStack = 4;

  /// Default constant for max width.
  static const double maxWidth = 360;

  /// Default constant for edge inset.
  static const double edgeInset = 20;
}
