import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Display mode for [PiRadioGroup].
enum PiRadioGroupStyle {
  standard,
  button,
}

/// Option descriptor for [PiRadioGroup].
@immutable
class PiRadioOption<T> {
  const PiRadioOption({
    required this.value,
    required this.label,
    this.description,
    this.disabled = false,
  });

  final T value;
  final String label;
  final String? description;
  final bool disabled;
}

/// Radio button primitive with keyboard focus ring and preset parity.
class PiRadio<T> extends StatefulWidget {
  const PiRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.label,
    this.description,
    this.disabled = false,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T>? onChanged;
  final String? label;
  final String? description;
  final bool disabled;

  bool get isSelected => value == groupValue;

  @override
  State<PiRadio<T>> createState() => _PiRadioState<T>();
}

class _PiRadioState<T> extends State<PiRadio<T>> {
  bool _hovered = false;
  bool _focused = false;

  void _select() {
    if (!widget.disabled) {
      widget.onChanged?.call(widget.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final bool interactive = !widget.disabled && widget.onChanged != null;
    final bool selected = widget.isSelected;

    final Color bg = widget.disabled
        ? (selected ? c.bgMuted : c.bgDisabled)
        : (selected ? c.primary : c.surface);
    final Color border = widget.disabled
        ? c.border
        : (selected ? c.primary : (_hovered ? c.borderHover : c.borderStrong));
    final Color dotColor = widget.disabled ? c.textDisabled : c.primaryFg;

    final double radius = theme.isPixel ? 0 : theme.radii.full;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      enabled: interactive,
      label: widget.label,
      child: FocusableActionDetector(
        enabled: interactive,
        mouseCursor: interactive
            ? SystemMouseCursors.click
            : SystemMouseCursors.forbidden,
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _select();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: interactive ? _select : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: widget.description != null
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.only(top: widget.description != null ? 2 : 0),
                child: AnimatedContainer(
                  duration: theme.motion.fast,
                  curve: theme.motion.easeOut,
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(radius),
                    border: Border.all(
                      color: border,
                      width: theme.isPixel ? theme.borders.thin : 1.5,
                    ),
                    boxShadow: _focused && interactive
                        ? <BoxShadow>[
                            BoxShadow(
                              color: c.primary.withValues(alpha: 0.28),
                              spreadRadius: 2,
                            ),
                          ]
                        : const <BoxShadow>[],
                  ),
                  child: AnimatedScale(
                    scale: selected ? 1.0 : 0.0,
                    duration: theme.motion.fast,
                    curve: theme.motion.easeOut,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: dotColor,
                        borderRadius: BorderRadius.circular(radius),
                      ),
                    ),
                  ),
                ),
              ),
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

/// Group of mutually exclusive [PiRadio] controls or segmented radio buttons.
class PiRadioGroup<T> extends StatelessWidget {
  const PiRadioGroup({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.direction = Axis.horizontal,
    this.style = PiRadioGroupStyle.standard,
    this.disabled = false,
  });

  final List<PiRadioOption<T>> options;
  final T? value;
  final ValueChanged<T> onChanged;
  final Axis direction;
  final PiRadioGroupStyle style;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    if (style == PiRadioGroupStyle.button) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: c.bgSubtle,
          borderRadius: BorderRadius.circular(theme.radii.md),
          border: Border.all(
            color: c.border,
            width: theme.borders.thin,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Wrap(
            spacing: 4,
            runSpacing: 4,
            children: <Widget>[
              for (final PiRadioOption<T> opt in options)
                PiButton(
                  label: opt.label,
                  size: PiButtonSize.sm,
                  disabled: disabled || opt.disabled,
                  variant: value == opt.value
                      ? PiButtonVariant.primary
                      : PiButtonVariant.ghost,
                  onPressed: () => onChanged(opt.value),
                ),
            ],
          ),
        ),
      );
    }

    final List<Widget> items = <Widget>[
      for (final PiRadioOption<T> opt in options)
        PiRadio<T>(
          value: opt.value,
          groupValue: value,
          label: opt.label,
          description: opt.description,
          disabled: disabled || opt.disabled,
          onChanged: onChanged,
        ),
    ];

    if (direction == Axis.vertical) {
      return PiSpace(
        direction: Axis.vertical,
        spacing: 10,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items,
      );
    }

    return Wrap(
      spacing: 20,
      runSpacing: 10,
      children: items,
    );
  }
}
