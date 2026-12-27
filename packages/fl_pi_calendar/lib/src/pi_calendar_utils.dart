import 'pi_calendar_constants.dart';

/// Normalizes a [DateTime] to local midnight (`00:00:00`).
DateTime piStartOfDay(DateTime date) =>
    DateTime(date.year, date.month, date.day);

/// Returns true when [a] and [b] fall on the same calendar day.
bool piIsSameDay(DateTime? a, DateTime? b) {
  if (a == null || b == null) {
    return false;
  }
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

/// Returns the number of days in the given [year] and 1-based [month].
int piDaysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// Clamps [day] into the valid range for `[year, month]`.
DateTime piClampDateInMonth(int year, int month, int day) {
  final int maxDay = piDaysInMonth(year, month);
  return DateTime(year, month, day.clamp(1, maxDay));
}

/// Builds a 42-cell (6×7) month grid starting on [firstDayOfWeek]
/// (`DateTime.monday` = 1, `DateTime.sunday` = 7).
List<DateTime> piBuildMonthGrid(
  int year,
  int month, {
  int firstDayOfWeek = DateTime.monday,
}) {
  final DateTime firstOfMonth = DateTime(year, month, 1);
  final int leading = (firstOfMonth.weekday - firstDayOfWeek + 7) % 7;
  final DateTime startDate = firstOfMonth.subtract(Duration(days: leading));
  return List<DateTime>.generate(
    PiCalendarConstants.totalGridCells,
    (int i) => DateTime(startDate.year, startDate.month, startDate.day + i),
    growable: false,
  );
}

/// Formats a [DateTime] as `YYYY-MM-DD`.
String piFormatYmd(DateTime date) {
  final String y = date.year.toString().padLeft(4, '0');
  final String m = date.month.toString().padLeft(2, '0');
  final String d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}
