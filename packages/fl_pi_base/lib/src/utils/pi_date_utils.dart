import 'pi_date_constants.dart';

/// Returns the number of calendar days in [month] (`1..12`) of [year].
int piDaysInMonth(int year, int month) {
  if (month < 1 || month > 12) {
    return 0;
  }
  return DateTime(year, month + 1, 0).day;
}

/// Returns whether `[year]-[month]-[day]` is a real Gregorian calendar date.
bool piIsValidCalendarDate(int year, int month, int day) {
  if (year < 1 || month < 1 || month > 12 || day < 1) {
    return false;
  }
  return day <= piDaysInMonth(year, month);
}

/// Formats [value] as `YYYY-MM-DD`.
String formatDateOnly(DateTime value) {
  final String y = value.year.toString().padLeft(4, '0');
  final String m = value.month.toString().padLeft(2, '0');
  final String d = value.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Formats [value] as a full ISO 8601 timestamp with explicit numeric UTC
/// offset: `YYYY-MM-DDTHH:mm:ss±HH:mm`.
String formatIsoWithOffset(DateTime value) {
  final DateTime local = value.isUtc ? value.toLocal() : value;
  final String y = local.year.toString().padLeft(4, '0');
  final String m = local.month.toString().padLeft(2, '0');
  final String d = local.day.toString().padLeft(2, '0');
  final String hh = local.hour.toString().padLeft(2, '0');
  final String mm = local.minute.toString().padLeft(2, '0');
  final String ss = local.second.toString().padLeft(2, '0');

  final Duration offset = local.timeZoneOffset;
  final bool negative = offset.isNegative;
  final int totalMinutes = offset.inMinutes.abs();
  final String offH = (totalMinutes ~/ 60).toString().padLeft(2, '0');
  final String offM = (totalMinutes % 60).toString().padLeft(2, '0');
  final String sign = negative ? '-' : '+';

  return '$y-${m}-${d}T$hh:$mm:$ss$sign$offH:$offM';
}

/// Formats [value] according to [format]:
/// - [PiDateValueFormat.iso]: `YYYY-MM-DDTHH:mm:ss±HH:mm`
/// - [PiDateValueFormat.date]: `YYYY-MM-DD`
String formatDateValue(
  DateTime value, [
  PiDateValueFormat format = PiDateValueFormat.iso,
]) {
  return switch (format) {
    PiDateValueFormat.iso => formatIsoWithOffset(value),
    PiDateValueFormat.date => formatDateOnly(value),
  };
}

/// Parses a full ISO 8601 timestamp (with `Z` or `±HH:mm` / `±HHmm` offset),
/// a naive ISO 8601 date-time string, or a strict `YYYY-MM-DD` date string.
///
/// Rejects invalid calendar dates (such as `2026-02-31` or `2026-04-31`) and
/// out-of-range time components by returning `null`.
DateTime? parseIsoOrDate(String? raw) {
  if (raw == null) {
    return null;
  }
  final String trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return null;
  }

  final RegExpMatch? dateOnly = piDateOnlyPattern.firstMatch(trimmed);
  if (dateOnly != null) {
    final int year = int.parse(dateOnly.group(1)!);
    final int month = int.parse(dateOnly.group(2)!);
    final int day = int.parse(dateOnly.group(3)!);
    if (!piIsValidCalendarDate(year, month, day)) {
      return null;
    }
    return DateTime(year, month, day);
  }

  final RegExpMatch? isoMatch = piIsoDateTimePattern.firstMatch(trimmed);
  if (isoMatch == null) {
    return null;
  }

  final int year = int.parse(isoMatch.group(1)!);
  final int month = int.parse(isoMatch.group(2)!);
  final int day = int.parse(isoMatch.group(3)!);
  final int hour = int.parse(isoMatch.group(4)!);
  final int minute = int.parse(isoMatch.group(5)!);
  final int second = isoMatch.group(6) != null
      ? int.parse(isoMatch.group(6)!)
      : 0;
  final String? fracStr = isoMatch.group(7);
  final String? tz = isoMatch.group(8);

  if (!piIsValidCalendarDate(year, month, day)) {
    return null;
  }
  if (hour < 0 ||
      hour > 23 ||
      minute < 0 ||
      minute > 59 ||
      second < 0 ||
      second > 59) {
    return null;
  }

  int millisecond = 0;
  int microsecond = 0;
  if (fracStr != null && fracStr.isNotEmpty) {
    final String padded = fracStr.padRight(6, '0').substring(0, 6);
    millisecond = int.parse(padded.substring(0, 3));
    microsecond = int.parse(padded.substring(3, 6));
  }

  if (tz == null || tz.isEmpty) {
    return DateTime(
      year,
      month,
      day,
      hour,
      minute,
      second,
      millisecond,
      microsecond,
    );
  }

  if (tz == 'Z') {
    return DateTime.utc(
      year,
      month,
      day,
      hour,
      minute,
      second,
      millisecond,
      microsecond,
    ).toLocal();
  }

  final bool isNegative = tz.startsWith('-');
  final String offsetBody = tz.substring(1).replaceAll(':', '');
  if (offsetBody.length != 4) {
    return null;
  }
  final int offHours = int.parse(offsetBody.substring(0, 2));
  final int offMinutes = int.parse(offsetBody.substring(2, 4));
  if (offHours > 23 || offMinutes > 59) {
    return null;
  }

  final Duration offset = Duration(hours: offHours, minutes: offMinutes);
  final DateTime utcBase = DateTime.utc(
    year,
    month,
    day,
    hour,
    minute,
    second,
    millisecond,
    microsecond,
  );
  final DateTime utcInstant = isNegative
      ? utcBase.add(offset)
      : utcBase.subtract(offset);
  return utcInstant.toLocal();
}

/// Formats an hour/minute/second selection as readable `HH:mm` or `HH:mm:ss`.
String formatTimeDisplay(
  int hour,
  int minute, {
  int second = 0,
  bool showSeconds = false,
}) {
  final String hh = hour.clamp(0, 23).toString().padLeft(2, '0');
  final String mm = minute.clamp(0, 59).toString().padLeft(2, '0');
  if (!showSeconds) {
    return '$hh:$mm';
  }
  final String ss = second.clamp(0, 59).toString().padLeft(2, '0');
  return '$hh:$mm:$ss';
}

/// Parses either a full ISO 8601 timestamp or an `HH:mm(:ss)?` time string
/// into a local [DateTime] anchored on [referenceDate] (or today if omitted).
DateTime? parseIsoOrTime(String? raw, {DateTime? referenceDate}) {
  if (raw == null) {
    return null;
  }
  final String trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  final RegExpMatch? timeMatch = piTimeOnlyPattern.firstMatch(trimmed);
  if (timeMatch != null) {
    final int hour = int.parse(timeMatch.group(1)!);
    final int minute = int.parse(timeMatch.group(2)!);
    final int second = timeMatch.group(3) != null
        ? int.parse(timeMatch.group(3)!)
        : 0;
    if (hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59 ||
        second < 0 ||
        second > 59) {
      return null;
    }
    final DateTime base = referenceDate ?? DateTime.now();
    return DateTime(base.year, base.month, base.day, hour, minute, second);
  }
  return parseIsoOrDate(trimmed);
}
