import 'pi_otp_input_constants.dart';

/// Clamps an OTP slot count into the valid `[1, 12]` range.
int clampPiOtpLength(int length) =>
    length.clamp(PiOtpInputConstants.minLength, PiOtpInputConstants.maxLength);

/// Strips characters disallowed by [type] from raw typed or pasted text.
String sanitizePiOtpText(String raw, PiOtpInputType type) {
  final RegExp pattern = type == PiOtpInputType.numeric
      ? piOtpNumericStripPattern
      : piOtpAlphanumericStripPattern;
  return raw.replaceAll(pattern, '');
}
