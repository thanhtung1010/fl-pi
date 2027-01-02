import 'dart:math' as math;

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_input.dart';

/// Suggestion item descriptor for [PiAutocomplete].
@immutable
class PiAutocompleteOption {
  /// Creates a [PiAutocompleteOption].
  const PiAutocompleteOption({
    required this.value,
    this.label,
    this.description,
    this.disabled = false,
  });

  /// Canonical string value written to the input when chosen.
  final String value;

  /// Optional display label (defaults to [value]).
  final String? label;

  /// Optional secondary description line.
  final String? description;

  /// Whether this suggestion cannot be selected.
  final bool disabled;

  /// Resolved display label.
  String get displayLabel => label ?? value;
}

/// Pure-Flutter autocomplete text input with exact `40px` `md` control height
/// and full trigger-width suggestion panel (`40px` option rows).
class PiAutocomplete extends StatefulWidget {
  /// Creates a [PiAutocomplete].
  const PiAutocomplete({
    super.key,
    required this.options,
    this.value = '',
    this.onChanged,
    this.onSelected,
    this.label,
    this.placeholder = 'Type to search...',
    this.emptyText = 'No suggestions',
    this.hintText,
    this.errorText,
    this.allowClear = true,
    this.size = PiInputSize.md,
    this.status = PiInputStatus.standard,
    this.disabled = false,
    this.readOnly = false,
  });

  /// Full list of candidate suggestions.
  final List<PiAutocompleteOption> options;

  /// Current text value.
  final String value;

  /// Callback invoked on every text edit.
  final ValueChanged<String>? onChanged;

  /// Callback invoked when a suggestion is selected.
  final ValueChanged<PiAutocompleteOption>? onSelected;

  /// Optional field label rendered above the control.
  final String? label;

  /// Placeholder text when empty.
  final String placeholder;

  /// Caption when no suggestions match.
  final String emptyText;

  /// Optional helper caption below the control.
  final String? hintText;

  /// Optional validation error message below the control.
  final String? errorText;

  /// Whether a clear button is shown when non-empty.
  final bool allowClear;

  /// Control height variant (`sm: 32`, `md: 40`, `lg: 44`).
  final PiInputSize size;

  /// Semantic validation status tone.
  final PiInputStatus status;

  /// Whether the input ignores interaction.
  final bool disabled;

  /// Whether editing is blocked while maintaining contrast.
  final bool readOnly;

  @override
  State<PiAutocomplete> createState() => _PiAutocompleteState();
}

class _PiAutocompleteState extends State<PiAutocomplete> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  bool _open = false;
  int? _hoveredIndex;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(PiAutocomplete oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && _controller.text != widget.value) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (_focusNode.hasFocus && !widget.disabled && !widget.readOnly) {
      setState(() => _open = true);
    }
  }

  List<PiAutocompleteOption> get _filtered {
    final String q = _controller.text.trim().toLowerCase();
    if (q.isEmpty) {
      return widget.options;
    }
    return widget.options
        .where((PiAutocompleteOption o) {
          return o.displayLabel.toLowerCase().contains(q) ||
              o.value.toLowerCase().contains(q) ||
              (o.description?.toLowerCase().contains(q) ?? false);
        })
        .toList(growable: false);
  }

  void _selectOption(PiAutocompleteOption option) {
    if (option.disabled) {
      return;
    }
    _controller.value = TextEditingValue(
      text: option.value,
      selection: TextSelection.collapsed(offset: option.value.length),
    );
    setState(() {
      _open = false;
      _hoveredIndex = null;
    });
    widget.onChanged?.call(option.value);
    widget.onSelected?.call(option);
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final List<PiAutocompleteOption> filtered = _filtered;

    return PiOverlay(
      open: _open && !widget.disabled && !widget.readOnly,
      onDismiss: () => setState(() => _open = false),
      placement: PiOverlayPlacement.bottomStart,
      offset: 6,
      matchTargetWidth: true,
      overlayBuilder:
          (BuildContext overlayContext, PiOverlayPlacement resolved) {
            final double listHeight = math.min(240.0, filtered.length * 40.0);
            return Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(theme.radii.lg),
                border: Border.all(
                  color: c.borderStrong,
                  width: theme.borders.thin,
                ),
                boxShadow: theme.shadows.lg,
              ),
              child: filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 10,
                      ),
                      child: Center(
                        child: Text(
                          widget.emptyText,
                          style: theme.typography.caption.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ),
                    )
                  : SizedBox(
                      height: listHeight,
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        itemExtent: 40,
                        itemCount: filtered.length,
                        itemBuilder: (BuildContext itemCtx, int idx) {
                          final PiAutocompleteOption opt = filtered[idx];
                          final bool hovered = _hoveredIndex == idx;
                          return MouseRegion(
                            cursor: opt.disabled
                                ? SystemMouseCursors.forbidden
                                : SystemMouseCursors.click,
                            onEnter: (_) => setState(() => _hoveredIndex = idx),
                            onExit: (_) => setState(() {
                              if (_hoveredIndex == idx) {
                                _hoveredIndex = null;
                              }
                            }),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: opt.disabled
                                  ? null
                                  : () => _selectOption(opt),
                              child: Container(
                                height: 40,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: hovered && !opt.disabled
                                      ? c.surfaceHover
                                      : c.surface.withValues(alpha: 0),
                                  borderRadius: BorderRadius.circular(
                                    theme.radii.sm,
                                  ),
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        opt.displayLabel,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.typography.body.copyWith(
                                          fontSize: 13,
                                          color: opt.disabled
                                              ? c.textDisabled
                                              : c.text,
                                        ),
                                      ),
                                    ),
                                    if (opt.description != null) ...<Widget>[
                                      const SizedBox(width: 8),
                                      Text(
                                        opt.description!,
                                        style: theme.typography.caption
                                            .copyWith(
                                              fontSize: 11.5,
                                              color: c.textMuted,
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            );
          },
      child: PiInput(
        controller: _controller,
        focusNode: _focusNode,
        label: widget.label,
        placeholder: widget.placeholder,
        hintText: widget.hintText,
        errorText: widget.errorText,
        size: widget.size,
        status: widget.status,
        prefixIcon: PiIcons.search,
        allowClear: widget.allowClear,
        disabled: widget.disabled,
        readOnly: widget.readOnly,
        onChanged: (String v) {
          setState(() => _open = true);
          widget.onChanged?.call(v);
        },
        onSubmitted: (_) => setState(() => _open = false),
      ),
    );
  }
}
