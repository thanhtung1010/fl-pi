import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pi_input.dart';

/// Multi-line pure-Flutter text area with optional auto-resize, character
/// counter, and validation states.
class PiTextarea extends StatefulWidget {
  /// Creates a [PiTextarea].
  const PiTextarea({
    super.key,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.onChanged,
    this.label,
    this.placeholder,
    this.hintText,
    this.errorText,
    this.minLines = 3,
    this.maxLines = 5,
    this.autoResize = false,
    this.showCount = false,
    this.maxLength,
    this.status = PiInputStatus.standard,
    this.disabled = false,
    this.readOnly = false,
  });

  /// Optional external text editing controller.
  final TextEditingController? controller;

  /// Optional external focus node for keyboard focus management.
  final FocusNode? focusNode;

  /// Initial value used when unmanaged by an external controller.
  final String? initialValue;

  /// Callback invoked whenever the value changes.
  final ValueChanged<String>? onChanged;

  /// Display text label.
  final String? label;

  /// Hint text displayed when the field is empty.
  final String? placeholder;

  /// Optional helper text shown below the control.
  final String? hintText;

  /// Optional validation error message shown below the control.
  final String? errorText;

  /// The min lines configuration value.
  final int minLines;

  /// The max lines configuration value.
  final int maxLines;

  /// Whether to automatically resize.
  final bool autoResize;

  /// Whether to show count.
  final bool showCount;

  /// The max length configuration value.
  final int? maxLength;

  /// Current semantic status state.
  final PiInputStatus status;

  /// Whether disabled is enabled.
  final bool disabled;

  /// Whether read only is enabled.
  final bool readOnly;

  @override
  State<PiTextarea> createState() => _PiTextareaState();
}

class _PiTextareaState extends State<PiTextarea> {
  TextEditingController? _ownedController;
  FocusNode? _ownedFocusNode;
  bool _hovered = false;
  bool _focused = false;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownedController ??= TextEditingController(text: widget.initialValue));

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(PiTextarea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownedController)?.removeListener(
        _onTextChanged,
      );
      if (widget.controller != null && _ownedController != null) {
        _ownedController!.dispose();
        _ownedController = null;
      }
      _controller.addListener(_onTextChanged);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocusNode)?.removeListener(_onFocusChanged);
      if (widget.focusNode != null && _ownedFocusNode != null) {
        _ownedFocusNode!.dispose();
        _ownedFocusNode = null;
      }
      _focusNode.addListener(_onFocusChanged);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _focusNode.removeListener(_onFocusChanged);
    _ownedController?.dispose();
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onFocusChanged() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiInputStatus effectiveStatus =
        (widget.errorText != null && widget.errorText!.isNotEmpty)
        ? PiInputStatus.error
        : widget.status;

    final Color statusColor = switch (effectiveStatus) {
      PiInputStatus.error => c.error,
      PiInputStatus.warning => c.warning,
      PiInputStatus.standard => c.primary,
    };

    final Color borderColor = widget.disabled
        ? c.border
        : (_focused || effectiveStatus != PiInputStatus.standard
              ? statusColor
              : (_hovered ? c.borderHover : c.borderStrong));

    final TextStyle style = theme.typography.body.copyWith(
      fontSize: 14,
      height: 1.55,
      color: widget.disabled ? c.textDisabled : c.text,
    );

    final double minHeight = widget.minLines * 22.0 + 20.0;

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
            onTap: widget.disabled ? null : () => _focusNode.requestFocus(),
            child: AnimatedContainer(
              duration: theme.motion.fast,
              curve: theme.motion.easeOut,
              constraints: BoxConstraints(minHeight: minHeight),
              padding: EdgeInsets.fromLTRB(
                PiSpacing.md,
                PiSpacing.sm,
                PiSpacing.md,
                widget.showCount ? 26 : PiSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: widget.disabled ? c.bgDisabled : c.surface,
                borderRadius: BorderRadius.circular(theme.radii.md),
                border: Border.all(
                  color: borderColor,
                  width: theme.borders.thin,
                ),
                boxShadow: _focused && !widget.disabled
                    ? <BoxShadow>[
                        BoxShadow(
                          color: statusColor.withValues(alpha: 0.22),
                          spreadRadius: 2,
                        ),
                      ]
                    : const <BoxShadow>[],
              ),
              child: Stack(
                children: <Widget>[
                  if (_controller.text.isEmpty && widget.placeholder != null)
                    IgnorePointer(
                      child: Text(
                        widget.placeholder!,
                        style: style.copyWith(color: c.textMuted),
                      ),
                    ),
                  EditableText(
                    controller: _controller,
                    focusNode: _focusNode,
                    style: style,
                    cursorColor: c.primary,
                    backgroundCursorColor: c.bgMuted,
                    selectionColor: c.primary.withValues(alpha: 0.22),
                    maxLines: widget.autoResize ? null : widget.maxLines,
                    minLines: widget.minLines,
                    readOnly: widget.disabled || widget.readOnly,
                    keyboardType: TextInputType.multiline,
                    inputFormatters: <TextInputFormatter>[
                      if (widget.maxLength != null)
                        LengthLimitingTextInputFormatter(widget.maxLength),
                    ],
                    onChanged: widget.disabled ? null : widget.onChanged,
                  ),
                  if (widget.showCount)
                    Positioned(
                      right: 0,
                      bottom: -18,
                      child: Text(
                        widget.maxLength != null
                            ? '${_controller.text.length}/${widget.maxLength}'
                            : '${_controller.text.length}',
                        style: theme.typography.caption.copyWith(
                          fontSize: 11,
                          color: c.textMuted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if ((widget.errorText != null && widget.errorText!.isNotEmpty) ||
            (widget.hintText != null &&
                widget.hintText!.isNotEmpty)) ...<Widget>[
          SizedBox(height: theme.spacing(1)),
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              widget.errorText != null && widget.errorText!.isNotEmpty
                  ? widget.errorText!
                  : widget.hintText!,
              softWrap: true,
              style: theme.typography.caption.copyWith(
                height: 1.4,
                color: effectiveStatus == PiInputStatus.error
                    ? c.errorText
                    : c.textMuted,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
