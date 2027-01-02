import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_color_picker_constants.dart';
import 'pi_input.dart';

/// Pure-Flutter color picker control with exact `40px` `md` trigger height,
/// swatch preview, hex readout, and popover preset grid + hex input.
class PiColorPicker extends StatefulWidget {
  /// Creates a [PiColorPicker].
  const PiColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.presets = piDefaultColorSwatches,
    this.label,
    this.hintText,
    this.errorText,
    this.size = PiInputSize.md,
    this.disabled = false,
  });

  /// Currently selected [Color].
  final Color value;

  /// Callback invoked whenever a new color is selected.
  final ValueChanged<Color> onChanged;

  /// Preset swatch palette rendered inside the popover.
  final List<Color> presets;

  /// Optional field label rendered above the control.
  final String? label;

  /// Optional helper caption rendered below the control.
  final String? hintText;

  /// Optional error message rendered below the control.
  final String? errorText;

  /// Control height variant (`sm: 32`, `md: 40`, `lg: 44`).
  final PiInputSize size;

  /// Whether interaction is disabled.
  final bool disabled;

  @override
  State<PiColorPicker> createState() => _PiColorPickerState();
}

class _PiColorPickerState extends State<PiColorPicker> {
  late final TextEditingController _hexController;
  bool _open = false;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _hexController = TextEditingController(text: _formatHex(widget.value));
  }

  @override
  void didUpdateWidget(PiColorPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      final String formatted = _formatHex(widget.value);
      if (_hexController.text != formatted) {
        _hexController.text = formatted;
      }
    }
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  String _formatHex(Color color) {
    final int r = (color.r * 255.0).round().clamp(0, 255);
    final int g = (color.g * 255.0).round().clamp(0, 255);
    final int b = (color.b * 255.0).round().clamp(0, 255);
    return '#${r.toRadixString(16).padLeft(2, '0')}'
            '${g.toRadixString(16).padLeft(2, '0')}'
            '${b.toRadixString(16).padLeft(2, '0')}'
        .toUpperCase();
  }

  Color? _parseHex(String raw) {
    final Match? match = piHexColorPattern.firstMatch(raw.trim());
    if (match == null) {
      return null;
    }
    final int rgb = int.parse(match.group(1)!, radix: 16);
    return Color(0xFF000000 | rgb);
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
        widget.errorText != null && widget.errorText!.isNotEmpty;
    final String hexLabel = _formatHex(widget.value);

    final Widget trigger = MouseRegion(
      cursor: widget.disabled
          ? SystemMouseCursors.forbidden
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.disabled ? null : () => setState(() => _open = !_open),
        child: AnimatedContainer(
          duration: motion.fast,
          curve: PiMotion.easeStandard,
          constraints: BoxConstraints(minHeight: height, maxHeight: height),
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: PiSpacing.md),
          decoration: BoxDecoration(
            color: widget.disabled ? c.bgDisabled : c.surface,
            borderRadius: BorderRadius.circular(theme.radii.md),
            border: Border.all(
              color: widget.disabled
                  ? c.border
                  : (hasError
                        ? c.error
                        : (_open
                              ? c.primary
                              : (_hovered ? c.borderHover : c.borderStrong))),
              width: theme.borders.thin,
            ),
            boxShadow: _open && !widget.disabled && !theme.isPixel
                ? <BoxShadow>[
                    BoxShadow(
                      color: c.primary.withValues(alpha: 0.22),
                      spreadRadius: 2,
                    ),
                  ]
                : const <BoxShadow>[],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: widget.value,
                  borderRadius: BorderRadius.circular(theme.radii.xs),
                  border: Border.all(
                    color: c.borderStrong,
                    width: theme.borders.thin,
                  ),
                ),
              ),
              const SizedBox(width: PiSpacing.sm),
              Expanded(
                child: Text(
                  hexLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textHeightBehavior: piNormalizedTextHeightBehavior,
                  style: theme.typography.code.copyWith(
                    fontSize: widget.size == PiInputSize.sm ? 12.5 : 13.5,
                    color: widget.disabled ? c.textDisabled : c.text,
                  ),
                ),
              ),
              const SizedBox(width: PiSpacing.sm),
              PiIcon(PiIcons.palette, size: 15, color: c.textMuted),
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
                return Container(
                  width: 232,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(theme.radii.lg),
                    border: Border.all(
                      color: c.borderStrong,
                      width: theme.borders.thin,
                    ),
                    boxShadow: theme.shadows.lg,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          for (final Color swatch in widget.presets)
                            Semantics(
                              button: true,
                              label: 'Select color ${_formatHex(swatch)}',
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: () {
                                    widget.onChanged(swatch);
                                    setState(() => _open = false);
                                  },
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: swatch,
                                      borderRadius: BorderRadius.circular(
                                        theme.radii.sm,
                                      ),
                                      border: Border.all(
                                        color: swatch == widget.value
                                            ? c.primary
                                            : c.borderStrong,
                                        width: swatch == widget.value
                                            ? theme.borders.focusRingWidth
                                            : theme.borders.thin,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      PiInput(
                        controller: _hexController,
                        size: PiInputSize.sm,
                        placeholder: '#6622CC',
                        onSubmitted: (String text) {
                          final Color? parsed = _parseHex(text);
                          if (parsed != null) {
                            widget.onChanged(parsed);
                            setState(() => _open = false);
                          }
                        },
                      ),
                    ],
                  ),
                );
              },
          child: trigger,
        ),
        if (hasError ||
            (widget.hintText != null &&
                widget.hintText!.isNotEmpty)) ...<Widget>[
          SizedBox(height: theme.spacing(1)),
          Text(
            hasError ? widget.errorText! : widget.hintText!,
            textHeightBehavior: piNormalizedTextHeightBehavior,
            style: theme.typography.caption.copyWith(
              color: hasError ? c.errorText : c.textMuted,
            ),
          ),
        ],
      ],
    );
  }
}
