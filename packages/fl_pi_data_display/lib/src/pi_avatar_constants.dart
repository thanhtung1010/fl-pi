/// Size presets for [PiAvatar] and [PiAvatarGroup], matching `@ng-pi`.
enum PiAvatarSize {
  /// The sm option for [PiAvatarSize].
  sm,

  /// The md option for [PiAvatarSize].
  md,

  /// The lg option for [PiAvatarSize].
  lg,

  /// The xl option for [PiAvatarSize].
  xl,
}

/// Shape presets for [PiAvatar].
enum PiAvatarShape {
  /// The circle option for [PiAvatarShape].
  circle,

  /// The square option for [PiAvatarShape].
  square,
}

/// Semantic color tones for [PiAvatar] fallback backgrounds.
enum PiAvatarTone {
  /// The standard option for [PiAvatarTone].
  standard,

  /// The primary option for [PiAvatarTone].
  primary,

  /// The success option for [PiAvatarTone].
  success,

  /// The warning option for [PiAvatarTone].
  warning,

  /// The danger option for [PiAvatarTone].
  danger,

  /// The info option for [PiAvatarTone].
  info,
}

/// Optional presence status indicator dot for [PiAvatar].
enum PiAvatarStatus {
  /// The online option for [PiAvatarStatus].
  online,

  /// The busy option for [PiAvatarStatus].
  busy,

  /// The away option for [PiAvatarStatus].
  away,

  /// The offline option for [PiAvatarStatus].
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
final RegExp piAvatarSchemePattern = RegExp(
  r'^[a-z][a-z0-9+.-]*:',
  caseSensitive: false,
);

/// Regex matching whitespace runs for splitting display names into initials.
final RegExp piAvatarWhitespacePattern = RegExp(r'\s+');

/// Allowed URI schemes for remote avatar images.
const Set<String> piAvatarAllowedSchemes = <String>{'https', 'http'};
