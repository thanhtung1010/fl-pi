import 'dart:math' as math;

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../data/countries_data.dart';
import '../pi_geo_constants.dart';
import '../pi_geo_utils.dart';

/// Composite international phone input mirroring `@ng-pi/geo` `PiPhoneInput`.
///
/// Combines a searchable dial-code country trigger (`🇻🇳 +84`) with a pure-Dart
/// `AsYouType` formatted phone field (`EditableText`). Strips domestic trunk
/// prefixes (`0901234567` -> `+84901234567`), auto-detects international `+`
/// prefixes, emits canonical E.164 values via [onChanged], and reports rich
/// [PiPhoneValue] metadata via [onPhoneMetaChanged].
class PiPhoneInput extends StatefulWidget {
  /// Creates a composite international phone input.
  const PiPhoneInput({
    super.key,
    this.value,
    this.onChanged,
    this.onPhoneMetaChanged,
    this.onCountryChanged,
    this.defaultCountry = 'VN',
    this.countries = piCountries,
    this.preferredCountries = piGeoDefaultPreferredCountries,
    this.locale,
    this.showFlag = true,
    this.allowClear = false,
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

  /// Current E.164 or raw phone number value (e.g. `'+84901234567'`).
  final String? value;

  /// Callback invoked with the canonical E.164 string (or `null` when empty).
  final ValueChanged<String?>? onChanged;

  /// Callback invoked with rich parsed [PiPhoneValue] metadata on every edit
  /// or country switch.
  final ValueChanged<PiPhoneValue>? onPhoneMetaChanged;

  /// Callback invoked when the active dial-code country changes.
  final ValueChanged<String>? onCountryChanged;

  /// Initial ISO-3166-1 alpha-2 country code (defaults to `'VN'`).
  final String defaultCountry;

  /// Country catalog; defaults to all 249 entries in [piCountries].
  final List<PiCountry> countries;

  /// Country codes pinned to the top of the country picker dropdown.
  final List<String> preferredCountries;

  /// Optional locale override; when `null`, follows ambient [PiLocalizations].
  final PiGeoLocale? locale;

  /// Whether flag emojis are shown on the country trigger and dropdown rows.
  final bool showFlag;

  /// Whether a clear icon button is shown when text is non-empty.
  final bool allowClear;

  /// Density-scaled control height variant.
  final PiInputSize size;

  /// Semantic validation status tone.
  final PiGeoStatus status;

  /// Whether the phone input and country trigger are disabled.
  final bool disabled;

  /// Whether editing and country switching are blocked while keeping readable
  /// text contrast.
  final bool readOnly;

  /// Optional field label rendered above the control.
  final String? label;

  /// Optional helper caption rendered below the control.
  final String? hintText;

  /// Optional validation error message that activates error styling.
  final String? errorText;

  /// Placeholder text inside the phone field; falls back to an example number
  /// for the active country or a localized prompt.
  final String? placeholder;

  /// Placeholder text inside the country dropdown search box.
  final String? searchPlaceholder;

  /// Empty-results caption when no countries match the search query.
  final String? emptyText;

  @override
  State<PiPhoneInput> createState() => _PiPhoneInputState();
}

class _PiPhoneInputState extends State<PiPhoneInput> {
  final TextEditingController _numberController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _numberFocusNode = FocusNode();
  final FocusNode _triggerFocusNode = FocusNode();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _listScrollController = ScrollController();

  late String _activeCountryCode;
  bool _open = false;
  bool _hovered = false;
  bool _focused = false;
  String _query = '';
  int? _highlightedIndex;
  String? _lastEmittedE164;

  bool get _isInteractive => !widget.disabled && !widget.readOnly;

  @override
  void initState() {
    super.initState();
    _activeCountryCode = _normalizeCountryCode(widget.defaultCountry);
    _numberFocusNode.addListener(_onFocusChanged);
    _triggerFocusNode.addListener(_onFocusChanged);
    _syncFromExternalValue(widget.value);
  }

  @override
  void didUpdateWidget(PiPhoneInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.defaultCountry != widget.defaultCountry &&
        (_numberController.text.isEmpty && (widget.value ?? '').isEmpty)) {
      _activeCountryCode = _normalizeCountryCode(widget.defaultCountry);
    }
    if (oldWidget.value != widget.value && widget.value != _lastEmittedE164) {
      _syncFromExternalValue(widget.value);
    }
  }

  @override
  void dispose() {
    _numberFocusNode.removeListener(_onFocusChanged);
    _triggerFocusNode.removeListener(_onFocusChanged);
    _numberController.dispose();
    _searchController.dispose();
    _numberFocusNode.dispose();
    _triggerFocusNode.dispose();
    _searchFocusNode.dispose();
    _listScrollController.dispose();
    super.dispose();
  }

  String _normalizeCountryCode(String code) {
    final String upper = code.trim().toUpperCase();
    return upper.isEmpty ? 'VN' : upper;
  }

  PiCountry _resolveActiveCountry() {
    return findPiCountryByCode(
          _activeCountryCode,
          countries: widget.countries,
        ) ??
        findPiCountryByCode('VN', countries: widget.countries) ??
        widget.countries.first;
  }

  void _syncFromExternalValue(String? rawValue) {
    final String raw = (rawValue ?? '').trim();
    _lastEmittedE164 = raw.isEmpty ? null : raw;
    if (raw.isEmpty) {
      _numberController.text = '';
      return;
    }
    final PiPhoneValue parsed = parsePiPhoneNumber(
      raw,
      defaultCountryCode: _activeCountryCode,
      countries: widget.countries,
    );
    _activeCountryCode = parsed.countryCode;
    final String display = parsed.nationalNumber.isNotEmpty
        ? parsed.nationalNumber
        : formatPiPhoneAsYouType(
            raw,
            parsed.countryCode,
            countries: widget.countries,
          );
    _numberController.value = TextEditingValue(
      text: display,
      selection: TextSelection.collapsed(offset: display.length),
    );
  }

  void _onFocusChanged() {
    final bool next = _numberFocusNode.hasFocus || _triggerFocusNode.hasFocus;
    if (mounted && _focused != next) {
      setState(() => _focused = next);
    }
  }

  void _processInput(String rawInput, {bool forceCountry = false}) {
    final String trimmed = rawInput.trim();
    final PiCountry currentCountry = _resolveActiveCountry();

    if (trimmed.isEmpty) {
      _lastEmittedE164 = null;
      if (_numberController.text.isNotEmpty) {
        _numberController.value = TextEditingValue.empty;
      }
      widget.onChanged?.call(null);
      widget.onPhoneMetaChanged?.call(
        PiPhoneValue.empty(
          countryCode: currentCountry.code,
          dialCode: currentCountry.dialCode,
        ),
      );
      setState(() {});
      return;
    }

    final PiPhoneValue parsed = parsePiPhoneNumber(
      trimmed,
      defaultCountryCode: currentCountry.code,
      countries: widget.countries,
    );

    if (!forceCountry && parsed.countryCode != _activeCountryCode) {
      _activeCountryCode = parsed.countryCode;
      widget.onCountryChanged?.call(parsed.countryCode);
    }

    // Format AsYouType while preserving natural domestic typing (if the user
    // typed with `+`, normalize display into national format once a country
    // dial code was detected, matching `@ng-pi/geo`).
    final String formattedDisplay = trimmed.startsWith('+')
        ? (parsed.nationalNumber.isNotEmpty
              ? parsed.nationalNumber
              : formatPiPhoneAsYouType(
                  trimmed,
                  _activeCountryCode,
                  countries: widget.countries,
                ))
        : formatPiPhoneAsYouType(
            trimmed,
            _activeCountryCode,
            countries: widget.countries,
          );

    if (_numberController.text != formattedDisplay) {
      _numberController.value = TextEditingValue(
        text: formattedDisplay,
        selection: TextSelection.collapsed(offset: formattedDisplay.length),
      );
    }

    final String? emitted = parsed.e164.isEmpty ? null : parsed.e164;
    _lastEmittedE164 = emitted;
    widget.onChanged?.call(emitted);
    widget.onPhoneMetaChanged?.call(parsed);
    setState(() {});
  }

  void _selectCountry(PiCountry country) {
    if (!_isInteractive) {
      return;
    }
    final bool changed = _activeCountryCode != country.code;
    setState(() {
      _activeCountryCode = country.code;
      _open = false;
      _query = '';
      _searchController.clear();
      _highlightedIndex = null;
    });
    if (changed) {
      widget.onCountryChanged?.call(country.code);
    }
    _processInput(_numberController.text, forceCountry: true);
    _numberFocusNode.requestFocus();
  }

  void _toggleCountryPicker() {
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

  void _closeCountryPicker() {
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

  List<PiCountry> _filteredCountries() {
    final List<PiCountry> ordered = sortPiCountriesWithPreferred(
      widget.countries,
      widget.preferredCountries,
    );
    final String q = _query.trim().toLowerCase();
    if (q.isEmpty) {
      return ordered;
    }
    return ordered
        .where((PiCountry c) {
          return c.nameEn.toLowerCase().contains(q) ||
              c.nameVi.toLowerCase().contains(q) ||
              c.code.toLowerCase().contains(q) ||
              (c.alpha3?.toLowerCase().contains(q) ?? false) ||
              c.dialCode.toLowerCase().contains(q);
        })
        .toList(growable: false);
  }

  KeyEventResult _handleTriggerKeyEvent(FocusNode node, KeyEvent event) {
    if ((event is! KeyDownEvent && event is! KeyRepeatEvent) ||
        !_isInteractive) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape && _open) {
      _closeCountryPicker();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.arrowDown) {
      if (!_open) {
        _toggleCountryPicker();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  KeyEventResult _handlePanelKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    final List<PiCountry> filtered = _filteredCountries();
    if (key == LogicalKeyboardKey.escape) {
      _closeCountryPicker();
      _triggerFocusNode.requestFocus();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown && filtered.isNotEmpty) {
      setState(
        () => _highlightedIndex =
            ((_highlightedIndex ?? -1) + 1) % filtered.length,
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp && filtered.isNotEmpty) {
      setState(
        () => _highlightedIndex =
            ((_highlightedIndex ?? filtered.length) - 1 + filtered.length) %
            filtered.length,
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter &&
        _highlightedIndex != null &&
        _highlightedIndex! >= 0 &&
        _highlightedIndex! < filtered.length) {
      _selectCountry(filtered[_highlightedIndex!]);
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
    final PiCountry activeCountry = _resolveActiveCountry();
    final PiPhoneCountryRule rule = findPiPhoneRule(
      activeCountry.code,
      countries: widget.countries,
    );

    final bool hasError =
        (widget.errorText != null && widget.errorText!.isNotEmpty) ||
        widget.status == PiGeoStatus.error;
    final bool hasWarning = !hasError && widget.status == PiGeoStatus.warning;

    final double height = switch (widget.size) {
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

    final TextStyle textStyle = theme.typography.body.copyWith(
      fontSize: widget.size == PiInputSize.sm ? 13 : 14,
      height: 1.25,
      color: widget.disabled ? c.textDisabled : c.text,
    );

    final String effectivePlaceholder =
        widget.placeholder ??
        (rule.exampleNational.isNotEmpty
            ? rule.exampleNational
            : PiGeoStrings.text(effectiveLocale, 'phonePlaceholder'));

    final Widget compositeField = MouseRegion(
      cursor: widget.disabled
          ? SystemMouseCursors.forbidden
          : SystemMouseCursors.text,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: theme.motion.fast,
        curve: theme.motion.easeOut,
        height: height,
        decoration: BoxDecoration(
          color: widget.disabled
              ? c.bgDisabled
              : (widget.readOnly ? c.bgSubtle : c.surface),
          borderRadius: BorderRadius.circular(theme.radii.md),
          border: Border.all(
            color: borderColor,
            width: (_open || _focused) && !widget.disabled && theme.isPixel
                ? theme.borders.focusRingWidth
                : theme.borders.thin,
          ),
          boxShadow: (_open || _focused) && !widget.disabled && !theme.isPixel
              ? <BoxShadow>[
                  BoxShadow(
                    color: focusColor.withValues(alpha: 0.22),
                    spreadRadius: 2,
                  ),
                ]
              : const <BoxShadow>[],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Dial-code country trigger
            Semantics(
              button: true,
              enabled: !widget.disabled,
              expanded: _open,
              label: PiGeoStrings.text(
                effectiveLocale,
                'phoneCountryButtonLabel',
              ),
              value: '${activeCountry.code} ${activeCountry.dialCode}',
              child: Focus(
                focusNode: _triggerFocusNode,
                canRequestFocus: !widget.disabled,
                onKeyEvent: _handleTriggerKeyEvent,
                child: MouseRegion(
                  cursor: _isInteractive
                      ? SystemMouseCursors.click
                      : SystemMouseCursors.basic,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _isInteractive ? _toggleCountryPicker : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: PiSpacing.md,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          if (widget.showFlag) ...<Widget>[
                            Text(
                              activeCountry.flag,
                              textHeightBehavior:
                                  piNormalizedTextHeightBehavior,
                              style: theme.typography.body.copyWith(
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            activeCountry.dialCode,
                            textHeightBehavior: piNormalizedTextHeightBehavior,
                            style: theme.typography.body.copyWith(
                              fontSize: widget.size == PiInputSize.sm
                                  ? 12.5
                                  : 13.5,
                              fontWeight: FontWeight.w600,
                              color: widget.disabled ? c.textDisabled : c.text,
                            ),
                          ),
                          const SizedBox(width: 4),
                          AnimatedRotation(
                            duration: theme.motion.fast,
                            curve: theme.motion.easeOut,
                            turns: _open ? 0.5 : 0.0,
                            child: PiIcon(
                              PiIcons.chevronDown,
                              size: 13,
                              color: widget.disabled
                                  ? c.textDisabled
                                  : c.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Vertical divider between trigger and text field
            Container(
              width: theme.borders.thin,
              margin: const EdgeInsets.symmetric(vertical: 6),
              color: c.border,
            ),
            // Phone EditableText
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.disabled
                    ? null
                    : () => _numberFocusNode.requestFocus(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: PiSpacing.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(
                        child: Stack(
                          alignment: Alignment.centerLeft,
                          children: <Widget>[
                            if (_numberController.text.isEmpty)
                              IgnorePointer(
                                child: Text(
                                  effectivePlaceholder,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textHeightBehavior:
                                      piNormalizedTextHeightBehavior,
                                  style: textStyle.copyWith(color: c.textMuted),
                                ),
                              ),
                            EditableText(
                              controller: _numberController,
                              focusNode: _numberFocusNode,
                              style: textStyle,
                              cursorColor: c.primary,
                              backgroundCursorColor: c.bgMuted,
                              selectionColor: c.primary.withValues(alpha: 0.22),
                              readOnly: widget.disabled || widget.readOnly,
                              keyboardType: TextInputType.phone,
                              onChanged: _isInteractive ? _processInput : null,
                            ),
                          ],
                        ),
                      ),
                      if (widget.allowClear &&
                          _isInteractive &&
                          _numberController.text.isNotEmpty) ...<Widget>[
                        const SizedBox(width: PiSpacing.xs),
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () => _processInput(''),
                            child: PiIcon(
                              PiIcons.error,
                              size: 15,
                              color: c.textMuted,
                              semanticLabel: PiLocalizations.of(context)
                                  .selectClearSelection,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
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
          onDismiss: _closeCountryPicker,
          placement: PiOverlayPlacement.bottomStart,
          offset: 6,
          matchTargetWidth: true,
          overlayBuilder:
              (BuildContext overlayContext, PiOverlayPlacement resolved) {
                return _buildCountryPanel(overlayContext, effectiveLocale);
              },
          child: compositeField,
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

  Widget _buildCountryPanel(BuildContext context, PiGeoLocale effectiveLocale) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final List<PiCountry> filtered = _filteredCountries();
    final double listHeight = math.min(248, filtered.length * 38.0);

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _handlePanelKeyEvent,
      child: Container(
        constraints: const BoxConstraints(minWidth: 260),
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
                  PiGeoStrings.text(effectiveLocale, 'phoneSearchPlaceholder'),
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
                        PiGeoStrings.text(effectiveLocale, 'countryEmptyText'),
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
                    final bool isSelected = country.code == _activeCountryCode;
                    final bool isHighlighted = _highlightedIndex == index;
                    final String displayName = country.localizedName(
                      effectiveLocale,
                    );
                    return Semantics(
                      button: true,
                      selected: isSelected,
                      label: '$displayName ${country.dialCode}',
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        onEnter: (_) =>
                            setState(() => _highlightedIndex = index),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _selectCountry(country),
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
                                    displayName,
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
                                  country.code,
                                  textHeightBehavior:
                                      piNormalizedTextHeightBehavior,
                                  style: theme.typography.caption.copyWith(
                                    fontSize: 11,
                                    color: c.textMuted,
                                  ),
                                ),
                                const SizedBox(width: PiSpacing.sm),
                                Text(
                                  country.dialCode,
                                  textHeightBehavior:
                                      piNormalizedTextHeightBehavior,
                                  style: theme.typography.caption.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: c.textSecondary,
                                  ),
                                ),
                                if (isSelected) ...<Widget>[
                                  const SizedBox(width: PiSpacing.xs),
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
