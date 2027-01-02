import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Active calendar grid mode for [PiSchedule].
enum PiScheduleView {
  /// The day option for [PiScheduleView].
  day('Day'),

  /// The week option for [PiScheduleView].
  week('Week'),

  /// The month option for [PiScheduleView].
  month('Month'),

  /// The agenda option for [PiScheduleView].
  agenda('Agenda');

  /// Creates a [PiScheduleView].
  const PiScheduleView(this.label);

  /// Display text label.
  final String label;
}

/// Semantic accent tones for schedule events.
enum PiScheduleEventTone {
  /// The primary option for [PiScheduleEventTone].
  primary,

  /// The success option for [PiScheduleEventTone].
  success,

  /// The warning option for [PiScheduleEventTone].
  warning,

  /// The danger option for [PiScheduleEventTone].
  danger,

  /// The info option for [PiScheduleEventTone].
  info,
}

/// Event entry rendered inside [PiSchedule].
@immutable
class PiScheduleEvent {
  /// Creates a [PiScheduleEvent].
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

  /// Creates a [PiScheduleEvent] from ISO 8601 (`YYYY-MM-DDTHH:mm:ss±HH:mm`)
  /// or `YYYY-MM-DD` start/end strings.
  factory PiScheduleEvent.fromIso({
    required String id,
    required String title,
    required String start,
    required String end,
    String? description,
    bool allDay = false,
    String? category,
    PiScheduleEventTone tone = PiScheduleEventTone.primary,
  }) {
    final DateTime parsedStart = parseIsoOrDate(start) ?? DateTime.now();
    final DateTime parsedEnd =
        parseIsoOrDate(end) ?? parsedStart.add(const Duration(hours: 1));
    return PiScheduleEvent(
      id: id,
      title: title,
      start: parsedStart,
      end: parsedEnd,
      description: description,
      allDay: allDay,
      category: category,
      tone: tone,
    );
  }

  /// Unique identifier for this item.
  final String id;

  /// Primary heading text.
  final String title;

  /// Inclusive start timestamp.
  final DateTime start;

  /// Exclusive end timestamp.
  final DateTime end;

  /// Supporting descriptive copy.
  final String? description;

  /// Whether all day is enabled.
  final bool allDay;

  /// Optional category tag.
  final String? category;

  /// Semantic color tone.
  final PiScheduleEventTone tone;
}

/// Computed visual slot metrics for a laid-out timed event.
@immutable
class PiScheduleEventLayout {
  /// Creates a [PiScheduleEventLayout].
  const PiScheduleEventLayout({
    required this.event,
    required this.top,
    required this.height,
    required this.column,
    required this.totalColumns,
  });

  /// The event configuration value.
  final PiScheduleEvent event;

  /// The top configuration value.
  final double top;

  /// Explicit height in logical pixels.
  final double height;

  /// The column configuration value.
  final int column;

  /// The total columns configuration value.
  final int totalColumns;
}

/// Geometry and default range constants for [PiSchedule], mirroring
/// `@ng-pi/schedule`.
abstract final class PiScheduleConstants {
  /// Default constant for default start hour.
  static const int defaultStartHour = 8;

  /// Default constant for default end hour.
  static const int defaultEndHour = 19;

  /// Default constant for hour height.
  static const double hourHeight = 56;

  /// Default constant for gutter width.
  static const double gutterWidth = 58;

  /// Default constant for min event minutes.
  static const int minEventMinutes = 15;

  /// Default constant for current time tick interval.
  static const Duration currentTimeTickInterval = Duration(seconds: 60);

  /// Default constant for short weekdays.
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
