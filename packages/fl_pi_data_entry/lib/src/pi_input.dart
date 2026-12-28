import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Size presets for [PiInput], [PiInputNumber], and [PiSelect].
enum PiInputSize {
  sm,
  md,
  lg,
}

/// Visual surface variants for [PiInput].
enum PiInputVariant {
  outlined,
  filled,
  borderless,
}

/// Validation status tones for form inputs.
enum PiInputStatus {
  standard,
  error,
  warning,
}

/// Pure-Flutter text input built on [EditableText] with prefix/suffix icons,
/// clear button, password visibility toggle, hint/error messages, and character
/// counter.
class PiInput extends StatefulWidget {
  const PiInput({
    super.key,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.onChanged,
    this.onSubmitted,
    this.label,
    this.placeholder,
    this.hintText,
    this.errorText,
    this.size = PiInputSize.md,
    this.variant = PiInputVariant.outlined,
    this.status = PiInputStatus.standard,
    this.prefixIcon,
    this.suffixIcon,
    this.prefix,
    this.suffix,
    this.allowClear = false,
    this.obscureText = false,
    this.passwordToggle = true,
    this.showCount = false,
    this.maxLength,
    this.disabled = false,
    this.readOnly = false,
    this.autofocus = false,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? label;
  final String? placeholder;
  final String? hintText;
  final String? errorText;
  final PiInputSize size;
  final PiInputVariant variant;
  final PiInputStatus status;
  final PiIconData? prefixIcon;
  final PiIconData? suffixIcon;
  final Widget? prefix;
  final Widget? suffix;
  final bool allowClear;
  final bool obscureText;
  final bool passwordToggle;
  final bool showCount;
  final int? maxLength;
  final bool disabled;
  final bool readOnly;
  final bool autofocus;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<PiInput> createState() => _PiInputState();
}

class _PiInputState extends State<PiInput> {
  TextEditingController? _ownedController;
  FocusNode? _ownedFocusNode;
  bool _hovered = false;
  bool _focused = false;
  bool _obscured = false;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownedController ??= TextEditingController(text: widget.initialValue));

  FocusNode get _focusNode => widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
    _controller.addListener(_onTextChanged);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(PiInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) {
      _obscured = widget.obscureText;
    }
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownedController)?.removeListener(_onTextChanged);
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

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiInputStatus effectiveStatus =
        (widget.errorText != null && widget.errorText!.isNotEmpty)
            ? PiInputStatus.error
            : widget.status;

    final double height = switch (widget.size) {
      PiInputSize.sm => theme.densityMetrics.controlSm,
      PiInputSize.md => theme.densityMetrics.inputHeight,
      PiInputSize.lg => theme.densityMetrics.controlLg,
    };

    final double hPad = widget.size == PiInputSize.sm ? PiSpacing.sm : PiSpacing.md;

    final Color statusColor = switch (effectiveStatus) {
      PiInputStatus.error => c.error,
      PiInputStatus.warning => c.warning,
      PiInputStatus.standard => c.primary,
    };

    final Color bgColor;
    if (widget.disabled) {
      bgColor = c.bgDisabled;
    } else if (widget.variant == PiInputVariant.filled) {
      if (_focused) {
        bgColor = c.surface;
      } else if (effectiveStatus == PiInputStatus.error) {
        bgColor = c.errorBg;
      } else if (effectiveStatus == PiInputStatus.warning) {
        bgColor = c.warningBg;
      } else {
        bgColor = _hovered ? c.surfaceHover : c.bgSubtle;
      }
    } else if (widget.variant == PiInputVariant.borderless) {
      bgColor = c.surface.withValues(alpha: 0);
    } else {
      bgColor = c.surface;
    }

    final Color borderColor;
    if (widget.variant == PiInputVariant.borderless) {
      borderColor = c.surface.withValues(alpha: 0);
    } else if (widget.disabled) {
      borderColor = c.border;
    } else if (_focused) {
      borderColor = statusColor;
    } else if (effectiveStatus != PiInputStatus.standard) {
      borderColor = statusColor;
    } else if (_hovered) {
      borderColor = c.borderHover;
    } else if (widget.variant == PiInputVariant.filled) {
      borderColor = c.surface.withValues(alpha: 0);
    } else {
      borderColor = c.borderStrong;
    }

    final List<BoxShadow> focusRing =
        _focused && !widget.disabled && widget.variant != PiInputVariant.borderless
            ? <BoxShadow>[
                BoxShadow(
                  color: statusColor.withValues(alpha: 0.22),
                  spreadRadius: 2,
                ),
              ]
            : const <BoxShadow>[];

    final List<TextInputFormatter> formatters = <TextInputFormatter>[
      if (widget.maxLength != null)
        LengthLimitingTextInputFormatter(widget.maxLength),
      ...?widget.inputFormatters,
    ];

    final bool showClearButton = widget.allowClear &&
        !widget.disabled &&
        !widget.readOnly &&
        _controller.text.isNotEmpty;

    final bool showPasswordToggle =
        widget.obscureText && widget.passwordToggle && !widget.disabled;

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
            onTap: widget.disabled ? null : () => _focusNode.requestFocus(),
            child: AnimatedContainer(
              duration: theme.motion.fast,
              curve: theme.motion.easeOut,
              height: height,
              padding: EdgeInsets.symmetric(horizontal: hPad),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(theme.radii.md),
                border: Border.all(
                  color: borderColor,
                  width: theme.borders.thin,
                ),
                boxShadow: focusRing,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  if (widget.prefix != null) ...<Widget>[
                    widget.prefix!,
                    const SizedBox(width: PiSpacing.sm),
                  ] else if (widget.prefixIcon != null) ...<Widget>[
                    PiIcon(
                      widget.prefixIcon!,
                      size: 16,
                      color: widget.disabled ? c.textDisabled : c.textMuted,
                    ),
                    const SizedBox(width: PiSpacing.sm),
                  ],
                  Expanded(
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: <Widget>[
                        if (_controller.text.isEmpty &&
                            widget.placeholder != null)
                          IgnorePointer(
                            child: Text(
                              widget.placeholder!,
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
                          obscureText: _obscured,
                          readOnly: widget.disabled || widget.readOnly,
                          autofocus: widget.autofocus,
                          keyboardType: widget.keyboardType,
                          inputFormatters: formatters,
                          onChanged: widget.disabled ? null : widget.onChanged,
                          onSubmitted:
                              widget.disabled ? null : widget.onSubmitted,
                        ),
                      ],
                    ),
                  ),
                  if (showClearButton) ...<Widget>[
                    const SizedBox(width: PiSpacing.xs),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: _clear,
                        child: PiIcon(
                          PiIcons.error,
                          size: 15,
                          color: c.textMuted,
                          semanticLabel: 'Clear',
                        ),
                      ),
                    ),
                  ],
                  if (showPasswordToggle) ...<Widget>[
                    const SizedBox(width: PiSpacing.xs),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => setState(() => _obscured = !_obscured),
                        child: PiIcon(
                          _obscured ? PiIcons.eye : PiIcons.eyeOff,
                          size: 15,
                          color: c.textMuted,
                          semanticLabel:
                              _obscured ? 'Show password' : 'Hide password',
                        ),
                      ),
                    ),
                  ],
                  if (widget.showCount) ...<Widget>[
                    const SizedBox(width: PiSpacing.sm),
                    Text(
                      widget.maxLength != null
                          ? '${_controller.text.length}/${widget.maxLength}'
                          : '${_controller.text.length}',
                      textHeightBehavior: piNormalizedTextHeightBehavior,
                      style: theme.typography.caption.copyWith(
                        fontSize: 11,
                        color: c.textMuted,
                      ),
                    ),
                  ],
                  if (widget.suffix != null) ...<Widget>[
                    const SizedBox(width: PiSpacing.sm),
                    widget.suffix!,
                  ] else if (widget.suffixIcon != null) ...<Widget>[
                    const SizedBox(width: PiSpacing.sm),
                    PiIcon(
                      widget.suffixIcon!,
                      size: 16,
                      color: widget.disabled ? c.textDisabled : c.textMuted,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if ((widget.errorText != null && widget.errorText!.isNotEmpty) ||
            (widget.hintText != null && widget.hintText!.isNotEmpty)) ...<Widget>[
          SizedBox(height: theme.spacing(1.5)),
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
                    : (effectiveStatus == PiInputStatus.warning
                        ? c.warningText
                        : c.textMuted),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
