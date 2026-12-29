/// Allowed character sets for [PiOtpInput].
enum PiOtpInputType {
  /// The numeric option for [PiOtpInputType].
  numeric,

  /// The alphanumeric option for [PiOtpInputType].
  alphanumeric,
}

/// Control size presets for [PiOtpInput].
enum PiOtpInputSize {
  /// The sm option for [PiOtpInputSize].
  sm,

  /// The md option for [PiOtpInputSize].
  md,

  /// The lg option for [PiOtpInputSize].
  lg,
}

/// Validation status tones for [PiOtpInput].
enum PiOtpInputStatus {
  /// The standard option for [PiOtpInputStatus].
  standard,

  /// The error option for [PiOtpInputStatus].
  error,

  /// The warning option for [PiOtpInputStatus].
  warning,
}

/// Limits and regex patterns for [PiOtpInput], mirroring `@ng-pi/otp-input`.
abstract final class PiOtpInputConstants {
  /// Default constant for min length.
  static const int minLength = 1;

  /// Default constant for max length.
  static const int maxLength = 12;

  /// Default constant for default length.
  static const int defaultLength = 6;

  /// Default constant for caret blink duration.
  static const Duration caretBlinkDuration = Duration(milliseconds: 560);
}

/// Strips non-digit characters for [PiOtpInputType.numeric].
final RegExp piOtpNumericStripPattern = RegExp(r'\D+');

/// Strips non-alphanumeric characters for [PiOtpInputType.alphanumeric].
final RegExp piOtpAlphanumericStripPattern = RegExp(r'[^a-zA-Z0-9]+');
