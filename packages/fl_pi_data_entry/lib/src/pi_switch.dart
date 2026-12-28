import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Size options for [PiSwitch], matching `@ng-pi`.
enum PiSwitchSize {
  sm(36, 20, 16, 10),
  md(44, 24, 20, 12);

  const PiSwitchSize(
    this.trackWidth,
    this.trackHeight,
    this.thumbSize,
    this.spinnerSize,
  );

  final double trackWidth;
  final double trackHeight;
  final double thumbSize;
  final double spinnerSize;
}

/// Toggle switch primitive with smooth thumb motion, optional inner labels,
/// loading spinner state, and keyboard Space/Enter toggle.
class PiSwitch extends StatefulWidget {
  const PiSwitch({
    super.key,
    required this.checked,
    required this.onChanged,
    this.size = PiSwitchSize.md,
    this.label,
    this.description,
    this.checkedLabel,
    this.uncheckedLabel,
    this.disabled = false,
    this.loading = false,
  });

  final bool checked;
  final ValueChanged<bool>? onChanged;
  final PiSwitchSize size;
  final String? label;
  final String? description;
  final String? checkedLabel;
  final String? uncheckedLabel;
  final bool disabled;
  final bool loading;

  @override
  State<PiSwitch> createState() => _PiSwitchState();
}

class _PiSwitchState extends State<PiSwitch> {
  bool _focused = false;

  bool get _interactive =>
      !widget.disabled && !widget.loading && widget.onChanged != null;

  void _toggle() {
    if (_interactive) {
      widget.onChanged?.call(!widget.checked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final bool hasInnerLabels =
        (widget.checkedLabel != null && widget.checkedLabel!.isNotEmpty) ||
            (widget.uncheckedLabel != null &&
                widget.uncheckedLabel!.isNotEmpty);

    final double width =
        hasInnerLabels ? widget.size.trackWidth + 12 : widget.size.trackWidth;
    final double height = widget.size.trackHeight;
    final double radius = theme.isPixel ? 0 : theme.radii.full;

    final Color trackColor = widget.disabled
        ? (widget.checked ? c.primary.withValues(alpha: 0.4) : c.bgDisabled)
        : (widget.checked ? c.primary : c.bgMuted);
    final Color borderColor =
        widget.checked ? trackColor : (widget.disabled ? c.border : c.borderStrong);

    final PiMotionTokens motion = theme.motion;

    final Widget track = AnimatedOpacity(
      duration: motion.fast,
      curve: motion.easeOut,
      opacity: widget.loading ? 0.8 : 1,
      child: AnimatedContainer(
        duration: motion.normal,
        curve: motion.easeInOut,
        width: width,
        height: height,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: trackColor,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: borderColor,
            width: theme.borders.thin,
          ),
          boxShadow: _focused && _interactive
              ? <BoxShadow>[
                  BoxShadow(
                    color: c.primary.withValues(alpha: 0.28),
                    spreadRadius: 2,
                  ),
                ]
              : const <BoxShadow>[],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            if (hasInnerLabels)
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: AnimatedAlign(
                    duration: motion.normal,
                    curve: motion.easeOut,
                    alignment: widget.checked
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: Text(
                      widget.checked
                          ? (widget.checkedLabel ?? '')
                          : (widget.uncheckedLabel ?? ''),
                      textHeightBehavior: piNormalizedTextHeightBehavior,
                      style: theme.typography.caption.copyWith(
                        fontSize: 9.5,
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: widget.checked ? c.primaryFg : c.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            AnimatedAlign(
              duration: motion.normal,
              curve: motion.easeInOut,
              alignment:
                  widget.checked ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: widget.size.thumbSize - 2,
                height: widget.size.thumbSize - 2,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(radius),
                  boxShadow: theme.shadows.sm,
                ),
                child: widget.loading
                    ? PiSpinner(
                        pixelSize: widget.size.spinnerSize,
                        color: c.primary,
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );

    return Semantics(
      toggled: widget.checked,
      enabled: _interactive,
      label: widget.label,
      child: FocusableActionDetector(
        enabled: _interactive,
        mouseCursor: widget.loading
            ? SystemMouseCursors.wait
            : (_interactive
                ? SystemMouseCursors.click
                : SystemMouseCursors.forbidden),
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _toggle();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _interactive ? _toggle : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: widget.description != null
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: <Widget>[
              track,
              if (widget.label != null || widget.description != null) ...<Widget>[
                const SizedBox(width: PiSpacing.sm),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (widget.label != null)
                        Text(
                          widget.label!,
                          textHeightBehavior: piNormalizedTextHeightBehavior,
                          style: theme.typography.body.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: widget.disabled ? c.textDisabled : c.text,
                          ),
                        ),
                      if (widget.description != null)
                        Text(
                          widget.description!,
                          textHeightBehavior: piNormalizedTextHeightBehavior,
                          style: theme.typography.caption.copyWith(
                            color: widget.disabled ? c.textDisabled : c.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
