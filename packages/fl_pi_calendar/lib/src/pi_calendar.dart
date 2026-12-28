import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pi_calendar_constants.dart';
import 'pi_calendar_utils.dart';

/// Interactive month/year calendar and date-range picker with quick month/year
/// switching, disabled dates, today badge, single & range selection, and arrow
/// keyboard navigation.
class PiCalendar extends StatefulWidget {
  const PiCalendar({
    super.key,
    this.selectionMode = PiCalendarSelectionMode.single,
    this.selectedDate,
    this.onDateSelected,
    this.selectedRange,
    this.onRangeSelected,
    this.disabledDate,
    this.firstDayOfWeek = DateTime.monday,
    this.showTodayButton = true,
    this.compact = false,
  });

  final PiCalendarSelectionMode selectionMode;
  final DateTime? selectedDate;
  final ValueChanged<DateTime>? onDateSelected;
  final PiDateRange? selectedRange;
  final ValueChanged<PiDateRange>? onRangeSelected;
  final bool Function(DateTime date)? disabledDate;
  final int firstDayOfWeek;
  final bool showTodayButton;
  final bool compact;

  @override
  State<PiCalendar> createState() => _PiCalendarState();
}

class _PiCalendarState extends State<PiCalendar> {
  final FocusNode _gridFocusNode = FocusNode();
  bool _gridFocused = false;
  late DateTime _viewMonth;
  late DateTime _focusedDate;
  PiCalendarViewMode _viewMode = PiCalendarViewMode.month;
  DateTime? _hoveredDate;
  int? _hoveredMonth;

  @override
  void initState() {
    super.initState();
    final DateTime anchor = piStartOfDay(
      widget.selectedDate ?? widget.selectedRange?.start ?? DateTime.now(),
    );
    _viewMonth = DateTime(anchor.year, anchor.month, 1);
    _focusedDate = anchor;
  }

  @override
  void didUpdateWidget(PiCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedDate != null &&
        !piIsSameDay(widget.selectedDate, oldWidget.selectedDate)) {
      final DateTime d = piStartOfDay(widget.selectedDate!);
      _focusedDate = d;
      _viewMonth = DateTime(d.year, d.month, 1);
    }
  }

  @override
  void dispose() {
    _gridFocusNode.dispose();
    super.dispose();
  }

  bool _isDisabled(DateTime day) => widget.disabledDate?.call(day) ?? false;

  void _stepView(int delta) {
    setState(() {
      if (_viewMode == PiCalendarViewMode.month) {
        _viewMonth = DateTime(_viewMonth.year, _viewMonth.month + delta, 1);
      } else {
        _viewMonth = DateTime(_viewMonth.year + delta, _viewMonth.month, 1);
      }
    });
  }

  void _goToday() {
    final DateTime today = piStartOfDay(DateTime.now());
    setState(() {
      _viewMode = PiCalendarViewMode.month;
      _viewMonth = DateTime(today.year, today.month, 1);
      _focusedDate = today;
    });
    if (!_isDisabled(today)) {
      _selectDate(today);
    }
  }

  void _selectDate(DateTime day) {
    if (_isDisabled(day)) {
      return;
    }
    final DateTime normalized = piStartOfDay(day);
    setState(() {
      _focusedDate = normalized;
      _viewMonth = DateTime(normalized.year, normalized.month, 1);
    });

    if (widget.selectionMode == PiCalendarSelectionMode.single) {
      widget.onDateSelected?.call(normalized);
      return;
    }

    final DateTime? currentStart = widget.selectedRange?.start;
    final DateTime? currentEnd = widget.selectedRange?.end;
    if (currentStart == null || currentEnd != null) {
      widget.onRangeSelected?.call(PiDateRange(start: normalized));
    } else if (normalized.isBefore(currentStart)) {
      widget.onRangeSelected?.call(
        PiDateRange(start: normalized, end: currentStart),
      );
    } else {
      widget.onRangeSelected?.call(
        PiDateRange(start: currentStart, end: normalized),
      );
    }
  }

  KeyEventResult _handleGridKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _viewMode != PiCalendarViewMode.month) {
      return KeyEventResult.ignored;
    }
    int deltaDays = 0;
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      deltaDays = -1;
    } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      deltaDays = 1;
    } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      deltaDays = -7;
    } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      deltaDays = 7;
    } else if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.space) {
      _selectDate(_focusedDate);
      return KeyEventResult.handled;
    } else {
      return KeyEventResult.ignored;
    }

    final DateTime candidate = DateTime(
      _focusedDate.year,
      _focusedDate.month,
      _focusedDate.day + deltaDays,
    );
    setState(() {
      _focusedDate = candidate;
      _viewMonth = DateTime(candidate.year, candidate.month, 1);
    });
    if (widget.selectionMode == PiCalendarSelectionMode.single &&
        !_isDisabled(candidate)) {
      _selectDate(candidate);
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final DateTime today = piStartOfDay(DateTime.now());
    final List<String> weekdays = widget.firstDayOfWeek == DateTime.sunday
        ? piCalendarWeekdaysSun
        : piCalendarWeekdaysMon;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: widget.compact ? 336 : 560,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(theme.radii.lg),
          border: Border.all(
            color: theme.isPixel ? c.borderStrong : c.border,
            width: theme.borders.thin,
          ),
          boxShadow: theme.isPixel ? theme.shadows.sm : const <BoxShadow>[],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(theme.radii.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Header toolbar
              Container(
                color: c.bgSubtle,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Wrap(
                  spacing: 8,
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
                          onPressed: () => _stepView(-1),
                        ),
                        const SizedBox(width: 8),
                        PiButton(
                          size: PiButtonSize.sm,
                          variant: PiButtonVariant.ghost,
                          label: _viewMode == PiCalendarViewMode.month
                              ? '${piCalendarMonthFullNames[_viewMonth.month - 1]} ${_viewMonth.year}'
                              : '${_viewMonth.year}',
                          onPressed: () => setState(() {
                            _viewMode = _viewMode == PiCalendarViewMode.month
                                ? PiCalendarViewMode.year
                                : PiCalendarViewMode.month;
                          }),
                        ),
                        const SizedBox(width: 8),
                        PiButton(
                          size: PiButtonSize.sm,
                          variant: PiButtonVariant.outline,
                          leadingIcon: const PiIcon(PiIcons.chevronRight),
                          semanticLabel: 'Next',
                          onPressed: () => _stepView(1),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (widget.showTodayButton) ...<Widget>[
                          PiButton(
                            label: 'Today',
                            size: PiButtonSize.sm,
                            variant: PiButtonVariant.outline,
                            onPressed: _goToday,
                          ),
                          const SizedBox(width: 6),
                        ],
                        PiButton(
                          label: _viewMode == PiCalendarViewMode.month
                              ? 'Year'
                              : 'Month',
                          size: PiButtonSize.sm,
                          variant: PiButtonVariant.secondary,
                          onPressed: () => setState(() {
                            _viewMode = _viewMode == PiCalendarViewMode.month
                                ? PiCalendarViewMode.year
                                : PiCalendarViewMode.month;
                          }),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const PiDivider(),
              Padding(
                padding: const EdgeInsets.all(12),
                child: AnimatedSwitcher(
                  duration: theme.motion.normal,
                  switchInCurve: theme.motion.easeOut,
                  child: KeyedSubtree(
                    key: ValueKey<PiCalendarViewMode>(_viewMode),
                    child: _viewMode == PiCalendarViewMode.year
                        ? _buildYearGrid(theme)
                        : _buildMonthGrid(theme, weekdays, today),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildYearGrid(PiTheme theme) {
    final PiColorPalette c = theme.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int row = 0; row < 4; row++) ...<Widget>[
          Row(
            children: <Widget>[
              for (int col = 0; col < 3; col++) ...<Widget>[
                Expanded(
                  child: Builder(
                    builder: (BuildContext ctx) {
                      final int month = row * 3 + col + 1;
                      final bool active = month == _viewMonth.month;
                      final bool hovered = _hoveredMonth == month;
                      return MouseRegion(
                        cursor: SystemMouseCursors.click,
                        onEnter: (_) => setState(() => _hoveredMonth = month),
                        onExit: (_) => setState(() {
                          if (_hoveredMonth == month) {
                            _hoveredMonth = null;
                          }
                        }),
                        child: GestureDetector(
                          onTap: () {
                            final DateTime clamped = piClampDateInMonth(
                              _viewMonth.year,
                              month,
                              _focusedDate.day,
                            );
                            setState(() {
                              _viewMonth = DateTime(_viewMonth.year, month, 1);
                              _focusedDate = clamped;
                              _viewMode = PiCalendarViewMode.month;
                            });
                          },
                          child: AnimatedContainer(
                            duration: theme.motion.fast,
                            curve: theme.motion.easeOut,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active
                                  ? c.bgSelected
                                  : (hovered ? c.surfaceHover : c.bgSubtle),
                              borderRadius:
                                  BorderRadius.circular(theme.radii.md),
                              border: Border.all(
                                color: active
                                    ? c.primary
                                    : (hovered ? c.borderHover : c.border),
                                width: theme.borders.thin,
                              ),
                            ),
                            child: Text(
                              piCalendarMonthShortNames[month - 1],
                              textAlign: TextAlign.center,
                              textHeightBehavior:
                                  piNormalizedTextHeightBehavior,
                              style: theme.typography.body.copyWith(
                                fontWeight:
                                    active ? FontWeight.w700 : FontWeight.w500,
                                color: active ? c.onSweet : c.text,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (col < 2) const SizedBox(width: 8),
              ],
            ],
          ),
          if (row < 3) const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildMonthGrid(
    PiTheme theme,
    List<String> weekdays,
    DateTime today,
  ) {
    final PiColorPalette c = theme.colors;
    final List<DateTime> cells = piBuildMonthGrid(
      _viewMonth.year,
      _viewMonth.month,
      firstDayOfWeek: widget.firstDayOfWeek,
    );

    final DateTime? rangeStart = widget.selectedRange?.start;
    final DateTime? rangeEnd = widget.selectedRange?.end ?? _hoveredDate;

    DateTime? effStart;
    DateTime? effEnd;
    if (widget.selectionMode == PiCalendarSelectionMode.range &&
        rangeStart != null &&
        rangeEnd != null) {
      if (rangeStart.isBefore(rangeEnd)) {
        effStart = rangeStart;
        effEnd = rangeEnd;
      } else {
        effStart = rangeEnd;
        effEnd = rangeStart;
      }
    }

    return Focus(
      focusNode: _gridFocusNode,
      onFocusChange: (bool f) => setState(() => _gridFocused = f),
      onKeyEvent: _handleGridKey,
      child: MouseRegion(
        onExit: (_) => setState(() => _hoveredDate = null),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                for (final String wd in weekdays)
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          wd,
                          style: theme.typography.caption.copyWith(
                            fontWeight: FontWeight.w700,
                            color: c.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            for (int week = 0; week < 6; week++)
              Row(
                children: <Widget>[
                  for (int dow = 0; dow < 7; dow++)
                    Expanded(
                      child: _buildDayCell(
                        theme: theme,
                        day: cells[week * 7 + dow],
                        today: today,
                        effStart: effStart,
                        effEnd: effEnd,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCell({
    required PiTheme theme,
    required DateTime day,
    required DateTime today,
    required DateTime? effStart,
    required DateTime? effEnd,
  }) {
    final PiColorPalette c = theme.colors;
    final bool isCurrentMonth = day.month == _viewMonth.month;
    final bool isToday = piIsSameDay(day, today);
    final bool disabled = _isDisabled(day);

    final bool isSingleSelected =
        widget.selectionMode == PiCalendarSelectionMode.single &&
            piIsSameDay(day, widget.selectedDate);
    final bool isRangeEndpoint =
        widget.selectionMode == PiCalendarSelectionMode.range &&
            (piIsSameDay(day, widget.selectedRange?.start) ||
                piIsSameDay(day, widget.selectedRange?.end));
    final bool isSelected = isSingleSelected || isRangeEndpoint;

    final bool inRange = effStart != null &&
        effEnd != null &&
        day.isAfter(effStart) &&
        day.isBefore(effEnd);
    final bool isHovered = !disabled && piIsSameDay(day, _hoveredDate);

    final Color cellBg = isSelected
        ? c.primary
        : (inRange
            ? c.sweet
            : (disabled
                ? c.bgDisabled
                : (isHovered
                    ? c.surfaceHover
                    : c.surface.withValues(alpha: 0))));

    final Color textColor = disabled
        ? c.textDisabled
        : (isSelected
            ? c.primaryFg
            : (inRange
                ? c.onSweet
                : (isCurrentMonth ? c.text : c.textMuted)));

    return MouseRegion(
      cursor: disabled ? SystemMouseCursors.forbidden : SystemMouseCursors.click,
      onEnter: (_) {
        if (!disabled) {
          setState(() => _hoveredDate = day);
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: disabled
            ? null
            : () {
                _gridFocusNode.requestFocus();
                _selectDate(day);
              },
        child: AnimatedContainer(
          duration: theme.motion.fast,
          curve: theme.motion.easeOut,
          height: widget.compact ? 36 : 44,
          margin: const EdgeInsets.all(2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: cellBg,
            borderRadius: BorderRadius.circular(
              inRange ? 0 : theme.radii.md,
            ),
            border: (_gridFocused && piIsSameDay(day, _focusedDate))
                ? Border.all(
                    color: c.primary,
                    width: theme.borders.focusRingWidth,
                  )
                : (isToday && !isSelected
                    ? Border.all(
                        color: c.primary,
                        width: theme.borders.thin,
                      )
                    : null),
          ),
          child: Text(
            '${day.day}',
            textAlign: TextAlign.center,
            textHeightBehavior: piNormalizedTextHeightBehavior,
            style: theme.typography.body.copyWith(
              fontSize: 13,
              height: 1.0,
              fontWeight: isSelected || isToday
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: textColor,
              decoration: disabled ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
      ),
    );
  }
}
