import 'pi_avatar_constants.dart';

/// Validates an avatar image URL against safe schemes and raster-only data URIs,
/// mirroring `@ng-pi` `isSafeAvatarSrc`.
bool isSafePiAvatarSrc(String? raw) {
  if (raw == null) {
    return false;
  }
  final String cleaned = raw.replaceAll(piAvatarControlCharPattern, '').trim();
  if (cleaned.isEmpty) {
    return false;
  }
  // Reject protocol-relative URLs.
  if (cleaned.startsWith('//')) {
    return false;
  }
  // Allow relative asset/path references.
  if (cleaned.startsWith('/') ||
      cleaned.startsWith('./') ||
      cleaned.startsWith('../')) {
    return true;
  }
  // Allow raster base64 data URIs (excludes SVG).
  if (piAvatarSafeDataImagePattern.hasMatch(cleaned)) {
    return true;
  }

  /// Default constant definition for uri.
  final Uri? uri = Uri.tryParse(cleaned);
  if (uri != null && uri.hasScheme) {
    return piAvatarAllowedSchemes.contains(uri.scheme.toLowerCase()) &&
        uri.host.isNotEmpty;
  }
  // Allow schemeless relative paths.
  return !piAvatarSchemePattern.hasMatch(cleaned);
}

/// Computes up to two uppercase initials from a display name or short text.
String piAvatarInitials(String? text) {
  if (text == null) {
    return '';
  }
  final String trimmed = text.trim();
  if (trimmed.isEmpty) {
    return '';
  }
  final List<String> parts = trimmed.split(piAvatarWhitespacePattern);
  if (parts.length >= 2) {
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
  return trimmed.substring(0, trimmed.length >= 2 ? 2 : 1).toUpperCase();
}
