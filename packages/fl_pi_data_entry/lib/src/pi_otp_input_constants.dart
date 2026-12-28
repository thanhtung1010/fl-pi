/// Allowed character sets for [PiOtpInput].
enum PiOtpInputType {
  numeric,
  alphanumeric,
}

/// Control size presets for [PiOtpInput].
enum PiOtpInputSize {
  sm,
  md,
  lg,
}

/// Validation status tones for [PiOtpInput].
enum PiOtpInputStatus {
  standard,
  error,
  warning,
}

/// Limits and regex patterns for [PiOtpInput], mirroring `@ng-pi/otp-input`.
abstract final class PiOtpInputConstants {
  static const int minLength = 1;
  static const int maxLength = 12;
  static const int defaultLength = 6;
  static const Duration caretBlinkDuration = Duration(milliseconds: 560);
}

/// Strips non-digit characters for [PiOtpInputType.numeric].
final RegExp piOtpNumericStripPattern = RegExp(r'\D+');

/// Strips non-alphanumeric characters for [PiOtpInputType.alphanumeric].
final RegExp piOtpAlphanumericStripPattern = RegExp(r'[^a-zA-Z0-9]+');
