import 'dart:math' as math;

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
    this.searchText,
  });

  /// Current value represented by this control or item.
  final T value;

  /// Display text label.
  final String label;

  /// Optional section group heading name.
  final String? group;

  /// Whether disabled is enabled.
  final bool disabled;

  /// Optional extra text matched during live search filtering.
  final String? searchText;
}

/// Custom builder for rendering a dropdown option row inside [PiSelect].
typedef PiSelectOptionBuilder<T> = Widget Function(
  BuildContext context,
  PiSelectOption<T> option,
  bool selected,
  bool highlighted,
);

/// Custom builder for rendering the selected value inside [PiSelect]'s trigger.
typedef PiSelectSelectedBuilder<T> = Widget Function(
  BuildContext context,
  PiSelectOption<T> option,
);

/// Custom search filter predicate for [PiSelect].
typedef PiSelectFilterOption<T> = bool Function(
  PiSelectOption<T> option,
  String query,
);

/// Optional custom trigger builder allowing composite controls (such as
/// `PiPhoneInput`) to anchor [PiSelect]'s full-width dropdown to a custom row.
typedef PiSelectTriggerBuilder = Widget Function(
  BuildContext context,
  VoidCallback toggle,
  bool open,
);

sealed class _PiSelectListRow<T> {
  const _PiSelectListRow();
}

final class _PiSelectGroupRow<T> extends _PiSelectListRow<T> {
  const _PiSelectGroupRow(this.title);
  final String title;
}

final class _PiSelectOptionRow<T> extends _PiSelectListRow<T> {
  const _PiSelectOptionRow(this.option, this.optionIndex);
  final PiSelectOption<T> option;
  final int optionIndex;
}

/// Single & multi-select searchable dropdown with removable tag chips,
/// anchored overlay positioning, inline loading indicator, and clearable state.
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
    this.clearLabel,
    this.loading = false,
    this.readOnly = false,
    this.status = PiInputStatus.standard,
    this.size = PiInputSize.md,
    this.disabled = false,
    this.optionHeight = 40.0,
    this.optionBuilder,
    this.selectedBuilder,
    this.filterOption,
    this.triggerBuilder,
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

  /// Optional semantic label for the clear button.
  final String? clearLabel;

  /// Whether options are currently loading; shows an inline spinner inside the
  /// trigger without blocking outer page rendering.
  final bool loading;

  /// Whether the selector prevents opening or changing selection while keeping
  /// standard text contrast.
  final bool readOnly;

  /// Semantic validation status tone.
  final PiInputStatus status;

  /// Density-scaled control height variant (`sm: 32`, `md: 40`, `lg: 44`).
  final PiInputSize size;

  /// Whether user interaction is disabled.
  final bool disabled;

  /// Fixed height in logical pixels for each option row (default `40.0`).
  final double optionHeight;

  /// Optional custom content builder for each option row.
  final PiSelectOptionBuilder<T>? optionBuilder;

  /// Optional custom content builder for the selected value in single mode.
  final PiSelectSelectedBuilder<T>? selectedBuilder;

  /// Optional custom search predicate when [searchable] is `true`.
  final PiSelectFilterOption<T>? filterOption;

  /// Optional custom trigger builder wrapping the full target width of the
  /// dropdown overlay.
  final PiSelectTriggerBuilder? triggerBuilder;

  @override
  State<PiSelect<T>> createState() => _PiSelectState<T>();
}

class _PiSelectState<T> extends State<PiSelect<T>> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _triggerFocusNode = FocusNode();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _listScrollController = ScrollController();

  bool _open = false;
  bool _hovered = false;
  bool _focused = false;
  String _query = '';
  int? _hoveredOptionIndex;

  bool get _isInteractive =>
      !widget.disabled && !widget.readOnly && !widget.loading;

  @override
  void dispose() {
    _searchController.dispose();
    _triggerFocusNode.dispose();
    _searchFocusNode.dispose();
    _listScrollController.dispose();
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
        !_isInteractive) {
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
    if (!_isInteractive) {
      return;
    }
    setState(() {
      _open = !_open;
      if (!_open) {
        _query = '';
        _searchController.clear();
        _hoveredOptionIndex = null;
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
        _hoveredOptionIndex = null;
      });
    }
  }

  void _handleOptionTap(PiSelectOption<T> option) {
    if (option.disabled || !_isInteractive) {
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
      _triggerFocusNode.requestFocus();
    }
  }

  void _removeMultiValue(T val) {
    if (!_isInteractive) {
      return;
    }
    final List<T> next = List<T>.from(widget.values)..remove(val);
    widget.onMultiChanged?.call(next);
  }

  void _clear() {
    if (!_isInteractive) {
      return;
    }
    if (widget.multiple) {
      widget.onMultiChanged?.call(<T>[]);
    } else {
      widget.onChanged?.call(null);
    }
  }

  List<PiSelectOption<T>> get _filteredOptions {
    final String trimmed = _query.trim();
    if (trimmed.isEmpty) {
      return widget.options;
    }
    if (widget.filterOption != null) {
      return widget.options
          .where((PiSelectOption<T> o) => widget.filterOption!(o, trimmed))
          .toList(growable: false);
    }
    final String lower = trimmed.toLowerCase();
    return widget.options
        .where((PiSelectOption<T> o) {
          return o.label.toLowerCase().contains(lower) ||
              (o.searchText?.toLowerCase().contains(lower) ?? false);
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiMotionTokens motion = theme.motion.resolved(context);
    final PiLocalizations l10n = PiLocalizations.of(context);
    final String resolvedPlaceholder =
        widget.placeholder ?? l10n.selectPlaceholder;

    final double height = switch (widget.size) {
      PiInputSize.sm => theme.densityMetrics.controlSm,
      PiInputSize.md => theme.densityMetrics.inputHeight,
      PiInputSize.lg => theme.densityMetrics.controlLg,
    };

    final bool hasError =
        (widget.errorText != null && widget.errorText!.isNotEmpty) ||
        widget.status == PiInputStatus.error;
    final bool hasWarning =
        !hasError && widget.status == PiInputStatus.warning;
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

    final Color focusColor = hasError
        ? c.error
        : (hasWarning ? c.warning : c.primary);
    final Color borderColor = widget.disabled
        ? c.border
        : (hasError
              ? c.error
              : (hasWarning
                    ? c.warning
                    : (_open || _focused
                          ? c.primary
                          : (_hovered ? c.borderHover : c.borderStrong))));

    final BoxConstraints triggerConstraints = widget.multiple
        ? BoxConstraints(minHeight: height)
        : BoxConstraints(minHeight: height, maxHeight: height);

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
              : (widget.loading
                    ? SystemMouseCursors.wait
                    : (widget.readOnly
                          ? SystemMouseCursors.basic
                          : SystemMouseCursors.click)),
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _isInteractive
                ? () {
                    _triggerFocusNode.requestFocus();
                    _toggle();
                  }
                : null,
            child: AnimatedContainer(
              duration: motion.fast,
              curve: PiMotion.easeStandard,
              constraints: triggerConstraints,
              padding: EdgeInsets.symmetric(
                horizontal: PiSpacing.md,
                vertical: widget.multiple ? PiSpacing.xs : 0,
              ),
              decoration: BoxDecoration(
                color: widget.disabled
                    ? c.bgDisabled
                    : (widget.readOnly ? c.bgSubtle : c.surface),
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
                                        if (_isInteractive) ...<Widget>[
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
                        : (selectedSingle != null &&
                                  widget.selectedBuilder != null
                              ? widget.selectedBuilder!(context, selectedSingle)
                              : Text(
                                  selectedSingle?.label ?? resolvedPlaceholder,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textHeightBehavior:
                                      piNormalizedTextHeightBehavior,
                                  style: theme.typography.body.copyWith(
                                    fontSize: widget.size == PiInputSize.sm
                                        ? 13
                                        : 14,
                                    color: hasSelection
                                        ? (widget.disabled
                                              ? c.textDisabled
                                              : c.text)
                                        : c.textMuted,
                                  ),
                                )),
                  ),
                  if (widget.loading) ...<Widget>[
                    const SizedBox(width: PiSpacing.sm),
                    PiSpinner(pixelSize: 15, color: c.primary),
                  ] else ...<Widget>[
                    if (widget.allowClear &&
                        hasSelection &&
                        _isInteractive) ...<Widget>[
                      const SizedBox(width: PiSpacing.xs),
                      Semantics(
                        button: true,
                        label: widget.clearLabel ?? l10n.selectClearSelection,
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
                      duration: motion.fast,
                      curve: PiMotion.easeStandard,
                      turns: _open ? 0.5 : 0.0,
                      child: PiIcon(
                        PiIcons.chevronDown,
                        size: 15,
                        color: widget.disabled ? c.textDisabled : c.textMuted,
                      ),
                    ),
                  ],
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
          open: _open && !widget.loading,
          onDismiss: _close,
          placement: PiOverlayPlacement.bottomStart,
          offset: 6,
          matchTargetWidth: true,
          overlayBuilder:
              (BuildContext overlayContext, PiOverlayPlacement resolved) {
                return _buildDropdownPanel(overlayContext);
              },
          child: widget.triggerBuilder != null
              ? widget.triggerBuilder!(context, _toggle, _open)
              : trigger,
        ),
        if ((widget.errorText != null && widget.errorText!.isNotEmpty) ||
            (widget.hintText != null &&
                widget.hintText!.isNotEmpty)) ...<Widget>[
          SizedBox(height: theme.spacing(1)),
          Text(
            widget.errorText != null && widget.errorText!.isNotEmpty
                ? widget.errorText!
                : widget.hintText!,
            textHeightBehavior: piNormalizedTextHeightBehavior,
            style: theme.typography.caption.copyWith(
              color: hasError
                  ? c.errorText
                  : (hasWarning ? c.warningText : c.textMuted),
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

    final List<_PiSelectListRow<T>> rows = <_PiSelectListRow<T>>[];
    bool hasGroups = false;
    String? lastGroup;
    for (int i = 0; i < filtered.length; i++) {
      final PiSelectOption<T> opt = filtered[i];
      if (opt.group != null &&
          opt.group!.isNotEmpty &&
          opt.group != lastGroup) {
        hasGroups = true;
        lastGroup = opt.group;
        rows.add(_PiSelectGroupRow<T>(opt.group!));
      }
      rows.add(_PiSelectOptionRow<T>(opt, i));
    }

    final double rowHeight = widget.optionHeight;
    final double listHeight = hasGroups
        ? math.min(248.0, rows.length * rowHeight)
        : math.min(248.0, filtered.length * rowHeight);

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
              SizedBox(
                height: listHeight,
                child: ListView.builder(
                  controller: _listScrollController,
                  padding: EdgeInsets.zero,
                  itemExtent: hasGroups ? null : rowHeight,
                  itemCount: rows.length,
                  itemBuilder: (BuildContext itemContext, int rowIdx) {
                    final _PiSelectListRow<T> row = rows[rowIdx];
                    return switch (row) {
                      _PiSelectGroupRow<T>(:final String title) => Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
                        child: Text(
                          title.toUpperCase(),
                          style: theme.typography.caption.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: c.textMuted,
                          ),
                        ),
                      ),
                      _PiSelectOptionRow<T>(
                        :final PiSelectOption<T> option,
                        :final int optionIndex,
                      ) =>
                        _buildOptionRow(
                          context: itemContext,
                          theme: theme,
                          option: option,
                          index: optionIndex,
                        ),
                    };
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionRow({
    required BuildContext context,
    required PiTheme theme,
    required PiSelectOption<T> option,
    required int index,
  }) {
    final PiColorPalette c = theme.colors;
    final PiMotionTokens motion = theme.motion.resolved(context);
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
            duration: motion.fast,
            curve: PiMotion.easeStandard,
            constraints: BoxConstraints(
              minHeight: widget.optionHeight,
              maxHeight: widget.optionHeight,
            ),
            height: widget.optionHeight,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(theme.radii.sm),
            ),
            child: widget.optionBuilder != null
                ? widget.optionBuilder!(context, option, isSelected, isHovered)
                : Row(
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
