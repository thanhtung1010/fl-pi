import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Size options for [PiCheckbox] and [PiCheckboxGroup].
enum PiCheckboxSize {
  /// The sm option for [PiCheckboxSize].
  sm(16, 12),

  /// The md option for [PiCheckboxSize].
  md(20, 14);

  /// Creates a [PiCheckboxSize].
  const PiCheckboxSize(this.boxSize, this.iconSize);

  /// The box size configuration value.
  final double boxSize;

  /// The icon size configuration value.
  final double iconSize;
}

/// Option descriptor for [PiCheckboxGroup].
@immutable
class PiCheckboxOption<T> {
  /// Creates a [PiCheckboxOption].
  const PiCheckboxOption({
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

/// Checkbox primitive supporting checked, unchecked, and indeterminate states,
/// keyboard activation, and high-contrast focus ring.
class PiCheckbox extends StatefulWidget {
  /// Creates a [PiCheckbox].
  const PiCheckbox({
    super.key,
    required this.checked,
    required this.onChanged,
    this.indeterminate = false,
    this.label,
    this.description,
    this.size = PiCheckboxSize.md,
    this.disabled = false,
    this.hasError = false,
  });

  /// Whether checked is enabled.
  final bool checked;

  /// Callback invoked whenever the value changes.
  final ValueChanged<bool>? onChanged;

  /// Whether indeterminate is enabled.
  final bool indeterminate;

  /// Display text label.
  final String? label;

  /// Supporting descriptive copy.
  final String? description;

  /// Visual control size variant.
  final PiCheckboxSize size;

  /// Whether disabled is enabled.
  final bool disabled;

  /// Whether this entry has error.
  final bool hasError;

  @override
  State<PiCheckbox> createState() => _PiCheckboxState();
}

class _PiCheckboxState extends State<PiCheckbox> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  void _toggle() {
    if (!widget.disabled) {
      widget.onChanged?.call(!widget.checked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final bool interactive = !widget.disabled && widget.onChanged != null;
    final bool isActive = widget.checked || widget.indeterminate;

    final Color bg;
    final Color border;
    final Color iconColor;

    if (widget.disabled) {
      bg = isActive ? c.bgMuted : c.bgDisabled;
      border = c.border;
      iconColor = c.textDisabled;
    } else if (widget.hasError) {
      bg = isActive ? c.error : c.errorBg;
      border = c.error;
      iconColor = c.primaryFg;
    } else if (isActive) {
      bg = _hovered ? c.primaryHover : c.primary;
      border = _hovered ? c.primaryHover : c.primary;
      iconColor = c.primaryFg;
    } else {
      bg = _hovered ? c.surfaceHover : c.surface;
      border = _hovered ? c.borderHover : c.borderStrong;
      iconColor = c.primaryFg;
    }

    final double radius = theme.isPixel
        ? 0
        : (widget.size == PiCheckboxSize.sm ? theme.radii.xs : theme.radii.sm);

    return Semantics(
      checked: widget.checked,
      mixed: widget.indeterminate,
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
              _toggle();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: interactive ? _toggle : null,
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
                    width: widget.size.boxSize,
                    height: widget.size.boxSize,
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
                      scale: isActive ? 1.0 : 0.0,
                      duration: theme.motion.fast,
                      curve: theme.motion.easeOut,
                      child: AnimatedOpacity(
                        opacity: isActive ? 1.0 : 0.0,
                        duration: theme.motion.fast,
                        curve: theme.motion.easeOut,
                        child: PiIcon(
                          widget.indeterminate ? PiIcons.minus : PiIcons.check,
                          size: widget.size.iconSize,
                          color: iconColor,
                          strokeWidth: 2.8,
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
                            fontSize: widget.size == PiCheckboxSize.sm
                                ? 13
                                : 14,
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

/// Group of [PiCheckbox] controls bound to a set/list of values.
class PiCheckboxGroup<T> extends StatelessWidget {
  /// Creates a [PiCheckboxGroup].
  const PiCheckboxGroup({
    super.key,
    required this.options,
    required this.values,
    required this.onChanged,
    this.direction = Axis.horizontal,
    this.size = PiCheckboxSize.md,
    this.disabled = false,
  });

  /// Selectable option descriptors.
  final List<PiCheckboxOption<T>> options;

  /// Current list of selected values.
  final List<T> values;

  /// Callback invoked whenever the value changes.
  final ValueChanged<List<T>> onChanged;

  /// Primary layout axis direction.
  final Axis direction;

  /// Visual control size variant.
  final PiCheckboxSize size;

  /// Whether disabled is enabled.
  final bool disabled;

  void _handleItemChange(T itemValue, bool nextChecked) {
    final List<T> next = List<T>.from(values);
    if (nextChecked) {
      if (!next.contains(itemValue)) {
        next.add(itemValue);
      }
    } else {
      next.remove(itemValue);
    }
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> items = <Widget>[
      for (final PiCheckboxOption<T> opt in options)
        PiCheckbox(
          checked: values.contains(opt.value),
          label: opt.label,
          description: opt.description,
          size: size,
          disabled: disabled || opt.disabled,
          onChanged: (bool checked) => _handleItemChange(opt.value, checked),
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
