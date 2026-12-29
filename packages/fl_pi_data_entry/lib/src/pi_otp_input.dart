import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pi_otp_input_constants.dart';
import 'pi_otp_input_utils.dart';

/// Multi-box OTP/PIN verification input with configurable length,
/// numeric/alphanumeric sanitization, auto-advance focus, backspace-to-previous,
/// full-code paste distribution, and error/disabled states.
class PiOtpInput extends StatefulWidget {
  /// Creates a [PiOtpInput].
  const PiOtpInput({
    super.key,
    this.value = '',
    this.onChanged,
    this.onCompleted,
    this.length = PiOtpInputConstants.defaultLength,
    this.type = PiOtpInputType.numeric,
    this.size = PiOtpInputSize.md,
    this.status = PiOtpInputStatus.standard,
    this.mask = false,
    this.disabled = false,
    this.readOnly = false,
    this.separatorIndex,
    this.errorText,
    this.label,
  });

  /// Current value represented by this control or item.
  final String value;

  /// Callback invoked whenever the value changes.
  final ValueChanged<String>? onChanged;

  /// Callback invoked when completed occurs.
  final ValueChanged<String>? onCompleted;

  /// The length configuration value.
  final int length;

  /// Structural or semantic variant type.
  final PiOtpInputType type;

  /// Visual control size variant.
  final PiOtpInputSize size;

  /// Current semantic status state.
  final PiOtpInputStatus status;

  /// Whether mask is enabled.
  final bool mask;

  /// Whether disabled is enabled.
  final bool disabled;

  /// Whether read only is enabled.
  final bool readOnly;

  /// The separator index configuration value.
  final int? separatorIndex;

  /// Optional validation error message shown below the control.
  final String? errorText;

  /// Display text label.
  final String? label;

  @override
  State<PiOtpInput> createState() => _PiOtpInputState();
}

class _PiOtpInputState extends State<PiOtpInput>
    with SingleTickerProviderStateMixin {
  final List<TextEditingController> _controllers = <TextEditingController>[];
  final List<FocusNode> _focusNodes = <FocusNode>[];
  late final AnimationController _caretController;
  late final CurvedAnimation _caretAnimation;
  late List<String> _slots;
  int _focusedIndex = -1;

  int get _safeLength => clampPiOtpLength(widget.length);

  @override
  void initState() {
    super.initState();
    _caretController = AnimationController(
      vsync: this,
      duration: PiOtpInputConstants.caretBlinkDuration,
    );
    _caretAnimation = CurvedAnimation(
      parent: _caretController,
      curve: PiMotion.easeInOut,
    );
    _initSlots();
    _applyExternalValue(widget.value);
  }

  @override
  void didUpdateWidget(PiOtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (clampPiOtpLength(oldWidget.length) != _safeLength) {
      _disposeSlots();
      _initSlots();
      _applyExternalValue(widget.value);
      _syncCaretAnimation();
    } else if (oldWidget.value != widget.value ||
        oldWidget.type != widget.type) {
      _applyExternalValue(widget.value);
      _syncCaretAnimation();
    } else if (oldWidget.disabled != widget.disabled ||
        oldWidget.readOnly != widget.readOnly) {
      _syncCaretAnimation();
    }
  }

  @override
  void dispose() {
    _caretAnimation.dispose();
    _caretController.dispose();
    _disposeSlots();
    super.dispose();
  }

  void _syncCaretAnimation() {
    final bool shouldBlink =
        !widget.disabled &&
        !widget.readOnly &&
        _focusedIndex >= 0 &&
        _focusedIndex < _slots.length &&
        _slots[_focusedIndex].isEmpty;
    if (shouldBlink && !_caretController.isAnimating) {
      _caretController.repeat(reverse: true);
    } else if (!shouldBlink && _caretController.isAnimating) {
      _caretController.stop();
      _caretController.value = 0;
    }
  }

  void _initSlots() {
    final int len = _safeLength;
    _slots = List<String>.filled(len, '');
    for (int i = 0; i < len; i++) {
      final int idx = i;
      final TextEditingController ctrl = TextEditingController();
      final FocusNode node = FocusNode();
      node.addListener(() {
        if (!mounted) {
          return;
        }
        setState(() {
          if (node.hasFocus) {
            _focusedIndex = idx;
            if (ctrl.text.isNotEmpty) {
              ctrl.selection = TextSelection(
                baseOffset: 0,
                extentOffset: ctrl.text.length,
              );
            }
          } else if (_focusedIndex == idx) {
            _focusedIndex = -1;
          }
          _syncCaretAnimation();
        });
      });
      _controllers.add(ctrl);
      _focusNodes.add(node);
    }
  }

  void _disposeSlots() {
    for (final TextEditingController ctrl in _controllers) {
      ctrl.dispose();
    }
    for (final FocusNode node in _focusNodes) {
      node.dispose();
    }
    _controllers.clear();
    _focusNodes.clear();
  }

  void _applyExternalValue(String raw) {
    final String clean = sanitizePiOtpText(raw, widget.type);
    final int len = _safeLength;
    for (int i = 0; i < len; i++) {
      final String ch = i < clean.length ? clean[i] : '';
      _slots[i] = ch;
      if (_controllers[i].text != ch) {
        _controllers[i].value = TextEditingValue(
          text: ch,
          selection: TextSelection.collapsed(offset: ch.length),
        );
      }
    }
  }

  void _emitValue() {
    _syncCaretAnimation();
    final String joined = _slots.join();
    widget.onChanged?.call(joined);
    final bool allFilled =
        _slots.length == _safeLength &&
        _slots.every((String s) => s.length == 1);
    if (allFilled) {
      widget.onCompleted?.call(joined);
    }
  }

  void _handleSlotChanged(int index, String raw) {
    if (widget.disabled || widget.readOnly) {
      return;
    }
    final String prev = _slots[index];
    final String clean = sanitizePiOtpText(raw, widget.type);
    if (clean.isEmpty) {
      if (prev.isEmpty) {
        _controllers[index].text = '';
        return;
      }
      _slots[index] = '';
      _controllers[index].text = '';
      _emitValue();
      return;
    }

    if (clean.length == 1) {
      if (clean == prev && raw != clean) {
        // Rejected character appended to an existing valid character.
        _controllers[index].value = TextEditingValue(
          text: prev,
          selection: TextSelection(baseOffset: 0, extentOffset: prev.length),
        );
        return;
      }
      _slots[index] = clean;
      _controllers[index].value = TextEditingValue(
        text: clean,
        selection: const TextSelection.collapsed(offset: 1),
      );
      if (index + 1 < _safeLength) {
        _focusNodes[index + 1].requestFocus();
      }
      _emitValue();
      return;
    }

    // If user typed 1 new char on top of a filled slot without selection,
    // overwrite the current slot cleanly instead of spilling into the next.
    if (clean.length == 2 && prev.isNotEmpty && clean.startsWith(prev)) {
      final String replacement = clean[1];
      _slots[index] = replacement;
      _controllers[index].value = TextEditingValue(
        text: replacement,
        selection: const TextSelection.collapsed(offset: 1),
      );
      if (index + 1 < _safeLength) {
        _focusNodes[index + 1].requestFocus();
      }
      _emitValue();
      return;
    }

    // Multi-character input / clipboard paste distribution across slots.
    int cursor = index;
    for (int k = 0; k < clean.length && cursor < _safeLength; k++) {
      final String ch = clean[k];
      _slots[cursor] = ch;
      _controllers[cursor].value = TextEditingValue(
        text: ch,
        selection: const TextSelection.collapsed(offset: 1),
      );
      cursor++;
    }
    final int targetFocus = cursor < _safeLength ? cursor : _safeLength - 1;
    _focusNodes[targetFocus].requestFocus();
    _emitValue();
  }

  KeyEventResult _handleKeyEvent(int index, KeyEvent event) {
    if (event is! KeyDownEvent || widget.disabled) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.backspace && !widget.readOnly) {
      if (_slots[index].isNotEmpty) {
        _slots[index] = '';
        _controllers[index].clear();
        _emitValue();
      } else if (index > 0) {
        _slots[index - 1] = '';
        _controllers[index - 1].clear();
        _focusNodes[index - 1].requestFocus();
        _emitValue();
      }
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.delete && !widget.readOnly) {
      if (_slots[index].isNotEmpty) {
        _slots[index] = '';
        _controllers[index].clear();
        _emitValue();
      }
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.home) {
      _focusNodes.first.requestFocus();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.end) {
      _focusNodes.last.requestFocus();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft && index > 0) {
      _focusNodes[index - 1].requestFocus();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowRight &&
        index + 1 < _safeLength) {
      _focusNodes[index + 1].requestFocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiOtpInputStatus effectiveStatus =
        (widget.errorText != null && widget.errorText!.isNotEmpty)
        ? PiOtpInputStatus.error
        : widget.status;

    final double slotDim = switch (widget.size) {
      PiOtpInputSize.sm => theme.densityMetrics.controlSm,
      PiOtpInputSize.md => theme.densityMetrics.controlMd,
      PiOtpInputSize.lg => theme.densityMetrics.controlLg,
    };

    final double fontSize = widget.size == PiOtpInputSize.sm ? 14 : 16;
    final Color statusColor = switch (effectiveStatus) {
      PiOtpInputStatus.error => c.error,
      PiOtpInputStatus.warning => c.warning,
      PiOtpInputStatus.standard => c.primary,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (widget.label != null && widget.label!.isNotEmpty) ...<Widget>[
          Text(
            widget.label!,
            style: theme.typography.caption.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.text,
            ),
          ),
          SizedBox(height: theme.spacing(2)),
        ],
        Wrap(
          spacing: theme.spacing(2),
          runSpacing: theme.spacing(2),
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            for (int i = 0; i < _safeLength; i++) ...<Widget>[
              _buildSlot(
                theme: theme,
                index: i,
                dim: slotDim,
                fontSize: fontSize,
                effectiveStatus: effectiveStatus,
                statusColor: statusColor,
              ),
              if (widget.separatorIndex != null &&
                  i == widget.separatorIndex! - 1 &&
                  i < _safeLength - 1)
                Text(
                  '—',
                  style: theme.typography.body.copyWith(
                    color: c.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ],
        ),
        if (widget.errorText != null &&
            widget.errorText!.isNotEmpty) ...<Widget>[
          SizedBox(height: theme.spacing(1.5)),
          Text(
            widget.errorText!,
            style: theme.typography.caption.copyWith(color: c.errorText),
          ),
        ],
      ],
    );
  }

  Widget _buildSlot({
    required PiTheme theme,
    required int index,
    required double dim,
    required double fontSize,
    required PiOtpInputStatus effectiveStatus,
    required Color statusColor,
  }) {
    final PiColorPalette c = theme.colors;
    final bool isFocused = _focusedIndex == index && !widget.disabled;
    final bool isFilled = _slots[index].isNotEmpty;

    final Color bg = widget.disabled
        ? c.bgDisabled
        : (widget.readOnly || isFilled ? c.bgSubtle : c.surface);
    final Color border = widget.disabled
        ? c.border
        : (isFocused || effectiveStatus != PiOtpInputStatus.standard
              ? statusColor
              : (isFilled ? c.borderHover : c.borderStrong));

    final bool showActiveCaret =
        isFocused && !isFilled && !widget.readOnly && !widget.disabled;

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (FocusNode node, KeyEvent event) =>
          _handleKeyEvent(index, event),
      child: GestureDetector(
        onTap: widget.disabled ? null : () => _focusNodes[index].requestFocus(),
        child: AnimatedContainer(
          duration: theme.motion.fast,
          curve: theme.motion.easeOut,
          width: dim,
          height: dim,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(theme.radii.md),
            border: Border.all(color: border, width: theme.borders.thin),
            boxShadow: isFocused && !theme.isPixel
                ? <BoxShadow>[
                    BoxShadow(
                      color: statusColor.withValues(alpha: 0.24),
                      spreadRadius: 2.5,
                    ),
                  ]
                : const <BoxShadow>[],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              if (showActiveCaret)
                IgnorePointer(
                  child: FadeTransition(
                    opacity: _caretAnimation,
                    child: Container(
                      width: 2,
                      height: fontSize * 1.1,
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(
                          theme.isPixel ? 0 : theme.radii.full,
                        ),
                      ),
                    ),
                  ),
                ),
              Center(
                child: EditableText(
                  controller: _controllers[index],
                  focusNode: _focusNodes[index],
                  textAlign: TextAlign.center,
                  showCursor: isFilled,
                  obscureText: widget.mask,
                  readOnly: widget.disabled || widget.readOnly,
                  autofillHints: index == 0
                      ? const <String>[AutofillHints.oneTimeCode]
                      : null,
                  keyboardType: widget.type == PiOtpInputType.numeric
                      ? TextInputType.number
                      : TextInputType.text,
                  style: theme.typography.code.copyWith(
                    fontSize: fontSize,
                    height: 1.0,
                    fontWeight: FontWeight.w700,
                    color: widget.disabled ? c.textDisabled : c.text,
                  ),
                  cursorColor: c.primary,
                  backgroundCursorColor: c.bgMuted,
                  selectionColor: c.primary.withValues(alpha: 0.2),
                  onChanged: (String value) => _handleSlotChanged(index, value),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
