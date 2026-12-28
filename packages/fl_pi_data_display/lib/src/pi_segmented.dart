import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Size presets for [PiSegmented].
enum PiSegmentedSize {
  sm,
  md,
}

/// Option descriptor for [PiSegmented].
@immutable
class PiSegmentedOption<T> {
  const PiSegmentedOption({
    required this.value,
    required this.label,
    this.icon,
    this.disabled = false,
  });

  final T value;
  final String label;
  final PiIconData? icon;
  final bool disabled;
}

/// Compact segmented control mirroring `@ng-pi`'s `pi-segmented` with
/// optional full-width [block] layout, icons, keyboard activation, and
/// Modern/Pixel theme parity.
class PiSegmented<T> extends StatelessWidget {
  const PiSegmented({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.size = PiSegmentedSize.md,
    this.block = false,
    this.disabled = false,
  });

  final List<PiSegmentedOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final PiSegmentedSize size;
  final bool block;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    final double height = size == PiSegmentedSize.sm
        ? theme.densityMetrics.controlSm
        : theme.densityMetrics.controlMd;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSubtle,
        borderRadius: BorderRadius.circular(theme.radii.md),
        border: Border.all(
          color: theme.isPixel ? c.borderStrong : c.border,
          width: theme.borders.thin,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Row(
          mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
          children: <Widget>[
            for (final PiSegmentedOption<T> opt in options)
              if (block)
                Expanded(
                  child: _PiSegmentedItem<T>(
                    option: opt,
                    selected: opt.value == value,
                    disabled: disabled || opt.disabled,
                    size: size,
                    height: (height - 6).clamp(24.0, double.infinity),
                    centered: true,
                    onTap: () => onChanged(opt.value),
                  ),
                )
              else
                _PiSegmentedItem<T>(
                  option: opt,
                  selected: opt.value == value,
                  disabled: disabled || opt.disabled,
                  size: size,
                  height: (height - 6).clamp(24.0, double.infinity),
                  centered: false,
                  onTap: () => onChanged(opt.value),
                ),
          ],
        ),
      ),
    );
  }
}

class _PiSegmentedItem<T> extends StatefulWidget {
  const _PiSegmentedItem({
    required this.option,
    required this.selected,
    required this.disabled,
    required this.size,
    required this.height,
    required this.centered,
    required this.onTap,
  });

  final PiSegmentedOption<T> option;
  final bool selected;
  final bool disabled;
  final PiSegmentedSize size;
  final double height;
  final bool centered;
  final VoidCallback onTap;

  @override
  State<_PiSegmentedItem<T>> createState() => _PiSegmentedItemState<T>();
}

class _PiSegmentedItemState<T> extends State<_PiSegmentedItem<T>> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final bool interactive = !widget.disabled;

    final Color fg = widget.disabled
        ? c.textDisabled
        : (widget.selected
            ? c.primary
            : (_hovered ? c.text : c.textSecondary));

    final Color bg = widget.selected
        ? c.surface
        : (_hovered && interactive
            ? c.surfaceHover
            : c.surface.withValues(alpha: 0));

    final double fontSize = widget.size == PiSegmentedSize.sm ? 12 : 13;
    final double iconSize = widget.size == PiSegmentedSize.sm ? 13 : 14;

    return Semantics(
      button: true,
      selected: widget.selected,
      enabled: interactive,
      label: widget.option.label,
      child: FocusableActionDetector(
        enabled: interactive,
        mouseCursor: interactive
            ? SystemMouseCursors.click
            : SystemMouseCursors.forbidden,
        onShowHoverHighlight: (bool hovered) {
          if (_hovered != hovered) {
            setState(() => _hovered = hovered);
          }
        },
        onShowFocusHighlight: (bool focused) {
          if (_focused != focused) {
            setState(() => _focused = focused);
          }
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              if (interactive) {
                widget.onTap();
              }
              return null;
            },
          ),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) {
              if (interactive) {
                widget.onTap();
              }
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: interactive ? widget.onTap : null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(theme.radii.sm),
              border: _focused
                  ? Border.all(
                      color: c.primary,
                      width: theme.borders.focusRingWidth,
                    )
                  : (widget.selected && theme.isPixel
                      ? Border.all(
                          color: c.borderStrong,
                          width: theme.borders.thin,
                        )
                      : null),
              boxShadow:
                  widget.selected ? theme.shadows.sm : const <BoxShadow>[],
            ),
            child: SizedBox(
              height: widget.height,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.centered ? 6 : 10,
                ),
                child: Row(
                  mainAxisSize:
                      widget.centered ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    if (widget.option.icon != null) ...<Widget>[
                      PiIcon(widget.option.icon!, size: iconSize, color: fg),
                      const SizedBox(width: 4),
                    ],
                    Flexible(
                      child: Text(
                        widget.option.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textHeightBehavior: piNormalizedTextHeightBehavior,
                        style: theme.typography.caption.copyWith(
                          fontSize: fontSize,
                          fontWeight: widget.selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: fg,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
