import 'package:flutter/widgets.dart';

/// Active calendar grid mode for [PiSchedule].
enum PiScheduleView {
  day('Day'),
  week('Week'),
  month('Month'),
  agenda('Agenda');

  const PiScheduleView(this.label);

  final String label;
}

/// Semantic accent tones for schedule events.
enum PiScheduleEventTone {
  primary,
  success,
  warning,
  danger,
  info,
}

/// Event entry rendered inside [PiSchedule].
@immutable
class PiScheduleEvent {
  const PiScheduleEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    this.description,
    this.allDay = false,
    this.category,
    this.tone = PiScheduleEventTone.primary,
  });

  final String id;
  final String title;
  final DateTime start;
  final DateTime end;
  final String? description;
  final bool allDay;
  final String? category;
  final PiScheduleEventTone tone;
}

/// Computed visual slot metrics for a laid-out timed event.
@immutable
class PiScheduleEventLayout {
  const PiScheduleEventLayout({
    required this.event,
    required this.top,
    required this.height,
    required this.column,
    required this.totalColumns,
  });

  final PiScheduleEvent event;
  final double top;
  final double height;
  final int column;
  final int totalColumns;
}

/// Geometry and default range constants for [PiSchedule], mirroring
/// `@ng-pi/schedule`.
abstract final class PiScheduleConstants {
  static const int defaultStartHour = 8;
  static const int defaultEndHour = 19;
  static const double hourHeight = 56;
  static const double gutterWidth = 58;
  static const int minEventMinutes = 15;
  static const Duration currentTimeTickInterval = Duration(seconds: 60);
  static const List<String> shortWeekdays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
}
