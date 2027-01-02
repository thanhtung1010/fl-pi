/// Output string format for date and time picker controls.
enum PiDateValueFormat {
  /// Full ISO 8601 timestamp with local UTC offset (`YYYY-MM-DDTHH:mm:ss±HH:mm`).
  iso,

  /// Date-only ISO string (`YYYY-MM-DD`).
  date,
}

/// Regex matching strict `YYYY-MM-DD` strings.
final RegExp piDateOnlyPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// Regex matching strict ISO 8601 date-time strings with optional seconds,
/// fractional seconds, and `Z` or `±HH:mm` / `±HHmm` timezone offset.
final RegExp piIsoDateTimePattern = RegExp(
  r'^(\d{4})-(\d{2})-(\d{2})[T ](\d{2}):(\d{2})(?::(\d{2})(?:\.(\d{1,6}))?)?(Z|[+-]\d{2}:?\d{2})?$',
);

/// Regex matching `HH:mm` or `HH:mm:ss` time-only strings.
final RegExp piTimeOnlyPattern = RegExp(r'^(\d{2}):(\d{2})(?::(\d{2}))?$');
