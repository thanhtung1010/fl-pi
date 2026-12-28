import 'dart:async';

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_schedule_constants.dart';
import 'pi_schedule_utils.dart';

/// Day/week event schedule grid with time axis, overlapping multi-column event
/// layout, live current-time indicator line, and event/slot tap callbacks.
class PiSchedule extends StatefulWidget {
  const PiSchedule({
    super.key,
    required this.events,
    this.initialDate,
    this.initialView = PiScheduleView.week,
    this.startHour = PiScheduleConstants.defaultStartHour,
    this.endHour = PiScheduleConstants.defaultEndHour,
    this.hourHeight = PiScheduleConstants.hourHeight,
    this.gridHeight = 440,
    this.showCurrentTime = true,
    this.onEventTap,
    this.onSlotTap,
  });

  final List<PiScheduleEvent> events;
  final DateTime? initialDate;
  final PiScheduleView initialView;
  final int startHour;
  final int endHour;
  final double hourHeight;
  final double gridHeight;
  final bool showCurrentTime;
  final ValueChanged<PiScheduleEvent>? onEventTap;
  final ValueChanged<DateTime>? onSlotTap;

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
    _anchorDate = widget.initialDate ?? DateTime.now();
    _view = widget.initialView;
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
      (int i) => start.add(Duration(days: i)),
      growable: false,
    );
  }

  void _step(int direction) {
    final int deltaDays = _view == PiScheduleView.day ? direction : direction * 7;
    setState(() {
      _anchorDate = _anchorDate.add(Duration(days: deltaDays));
    });
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final List<DateTime> days = _visibleDays;
    final int totalHours = _safeEndHour - _safeStartHour;
    final double totalHeight = totalHours * widget.hourHeight;

    final int nowMin = _now.hour * 60 + _now.minute;
    final bool showNowLine = widget.showCurrentTime &&
        nowMin >= _safeStartHour * 60 &&
        nowMin <= _safeEndHour * 60;
    final double nowTop =
        ((nowMin - _safeStartHour * 60) / 60.0) * widget.hourHeight;

    return DecoratedBox(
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                        semanticLabel: 'Previous',
                        onPressed: () => _step(-1),
                      ),
                      const SizedBox(width: 6),
                      PiButton(
                        label: 'Today',
                        size: PiButtonSize.sm,
                        variant: PiButtonVariant.outline,
                        onPressed: () =>
                            setState(() => _anchorDate = DateTime.now()),
                      ),
                      const SizedBox(width: 6),
                      PiButton(
                        size: PiButtonSize.sm,
                        variant: PiButtonVariant.outline,
                        leadingIcon: const PiIcon(PiIcons.chevronRight),
                        semanticLabel: 'Next',
                        onPressed: () => _step(1),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _view == PiScheduleView.day
                            ? '${days.first.year}-${days.first.month.toString().padLeft(2, '0')}-${days.first.day.toString().padLeft(2, '0')}'
                            : '${days.first.month}/${days.first.day} – ${days.last.month}/${days.last.day}, ${days.last.year}',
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
                      for (final PiScheduleView v in PiScheduleView.values) ...<Widget>[
                        PiButton(
                          label: v.label,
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
                              PiScheduleConstants.shortWeekdays[day.weekday - 1],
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
                            for (int h = _safeStartHour;
                                h < _safeEndHour;
                                h++)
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
      events: widget.events,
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
                          cursor: widget.onSlotTap != null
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
                            onTap: widget.onSlotTap == null
                                ? null
                                : () => widget.onSlotTap!(
                                      DateTime(
                                        day.year,
                                        day.month,
                                        day.day,
                                        _safeStartHour + i,
                                      ),
                                    ),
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
                                    color: c.border.withValues(alpha: 0.7),
                                    width: theme.borders.thin,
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
                _buildEventCard(
                  theme: theme,
                  layout: item,
                  colWidth: colWidth,
                ),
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
                        Expanded(
                          child: Container(
                            height: 2,
                            color: c.error,
                          ),
                        ),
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
    final double width = (slotWidth - 4).clamp(24.0, colWidth);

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
}
