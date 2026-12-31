import 'dart:math' as math;

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../data/countries_data.dart';
import '../pi_geo_constants.dart';
import '../pi_geo_utils.dart';

/// Searchable nationality / demonym selector mirroring `@ng-pi/geo`
/// `PiNationalitySelect`.
///
/// Renders flag emojis and localized English/Vietnamese demonyms (e.g.
/// `Vietnamese` / `Người Việt Nam`), excludes uninhabited territories where
/// `isNationality == false`, and supports `PiPreset.modern`, `PiPreset.pixel`,
/// `PiDensity`, `PiLocalizations`, preferred country pinning, alpha-2 or
/// alpha-3 value binding, and clearable state.
class PiNationalitySelect extends StatefulWidget {
  /// Creates a searchable nationality / demonym selector.
  const PiNationalitySelect({
    super.key,
    required this.value,
    required this.onChanged,
    this.countries = piCountries,
    this.preferredCountries = piGeoDefaultPreferredCountries,
    this.useAlpha3 = false,
    this.locale,
    this.showFlag = true,
    this.clearable = false,
    this.size = PiInputSize.md,
    this.status = PiGeoStatus.standard,
    this.disabled = false,
    this.readOnly = false,
    this.label,
    this.hintText,
    this.errorText,
    this.placeholder,
    this.searchPlaceholder,
    this.emptyText,
  });

  /// Currently selected country code (`VN` or `VNM` when [useAlpha3] is true).
  final String? value;

  /// Callback invoked when the selected nationality changes or is cleared.
  final ValueChanged<String?> onChanged;

  /// Source country catalog; uninhabited territories (`isNationality == false`)
  /// are filtered out automatically.
  final List<PiCountry> countries;

  /// Country codes pinned to the top of the dropdown list in order.
  final List<String> preferredCountries;

  /// When `true`, binds and emits ISO-3166-1 alpha-3 codes (e.g. `VNM`).
  final bool useAlpha3;

  /// Optional locale override; when `null`, follows ambient [PiLocalizations].
  final PiGeoLocale? locale;

  /// Whether Unicode flag emojis are displayed in the trigger and options.
  final bool showFlag;

  /// Whether a clear button is displayed when a nationality is selected.
  final bool clearable;

  /// Density-scaled control height variant.
  final PiInputSize size;

  /// Semantic validation status tone.
  final PiGeoStatus status;

  /// Whether interaction is disabled.
  final bool disabled;

  /// Whether the selector prevents opening or editing while retaining normal
  /// text contrast.
  final bool readOnly;

  /// Optional field label rendered above the control.
  final String? label;

  /// Optional helper caption rendered below the control.
  final String? hintText;

  /// Optional validation error message that activates error styling.
  final String? errorText;

  /// Placeholder text when [value] is `null`.
  final String? placeholder;

  /// Placeholder text inside the dropdown search input.
  final String? searchPlaceholder;

  /// Empty-results caption when no nationalities match the query.
  final String? emptyText;

  @override
  State<PiNationalitySelect> createState() => _PiNationalitySelectState();
}

class _PiNationalitySelectState extends State<PiNationalitySelect> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _triggerFocusNode = FocusNode();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _listScrollController = ScrollController();

  bool _open = false;
  bool _hovered = false;
  bool _focused = false;
  String _query = '';
  int? _highlightedIndex;

  bool get _isInteractive => !widget.disabled && !widget.readOnly;

  @override
  void dispose() {
    _searchController.dispose();
    _triggerFocusNode.dispose();
    _searchFocusNode.dispose();
    _listScrollController.dispose();
    super.dispose();
  }

  List<PiCountry> _resolvedNationalities() =>
      getPiNationalities(countries: widget.countries);

  List<PiCountry> _filteredNationalities() {
    final List<PiCountry> ordered = sortPiCountriesWithPreferred(
      _resolvedNationalities(),
      widget.preferredCountries,
    );
    final String q = _query.trim().toLowerCase();
    if (q.isEmpty) {
      return ordered;
    }
    return ordered
        .where((PiCountry c) {
          return c.nationalityEn.toLowerCase().contains(q) ||
              c.nationalityVi.toLowerCase().contains(q) ||
              c.nameEn.toLowerCase().contains(q) ||
              c.nameVi.toLowerCase().contains(q) ||
              c.code.toLowerCase().contains(q) ||
              (c.alpha3?.toLowerCase().contains(q) ?? false);
        })
        .toList(growable: false);
  }

  String _codeFor(PiCountry country) =>
      widget.useAlpha3 ? (country.alpha3 ?? country.code) : country.code;

  void _toggle() {
    if (!_isInteractive) {
      return;
    }
    setState(() {
      _open = !_open;
      _query = '';
      _searchController.clear();
      _highlightedIndex = null;
    });
    if (_open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _open) {
          _searchFocusNode.requestFocus();
        }
      });
    }
  }

  void _close() {
    if (!_open) {
      return;
    }
    setState(() {
      _open = false;
      _query = '';
      _searchController.clear();
      _highlightedIndex = null;
    });
  }

  void _select(PiCountry country) {
    if (!_isInteractive) {
      return;
    }
    widget.onChanged(_codeFor(country));
    _close();
    _triggerFocusNode.requestFocus();
  }

  void _clear() {
    if (!_isInteractive) {
      return;
    }
    widget.onChanged(null);
    _close();
  }

  void _moveHighlight(int delta, int count) {
    if (count == 0) {
      return;
    }
    final int next =
        ((_highlightedIndex ?? (delta > 0 ? -1 : count)) + delta + count) %
        count;
    setState(() => _highlightedIndex = next);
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
      final List<PiCountry> filtered = _filteredNationalities();
      if (_highlightedIndex != null &&
          _highlightedIndex! >= 0 &&
          _highlightedIndex! < filtered.length) {
        _select(filtered[_highlightedIndex!]);
        return KeyEventResult.handled;
      }
    }
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp) {
      if (!_open) {
        _toggle();
        return KeyEventResult.handled;
      }
      final List<PiCountry> filtered = _filteredNationalities();
      _moveHighlight(
        key == LogicalKeyboardKey.arrowDown ? 1 : -1,
        filtered.length,
      );
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  KeyEventResult _handlePanelKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    final List<PiCountry> filtered = _filteredNationalities();
    if (key == LogicalKeyboardKey.escape) {
      _close();
      _triggerFocusNode.requestFocus();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      _moveHighlight(1, filtered.length);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _moveHighlight(-1, filtered.length);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home && filtered.isNotEmpty) {
      setState(() => _highlightedIndex = 0);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end && filtered.isNotEmpty) {
      setState(() => _highlightedIndex = filtered.length - 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter &&
        _highlightedIndex != null &&
        _highlightedIndex! >= 0 &&
        _highlightedIndex! < filtered.length) {
      _select(filtered[_highlightedIndex!]);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiGeoLocale effectiveLocale = resolvePiGeoLocale(
      context,
      override: widget.locale,
    );
    final List<PiCountry> nationalities = _resolvedNationalities();
    final PiCountry? selected = findPiCountryByCode(
      widget.value,
      countries: nationalities,
      useAlpha3: widget.useAlpha3,
    );

    final bool hasError =
        (widget.errorText != null && widget.errorText!.isNotEmpty) ||
        widget.status == PiGeoStatus.error;
    final bool hasWarning = !hasError && widget.status == PiGeoStatus.warning;

    final double minHeight = switch (widget.size) {
      PiInputSize.sm => theme.densityMetrics.controlSm,
      PiInputSize.md => theme.densityMetrics.inputHeight,
      PiInputSize.lg => theme.densityMetrics.controlLg,
    };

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

    final String resolvedPlaceholder =
        widget.placeholder ??
        PiGeoStrings.text(effectiveLocale, 'nationalityPlaceholder');

    final Widget trigger = Semantics(
      button: true,
      enabled: !widget.disabled,
      expanded: _open,
      label: widget.label ?? resolvedPlaceholder,
      value: selected?.localizedNationality(effectiveLocale) ?? '',
      child: Focus(
        focusNode: _triggerFocusNode,
        canRequestFocus: !widget.disabled,
        onFocusChange: (bool f) => setState(() => _focused = f),
        onKeyEvent: _handleTriggerKeyEvent,
        child: MouseRegion(
          cursor: widget.disabled
              ? SystemMouseCursors.forbidden
              : (widget.readOnly
                    ? SystemMouseCursors.basic
                    : SystemMouseCursors.click),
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
              duration: theme.motion.fast,
              curve: theme.motion.easeOut,
              constraints: BoxConstraints(minHeight: minHeight),
              padding: const EdgeInsets.symmetric(
                horizontal: PiSpacing.md,
                vertical: PiSpacing.xs,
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
                  if (selected != null && widget.showFlag) ...<Widget>[
                    Text(
                      selected.flag,
                      textHeightBehavior: piNormalizedTextHeightBehavior,
                      style: theme.typography.body.copyWith(fontSize: 16),
                    ),
                    const SizedBox(width: PiSpacing.sm),
                  ],
                  Expanded(
                    child: Text(
                      selected != null
                          ? selected.localizedNationality(effectiveLocale)
                          : resolvedPlaceholder,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: piNormalizedTextHeightBehavior,
                      style: theme.typography.body.copyWith(
                        fontSize: widget.size == PiInputSize.sm ? 13 : 14,
                        color: selected != null
                            ? (widget.disabled ? c.textDisabled : c.text)
                            : c.textMuted,
                      ),
                    ),
                  ),
                  if (widget.clearable &&
                      selected != null &&
                      _isInteractive) ...<Widget>[
                    const SizedBox(width: PiSpacing.xs),
                    Semantics(
                      button: true,
                      label: PiGeoStrings.text(
                        effectiveLocale,
                        'nationalityClearLabel',
                      ),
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
                return _buildDropdownPanel(overlayContext, effectiveLocale);
              },
          child: trigger,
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

  Widget _buildDropdownPanel(
    BuildContext context,
    PiGeoLocale effectiveLocale,
  ) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final List<PiCountry> filtered = _filteredNationalities();
    final String selectedCode = widget.value?.trim().toUpperCase() ?? '';
    final double listHeight = math.min(248, filtered.length * 38.0);

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _handlePanelKeyEvent,
      child: Container(
        constraints: const BoxConstraints(minWidth: 240),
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
            PiInput(
              controller: _searchController,
              focusNode: _searchFocusNode,
              size: PiInputSize.sm,
              prefixIcon: PiIcons.search,
              placeholder:
                  widget.searchPlaceholder ??
                  PiGeoStrings.text(
                    effectiveLocale,
                    'nationalitySearchPlaceholder',
                  ),
              allowClear: true,
              onChanged: (String value) => setState(() {
                _query = value;
                _highlightedIndex = null;
              }),
            ),
            const SizedBox(height: 6),
            if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 10,
                ),
                child: Center(
                  child: Text(
                    widget.emptyText ??
                        PiGeoStrings.text(
                          effectiveLocale,
                          'nationalityEmptyText',
                        ),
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
                  itemExtent: 38,
                  itemCount: filtered.length,
                  itemBuilder: (BuildContext itemContext, int index) {
                    final PiCountry country = filtered[index];
                    final String optionCode = _codeFor(country);
                    final bool isSelected =
                        optionCode.toUpperCase() == selectedCode;
                    final bool isHighlighted = _highlightedIndex == index;
                    final String displayLabel = country.localizedNationality(
                      effectiveLocale,
                    );
                    return Semantics(
                      button: true,
                      selected: isSelected,
                      label: '$displayLabel ($optionCode)',
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        onEnter: (_) =>
                            setState(() => _highlightedIndex = index),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _select(country),
                          child: AnimatedContainer(
                            duration: theme.motion.fast,
                            curve: theme.motion.easeOut,
                            margin: const EdgeInsets.symmetric(vertical: 1),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? c.bgSelected
                                  : (isHighlighted
                                        ? c.surfaceHover
                                        : c.surface.withValues(alpha: 0)),
                              borderRadius: BorderRadius.circular(
                                theme.radii.sm,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                if (widget.showFlag) ...<Widget>[
                                  Text(
                                    country.flag,
                                    textHeightBehavior:
                                        piNormalizedTextHeightBehavior,
                                    style: theme.typography.body.copyWith(
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(width: PiSpacing.sm),
                                ],
                                Expanded(
                                  child: Text(
                                    displayLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textHeightBehavior:
                                        piNormalizedTextHeightBehavior,
                                    style: theme.typography.body.copyWith(
                                      fontSize: 13,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: isSelected ? c.primary : c.text,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: PiSpacing.xs),
                                Text(
                                  optionCode,
                                  textHeightBehavior:
                                      piNormalizedTextHeightBehavior,
                                  style: theme.typography.caption.copyWith(
                                    fontSize: 11,
                                    color: c.textMuted,
                                  ),
                                ),
                                if (isSelected) ...<Widget>[
                                  const SizedBox(width: PiSpacing.sm),
                                  PiIcon(
                                    PiIcons.check,
                                    size: 14,
                                    color: c.primary,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
