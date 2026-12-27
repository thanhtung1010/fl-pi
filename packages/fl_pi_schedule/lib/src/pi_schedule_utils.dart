import 'dart:math' as math;

import 'pi_schedule_constants.dart';

/// Returns the Monday of the week containing [date] at `00:00`.
DateTime piScheduleStartOfWeek(DateTime date) {
  final DateTime midnight = DateTime(date.year, date.month, date.day);
  return midnight.subtract(Duration(days: midnight.weekday - DateTime.monday));
}

/// Returns true if [a] and [b] fall on the same calendar day.
bool piScheduleSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Formats an hour integer (`0..24`) as `08:00`.
String piFormatScheduleHour(int hour) =>
    '${hour.toString().padLeft(2, '0')}:00';

/// Formats a start–end time span as `09:00 – 10:30`.
String piFormatScheduleRange(DateTime start, DateTime end) {
  String fmt(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  return '${fmt(start)} – ${fmt(end)}';
}

/// Packs overlapping timed events for a single [day] into greedy side-by-side
/// columns, mirroring `@ng-pi/schedule` `layoutTimedEventsForDay`.
List<PiScheduleEventLayout> piLayoutDayEvents({
  required DateTime day,
  required List<PiScheduleEvent> events,
  required int startHour,
  required int endHour,
  double hourHeight = PiScheduleConstants.hourHeight,
}) {
  final DateTime dayStart = DateTime(day.year, day.month, day.day);
  final DateTime dayEnd = dayStart.add(const Duration(days: 1));
  final int minWindow = startHour * 60;
  final int maxWindow = endHour * 60;

  final List<({PiScheduleEvent event, int startMin, int endMin})> entries =
      <({PiScheduleEvent event, int startMin, int endMin})>[];

  for (final PiScheduleEvent ev in events) {
    final bool overlaps = ev.end.isAfter(ev.start)
        ? ev.start.isBefore(dayEnd) && ev.end.isAfter(dayStart)
        : !ev.start.isBefore(dayStart) && ev.start.isBefore(dayEnd);
    if (!overlaps) {
      continue;
    }

    final int rawStart = ev.start.isBefore(dayStart)
        ? 0
        : ev.start.hour * 60 + ev.start.minute;
    final int rawEnd = !ev.end.isBefore(dayEnd)
        ? 24 * 60
        : ev.end.hour * 60 + ev.end.minute;

    if (rawEnd <= minWindow || rawStart >= maxWindow) {
      continue;
    }

    final int clampedStart = rawStart.clamp(minWindow, maxWindow);
    final int clampedEnd = math.max(
      clampedStart + PiScheduleConstants.minEventMinutes,
      rawEnd.clamp(minWindow, maxWindow),
    );
    entries.add((event: ev, startMin: clampedStart, endMin: clampedEnd));
  }

  entries.sort((a, b) {
    final int cmp = a.startMin.compareTo(b.startMin);
    return cmp != 0 ? cmp : b.endMin.compareTo(a.endMin);
  });

  // Partition into connected overlapping clusters and greedily pack columns.
  final List<PiScheduleEventLayout> result = <PiScheduleEventLayout>[];
  int i = 0;
  while (i < entries.length) {
    int clusterEnd = entries[i].endMin;
    int j = i + 1;
    while (j < entries.length && entries[j].startMin < clusterEnd) {
      clusterEnd = math.max(clusterEnd, entries[j].endMin);
      j++;
    }

    final List<({PiScheduleEvent event, int startMin, int endMin})> cluster =
        entries.sublist(i, j);
    final List<int> colEnds = <int>[];
    final List<({PiScheduleEvent event, int startMin, int endMin, int col})>
        placed =
        <({PiScheduleEvent event, int startMin, int endMin, int col})>[];

    for (final ({PiScheduleEvent event, int startMin, int endMin}) item
        in cluster) {
      int assigned = -1;
      for (int c = 0; c < colEnds.length; c++) {
        if (colEnds[c] <= item.startMin) {
          assigned = c;
          colEnds[c] = item.endMin;
          break;
        }
      }
      if (assigned == -1) {
        assigned = colEnds.length;
        colEnds.add(item.endMin);
      }
      placed.add((
        event: item.event,
        startMin: item.startMin,
        endMin: item.endMin,
        col: assigned,
      ));
    }

    final int totalCols = colEnds.length;
    for (final ({PiScheduleEvent event, int startMin, int endMin, int col}) p
        in placed) {
      final double top = ((p.startMin - minWindow) / 60.0) * hourHeight;
      final double height =
          math.max(22.0, ((p.endMin - p.startMin) / 60.0) * hourHeight);
      result.add(
        PiScheduleEventLayout(
          event: p.event,
          top: top,
          height: height,
          column: p.col,
          totalColumns: totalCols,
        ),
      );
    }

    i = j;
  }

  return result;
}
