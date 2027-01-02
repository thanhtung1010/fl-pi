import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_date_picker_constants.dart';
import 'pi_input.dart';

/// Pure-Flutter date range picker with full ISO 8601 output
/// (`YYYY-MM-DDTHH:mm:ss±HH:mm`), inline editable inputs, `arrow-right` icon
/// separator, decoupled left/right calendar month/year navigation, auto-close
/// on range completion, and single horizontal row layout across breakpoints
/// (`2` calendar icons on `>= md`, `1` leading calendar icon on `< md`).
class PiDateRangePicker extends StatefulWidget {
  /// Creates a [PiDateRangePicker].
  const PiDateRangePicker({
    super.key,
    this.value,
    this.onChanged,
    this.valueFormat = PiDateValueFormat.iso,
    this.editable = true,
    this.allowClear = true,
    this.minDate,
    this.maxDate,
    this.presets = const <PiDateRangePreset>[],
    this.label,
    this.startPlaceholder = 'Start date',
    this.endPlaceholder = 'End date',
    this.hintText,
    this.errorText,
    this.size = PiInputSize.md,
    this.status = PiInputStatus.standard,
    this.disabled = false,
    this.readOnly = false,
  });

  /// Current selected range (`start` / `end` as ISO 8601 or `YYYY-MM-DD`).
  final PiDateRangeValue? value;

  /// Callback invoked when the range updates or clears.
  final ValueChanged<PiDateRangeValue>? onChanged;

  /// Output string format (defaults to [PiDateValueFormat.iso]).
  final PiDateValueFormat valueFormat;

  /// Whether users can edit the start and end dates inline (defaults to `true`).
  final bool editable;

  /// Whether a clear button is displayed when a range is selected.
  final bool allowClear;

  /// Optional earliest selectable date (inclusive).
  final DateTime? minDate;

  /// Optional latest selectable date (inclusive).
  final DateTime? maxDate;

  /// Optional range presets rendered alongside the dual calendars.
  final List<PiDateRangePreset> presets;

  /// Optional field label rendered above the control.
  final String? label;

  /// Placeholder for the start date field.
  final String startPlaceholder;

  /// Placeholder for the end date field.
  final String endPlaceholder;

  /// Optional helper caption rendered below the control.
  final String? hintText;

  /// Optional validation error message activating error styling.
  final String? errorText;

  /// Control height variant (`sm: 32`, `md: 40`, `lg: 44`).
  final PiInputSize size;

  /// Semantic validation status tone.
  final PiInputStatus status;

  /// Whether the control ignores interaction.
  final bool disabled;

  /// Whether editing and opening the popup are blocked while keeping contrast.
  final bool readOnly;

  @override
  State<PiDateRangePicker> createState() => _PiDateRangePickerState();
}

class _PiDateRangePickerState extends State<PiDateRangePicker> {
  late final TextEditingController _startController;
  late final TextEditingController _endController;
  final FocusNode _startFocusNode = FocusNode();
  final FocusNode _endFocusNode = FocusNode();

  bool _open = false;
  bool _hovered = false;
  bool _focused = false;
  bool _startInvalid = false;
  bool _endInvalid = false;

  DateTime? _draftStart;
  DateTime? _draftEnd;
  DateTime? _hoveredDay;

  late int _leftYear;
  late int _leftMonth;
  late int _rightYear;
  late int _rightMonth;

  bool get _isInteractive => !widget.disabled && !widget.readOnly;

  @override
  void initState() {
    super.initState();
    _draftStart = parseIsoOrDate(widget.value?.start);
    _draftEnd = parseIsoOrDate(widget.value?.end);
    _startController = TextEditingController(
      text: _draftStart != null ? formatDateOnly(_draftStart!) : '',
    );
    _endController = TextEditingController(
      text: _draftEnd != null ? formatDateOnly(_draftEnd!) : '',
    );
    _syncCalendarsToRange(_draftStart, _draftEnd);
    _startFocusNode.addListener(_handleFocusChange);
    _endFocusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(PiDateRangePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _draftStart = parseIsoOrDate(widget.value?.start);
      _draftEnd = parseIsoOrDate(widget.value?.end);
      _syncControllersFromDraft();
      _syncCalendarsToRange(_draftStart, _draftEnd);
      _startInvalid = false;
      _endInvalid = false;
    }
  }

  @override
  void dispose() {
    _startFocusNode.removeListener(_handleFocusChange);
    _endFocusNode.removeListener(_handleFocusChange);
    _startFocusNode.dispose();
    _endFocusNode.dispose();
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  void _syncCalendarsToRange(DateTime? start, DateTime? end) {
    final DateTime base = start ?? DateTime.now();
    _leftYear = base.year;
    _leftMonth = base.month;
    if (end != null && (end.year != base.year || end.month != base.month)) {
      _rightYear = end.year;
      _rightMonth = end.month;
    } else {
      final DateTime nextMonth = DateTime(base.year, base.month + 1, 1);
      _rightYear = nextMonth.year;
      _rightMonth = nextMonth.month;
    }
  }

  void _syncControllersFromDraft() {
    final String startDisplay = _draftStart != null
        ? formatDateOnly(_draftStart!)
        : '';
    final String endDisplay = _draftEnd != null
        ? formatDateOnly(_draftEnd!)
        : '';
    if (_startController.text != startDisplay) {
      _startController.value = TextEditingValue(
        text: startDisplay,
        selection: TextSelection.collapsed(offset: startDisplay.length),
      );
    }
    if (_endController.text != endDisplay) {
      _endController.value = TextEditingValue(
        text: endDisplay,
        selection: TextSelection.collapsed(offset: endDisplay.length),
      );
    }
  }

  void _handleFocusChange() {
    final bool hasFocus = _startFocusNode.hasFocus || _endFocusNode.hasFocus;
    if (hasFocus && _isInteractive && !_open) {
      setState(() {
        _open = true;
        _syncCalendarsToRange(_draftStart, _draftEnd);
      });
    } else if (!hasFocus && _focused && widget.editable) {
      _commitManualInputs(closeAfter: false);
    }
    if (mounted && _focused != hasFocus) {
      setState(() => _focused = hasFocus);
    }
  }

  bool _isDateDisabled(DateTime day) {
    final DateTime d = DateTime(day.year, day.month, day.day);
    if (widget.minDate != null) {
      final DateTime min = DateTime(
        widget.minDate!.year,
        widget.minDate!.month,
        widget.minDate!.day,
      );
      if (d.isBefore(min)) {
        return true;
      }
    }
    if (widget.maxDate != null) {
      final DateTime max = DateTime(
        widget.maxDate!.year,
        widget.maxDate!.month,
        widget.maxDate!.day,
      );
      if (d.isAfter(max)) {
        return true;
      }
    }
    return false;
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  void _emitRange(DateTime? start, DateTime? end, {required bool closeAfter}) {
    DateTime? s = start;
    DateTime? e = end;
    if (s != null && e != null && _dateOnly(e).isBefore(_dateOnly(s))) {
      final DateTime tmp = s;
      s = e;
      e = tmp;
    }
    _draftStart = s;
    _draftEnd = e;
    _syncControllersFromDraft();
    setState(() {
      _startInvalid = false;
      _endInvalid = false;
      _hoveredDay = null;
      if (closeAfter) {
        _open = false;
      }
    });
    widget.onChanged?.call(
      PiDateRangeValue(
        start: s != null ? formatDateValue(s, widget.valueFormat) : null,
        end: e != null ? formatDateValue(e, widget.valueFormat) : null,
      ),
    );
  }

  void _handleDayTap(DateTime day) {
    if (!_isInteractive || _isDateDisabled(day)) {
      return;
    }
    final DateTime picked = _dateOnly(day);
    if (_draftStart == null || _draftEnd != null) {
      // Begin a fresh range selection (start chosen, waiting for end).
      setState(() {
        _draftStart = picked;
        _draftEnd = null;
        _hoveredDay = null;
      });
      _syncControllersFromDraft();
      return;
    }
    // Complete the range (start -> end) and auto-close immediately.
    _emitRange(_draftStart, picked, closeAfter: true);
  }

  void _commitManualInputs({required bool closeAfter}) {
    final String rawStart = _startController.text.trim();
    final String rawEnd = _endController.text.trim();

    DateTime? parsedStart;
    DateTime? parsedEnd;
    bool startErr = false;
    bool endErr = false;

    if (rawStart.isNotEmpty) {
      parsedStart = parseIsoOrDate(rawStart);
      if (parsedStart == null || _isDateDisabled(parsedStart)) {
        startErr = true;
        parsedStart = parseIsoOrDate(widget.value?.start);
      }
    }
    if (rawEnd.isNotEmpty) {
      parsedEnd = parseIsoOrDate(rawEnd);
      if (parsedEnd == null || _isDateDisabled(parsedEnd)) {
        endErr = true;
        parsedEnd = parseIsoOrDate(widget.value?.end);
      }
    }

    if (startErr || endErr) {
      _draftStart = parsedStart;
      _draftEnd = parsedEnd;
      _syncControllersFromDraft();
      setState(() {
        _startInvalid = startErr;
        _endInvalid = endErr;
      });
      return;
    }

    _emitRange(parsedStart, parsedEnd, closeAfter: closeAfter);
  }

  void _clear() {
    if (!_isInteractive) {
      return;
    }
    _draftStart = null;
    _draftEnd = null;
    _startController.clear();
    _endController.clear();
    setState(() {
      _startInvalid = false;
      _endInvalid = false;
      _hoveredDay = null;
      _open = false;
    });
    widget.onChanged?.call(const PiDateRangeValue());
  }

  void _shiftLeftMonth(int delta) {
    final DateTime next = DateTime(_leftYear, _leftMonth + delta, 1);
    setState(() {
      _leftYear = next.year;
      _leftMonth = next.month;
    });
  }

  void _shiftLeftYear(int delta) => setState(() => _leftYear += delta);

  void _shiftRightMonth(int delta) {
    final DateTime next = DateTime(_rightYear, _rightMonth + delta, 1);
    setState(() {
      _rightYear = next.year;
      _rightMonth = next.month;
    });
  }

  void _shiftRightYear(int delta) => setState(() => _rightYear += delta);

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiMotionTokens motion = theme.motion.resolved(context);
    final double viewportWidth = MediaQuery.sizeOf(context).width;
    final bool isMdUp = viewportWidth >= PiDatePickerConstants.mdBreakpoint;

    final double height = switch (widget.size) {
      PiInputSize.sm => theme.densityMetrics.controlSm,
      PiInputSize.md => theme.densityMetrics.inputHeight,
      PiInputSize.lg => theme.densityMetrics.controlLg,
    };

    final bool hasError =
        _startInvalid ||
        _endInvalid ||
        (widget.errorText != null && widget.errorText!.isNotEmpty) ||
        widget.status == PiInputStatus.error;
    final bool hasWarning =
        !hasError && widget.status == PiInputStatus.warning;

    final Color focusColor = hasError
        ? c.error
        : (hasWarning ? c.warning : c.primary);
    final Color borderColor = widget.disabled
        ? c.border
        : (hasError
              ? c.error
              : (hasWarning
                    ? c.warning
                    : (_open || _focused
                          ? c.primary
                          : (_hovered ? c.borderHover : c.borderStrong))));

    final TextStyle textStyle = theme.typography.body.copyWith(
      fontSize: widget.size == PiInputSize.sm ? 13 : 14,
      height: 1.25,
      color: widget.disabled ? c.textDisabled : c.text,
    );

    final bool hasAnyText =
        _startController.text.isNotEmpty || _endController.text.isNotEmpty;

    final Widget trigger = MouseRegion(
      cursor: widget.disabled
          ? SystemMouseCursors.forbidden
          : (widget.editable && !widget.readOnly
                ? SystemMouseCursors.text
                : SystemMouseCursors.click),
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _isInteractive
            ? () {
                if (widget.editable) {
                  _startFocusNode.requestFocus();
                }
                setState(() {
                  _open = true;
                  _syncCalendarsToRange(_draftStart, _draftEnd);
                });
              }
            : null,
        child: AnimatedContainer(
          duration: motion.fast,
          curve: PiMotion.easeStandard,
          constraints: BoxConstraints(minHeight: height, maxHeight: height),
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: PiSpacing.md),
          decoration: BoxDecoration(
            color: widget.disabled
                ? c.bgDisabled
                : (widget.readOnly ? c.bgSubtle : c.surface),
            borderRadius: BorderRadius.circular(theme.radii.md),
            border: Border.all(
              color: borderColor,
              width: (_open || _focused) && !widget.disabled && theme.isPixel
                  ? theme.borders.focusRingWidth
                  : theme.borders.thin,
            ),
            boxShadow: (_open || _focused) && !widget.disabled && !theme.isPixel
                ? <BoxShadow>[
                    BoxShadow(
                      color: focusColor.withValues(alpha: 0.22),
                      spreadRadius: 2,
                    ),
                  ]
                : const <BoxShadow>[],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              // Leading calendar icon (always shown at start on both < md & >= md)
              PiIcon(
                PiIcons.calendar,
                size: 15,
                color: widget.disabled ? c.textDisabled : c.textMuted,
              ),
              const SizedBox(width: PiSpacing.sm),
              // Start date input
              Expanded(
                child: _buildDateInputSlot(
                  controller: _startController,
                  focusNode: _startFocusNode,
                  placeholder: widget.startPlaceholder,
                  textStyle: textStyle,
                  mutedColor: c.textMuted,
                  cursorColor: c.primary,
                  selectionColor: c.primary.withValues(alpha: 0.22),
                  bgCursorColor: c.bgMuted,
                  onTapOpen: () {
                    if (_isInteractive && !_open) {
                      setState(() {
                        _open = true;
                        _syncCalendarsToRange(_draftStart, _draftEnd);
                      });
                    }
                  },
                  onChanged: (String text) {
                    setState(() => _startInvalid = false);
                    final DateTime? live = parseIsoOrDate(text);
                    if (live != null && !_isDateDisabled(live)) {
                      setState(() {
                        _draftStart = _dateOnly(live);
                        _leftYear = live.year;
                        _leftMonth = live.month;
                      });
                    }
                  },
                  onSubmitted: (_) {
                    _commitManualInputs(closeAfter: false);
                    if (widget.editable) {
                      _endFocusNode.requestFocus();
                    }
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: PiSpacing.sm),
                child: PiIcon(
                  PiIcons.arrowRight,
                  size: 14,
                  color: widget.disabled ? c.textDisabled : c.textMuted,
                ),
              ),
              // Second calendar icon shown only on >= md breakpoints
              if (isMdUp) ...<Widget>[
                PiIcon(
                  PiIcons.calendar,
                  size: 15,
                  color: widget.disabled ? c.textDisabled : c.textMuted,
                ),
                const SizedBox(width: PiSpacing.sm),
              ],
              // End date input
              Expanded(
                child: _buildDateInputSlot(
                  controller: _endController,
                  focusNode: _endFocusNode,
                  placeholder: widget.endPlaceholder,
                  textStyle: textStyle,
                  mutedColor: c.textMuted,
                  cursorColor: c.primary,
                  selectionColor: c.primary.withValues(alpha: 0.22),
                  bgCursorColor: c.bgMuted,
                  onTapOpen: () {
                    if (_isInteractive && !_open) {
                      setState(() {
                        _open = true;
                        _syncCalendarsToRange(_draftStart, _draftEnd);
                      });
                    }
                  },
                  onChanged: (String text) {
                    setState(() => _endInvalid = false);
                    final DateTime? live = parseIsoOrDate(text);
                    if (live != null && !_isDateDisabled(live)) {
                      setState(() {
                        _draftEnd = _dateOnly(live);
                        _rightYear = live.year;
                        _rightMonth = live.month;
                      });
                    }
                  },
                  onSubmitted: (_) {
                    _commitManualInputs(closeAfter: true);
                  },
                ),
              ),
              if (widget.allowClear && _isInteractive && hasAnyText) ...<Widget>[
                const SizedBox(width: PiSpacing.xs),
                Semantics(
                  button: true,
                  label: 'Clear date range',
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: _clear,
                      child: PiIcon(
                        PiIcons.error,
                        size: 15,
                        color: c.textMuted,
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.label != null && widget.label!.isNotEmpty) ...<Widget>[
          Text(
            widget.label!,
            textHeightBehavior: piNormalizedTextHeightBehavior,
            style: theme.typography.caption.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.text,
            ),
          ),
          SizedBox(height: theme.spacing(1.5)),
        ],
        PiOverlay(
          open: _open,
          onDismiss: () => setState(() => _open = false),
          placement: PiOverlayPlacement.bottomStart,
          offset: 6,
          overlayBuilder:
              (BuildContext overlayContext, PiOverlayPlacement resolved) {
                return _buildRangePanel(overlayContext, isMdUp: isMdUp);
              },
          child: trigger,
        ),
        if ((widget.errorText != null && widget.errorText!.isNotEmpty) ||
            (widget.hintText != null &&
                widget.hintText!.isNotEmpty)) ...<Widget>[
          SizedBox(height: theme.spacing(1)),
          Text(
            widget.errorText != null && widget.errorText!.isNotEmpty
                ? widget.errorText!
                : widget.hintText!,
            textHeightBehavior: piNormalizedTextHeightBehavior,
            style: theme.typography.caption.copyWith(
              color: hasError
                  ? c.errorText
                  : (hasWarning ? c.warningText : c.textMuted),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDateInputSlot({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String placeholder,
    required TextStyle textStyle,
    required Color mutedColor,
    required Color cursorColor,
    required Color selectionColor,
    required Color bgCursorColor,
    required VoidCallback onTapOpen,
    required ValueChanged<String> onChanged,
    required ValueChanged<String> onSubmitted,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (widget.editable && _isInteractive) {
          focusNode.requestFocus();
        }
        onTapOpen();
      },
      child: Stack(
        alignment: Alignment.centerLeft,
        children: <Widget>[
          if (controller.text.isEmpty)
            IgnorePointer(
              child: Text(
                placeholder,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textHeightBehavior: piNormalizedTextHeightBehavior,
                style: textStyle.copyWith(color: mutedColor),
              ),
            ),
          EditableText(
            controller: controller,
            focusNode: focusNode,
            style: textStyle,
            cursorColor: cursorColor,
            backgroundCursorColor: bgCursorColor,
            selectionColor: selectionColor,
            readOnly: widget.disabled || widget.readOnly || !widget.editable,
            showCursor: widget.editable && _isInteractive,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
          ),
        ],
      ),
    );
  }

  Widget _buildRangePanel(BuildContext context, {required bool isMdUp}) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    final Widget leftCal = _buildSingleMonth(
      theme: theme,
      year: _leftYear,
      month: _leftMonth,
      onPrevYear: () => _shiftLeftYear(-1),
      onPrevMonth: () => _shiftLeftMonth(-1),
      onNextMonth: () => _shiftLeftMonth(1),
      onNextYear: () => _shiftLeftYear(1),
    );

    final Widget rightCal = _buildSingleMonth(
      theme: theme,
      year: _rightYear,
      month: _rightMonth,
      onPrevYear: () => _shiftRightYear(-1),
      onPrevMonth: () => _shiftRightMonth(-1),
      onNextMonth: () => _shiftRightMonth(1),
      onNextYear: () => _shiftRightYear(1),
    );

    final Widget? presetsWidget = widget.presets.isEmpty
        ? null
        : Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final PiDateRangePreset preset in widget.presets)
                PiButton(
                  label: preset.label,
                  size: PiButtonSize.sm,
                  variant: PiButtonVariant.ghost,
                  onPressed: () {
                    _syncCalendarsToRange(preset.start, preset.end);
                    _emitRange(
                      _dateOnly(preset.start),
                      _dateOnly(preset.end),
                      closeAfter: true,
                    );
                  },
                ),
            ],
          );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(theme.radii.lg),
        border: Border.all(color: c.borderStrong, width: theme.borders.thin),
        boxShadow: theme.shadows.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (presetsWidget != null) ...<Widget>[
              presetsWidget,
              const SizedBox(height: 8),
              const PiDivider(),
              const SizedBox(height: 8),
            ],
            if (isMdUp)
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(width: 256, child: leftCal),
                  Container(
                    width: theme.borders.thin,
                    height: 252,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    color: c.border,
                  ),
                  SizedBox(width: 256, child: rightCal),
                ],
              )
            else
              SizedBox(
                width: 256,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    leftCal,
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: PiDivider(),
                    ),
                    rightCal,
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSingleMonth({
    required PiTheme theme,
    required int year,
    required int month,
    required VoidCallback onPrevYear,
    required VoidCallback onPrevMonth,
    required VoidCallback onNextMonth,
    required VoidCallback onNextYear,
  }) {
    final PiColorPalette c = theme.colors;
    final DateTime today = _dateOnly(DateTime.now());
    final DateTime firstOfMonth = DateTime(year, month, 1);
    final int leading = (firstOfMonth.weekday - DateTime.monday + 7) % 7;
    final List<DateTime> cells = List<DateTime>.generate(
      42,
      (int i) => DateTime(year, month, 1 - leading + i),
      growable: false,
    );

    final DateTime? rangeStart = _draftStart != null
        ? _dateOnly(_draftStart!)
        : null;
    final DateTime? previewEnd = _draftEnd != null
        ? _dateOnly(_draftEnd!)
        : (_draftStart != null ? _hoveredDay : null);

    DateTime? normStart = rangeStart;
    DateTime? normEnd = previewEnd;
    if (normStart != null && normEnd != null && normEnd.isBefore(normStart)) {
      final DateTime tmp = normStart;
      normStart = normEnd;
      normEnd = tmp;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            _RangeNavButton(
              icon: PiIcons.chevronsLeft,
              label: 'Previous year',
              onTap: onPrevYear,
            ),
            _RangeNavButton(
              icon: PiIcons.chevronLeft,
              label: 'Previous month',
              onTap: onPrevMonth,
            ),
            Expanded(
              child: Center(
                child: Text(
                  '${PiDatePickerConstants.monthNames[month - 1]} $year',
                  style: theme.typography.body.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: c.text,
                  ),
                ),
              ),
            ),
            _RangeNavButton(
              icon: PiIcons.chevronRight,
              label: 'Next month',
              onTap: onNextMonth,
            ),
            _RangeNavButton(
              icon: PiIcons.chevronsRight,
              label: 'Next year',
              onTap: onNextYear,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: <Widget>[
            for (final String wd in PiDatePickerConstants.weekdayLabels)
              Expanded(
                child: Center(
                  child: Text(
                    wd,
                    style: theme.typography.caption.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: c.textMuted,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (int row = 0; row < 6; row++)
          Row(
            children: <Widget>[
              for (int col = 0; col < 7; col++)
                Expanded(
                  child: Builder(
                    builder: (BuildContext ctx) {
                      final DateTime day = cells[row * 7 + col];
                      final bool inMonth = day.month == month;
                      final bool disabled = _isDateDisabled(day);
                      final bool isToday = day == today;
                      final bool isStart =
                          normStart != null && day == normStart;
                      final bool isEnd = normEnd != null && day == normEnd;
                      final bool inRange =
                          normStart != null &&
                          normEnd != null &&
                          day.isAfter(normStart) &&
                          day.isBefore(normEnd);
                      final bool isEdge = isStart || isEnd;

                      return MouseRegion(
                        cursor: disabled
                            ? SystemMouseCursors.forbidden
                            : SystemMouseCursors.click,
                        onEnter: (_) {
                          if (!disabled &&
                              _draftStart != null &&
                              _draftEnd == null) {
                            setState(() => _hoveredDay = day);
                          }
                        },
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: disabled ? null : () => _handleDayTap(day),
                          child: Container(
                            height: 32,
                            margin: const EdgeInsets.symmetric(vertical: 1),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isEdge
                                  ? c.primary
                                  : (inRange
                                        ? c.primarySubtle
                                        : c.surface.withValues(alpha: 0)),
                              borderRadius: BorderRadius.circular(
                                isEdge ? theme.radii.sm : 0,
                              ),
                              border: isToday && !isEdge
                                  ? Border.all(
                                      color: c.primary,
                                      width: theme.borders.thin,
                                    )
                                  : null,
                            ),
                            child: Text(
                              '${day.day}',
                              style: theme.typography.caption.copyWith(
                                fontSize: 12,
                                fontWeight: isEdge || isToday
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: disabled
                                    ? c.textDisabled
                                    : (isEdge
                                          ? c.primaryFg
                                          : (inRange
                                                ? c.primary
                                                : (inMonth
                                                      ? c.text
                                                      : c.textMuted.withValues(
                                                          alpha: 0.5,
                                                        )))),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _RangeNavButton extends StatelessWidget {
  const _RangeNavButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final PiIconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    return Semantics(
      button: true,
      label: label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: 26,
            height: 26,
            child: Center(
              child: PiIcon(icon, size: 13, color: theme.colors.textSecondary),
            ),
          ),
        ),
      ),
    );
  }
}
