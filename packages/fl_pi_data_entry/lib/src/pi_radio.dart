import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_segmented.dart';

/// Display mode for [PiRadioGroup].
enum PiRadioGroupStyle {
  /// The standard option for [PiRadioGroupStyle].
  standard,

  /// The button option for [PiRadioGroupStyle].
  button,
}

/// Option descriptor for [PiRadioGroup].
@immutable
class PiRadioOption<T> {
  /// Creates a [PiRadioOption].
  const PiRadioOption({
    required this.value,
    required this.label,
    this.description,
    this.disabled = false,
  });

  /// Current value represented by this control or item.
  final T value;

  /// Display text label.
  final String label;

  /// Supporting descriptive copy.
  final String? description;

  /// Whether disabled is enabled.
  final bool disabled;
}

/// Radio button primitive with keyboard focus ring and preset parity.
class PiRadio<T> extends StatefulWidget {
  /// Creates a [PiRadio].
  const PiRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.label,
    this.description,
    this.disabled = false,
  });

  /// Current value represented by this control or item.
  final T value;

  /// The group value configuration value.
  final T? groupValue;

  /// Callback invoked whenever the value changes.
  final ValueChanged<T>? onChanged;

  /// Display text label.
  final String? label;

  /// Supporting descriptive copy.
  final String? description;

  /// Whether disabled is enabled.
  final bool disabled;

  /// Whether this widget is selected.
  bool get isSelected => value == groupValue;

  @override
  State<PiRadio<T>> createState() => _PiRadioState<T>();
}

class _PiRadioState<T> extends State<PiRadio<T>> {
  bool _hovered = false;
  bool _pressed = false;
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
        : (selected
              ? (_hovered ? c.primaryHover : c.primary)
              : (_hovered ? c.surfaceHover : c.surface));
    final Color border = widget.disabled
        ? c.border
        : (selected
              ? (_hovered ? c.primaryHover : c.primary)
              : (_hovered ? c.borderHover : c.borderStrong));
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
          onTapDown: interactive
              ? (_) => setState(() => _pressed = true)
              : null,
          onTapUp: interactive ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: interactive
              ? () => setState(() => _pressed = false)
              : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: widget.description != null
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.only(
                  top: widget.description != null ? 2 : 0,
                ),
                child: AnimatedScale(
                  scale: _pressed && interactive && !theme.isPixel ? 0.92 : 1.0,
                  duration: theme.motion.fast,
                  curve: theme.motion.easeOut,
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
                      child: AnimatedOpacity(
                        opacity: selected ? 1.0 : 0.0,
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
                ),
              ),
              if (widget.label != null ||
                  widget.description != null) ...<Widget>[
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
                            color: widget.disabled
                                ? c.textDisabled
                                : c.textMuted,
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
  /// Creates a [PiRadioGroup].
  const PiRadioGroup({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.direction = Axis.horizontal,
    this.style = PiRadioGroupStyle.standard,
    this.disabled = false,
  });

  /// Selectable option descriptors.
  final List<PiRadioOption<T>> options;

  /// Current value represented by this control or item.
  final T? value;

  /// Callback invoked whenever the value changes.
  final ValueChanged<T> onChanged;

  /// Primary layout axis direction.
  final Axis direction;

  /// The style configuration value.
  final PiRadioGroupStyle style;

  /// Whether disabled is enabled.
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    if (style == PiRadioGroupStyle.button) {
      return PiSegmented<T>(
        value: value,
        onChanged: onChanged,
        size: PiSegmentedSize.sm,
        disabled: disabled,
        options: <PiSegmentedOption<T>>[
          for (final PiRadioOption<T> opt in options)
            PiSegmentedOption<T>(
              value: opt.value,
              label: opt.label,
              disabled: opt.disabled,
            ),
        ],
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

    return Wrap(spacing: 20, runSpacing: 10, children: items);
  }
}
