import 'dart:async';
import 'dart:math' as math;

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_schedule_constants.dart';
import 'pi_schedule_utils.dart';

/// Day/week event schedule grid with time axis, overlapping multi-column event
/// layout, live current-time indicator line, and event/slot tap callbacks.
class PiSchedule extends StatefulWidget {
  /// Creates a [PiSchedule].
  const PiSchedule({
    super.key,
    required this.events,
    this.initialDate,
    this.initialDateString,
    this.initialView = PiScheduleView.week,
    this.valueFormat = PiDateValueFormat.iso,
    this.startHour = PiScheduleConstants.defaultStartHour,
    this.endHour = PiScheduleConstants.defaultEndHour,
    this.hourHeight = PiScheduleConstants.hourHeight,
    this.gridHeight = 440,
    this.showCurrentTime = true,
    this.onEventTap,
    this.onSlotTap,
    this.onSlotTapFormatted,
    this.onDateChanged,
  });

  /// The events configuration value.
  final List<PiScheduleEvent> events;

  /// The initial date configuration value.
  final DateTime? initialDate;

  /// Optional initial date as an ISO 8601 (`YYYY-MM-DDTHH:mm:ss±HH:mm`) or
  /// `YYYY-MM-DD` string. Takes precedence over [initialDate] when valid.
  final String? initialDateString;

  /// The initial view configuration value.
  final PiScheduleView initialView;

  /// Output string format for [onDateChanged] and [onSlotTapFormatted]
  /// (defaults to [PiDateValueFormat.iso]).
  final PiDateValueFormat valueFormat;

  /// The start hour configuration value.
  final int startHour;

  /// The end hour configuration value.
  final int endHour;

  /// The hour height configuration value.
  final double hourHeight;

  /// The grid height configuration value.
  final double gridHeight;

  /// Whether to show current time.
  final bool showCurrentTime;

  /// Callback invoked when event tap occurs.
  final ValueChanged<PiScheduleEvent>? onEventTap;

  /// Callback invoked when slot tap occurs.
  final ValueChanged<DateTime>? onSlotTap;

  /// Callback invoked when a slot is tapped, emitting a formatted ISO 8601 or
  /// `YYYY-MM-DD` string according to [valueFormat].
  final ValueChanged<String>? onSlotTapFormatted;

  /// Callback invoked when navigating dates (`Today` / `Previous` / `Next`),
  /// emitting a formatted ISO 8601 or `YYYY-MM-DD` string according to
  /// [valueFormat].
  final ValueChanged<String>? onDateChanged;

  @override
  State<PiSchedule> createState() => _PiScheduleState();
}

class _PiScheduleState extends State<PiSchedule> {
  final ScrollController _scrollController = ScrollController();
  Timer? _clockTimer;
  late DateTime _anchorDate;
  late PiScheduleView _view;
  DateTime _now = DateTime.now();
  String? _hoveredEventId;
  String? _hoveredSlotKey;

  int get _safeStartHour => widget.startHour.clamp(0, 22);
  int get _safeEndHour => widget.endHour.clamp(_safeStartHour + 1, 24);

  @override
  void initState() {
    super.initState();
    _anchorDate =
        parseIsoOrDate(widget.initialDateString) ??
        widget.initialDate ??
        DateTime.now();
    _view = widget.initialView;
    _syncClockTimer();
  }

  @override
  void didUpdateWidget(PiSchedule oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showCurrentTime != widget.showCurrentTime) {
      _syncClockTimer();
    }
  }

  void _syncClockTimer() {
    _clockTimer?.cancel();
    _clockTimer = null;
    if (widget.showCurrentTime) {
      _clockTimer = Timer.periodic(
        PiScheduleConstants.currentTimeTickInterval,
        (_) {
          if (mounted) {
            setState(() => _now = DateTime.now());
          }
        },
      );
    }
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  List<DateTime> get _visibleDays {
    if (_view == PiScheduleView.day) {
      return <DateTime>[
        DateTime(_anchorDate.year, _anchorDate.month, _anchorDate.day),
      ];
    }
    final DateTime start = piScheduleStartOfWeek(_anchorDate);
    return List<DateTime>.generate(
      7,
      (int i) => DateTime(start.year, start.month, start.day + i),
      growable: false,
    );
  }

  void _step(int direction) {
    setState(() {
      if (_view == PiScheduleView.month) {
        _anchorDate = DateTime(
          _anchorDate.year,
          _anchorDate.month + direction,
          1,
        );
      } else if (_view == PiScheduleView.agenda) {
        _anchorDate = DateTime(
          _anchorDate.year,
          _anchorDate.month,
          _anchorDate.day + direction * 14,
        );
      } else {
        final int deltaDays = _view == PiScheduleView.day
            ? direction
            : direction * 7;
        _anchorDate = DateTime(
          _anchorDate.year,
          _anchorDate.month,
          _anchorDate.day + deltaDays,
        );
      }
    });
    widget.onDateChanged?.call(
      formatDateValue(_anchorDate, widget.valueFormat),
    );
  }

  Color _toneColor(PiColorPalette c, PiScheduleEventTone tone) {
    return switch (tone) {
      PiScheduleEventTone.primary => c.primary,
      PiScheduleEventTone.success => c.success,
      PiScheduleEventTone.warning => c.warning,
      PiScheduleEventTone.danger => c.error,
      PiScheduleEventTone.info => c.info,
    };
  }

  String _headerRangeLabel(List<DateTime> days) {
    if (_view == PiScheduleView.month) {
      return '${_anchorDate.year}-${_anchorDate.month.toString().padLeft(2, '0')}';
    }
    if (_view == PiScheduleView.agenda) {
      final DateTime end = DateTime(
        _anchorDate.year,
        _anchorDate.month,
        _anchorDate.day + 29,
      );
      return '${_anchorDate.month}/${_anchorDate.day} – ${end.month}/${end.day}, ${end.year}';
    }
    if (_view == PiScheduleView.day) {
      return '${days.first.year}-${days.first.month.toString().padLeft(2, '0')}-${days.first.day.toString().padLeft(2, '0')}';
    }
    return '${days.first.month}/${days.first.day} – ${days.last.month}/${days.last.day}, ${days.last.year}';
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiLocalizations l10n = PiLocalizations.of(context);
    final List<DateTime> days = _visibleDays;
    final int totalHours = _safeEndHour - _safeStartHour;
    final double totalHeight = totalHours * widget.hourHeight;

    final int nowMin = _now.hour * 60 + _now.minute;
    final bool showNowLine =
        widget.showCurrentTime &&
        nowMin >= _safeStartHour * 60 &&
        nowMin <= _safeEndHour * 60;
    final double nowTop =
        ((nowMin - _safeStartHour * 60) / 60.0) * widget.hourHeight;

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(theme.radii.xl),
          border: Border.all(
            color: theme.isPixel ? c.borderStrong : c.border,
            width: theme.borders.thin,
          ),
          boxShadow: theme.isPixel ? theme.shadows.sm : const <BoxShadow>[],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(theme.radii.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Toolbar
              Container(
                color: c.bgSubtle,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        PiButton(
                          size: PiButtonSize.sm,
                          variant: PiButtonVariant.outline,
                          leadingIcon: const PiIcon(PiIcons.chevronLeft),
                          semanticLabel: l10n.schedulePrevious,
                          onPressed: () => _step(-1),
                        ),
                        const SizedBox(width: 6),
                        PiButton(
                          label: l10n.scheduleToday,
                          size: PiButtonSize.sm,
                          variant: PiButtonVariant.outline,
                          onPressed: () {
                            final DateTime now = DateTime.now();
                            setState(() => _anchorDate = now);
                            widget.onDateChanged?.call(
                              formatDateValue(now, widget.valueFormat),
                            );
                          },
                        ),
                        const SizedBox(width: 6),
                        PiButton(
                          size: PiButtonSize.sm,
                          variant: PiButtonVariant.outline,
                          leadingIcon: const PiIcon(PiIcons.chevronRight),
                          semanticLabel: l10n.scheduleNext,
                          onPressed: () => _step(1),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _headerRangeLabel(days),
                          style: theme.typography.body.copyWith(
                            fontWeight: FontWeight.w600,
                            color: c.text,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        for (final PiScheduleView v
                            in PiScheduleView.values) ...<Widget>[
                          PiButton(
                            label: switch (v) {
                              PiScheduleView.day => l10n.scheduleDay,
                              PiScheduleView.week => l10n.scheduleWeek,
                              PiScheduleView.month => l10n.scheduleMonth,
                              PiScheduleView.agenda => l10n.scheduleAgenda,
                            },
                            size: PiButtonSize.sm,
                            variant: _view == v
                                ? PiButtonVariant.primary
                                : PiButtonVariant.ghost,
                            onPressed: () => setState(() => _view = v),
                          ),
                          const SizedBox(width: 4),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const PiDivider(),
              if (_view == PiScheduleView.month)
                _buildMonthView(theme, l10n)
              else if (_view == PiScheduleView.agenda)
                _buildAgendaView(theme, l10n)
              else ...<Widget>[
                // Day column headers
                Container(
                  color: c.bgSubtle.withValues(alpha: 0.55),
                  child: Row(
                    children: <Widget>[
                      const SizedBox(width: PiScheduleConstants.gutterWidth),
                      for (final DateTime day in days)
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              border: Border(
                                left: BorderSide(
                                  color: c.border,
                                  width: theme.borders.thin,
                                ),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  l10n.shortWeekdays[day.weekday - 1],
                                  style: theme.typography.caption.copyWith(
                                    color: c.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  width: 26,
                                  height: 26,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: piScheduleSameDay(day, _now)
                                        ? c.primary
                                        : c.surface.withValues(alpha: 0),
                                    borderRadius: BorderRadius.circular(
                                      theme.isPixel ? 0 : theme.radii.full,
                                    ),
                                  ),
                                  child: Text(
                                    '${day.day}',
                                    style: theme.typography.caption.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: piScheduleSameDay(day, _now)
                                          ? c.primaryFg
                                          : c.text,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (widget.events.any(
                  (PiScheduleEvent e) => e.allDay,
                )) ...<Widget>[
                  const PiDivider(),
                  _buildAllDayRow(theme, l10n, days),
                ],
                const PiDivider(),
                // Scrollable time grid
                SizedBox(
                  height: widget.gridHeight,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    child: SizedBox(
                      height: totalHeight,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          // Time gutter
                          SizedBox(
                            width: PiScheduleConstants.gutterWidth,
                            child: Column(
                              children: <Widget>[
                                for (
                                  int h = _safeStartHour;
                                  h < _safeEndHour;
                                  h++
                                )
                                  SizedBox(
                                    height: widget.hourHeight,
                                    child: Align(
                                      alignment: Alignment.topRight,
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                          right: 8,
                                          top: 2,
                                        ),
                                        child: Text(
                                          piFormatScheduleHour(h),
                                          style: theme.typography.code.copyWith(
                                            fontSize: 11,
                                            color: c.textMuted,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          // Day columns
                          for (final DateTime day in days)
                            Expanded(
                              child: _buildDayColumn(
                                theme: theme,
                                day: day,
                                totalHours: totalHours,
                                showNowLine:
                                    showNowLine && piScheduleSameDay(day, _now),
                                nowTop: nowTop,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDayColumn({
    required PiTheme theme,
    required DateTime day,
    required int totalHours,
    required bool showNowLine,
    required double nowTop,
  }) {
    final PiColorPalette c = theme.colors;
    final bool isToday = piScheduleSameDay(day, _now);
    final List<PiScheduleEventLayout> layouts = piLayoutDayEvents(
      day: day,
      events: widget.events
          .where((PiScheduleEvent e) => !e.allDay)
          .toList(growable: false),
      startHour: _safeStartHour,
      endHour: _safeEndHour,
      hourHeight: widget.hourHeight,
    );

    return Container(
      decoration: BoxDecoration(
        color: isToday ? c.primary.withValues(alpha: 0.03) : null,
        border: Border(
          left: BorderSide(color: c.border, width: theme.borders.thin),
        ),
      ),
      child: LayoutBuilder(
        builder: (BuildContext ctx, BoxConstraints constraints) {
          final double colWidth = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : 120;

          return Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              // Tappable hourly background slots
              Column(
                children: <Widget>[
                  for (int i = 0; i < totalHours; i++)
                    Builder(
                      builder: (BuildContext slotCtx) {
                        final String slotKey =
                            '${day.year}-${day.month}-${day.day}-${_safeStartHour + i}';
                        final bool isHovered = _hoveredSlotKey == slotKey;
                        return MouseRegion(
                          cursor:
                              (widget.onSlotTap != null ||
                                  widget.onSlotTapFormatted != null)
                              ? SystemMouseCursors.click
                              : SystemMouseCursors.basic,
                          onEnter: (_) =>
                              setState(() => _hoveredSlotKey = slotKey),
                          onExit: (_) => setState(() {
                            if (_hoveredSlotKey == slotKey) {
                              _hoveredSlotKey = null;
                            }
                          }),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap:
                                (widget.onSlotTap == null &&
                                    widget.onSlotTapFormatted == null)
                                ? null
                                : () {
                                    final DateTime slot = DateTime(
                                      day.year,
                                      day.month,
                                      day.day,
                                      _safeStartHour + i,
                                    );
                                    widget.onSlotTap?.call(slot);
                                    widget.onSlotTapFormatted?.call(
                                      formatDateValue(slot, widget.valueFormat),
                                    );
                                  },
                            child: AnimatedContainer(
                              duration: theme.motion.fast,
                              curve: theme.motion.easeOut,
                              height: widget.hourHeight,
                              decoration: BoxDecoration(
                                color: isHovered
                                    ? c.surfaceHover.withValues(alpha: 0.45)
                                    : c.surface.withValues(alpha: 0),
                                border: Border(
                                  bottom: BorderSide(
                                    color: c.border.withValues(
                                      alpha: theme.isPixel ? 0.35 : 0.7,
                                    ),
                                    width: theme.isPixel
                                        ? 1
                                        : theme.borders.thin,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
              // Overlapping laid-out events
              for (final PiScheduleEventLayout item in layouts)
                _buildEventCard(theme: theme, layout: item, colWidth: colWidth),
              // Current-time indicator line
              if (showNowLine)
                Positioned(
                  left: 0,
                  right: 0,
                  top: nowTop - 4,
                  child: IgnorePointer(
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: c.error,
                            borderRadius: BorderRadius.circular(
                              theme.isPixel ? 0 : theme.radii.full,
                            ),
                          ),
                        ),
                        Expanded(child: Container(height: 2, color: c.error)),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEventCard({
    required PiTheme theme,
    required PiScheduleEventLayout layout,
    required double colWidth,
  }) {
    final PiColorPalette c = theme.colors;
    final Color accent = switch (layout.event.tone) {
      PiScheduleEventTone.primary => c.primary,
      PiScheduleEventTone.success => c.success,
      PiScheduleEventTone.warning => c.warning,
      PiScheduleEventTone.danger => c.error,
      PiScheduleEventTone.info => c.info,
    };

    final double slotWidth = colWidth / layout.totalColumns;
    final double left = layout.column * slotWidth + 2;
    final double maxAvail = math.max(0.0, colWidth - 4);
    final double width = math.min(maxAvail, math.max(0.0, slotWidth - 4));

    final bool isHovered = _hoveredEventId == layout.event.id;

    return Positioned(
      left: left,
      top: layout.top + 1,
      width: width,
      height: (layout.height - 2).clamp(20.0, double.infinity),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hoveredEventId = layout.event.id),
        onExit: (_) => setState(() {
          if (_hoveredEventId == layout.event.id) {
            _hoveredEventId = null;
          }
        }),
        child: GestureDetector(
          onTap: () => widget.onEventTap?.call(layout.event),
          child: AnimatedContainer(
            duration: theme.motion.fast,
            curve: theme.motion.easeOut,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isHovered ? 0.24 : 0.14),
              borderRadius: BorderRadius.circular(theme.radii.sm),
              border: Border.all(
                color: accent.withValues(alpha: isHovered ? 0.7 : 0.35),
                width: theme.borders.thin,
              ),
              boxShadow: isHovered ? theme.shadows.sm : const <BoxShadow>[],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(theme.radii.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(width: 3, color: accent),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            layout.event.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textHeightBehavior: piNormalizedTextHeightBehavior,
                            style: theme.typography.caption.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: c.text,
                            ),
                          ),
                          if (layout.height >= 38)
                            Text(
                              piFormatScheduleRange(
                                layout.event.start,
                                layout.event.end,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textHeightBehavior:
                                  piNormalizedTextHeightBehavior,
                              style: theme.typography.code.copyWith(
                                fontSize: 10,
                                color: c.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAllDayRow(
    PiTheme theme,
    PiLocalizations l10n,
    List<DateTime> days,
  ) {
    final PiColorPalette c = theme.colors;
    return Container(
      color: c.bgSubtle.withValues(alpha: 0.35),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: PiScheduleConstants.gutterWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Text(
                l10n.scheduleAllDay,
                textAlign: TextAlign.right,
                style: theme.typography.caption.copyWith(
                  fontSize: 10.5,
                  color: c.textMuted,
                ),
              ),
            ),
          ),
          for (final DateTime day in days)
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: c.border,
                      width: theme.borders.thin,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (final PiScheduleEvent ev in widget.events.where(
                      (PiScheduleEvent e) =>
                          e.allDay && piScheduleSameDay(e.start, day),
                    ))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: GestureDetector(
                          onTap: () => widget.onEventTap?.call(ev),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: _toneColor(
                                c,
                                ev.tone,
                              ).withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(
                                theme.radii.xs,
                              ),
                              border: Border.all(
                                color: _toneColor(
                                  c,
                                  ev.tone,
                                ).withValues(alpha: 0.45),
                                width: 1,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              child: Text(
                                ev.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.typography.caption.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: c.text,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMonthView(PiTheme theme, PiLocalizations l10n) {
    final PiColorPalette c = theme.colors;
    final DateTime firstOfMonth = DateTime(
      _anchorDate.year,
      _anchorDate.month,
      1,
    );
    final int leading = (firstOfMonth.weekday - DateTime.monday + 7) % 7;
    final List<DateTime> cells = List<DateTime>.generate(
      42,
      (int i) =>
          DateTime(firstOfMonth.year, firstOfMonth.month, 1 - leading + i),
      growable: false,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          color: c.bgSubtle.withValues(alpha: 0.55),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: <Widget>[
              for (final String wd in l10n.shortWeekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      wd,
                      style: theme.typography.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: c.textMuted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const PiDivider(),
        for (int week = 0; week < 6; week++) ...<Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int d = 0; d < 7; d++)
                Expanded(
                  child: Builder(
                    builder: (BuildContext ctx) {
                      final DateTime day = cells[week * 7 + d];
                      final bool inMonth = day.month == _anchorDate.month;
                      final bool isToday = piScheduleSameDay(day, _now);
                      final List<PiScheduleEvent> dayEvents = widget.events
                          .where(
                            (PiScheduleEvent e) =>
                                piScheduleSameDay(e.start, day),
                          )
                          .toList(growable: false);
                      final List<PiScheduleEvent> shown = dayEvents
                          .take(3)
                          .toList(growable: false);
                      final int overflow = dayEvents.length - shown.length;

                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => widget.onSlotTap?.call(day),
                        child: Container(
                          height: 84,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: isToday
                                ? c.primary.withValues(alpha: 0.05)
                                : (inMonth
                                      ? c.surface
                                      : c.bgSubtle.withValues(alpha: 0.4)),
                            border: Border(
                              left: d > 0
                                  ? BorderSide(color: c.border, width: 1)
                                  : BorderSide.none,
                              bottom: week < 5
                                  ? BorderSide(color: c.border, width: 1)
                                  : BorderSide.none,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  '${day.day}',
                                  style: theme.typography.caption.copyWith(
                                    fontSize: 11,
                                    fontWeight: isToday
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isToday
                                        ? c.primary
                                        : (inMonth ? c.text : c.textMuted),
                                  ),
                                ),
                              ),
                              for (final PiScheduleEvent ev in shown)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: GestureDetector(
                                    onTap: () => widget.onEventTap?.call(ev),
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: _toneColor(
                                          c,
                                          ev.tone,
                                        ).withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(
                                          theme.radii.xs,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 1,
                                        ),
                                        child: Text(
                                          ev.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.typography.caption
                                              .copyWith(
                                                fontSize: 10,
                                                color: c.text,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              if (overflow > 0)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    l10n.scheduleMoreEvents(overflow),
                                    style: theme.typography.caption.copyWith(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: c.primary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildAgendaView(PiTheme theme, PiLocalizations l10n) {
    final PiColorPalette c = theme.colors;
    final DateTime start = DateTime(
      _anchorDate.year,
      _anchorDate.month,
      _anchorDate.day,
    );
    final DateTime end = DateTime(start.year, start.month, start.day + 30);
    final List<PiScheduleEvent> upcoming =
        widget.events
            .where(
              (PiScheduleEvent e) =>
                  !e.start.isBefore(start) && e.start.isBefore(end),
            )
            .toList()
          ..sort(
            (PiScheduleEvent a, PiScheduleEvent b) =>
                a.start.compareTo(b.start),
          );

    if (upcoming.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            l10n.scheduleNoUpcomingEvents,
            style: theme.typography.body.copyWith(color: c.textMuted),
          ),
        ),
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: widget.gridHeight),
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.all(12),
        itemCount: upcoming.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (BuildContext ctx, int idx) {
          final PiScheduleEvent ev = upcoming[idx];
          final Color accent = _toneColor(c, ev.tone);
          return MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => widget.onEventTap?.call(ev),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.bgSubtle,
                  borderRadius: BorderRadius.circular(theme.radii.md),
                  border: Border.all(
                    color: c.border,
                    width: theme.borders.thin,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Container(
                        width: 4,
                        height: 34,
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(theme.radii.xs),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 96,
                        child: Text(
                          '${ev.start.month}/${ev.start.day} ${ev.allDay ? l10n.scheduleAllDay : piFormatScheduleRange(ev.start, ev.end)}',
                          style: theme.typography.code.copyWith(
                            fontSize: 11,
                            color: c.textMuted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              ev.title,
                              style: theme.typography.body.copyWith(
                                fontWeight: FontWeight.w600,
                                color: c.text,
                              ),
                            ),
                            if (ev.description != null &&
                                ev.description!.isNotEmpty)
                              Text(
                                ev.description!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.typography.caption.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (ev.category != null && ev.category!.isNotEmpty)
                        PiBadge(
                          label: ev.category!,
                          variant: PiBadgeVariant.outline,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
