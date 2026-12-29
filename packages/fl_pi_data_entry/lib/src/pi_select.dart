import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pi_input.dart';

/// Option descriptor for [PiSelect].
@immutable
class PiSelectOption<T> {
  /// Creates a [PiSelectOption].
  const PiSelectOption({
    required this.value,
    required this.label,
    this.group,
    this.disabled = false,
  });

  /// Current value represented by this control or item.
  final T value;

  /// Display text label.
  final String label;

  /// Optional section group heading name.
  final String? group;

  /// Whether disabled is enabled.
  final bool disabled;
}

/// Single & multi-select searchable dropdown with removable tag chips,
/// anchored overlay positioning, and clearable state.
class PiSelect<T> extends StatefulWidget {
  /// Creates a single- or multi-select dropdown widget.
  const PiSelect({
    super.key,
    required this.options,
    this.value,
    this.onChanged,
    this.multiple = false,
    this.values = const <Never>[],
    this.onMultiChanged,
    this.label,
    this.hintText,
    this.errorText,
    this.placeholder,
    this.searchPlaceholder,
    this.emptyText,
    this.searchable = false,
    this.allowClear = false,
    this.size = PiInputSize.md,
    this.disabled = false,
  });

  /// Selectable options rendered inside the dropdown overlay.
  final List<PiSelectOption<T>> options;

  /// Selected value in single-select mode.
  final T? value;

  /// Callback invoked when the single-select value changes.
  final ValueChanged<T?>? onChanged;

  /// Whether multiple options can be selected simultaneously.
  final bool multiple;

  /// Selected values in multi-select mode.
  final List<T> values;

  /// Callback invoked when the multi-select values list changes.
  final ValueChanged<List<T>>? onMultiChanged;

  /// Optional field label rendered above the control.
  final String? label;

  /// Optional helper caption rendered below the control.
  final String? hintText;

  /// Optional validation error message that turns the border to error tone.
  final String? errorText;

  /// Placeholder text when empty; defaults to
  /// [PiLocalizations.selectPlaceholder].
  final String? placeholder;

  /// Search input placeholder; defaults to
  /// [PiLocalizations.selectSearchPlaceholder].
  final String? searchPlaceholder;

  /// Empty-results label; defaults to [PiLocalizations.selectEmptyText].
  final String? emptyText;

  /// Whether the dropdown includes a live filter input.
  final bool searchable;

  /// Whether a clear button is displayed when a value is selected.
  final bool allowClear;

  /// Density-scaled control height variant.
  final PiInputSize size;

  /// Whether user interaction is disabled.
  final bool disabled;

  @override
  State<PiSelect<T>> createState() => _PiSelectState<T>();
}

class _PiSelectState<T> extends State<PiSelect<T>> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _triggerFocusNode = FocusNode();
  final FocusNode _searchFocusNode = FocusNode();
  bool _open = false;
  bool _hovered = false;
  bool _focused = false;
  String _query = '';
  int? _hoveredOptionIndex;

  @override
  void dispose() {
    _searchController.dispose();
    _triggerFocusNode.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _moveOptionHighlight(int delta) {
    final List<PiSelectOption<T>> opts = _filteredOptions;
    if (opts.isEmpty) {
      return;
    }
    int next = (_hoveredOptionIndex ?? (delta > 0 ? -1 : opts.length)) + delta;
    for (int tries = 0; tries < opts.length; tries++) {
      next = (next + opts.length) % opts.length;
      if (!opts[next].disabled) {
        setState(() => _hoveredOptionIndex = next);
        return;
      }
      next += delta;
    }
  }

  void _highlightEdge({required bool first}) {
    final List<PiSelectOption<T>> opts = _filteredOptions;
    if (opts.isEmpty) {
      return;
    }
    final Iterable<int> indices = first
        ? List<int>.generate(opts.length, (int i) => i)
        : List<int>.generate(opts.length, (int i) => opts.length - 1 - i);
    for (final int idx in indices) {
      if (!opts[idx].disabled) {
        setState(() => _hoveredOptionIndex = idx);
        return;
      }
    }
  }

  KeyEventResult _handleTriggerKeyEvent(FocusNode node, KeyEvent event) {
    if ((event is! KeyDownEvent && event is! KeyRepeatEvent) ||
        widget.disabled) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape && _open) {
      _close();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space) {
      if (!_open) {
        _toggle();
        return KeyEventResult.handled;
      }
      final List<PiSelectOption<T>> opts = _filteredOptions;
      if (_hoveredOptionIndex != null &&
          _hoveredOptionIndex! >= 0 &&
          _hoveredOptionIndex! < opts.length) {
        _handleOptionTap(opts[_hoveredOptionIndex!]);
        return KeyEventResult.handled;
      }
    }
    if (key == LogicalKeyboardKey.home && _open) {
      _highlightEdge(first: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end && _open) {
      _highlightEdge(first: false);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp) {
      if (!_open) {
        _toggle();
        return KeyEventResult.handled;
      }
      _moveOptionHighlight(key == LogicalKeyboardKey.arrowDown ? 1 : -1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  KeyEventResult _handlePanelKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      _close();
      _triggerFocusNode.requestFocus();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      _moveOptionHighlight(1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _moveOptionHighlight(-1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      _highlightEdge(first: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      _highlightEdge(first: false);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter) {
      final List<PiSelectOption<T>> opts = _filteredOptions;
      if (_hoveredOptionIndex != null &&
          _hoveredOptionIndex! >= 0 &&
          _hoveredOptionIndex! < opts.length) {
        _handleOptionTap(opts[_hoveredOptionIndex!]);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  void _toggle() {
    if (widget.disabled) {
      return;
    }
    setState(() {
      _open = !_open;
      if (!_open) {
        _query = '';
        _searchController.clear();
      }
    });
    if (_open && widget.searchable) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _open) {
          _searchFocusNode.requestFocus();
        }
      });
    }
  }

  void _close() {
    if (_open) {
      setState(() {
        _open = false;
        _query = '';
        _searchController.clear();
      });
    }
  }

  void _handleOptionTap(PiSelectOption<T> option) {
    if (option.disabled) {
      return;
    }
    if (widget.multiple) {
      final List<T> next = List<T>.from(widget.values);
      if (next.contains(option.value)) {
        next.remove(option.value);
      } else {
        next.add(option.value);
      }
      widget.onMultiChanged?.call(next);
    } else {
      widget.onChanged?.call(option.value);
      _close();
    }
  }

  void _removeMultiValue(T val) {
    final List<T> next = List<T>.from(widget.values)..remove(val);
    widget.onMultiChanged?.call(next);
  }

  void _clear() {
    if (widget.multiple) {
      widget.onMultiChanged?.call(<T>[]);
    } else {
      widget.onChanged?.call(null);
    }
  }

  List<PiSelectOption<T>> get _filteredOptions {
    if (_query.trim().isEmpty) {
      return widget.options;
    }
    final String lower = _query.trim().toLowerCase();
    return widget.options
        .where((PiSelectOption<T> o) => o.label.toLowerCase().contains(lower))
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiLocalizations l10n = PiLocalizations.of(context);
    final String resolvedPlaceholder =
        widget.placeholder ?? l10n.selectPlaceholder;

    final double minHeight = switch (widget.size) {
      PiInputSize.sm => theme.densityMetrics.controlSm,
      PiInputSize.md => theme.densityMetrics.inputHeight,
      PiInputSize.lg => theme.densityMetrics.controlLg,
    };

    final bool hasError =
        widget.errorText != null && widget.errorText!.isNotEmpty;
    final bool hasSelection = widget.multiple
        ? widget.values.isNotEmpty
        : widget.value != null;

    final PiSelectOption<T>? selectedSingle =
        !widget.multiple && widget.value != null
        ? widget.options
              .where((PiSelectOption<T> o) => o.value == widget.value)
              .cast<PiSelectOption<T>?>()
              .firstOrNull
        : null;

    final List<PiSelectOption<T>> selectedMulti = widget.multiple
        ? widget.options
              .where((PiSelectOption<T> o) => widget.values.contains(o.value))
              .toList(growable: false)
        : const <PiSelectOption<Never>>[];

    final Color focusColor = hasError ? c.error : c.primary;
    final Color borderColor = widget.disabled
        ? c.border
        : (hasError
              ? c.error
              : (_open || _focused
                    ? c.primary
                    : (_hovered ? c.borderHover : c.borderStrong)));

    final Widget trigger = Semantics(
      button: true,
      enabled: !widget.disabled,
      expanded: _open,
      label: widget.label ?? resolvedPlaceholder,
      value: widget.multiple
          ? selectedMulti.map((PiSelectOption<T> o) => o.label).join(', ')
          : (selectedSingle?.label ?? ''),
      child: Focus(
        focusNode: _triggerFocusNode,
        canRequestFocus: !widget.disabled,
        onFocusChange: (bool f) => setState(() => _focused = f),
        onKeyEvent: _handleTriggerKeyEvent,
        child: MouseRegion(
          cursor: widget.disabled
              ? SystemMouseCursors.forbidden
              : SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (!widget.disabled) {
                _triggerFocusNode.requestFocus();
              }
              _toggle();
            },
            child: AnimatedContainer(
              duration: theme.motion.fast,
              curve: theme.motion.easeOut,
              constraints: BoxConstraints(minHeight: minHeight),
              padding: const EdgeInsets.symmetric(
                horizontal: PiSpacing.md,
                vertical: PiSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: widget.disabled ? c.bgDisabled : c.surface,
                borderRadius: BorderRadius.circular(theme.radii.md),
                border: Border.all(
                  color: borderColor,
                  width:
                      (_open || _focused) && !widget.disabled && theme.isPixel
                      ? theme.borders.focusRingWidth
                      : theme.borders.thin,
                ),
                boxShadow:
                    (_open || _focused) && !widget.disabled && !theme.isPixel
                    ? <BoxShadow>[
                        BoxShadow(
                          color: focusColor.withValues(alpha: 0.22),
                          spreadRadius: 2,
                        ),
                      ]
                    : const <BoxShadow>[],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: widget.multiple && selectedMulti.isNotEmpty
                        ? Wrap(
                            spacing: PiSpacing.xs,
                            runSpacing: PiSpacing.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              for (final PiSelectOption<T> opt in selectedMulti)
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: c.primarySubtle,
                                    borderRadius: BorderRadius.circular(
                                      theme.radii.xs,
                                    ),
                                    border: Border.all(
                                      color: c.sweetBorder,
                                      width: theme.borders.thin,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: <Widget>[
                                        Text(
                                          opt.label,
                                          textHeightBehavior:
                                              piNormalizedTextHeightBehavior,
                                          style: theme.typography.caption
                                              .copyWith(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: c.onSweet,
                                              ),
                                        ),
                                        if (!widget.disabled) ...<Widget>[
                                          const SizedBox(width: PiSpacing.xs),
                                          Semantics(
                                            button: true,
                                            label: 'Remove ${opt.label}',
                                            child: MouseRegion(
                                              cursor: SystemMouseCursors.click,
                                              child: GestureDetector(
                                                onTap: () => _removeMultiValue(
                                                  opt.value,
                                                ),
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
                            ],
                          )
                        : Text(
                            selectedSingle?.label ?? resolvedPlaceholder,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textHeightBehavior: piNormalizedTextHeightBehavior,
                            style: theme.typography.body.copyWith(
                              fontSize: widget.size == PiInputSize.sm ? 13 : 14,
                              color: hasSelection
                                  ? (widget.disabled ? c.textDisabled : c.text)
                                  : c.textMuted,
                            ),
                          ),
                  ),
                  if (widget.allowClear &&
                      hasSelection &&
                      !widget.disabled) ...<Widget>[
                    const SizedBox(width: PiSpacing.xs),
                    Semantics(
                      button: true,
                      label: l10n.selectClearSelection,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: _clear,
                          child: PiIcon(
                            PiIcons.error,
                            size: 15,
                            color: c.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: PiSpacing.sm),
                  AnimatedRotation(
                    duration: theme.motion.fast,
                    curve: theme.motion.easeOut,
                    turns: _open ? 0.5 : 0.0,
                    child: PiIcon(
                      PiIcons.chevronDown,
                      size: 15,
                      color: widget.disabled ? c.textDisabled : c.textMuted,
                    ),
                  ),
                ],
              ),
            ),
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
          onDismiss: _close,
          placement: PiOverlayPlacement.bottomStart,
          offset: 6,
          matchTargetWidth: true,
          overlayBuilder:
              (BuildContext overlayContext, PiOverlayPlacement resolved) {
                return _buildDropdownPanel(overlayContext);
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

  Widget _buildDropdownPanel(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiLocalizations l10n = PiLocalizations.of(context);
    final List<PiSelectOption<T>> filtered = _filteredOptions;

    final List<Widget> optionWidgets = <Widget>[];
    String? lastGroup;
    for (int i = 0; i < filtered.length; i++) {
      final PiSelectOption<T> opt = filtered[i];
      if (opt.group != null &&
          opt.group!.isNotEmpty &&
          opt.group != lastGroup) {
        lastGroup = opt.group;
        optionWidgets.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
            child: Text(
              opt.group!.toUpperCase(),
              style: theme.typography.caption.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: c.textMuted,
              ),
            ),
          ),
        );
      }
      optionWidgets.add(_buildOptionRow(theme: theme, option: opt, index: i));
    }

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _handlePanelKeyEvent,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(theme.radii.lg),
          border: Border.all(color: c.borderStrong, width: theme.borders.thin),
          boxShadow: theme.shadows.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (widget.searchable) ...<Widget>[
              PiInput(
                controller: _searchController,
                focusNode: _searchFocusNode,
                size: PiInputSize.sm,
                prefixIcon: PiIcons.search,
                placeholder:
                    widget.searchPlaceholder ?? l10n.selectSearchPlaceholder,
                allowClear: true,
                onChanged: (String value) => setState(() {
                  _query = value;
                  _hoveredOptionIndex = null;
                }),
              ),
              const SizedBox(height: 6),
            ],
            if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 10,
                ),
                child: Center(
                  child: Text(
                    widget.emptyText ?? l10n.selectEmptyText,
                    style: theme.typography.caption.copyWith(
                      color: c.textMuted,
                    ),
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 224),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: optionWidgets,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionRow({
    required PiTheme theme,
    required PiSelectOption<T> option,
    required int index,
  }) {
    final PiColorPalette c = theme.colors;
    final bool isSelected = widget.multiple
        ? widget.values.contains(option.value)
        : widget.value == option.value;
    final bool isHovered = _hoveredOptionIndex == index && !option.disabled;

    final Color bg = isSelected
        ? c.bgSelected
        : (isHovered ? c.surfaceHover : c.surface.withValues(alpha: 0));
    final Color fg = option.disabled
        ? c.textDisabled
        : (isSelected ? c.primary : c.text);

    return Semantics(
      button: true,
      selected: isSelected,
      enabled: !option.disabled,
      label: option.label,
      child: MouseRegion(
        cursor: option.disabled
            ? SystemMouseCursors.forbidden
            : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hoveredOptionIndex = index),
        onExit: (_) => setState(() {
          if (_hoveredOptionIndex == index) {
            _hoveredOptionIndex = null;
          }
        }),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: option.disabled ? null : () => _handleOptionTap(option),
          child: AnimatedContainer(
            duration: theme.motion.fast,
            curve: theme.motion.easeOut,
            height: 36,
            margin: const EdgeInsets.symmetric(vertical: 1),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(theme.radii.sm),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: piNormalizedTextHeightBehavior,
                    style: theme.typography.body.copyWith(
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: fg,
                    ),
                  ),
                ),
                if (isSelected) ...<Widget>[
                  const SizedBox(width: PiSpacing.sm),
                  PiIcon(PiIcons.check, size: 14, color: c.primary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
