import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_date_picker_constants.dart';
import 'pi_input.dart';

/// Pure-Flutter date picker control emitting full ISO 8601 timestamps
/// (`YYYY-MM-DDTHH:mm:ss±HH:mm`) by default while keeping visible input text
/// readable (`YYYY-MM-DD`).
class PiDatePicker extends StatefulWidget {
  /// Creates a [PiDatePicker].
  const PiDatePicker({
    super.key,
    this.value,
    this.onChanged,
    this.valueFormat = PiDateValueFormat.iso,
    this.editable = true,
    this.allowClear = true,
    this.minDate,
    this.maxDate,
    this.presets = const <PiDatePreset>[],
    this.label,
    this.placeholder = 'YYYY-MM-DD',
    this.hintText,
    this.errorText,
    this.size = PiInputSize.md,
    this.status = PiInputStatus.standard,
    this.disabled = false,
    this.readOnly = false,
  });

  /// Current date value as full ISO 8601 (`YYYY-MM-DDTHH:mm:ss±HH:mm`) or
  /// `YYYY-MM-DD`.
  final String? value;

  /// Callback invoked with the formatted date string (or `null` when cleared).
  final ValueChanged<String?>? onChanged;

  /// Output string format (defaults to [PiDateValueFormat.iso]).
  final PiDateValueFormat valueFormat;

  /// Whether users can type a date directly into the input field.
  final bool editable;

  /// Whether a clear button is displayed when a date is selected.
  final bool allowClear;

  /// Optional earliest selectable date (inclusive).
  final DateTime? minDate;

  /// Optional latest selectable date (inclusive).
  final DateTime? maxDate;

  /// Optional quick-select presets shown in the calendar popover.
  final List<PiDatePreset> presets;

  /// Optional field label rendered above the control.
  final String? label;

  /// Placeholder text displayed when no date is selected.
  final String placeholder;

  /// Optional helper caption rendered below the control.
  final String? hintText;

  /// Optional validation error message that activates error styling.
  final String? errorText;

  /// Control height variant (`sm: 32`, `md: 40`, `lg: 44`).
  final PiInputSize size;

  /// Semantic validation status tone.
  final PiInputStatus status;

  /// Whether the control ignores interaction.
  final bool disabled;

  /// Whether editing and opening the popup are disabled while retaining normal
  /// contrast.
  final bool readOnly;

  @override
  State<PiDatePicker> createState() => _PiDatePickerState();
}

class _PiDatePickerState extends State<PiDatePicker> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  bool _open = false;
  bool _hovered = false;
  bool _focused = false;
  bool _inputInvalid = false;
  late int _viewYear;
  late int _viewMonth;

  bool get _isInteractive => !widget.disabled && !widget.readOnly;

  @override
  void initState() {
    super.initState();
    final DateTime? parsed = parseIsoOrDate(widget.value);
    final DateTime anchor = parsed ?? DateTime.now();
    _viewYear = anchor.year;
    _viewMonth = anchor.month;
    _controller = TextEditingController(
      text: parsed != null ? formatDateOnly(parsed) : '',
    );
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(PiDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      final DateTime? parsed = parseIsoOrDate(widget.value);
      final String display = parsed != null ? formatDateOnly(parsed) : '';
      if (_controller.text != display) {
        _controller.value = TextEditingValue(
          text: display,
          selection: TextSelection.collapsed(offset: display.length),
        );
      }
      if (parsed != null) {
        _viewYear = parsed.year;
        _viewMonth = parsed.month;
      }
      _inputInvalid = false;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    final bool hasFocus = _focusNode.hasFocus;
    if (hasFocus && _isInteractive && !_open) {
      setState(() => _open = true);
    } else if (!hasFocus && _focused && widget.editable) {
      _commitManualText(_controller.text);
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

  DateTime _mergeWithExistingTime(DateTime selectedDay) {
    final DateTime? existing = parseIsoOrDate(widget.value);
    final bool preserveTime =
        widget.valueFormat == PiDateValueFormat.iso &&
        existing != null &&
        (widget.value?.contains('T') ?? false);
    if (preserveTime) {
      return DateTime(
        selectedDay.year,
        selectedDay.month,
        selectedDay.day,
        existing.hour,
        existing.minute,
        existing.second,
      );
    }
    return DateTime(selectedDay.year, selectedDay.month, selectedDay.day);
  }

  void _selectDate(DateTime date, {bool closeAfter = true}) {
    if (!_isInteractive || _isDateDisabled(date)) {
      return;
    }
    final DateTime resolved = _mergeWithExistingTime(date);
    final String formattedOutput = formatDateValue(
      resolved,
      widget.valueFormat,
    );
    final String display = formatDateOnly(resolved);
    _controller.value = TextEditingValue(
      text: display,
      selection: TextSelection.collapsed(offset: display.length),
    );
    setState(() {
      _viewYear = resolved.year;
      _viewMonth = resolved.month;
      _inputInvalid = false;
      if (closeAfter) {
        _open = false;
      }
    });
    widget.onChanged?.call(formattedOutput);
  }

  void _commitManualText(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) {
      setState(() => _inputInvalid = false);
      if (widget.value != null && widget.value!.isNotEmpty) {
        widget.onChanged?.call(null);
      }
      return;
    }
    final DateTime? parsed = parseIsoOrDate(trimmed);
    if (parsed == null || _isDateDisabled(parsed)) {
      final DateTime? prev = parseIsoOrDate(widget.value);
      final String revert = prev != null ? formatDateOnly(prev) : '';
      _controller.value = TextEditingValue(
        text: revert,
        selection: TextSelection.collapsed(offset: revert.length),
      );
      setState(() => _inputInvalid = true);
      return;
    }
    final DateTime resolved = trimmed.contains('T')
        ? parsed
        : _mergeWithExistingTime(parsed);
    final String display = formatDateOnly(resolved);
    _controller.value = TextEditingValue(
      text: display,
      selection: TextSelection.collapsed(offset: display.length),
    );
    setState(() {
      _viewYear = resolved.year;
      _viewMonth = resolved.month;
      _inputInvalid = false;
    });
    widget.onChanged?.call(formatDateValue(resolved, widget.valueFormat));
  }

  void _clear() {
    if (!_isInteractive) {
      return;
    }
    _controller.clear();
    setState(() {
      _inputInvalid = false;
      _open = false;
    });
    widget.onChanged?.call(null);
  }

  void _shiftMonth(int delta) {
    final DateTime next = DateTime(_viewYear, _viewMonth + delta, 1);
    setState(() {
      _viewYear = next.year;
      _viewMonth = next.month;
    });
  }

  void _shiftYear(int delta) {
    setState(() => _viewYear += delta);
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiMotionTokens motion = theme.motion.resolved(context);

    final double height = switch (widget.size) {
      PiInputSize.sm => theme.densityMetrics.controlSm,
      PiInputSize.md => theme.densityMetrics.inputHeight,
      PiInputSize.lg => theme.densityMetrics.controlLg,
    };

    final bool hasError =
        _inputInvalid ||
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
                  _focusNode.requestFocus();
                }
                setState(() => _open = true);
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
              PiIcon(
                PiIcons.calendar,
                size: 15,
                color: widget.disabled ? c.textDisabled : c.textMuted,
              ),
              const SizedBox(width: PiSpacing.sm),
              Expanded(
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: <Widget>[
                    if (_controller.text.isEmpty)
                      IgnorePointer(
                        child: Text(
                          widget.placeholder,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior: piNormalizedTextHeightBehavior,
                          style: textStyle.copyWith(color: c.textMuted),
                        ),
                      ),
                    EditableText(
                      controller: _controller,
                      focusNode: _focusNode,
                      style: textStyle,
                      cursorColor: c.primary,
                      backgroundCursorColor: c.bgMuted,
                      selectionColor: c.primary.withValues(alpha: 0.22),
                      readOnly:
                          widget.disabled ||
                          widget.readOnly ||
                          !widget.editable,
                      showCursor: widget.editable && _isInteractive,
                      onChanged: (String text) {
                        setState(() => _inputInvalid = false);
                        final DateTime? live = parseIsoOrDate(text);
                        if (live != null && !_isDateDisabled(live)) {
                          setState(() {
                            _viewYear = live.year;
                            _viewMonth = live.month;
                          });
                        }
                      },
                      onSubmitted: (String text) {
                        _commitManualText(text);
                        setState(() => _open = false);
                      },
                    ),
                  ],
                ),
              ),
              if (widget.allowClear &&
                  _isInteractive &&
                  _controller.text.isNotEmpty) ...<Widget>[
                const SizedBox(width: PiSpacing.xs),
                Semantics(
                  button: true,
                  label: 'Clear date',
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
                return _buildCalendarPanel(overlayContext);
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

  Widget _buildCalendarPanel(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final DateTime? selected = parseIsoOrDate(widget.value);
    final DateTime today = DateTime.now();

    final DateTime firstOfMonth = DateTime(_viewYear, _viewMonth, 1);
    final int leading = (firstOfMonth.weekday - DateTime.monday + 7) % 7;
    final List<DateTime> cells = List<DateTime>.generate(
      42,
      (int i) => DateTime(_viewYear, _viewMonth, 1 - leading + i),
      growable: false,
    );

    return Container(
      width: PiDatePickerConstants.calendarWidth,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(theme.radii.lg),
        border: Border.all(color: c.borderStrong, width: theme.borders.thin),
        boxShadow: theme.shadows.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              _NavIconButton(
                icon: PiIcons.chevronsLeft,
                label: 'Previous year',
                onTap: () => _shiftYear(-1),
              ),
              _NavIconButton(
                icon: PiIcons.chevronLeft,
                label: 'Previous month',
                onTap: () => _shiftMonth(-1),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    '${PiDatePickerConstants.monthNames[_viewMonth - 1]} $_viewYear',
                    style: theme.typography.body.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: c.text,
                    ),
                  ),
                ),
              ),
              _NavIconButton(
                icon: PiIcons.chevronRight,
                label: 'Next month',
                onTap: () => _shiftMonth(1),
              ),
              _NavIconButton(
                icon: PiIcons.chevronsRight,
                label: 'Next year',
                onTap: () => _shiftYear(1),
              ),
            ],
          ),
          const SizedBox(height: 8),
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
                    child: _buildDayCell(
                      theme: theme,
                      day: cells[row * 7 + col],
                      inMonth: cells[row * 7 + col].month == _viewMonth,
                      isToday:
                          cells[row * 7 + col].year == today.year &&
                          cells[row * 7 + col].month == today.month &&
                          cells[row * 7 + col].day == today.day,
                      isSelected:
                          selected != null &&
                          cells[row * 7 + col].year == selected.year &&
                          cells[row * 7 + col].month == selected.month &&
                          cells[row * 7 + col].day == selected.day,
                      disabled: _isDateDisabled(cells[row * 7 + col]),
                    ),
                  ),
              ],
            ),
          if (widget.presets.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            const PiDivider(),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final PiDatePreset preset in widget.presets)
                  PiButton(
                    label: preset.label,
                    size: PiButtonSize.sm,
                    variant: PiButtonVariant.ghost,
                    onPressed: () => _selectDate(preset.value),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          const PiDivider(),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              PiButton(
                label: 'Today',
                size: PiButtonSize.sm,
                variant: PiButtonVariant.ghost,
                onPressed: () => _selectDate(DateTime.now()),
              ),
              if (widget.allowClear &&
                  widget.value != null &&
                  widget.value!.isNotEmpty)
                PiButton(
                  label: 'Clear',
                  size: PiButtonSize.sm,
                  variant: PiButtonVariant.ghost,
                  onPressed: _clear,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell({
    required PiTheme theme,
    required DateTime day,
    required bool inMonth,
    required bool isToday,
    required bool isSelected,
    required bool disabled,
  }) {
    final PiColorPalette c = theme.colors;
    return MouseRegion(
      cursor: disabled
          ? SystemMouseCursors.forbidden
          : SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: disabled ? null : () => _selectDate(day),
        child: Container(
          height: PiDatePickerConstants.dayCellSize,
          margin: const EdgeInsets.all(1),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? c.primary : c.surface.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(theme.radii.sm),
            border: isToday && !isSelected
                ? Border.all(color: c.primary, width: theme.borders.thin)
                : null,
          ),
          child: Text(
            '${day.day}',
            style: theme.typography.caption.copyWith(
              fontSize: 12.5,
              fontWeight: isSelected || isToday
                  ? FontWeight.w700
                  : FontWeight.w400,
              color: disabled
                  ? c.textDisabled
                  : (isSelected
                        ? c.primaryFg
                        : (inMonth ? c.text : c.textMuted.withValues(alpha: 0.55))),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavIconButton extends StatelessWidget {
  const _NavIconButton({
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
            width: 28,
            height: 28,
            child: Center(
              child: PiIcon(icon, size: 14, color: theme.colors.textSecondary),
            ),
          ),
        ),
      ),
    );
  }
}
