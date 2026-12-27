import 'package:flutter/widgets.dart';

/// Selection mode for [PiCalendar].
enum PiCalendarSelectionMode {
  single,
  range,
}

/// Active view panel inside [PiCalendar].
enum PiCalendarViewMode {
  month,
  year,
}

/// Selected date range value (`start` <= `end` when both are non-null).
@immutable
class PiDateRange {
  const PiDateRange({
    this.start,
    this.end,
  });

  final DateTime? start;
  final DateTime? end;
}

/// Monday-first short weekday labels.
const List<String> piCalendarWeekdaysMon = <String>[
  'Mo',
  'Tu',
  'We',
  'Th',
  'Fr',
  'Sa',
  'Su',
];

/// Sunday-first short weekday labels.
const List<String> piCalendarWeekdaysSun = <String>[
  'Su',
  'Mo',
  'Tu',
  'We',
  'Th',
  'Fr',
  'Sa',
];

/// Short month labels for the year-view 3x4 grid.
const List<String> piCalendarMonthShortNames = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Full month names for the calendar header.
const List<String> piCalendarMonthFullNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Grid dimensions matching `@ng-pi/calendar`.
abstract final class PiCalendarConstants {
  static const int totalGridCells = 42;
  static const int daysPerWeek = 7;
}
