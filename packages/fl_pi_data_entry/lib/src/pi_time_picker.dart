import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_input.dart';

/// Pure-Flutter time picker control emitting full ISO 8601 timestamps
/// (`YYYY-MM-DDTHH:mm:ss±HH:mm`) by default while keeping visible input text
/// readable (`HH:mm` or `HH:mm:ss`).
class PiTimePicker extends StatefulWidget {
  /// Creates a [PiTimePicker].
  const PiTimePicker({
    super.key,
    this.value,
    this.onChanged,
    this.valueFormat = PiDateValueFormat.iso,
    this.showSeconds = false,
    this.hourStep = 1,
    this.minuteStep = 1,
    this.secondStep = 1,
    this.allowClear = true,
    this.label,
    this.placeholder = 'HH:mm',
    this.hintText,
    this.errorText,
    this.size = PiInputSize.md,
    this.status = PiInputStatus.standard,
    this.disabled = false,
    this.readOnly = false,
  });

  /// Current time value as ISO 8601 (`YYYY-MM-DDTHH:mm:ss±HH:mm`) or `HH:mm(:ss)?`.
  final String? value;

  /// Callback invoked when the time is confirmed or cleared.
  final ValueChanged<String?>? onChanged;

  /// Output string format (defaults to [PiDateValueFormat.iso]).
  /// When [PiDateValueFormat.date] is passed, emits `HH:mm` / `HH:mm:ss`.
  final PiDateValueFormat valueFormat;

  /// Whether seconds are displayed and selectable.
  final bool showSeconds;

  /// Increment step for hours (default `1`).
  final int hourStep;

  /// Increment step for minutes (default `1`).
  final int minuteStep;

  /// Increment step for seconds (default `1`).
  final int secondStep;

  /// Whether a clear button is displayed when a time is selected.
  final bool allowClear;

  /// Optional field label rendered above the control.
  final String? label;

  /// Placeholder text displayed when empty.
  final String placeholder;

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

  /// Whether interaction is blocked while maintaining contrast.
  final bool readOnly;

  @override
  State<PiTimePicker> createState() => _PiTimePickerState();
}

class _PiTimePickerState extends State<PiTimePicker> {
  bool _open = false;
  bool _hovered = false;
  late int _draftHour;
  late int _draftMinute;
  late int _draftSecond;

  bool get _isInteractive => !widget.disabled && !widget.readOnly;

  @override
  void initState() {
    super.initState();
    _syncDraftFromValue();
  }

  @override
  void didUpdateWidget(PiTimePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _syncDraftFromValue();
    }
  }

  void _syncDraftFromValue() {
    final DateTime? parsed = parseIsoOrTime(widget.value);
    final DateTime base = parsed ?? DateTime.now();
    _draftHour = base.hour;
    _draftMinute = base.minute;
    _draftSecond = base.second;
  }

  String _formatOutput(DateTime dt) {
    if (widget.valueFormat == PiDateValueFormat.iso) {
      return formatIsoWithOffset(dt);
    }
    return formatTimeDisplay(
      dt.hour,
      dt.minute,
      second: dt.second,
      showSeconds: widget.showSeconds,
    );
  }

  void _confirm({DateTime? overrideDate}) {
    if (!_isInteractive) {
      return;
    }
    final DateTime? existing = parseIsoOrTime(widget.value);
    final DateTime anchor = overrideDate ?? existing ?? DateTime.now();
    final DateTime resolved = overrideDate ??
        DateTime(
          anchor.year,
          anchor.month,
          anchor.day,
          _draftHour,
          _draftMinute,
          widget.showSeconds ? _draftSecond : 0,
        );
    setState(() {
      _draftHour = resolved.hour;
      _draftMinute = resolved.minute;
      _draftSecond = resolved.second;
      _open = false;
    });
    widget.onChanged?.call(_formatOutput(resolved));
  }

  void _clear() {
    if (!_isInteractive) {
      return;
    }
    setState(() => _open = false);
    widget.onChanged?.call(null);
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

    final DateTime? parsed = parseIsoOrTime(widget.value);
    final String display = parsed != null
        ? formatTimeDisplay(
            parsed.hour,
            parsed.minute,
            second: parsed.second,
            showSeconds: widget.showSeconds,
          )
        : '';

    final bool hasError =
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
                    : (_open
                          ? c.primary
                          : (_hovered ? c.borderHover : c.borderStrong))));

    final Widget trigger = MouseRegion(
      cursor: widget.disabled
          ? SystemMouseCursors.forbidden
          : (widget.readOnly
                ? SystemMouseCursors.basic
                : SystemMouseCursors.click),
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _isInteractive
            ? () {
                _syncDraftFromValue();
                setState(() => _open = !_open);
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
              width: _open && !widget.disabled && theme.isPixel
                  ? theme.borders.focusRingWidth
                  : theme.borders.thin,
            ),
            boxShadow: _open && !widget.disabled && !theme.isPixel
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
                PiIcons.clock,
                size: 15,
                color: widget.disabled ? c.textDisabled : c.textMuted,
              ),
              const SizedBox(width: PiSpacing.sm),
              Expanded(
                child: Text(
                  display.isNotEmpty ? display : widget.placeholder,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textHeightBehavior: piNormalizedTextHeightBehavior,
                  style: theme.typography.body.copyWith(
                    fontSize: widget.size == PiInputSize.sm ? 13 : 14,
                    color: display.isNotEmpty
                        ? (widget.disabled ? c.textDisabled : c.text)
                        : c.textMuted,
                  ),
                ),
              ),
              if (widget.allowClear &&
                  _isInteractive &&
                  display.isNotEmpty) ...<Widget>[
                const SizedBox(width: PiSpacing.xs),
                Semantics(
                  button: true,
                  label: 'Clear time',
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
                return _buildTimePanel(overlayContext);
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

  Widget _buildTimePanel(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final int hStep = widget.hourStep < 1 ? 1 : widget.hourStep;
    final int mStep = widget.minuteStep < 1 ? 1 : widget.minuteStep;
    final int sStep = widget.secondStep < 1 ? 1 : widget.secondStep;

    final List<int> hours = <int>[for (int h = 0; h < 24; h += hStep) h];
    final List<int> minutes = <int>[for (int m = 0; m < 60; m += mStep) m];
    final List<int> seconds = <int>[for (int s = 0; s < 60; s += sStep) s];

    return Container(
      width: widget.showSeconds ? 240 : 188,
      padding: const EdgeInsets.all(10),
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
          SizedBox(
            height: 200,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _buildColumn(
                    theme: theme,
                    header: 'HH',
                    values: hours,
                    selected: _draftHour,
                    onSelect: (int v) => setState(() => _draftHour = v),
                  ),
                ),
                Container(width: theme.borders.thin, color: c.border),
                Expanded(
                  child: _buildColumn(
                    theme: theme,
                    header: 'MM',
                    values: minutes,
                    selected: _draftMinute,
                    onSelect: (int v) => setState(() => _draftMinute = v),
                  ),
                ),
                if (widget.showSeconds) ...<Widget>[
                  Container(width: theme.borders.thin, color: c.border),
                  Expanded(
                    child: _buildColumn(
                      theme: theme,
                      header: 'SS',
                      values: seconds,
                      selected: _draftSecond,
                      onSelect: (int v) => setState(() => _draftSecond = v),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          const PiDivider(),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              PiButton(
                label: 'Now',
                size: PiButtonSize.sm,
                variant: PiButtonVariant.ghost,
                onPressed: () => _confirm(overrideDate: DateTime.now()),
              ),
              PiButton(
                label: 'OK',
                size: PiButtonSize.sm,
                variant: PiButtonVariant.primary,
                onPressed: _confirm,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildColumn({
    required PiTheme theme,
    required String header,
    required List<int> values,
    required int selected,
    required ValueChanged<int> onSelect,
  }) {
    final PiColorPalette c = theme.colors;
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            header,
            style: theme.typography.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: c.textMuted,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            itemExtent: 32,
            itemCount: values.length,
            itemBuilder: (BuildContext ctx, int idx) {
              final int val = values[idx];
              final bool isSelected = val == selected;
              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(val),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? c.bgSelected
                          : c.surface.withValues(alpha: 0),
                      borderRadius: BorderRadius.circular(theme.radii.sm),
                    ),
                    child: Text(
                      val.toString().padLeft(2, '0'),
                      style: theme.typography.code.copyWith(
                        fontSize: 12.5,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: isSelected ? c.primary : c.text,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
