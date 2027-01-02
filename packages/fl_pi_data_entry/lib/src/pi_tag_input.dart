import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pi_input.dart';

/// Multi-tag token input control enforcing `minHeight: 40.0` (`md`) with
/// wrapping removable chips and Enter / comma submission.
class PiTagInput extends StatefulWidget {
  /// Creates a [PiTagInput].
  const PiTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.label,
    this.placeholder = 'Add tag and press Enter...',
    this.hintText,
    this.errorText,
    this.maxTags,
    this.allowDuplicates = false,
    this.size = PiInputSize.md,
    this.disabled = false,
    this.readOnly = false,
  });

  /// Current list of entered tags.
  final List<String> values;

  /// Callback invoked whenever a tag is added or removed.
  final ValueChanged<List<String>> onChanged;

  /// Optional field label rendered above the control.
  final String? label;

  /// Placeholder text displayed when empty.
  final String placeholder;

  /// Optional helper caption below the control.
  final String? hintText;

  /// Optional validation error message below the control.
  final String? errorText;

  /// Optional maximum tag count.
  final int? maxTags;

  /// Whether duplicate tag strings are permitted.
  final bool allowDuplicates;

  /// Minimum height variant (`sm: 32`, `md: 40`, `lg: 44`).
  final PiInputSize size;

  /// Whether interaction is disabled.
  final bool disabled;

  /// Whether editing is blocked while keeping contrast.
  final bool readOnly;

  @override
  State<PiTagInput> createState() => _PiTagInputState();
}

class _PiTagInputState extends State<PiTagInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;
  bool _hovered = false;

  bool get _isInteractive => !widget.disabled && !widget.readOnly;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  void _addTag(String raw) {
    if (!_isInteractive) {
      return;
    }
    final String tag = raw.trim();
    if (tag.isEmpty) {
      return;
    }
    if (widget.maxTags != null && widget.values.length >= widget.maxTags!) {
      return;
    }
    if (!widget.allowDuplicates && widget.values.contains(tag)) {
      _controller.clear();
      return;
    }
    _controller.clear();
    widget.onChanged(<String>[...widget.values, tag]);
  }

  void _removeTag(int index) {
    if (!_isInteractive) {
      return;
    }
    final List<String> next = List<String>.from(widget.values)
      ..removeAt(index);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiMotionTokens motion = theme.motion.resolved(context);

    final double minHeight = switch (widget.size) {
      PiInputSize.sm => theme.densityMetrics.controlSm,
      PiInputSize.md => theme.densityMetrics.inputHeight,
      PiInputSize.lg => theme.densityMetrics.controlLg,
    };

    final bool hasError =
        widget.errorText != null && widget.errorText!.isNotEmpty;
    final Color borderColor = widget.disabled
        ? c.border
        : (hasError
              ? c.error
              : (_focused
                    ? c.primary
                    : (_hovered ? c.borderHover : c.borderStrong)));

    final TextStyle textStyle = theme.typography.body.copyWith(
      fontSize: widget.size == PiInputSize.sm ? 13 : 14,
      height: 1.25,
      color: widget.disabled ? c.textDisabled : c.text,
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
        MouseRegion(
          cursor: widget.disabled
              ? SystemMouseCursors.forbidden
              : SystemMouseCursors.text,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _isInteractive ? () => _focusNode.requestFocus() : null,
            child: AnimatedContainer(
              duration: motion.fast,
              curve: PiMotion.easeStandard,
              constraints: BoxConstraints(minHeight: minHeight),
              padding: const EdgeInsets.symmetric(
                horizontal: PiSpacing.md,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: widget.disabled
                    ? c.bgDisabled
                    : (widget.readOnly ? c.bgSubtle : c.surface),
                borderRadius: BorderRadius.circular(theme.radii.md),
                border: Border.all(
                  color: borderColor,
                  width: theme.borders.thin,
                ),
                boxShadow: _focused && !widget.disabled && !theme.isPixel
                    ? <BoxShadow>[
                        BoxShadow(
                          color: (hasError ? c.error : c.primary).withValues(
                            alpha: 0.22,
                          ),
                          spreadRadius: 2,
                        ),
                      ]
                    : const <BoxShadow>[],
              ),
              child: Focus(
                onKeyEvent: (FocusNode node, KeyEvent event) {
                  if (event is KeyDownEvent &&
                      event.logicalKey == LogicalKeyboardKey.backspace &&
                      _controller.text.isEmpty &&
                      widget.values.isNotEmpty &&
                      _isInteractive) {
                    _removeTag(widget.values.length - 1);
                    return KeyEventResult.handled;
                  }
                  return KeyEventResult.ignored;
                },
                child: Wrap(
                  spacing: PiSpacing.xs,
                  runSpacing: PiSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    for (int i = 0; i < widget.values.length; i++)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.primarySubtle,
                          borderRadius: BorderRadius.circular(theme.radii.xs),
                          border: Border.all(
                            color: c.sweetBorder,
                            width: theme.borders.thin,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                widget.values[i],
                                textHeightBehavior:
                                    piNormalizedTextHeightBehavior,
                                style: theme.typography.caption.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: c.onSweet,
                                ),
                              ),
                              if (_isInteractive) ...<Widget>[
                                const SizedBox(width: 4),
                                Semantics(
                                  button: true,
                                  label: 'Remove ${widget.values[i]}',
                                  child: MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: GestureDetector(
                                      onTap: () => _removeTag(i),
                                      child: PiIcon(
                                        PiIcons.close,
                                        size: 12,
                                        color: c.onSweet,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    IntrinsicWidth(
                      stepWidth: 80,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 110),
                        child: Stack(
                          alignment: Alignment.centerLeft,
                          children: <Widget>[
                            if (_controller.text.isEmpty &&
                                widget.values.isEmpty)
                              IgnorePointer(
                                child: Text(
                                  widget.placeholder,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
                              readOnly: !_isInteractive,
                              onChanged: (String text) {
                                if (text.endsWith(',')) {
                                  _addTag(text.substring(0, text.length - 1));
                                } else {
                                  setState(() {});
                                }
                              },
                              onSubmitted: _addTag,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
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
