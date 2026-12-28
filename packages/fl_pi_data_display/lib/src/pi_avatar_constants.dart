/// Size presets for [PiAvatar] and [PiAvatarGroup], matching `@ng-pi`.
enum PiAvatarSize {
  sm,
  md,
  lg,
  xl,
}

/// Shape presets for [PiAvatar].
enum PiAvatarShape {
  circle,
  square,
}

/// Semantic color tones for [PiAvatar] fallback backgrounds.
enum PiAvatarTone {
  standard,
  primary,
  success,
  warning,
  danger,
  info,
}

/// Optional presence status indicator dot for [PiAvatar].
enum PiAvatarStatus {
  online,
  busy,
  away,
  offline,
}

/// Pixel dimensions for each [PiAvatarSize].
const Map<PiAvatarSize, double> piAvatarPixelSizes = <PiAvatarSize, double>{
  PiAvatarSize.sm: 24,
  PiAvatarSize.md: 32,
  PiAvatarSize.lg: 40,
  PiAvatarSize.xl: 48,
};

/// Fallback icon dimensions for each [PiAvatarSize].
const Map<PiAvatarSize, double> piAvatarIconSizes = <PiAvatarSize, double>{
  PiAvatarSize.sm: 13,
  PiAvatarSize.md: 16,
  PiAvatarSize.lg: 20,
  PiAvatarSize.xl: 24,
};

/// Regex matching ASCII control characters stripped before URL validation.
final RegExp piAvatarControlCharPattern = RegExp(r'[\u0000-\u001f\u007f]+');

/// Regex allowing raster base64 data URIs while blocking SVG script payloads.
final RegExp piAvatarSafeDataImagePattern = RegExp(
  r'^data:image/(png|jpeg|jpg|gif|webp|avif);base64,[a-z0-9+/=]+$',
  caseSensitive: false,
);

/// Regex detecting URI schemes.
final RegExp piAvatarSchemePattern = RegExp(r'^[a-z][a-z0-9+.-]*:', caseSensitive: false);

/// Regex matching whitespace runs for splitting display names into initials.
final RegExp piAvatarWhitespacePattern = RegExp(r'\s+');

/// Allowed URI schemes for remote avatar images.
const Set<String> piAvatarAllowedSchemes = <String>{'https', 'http'};
