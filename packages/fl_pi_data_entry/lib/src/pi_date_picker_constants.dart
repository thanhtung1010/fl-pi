import 'package:flutter/widgets.dart';

/// Immutable start/end range value emitted by `PiDateRangePicker`.
@immutable
class PiDateRangeValue {
  /// Creates a [PiDateRangeValue].
  const PiDateRangeValue({this.start, this.end});

  /// Inclusive start date/timestamp string (ISO 8601 or `YYYY-MM-DD`).
  final String? start;

  /// Inclusive end date/timestamp string (ISO 8601 or `YYYY-MM-DD`).
  final String? end;

  /// Whether neither [start] nor [end] is populated.
  bool get isEmpty =>
      (start == null || start!.isEmpty) && (end == null || end!.isEmpty);

  /// Whether both [start] and [end] are populated.
  bool get isComplete =>
      start != null && start!.isNotEmpty && end != null && end!.isNotEmpty;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PiDateRangeValue &&
            other.start == start &&
            other.end == end);
  }

  @override
  int get hashCode => Object.hash(start, end);
}

/// Quick-select preset entry for `PiDatePicker`.
@immutable
class PiDatePreset {
  /// Creates a [PiDatePreset].
  const PiDatePreset({required this.label, required this.value});

  /// Human-readable preset label (e.g., `Today`, `Next Week`).
  final String label;

  /// Target date value.
  final DateTime value;
}

/// Quick-select preset entry for `PiDateRangePicker`.
@immutable
class PiDateRangePreset {
  /// Creates a [PiDateRangePreset].
  const PiDateRangePreset({
    required this.label,
    required this.start,
    required this.end,
  });

  /// Human-readable preset label (e.g., `Last 7 Days`).
  final String label;

  /// Inclusive start date.
  final DateTime start;

  /// Inclusive end date.
  final DateTime end;
}

/// Shared constants for `PiDatePicker`, `PiDateRangePicker`, and `PiTimePicker`.
abstract final class PiDatePickerConstants {
  /// Responsive breakpoint (`md`) below which `PiDateRangePicker` hides the
  /// trailing calendar icon and stacks the dual calendar popup vertically.
  static const double mdBreakpoint = 768.0;

  /// Short English month names (`1..12`).
  static const List<String> monthNames = <String>[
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

  /// Short Monday-first weekday labels.
  static const List<String> weekdayLabels = <String>[
    'Mo',
    'Tu',
    'We',
    'Th',
    'Fr',
    'Sa',
    'Su',
  ];

  /// Default single-calendar popup width.
  static const double calendarWidth = 280.0;

  /// Day cell dimension in logical pixels.
  static const double dayCellSize = 34.0;
}
