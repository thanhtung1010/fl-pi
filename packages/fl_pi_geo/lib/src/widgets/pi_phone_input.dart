import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/widgets.dart';

import '../data/countries_data.dart';
import '../pi_geo_constants.dart';
import '../pi_geo_utils.dart';

/// Composite international phone input mirroring `@ng-pi/geo` `PiPhoneInput`.
///
/// Reuses [PiSelect] (`searchable: true`, full trigger-width dropdown alignment,
/// `40.0` option row height) for the dial-code country selector, enforces exact
/// `40.0` `md` control height, exposes an inline [loading] spinner inside the
/// trigger, formats domestic/international numbers offline via pure-Dart
/// `AsYouType` rules, strips domestic trunk prefixes (`0901234567` ->
/// `+84901234567`), and emits rich [PiPhoneValue] metadata.
class PiPhoneInput extends StatefulWidget {
  /// Creates a composite international phone input.
  const PiPhoneInput({
    super.key,
    this.value,
    this.onChanged,
    this.onPhoneMetaChanged,
    this.onCountryChanged,
    this.defaultCountry = 'VN',
    this.countries,
    this.preferredCountries = piGeoDefaultPreferredCountries,
    this.locale,
    this.showFlag = true,
    this.allowClear = false,
    this.loading = false,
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

  /// Optional custom country catalog; when `null`, uses all 249 built-in
  /// ISO-3166-1 entries in [piCountries].
  final List<PiCountry>? countries;

  /// Country codes pinned to the top of the country picker dropdown.
  final List<String> preferredCountries;

  /// Optional locale override; when `null`, follows ambient [PiLocalizations].
  final PiGeoLocale? locale;

  /// Whether flag emojis are shown on the country trigger and dropdown rows.
  final bool showFlag;

  /// Whether a clear icon button is shown when text is non-empty.
  final bool allowClear;

  /// Whether country/phone metadata is loading; renders an inline spinner
  /// inside the `40.0` trigger without blocking page rendering.
  final bool loading;

  /// Density-scaled control height variant (`sm: 32`, `md: 40`, `lg: 44`).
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
  final FocusNode _numberFocusNode = FocusNode();

  late String _activeCountryCode;
  bool _hovered = false;
  bool _focused = false;
  String? _lastEmittedE164;

  bool get _isInteractive =>
      !widget.disabled && !widget.readOnly && !widget.loading;

  @override
  void initState() {
    super.initState();
    _activeCountryCode = _normalizeCountryCode(widget.defaultCountry);
    _numberFocusNode.addListener(_onFocusChanged);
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
    _numberController.dispose();
    _numberFocusNode.dispose();
    super.dispose();
  }

  String _normalizeCountryCode(String code) {
    final String upper = code.trim().toUpperCase();
    return upper.isEmpty ? 'VN' : upper;
  }

  List<PiCountry> get _resolvedCountries => widget.countries ?? piCountries;

  PiCountry _resolveActiveCountry() {
    final List<PiCountry> countries = _resolvedCountries;
    return findPiCountryByCode(_activeCountryCode, countries: countries) ??
        findPiCountryByCode('VN', countries: countries) ??
        (countries.isNotEmpty ? countries.first : piCountries.first);
  }

  void _syncFromExternalValue(String? rawValue) {
    final String raw = (rawValue ?? '').trim();
    _lastEmittedE164 = raw.isEmpty ? null : raw;
    if (raw.isEmpty) {
      _numberController.text = '';
      return;
    }
    final List<PiCountry> countries = _resolvedCountries;
    final PiPhoneValue parsed = parsePiPhoneNumber(
      raw,
      defaultCountryCode: _activeCountryCode,
      countries: countries,
    );
    _activeCountryCode = parsed.countryCode;
    final String display = parsed.nationalNumber.isNotEmpty
        ? parsed.nationalNumber
        : formatPiPhoneAsYouType(
            raw,
            parsed.countryCode,
            countries: countries,
          );
    _numberController.value = TextEditingValue(
      text: display,
      selection: TextSelection.collapsed(offset: display.length),
    );
  }

  void _onFocusChanged() {
    final bool next = _numberFocusNode.hasFocus;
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

    final List<PiCountry> countries = _resolvedCountries;
    final PiPhoneValue parsed = parsePiPhoneNumber(
      trimmed,
      defaultCountryCode: currentCountry.code,
      countries: countries,
    );

    if (!forceCountry && parsed.countryCode != _activeCountryCode) {
      _activeCountryCode = parsed.countryCode;
      widget.onCountryChanged?.call(parsed.countryCode);
    }

    final String formattedDisplay = trimmed.startsWith('+')
        ? (parsed.nationalNumber.isNotEmpty
              ? parsed.nationalNumber
              : formatPiPhoneAsYouType(
                  trimmed,
                  _activeCountryCode,
                  countries: countries,
                ))
        : formatPiPhoneAsYouType(
            trimmed,
            _activeCountryCode,
            countries: countries,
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

  void _handleCountrySelected(String? countryCode) {
    if (!_isInteractive || countryCode == null || countryCode.isEmpty) {
      return;
    }
    final String upper = countryCode.toUpperCase();
    final bool changed = _activeCountryCode != upper;
    setState(() => _activeCountryCode = upper);
    if (changed) {
      widget.onCountryChanged?.call(upper);
    }
    _processInput(_numberController.text, forceCountry: true);
    _numberFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiMotionTokens motion = theme.motion.resolved(context);
    final PiGeoLocale effectiveLocale = resolvePiGeoLocale(
      context,
      override: widget.locale,
    );
    final List<PiCountry> countries = _resolvedCountries;
    final PiCountry activeCountry = _resolveActiveCountry();
    final PiPhoneCountryRule rule = findPiPhoneRule(
      activeCountry.code,
      countries: countries,
    );

    final List<PiCountry> orderedCountries = sortPiCountriesWithPreferred(
      countries,
      widget.preferredCountries,
    );
    final Map<String, PiCountry> byCode = <String, PiCountry>{
      for (final PiCountry country in orderedCountries)
        country.code.toUpperCase(): country,
    };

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

    final List<PiSelectOption<String>> countryOptions = orderedCountries
        .map(
          (PiCountry country) => PiSelectOption<String>(
            value: country.code.toUpperCase(),
            label: country.localizedName(effectiveLocale),
            searchText:
                '${country.nameEn} ${country.nameVi} ${country.code} '
                '${country.alpha3 ?? ''} ${country.dialCode}',
          ),
        )
        .toList(growable: false);

    return PiSelect<String>(
      options: countryOptions,
      value: activeCountry.code.toUpperCase(),
      onChanged: _handleCountrySelected,
      searchable: true,
      loading: widget.loading,
      disabled: widget.disabled,
      readOnly: widget.readOnly,
      size: widget.size,
      optionHeight: 40.0,
      label: widget.label,
      hintText: widget.hintText,
      errorText: widget.errorText,
      status: hasError
          ? PiInputStatus.error
          : (hasWarning ? PiInputStatus.warning : PiInputStatus.standard),
      searchPlaceholder:
          widget.searchPlaceholder ??
          PiGeoStrings.text(effectiveLocale, 'phoneSearchPlaceholder'),
      emptyText:
          widget.emptyText ??
          PiGeoStrings.text(effectiveLocale, 'countryEmptyText'),
      optionBuilder:
          (
            BuildContext ctx,
            PiSelectOption<String> opt,
            bool isSelected,
            bool isHighlighted,
          ) {
            final PiCountry? country = byCode[opt.value];
            final String displayName =
                country?.localizedName(effectiveLocale) ?? opt.label;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                if (widget.showFlag && country != null) ...<Widget>[
                  Text(
                    country.flag,
                    textHeightBehavior: piNormalizedTextHeightBehavior,
                    style: theme.typography.body.copyWith(fontSize: 15),
                  ),
                  const SizedBox(width: PiSpacing.sm),
                ],
                Expanded(
                  child: Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: piNormalizedTextHeightBehavior,
                    style: theme.typography.body.copyWith(
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSelected ? c.primary : c.text,
                    ),
                  ),
                ),
                if (country != null) ...<Widget>[
                  const SizedBox(width: PiSpacing.sm),
                  Text(
                    country.dialCode,
                    textHeightBehavior: piNormalizedTextHeightBehavior,
                    style: theme.typography.caption.copyWith(
                      fontSize: 11.5,
                      color: c.textSecondary,
                    ),
                  ),
                ],
                if (isSelected) ...<Widget>[
                  const SizedBox(width: PiSpacing.sm),
                  PiIcon(PiIcons.check, size: 14, color: c.primary),
                ],
              ],
            );
          },
      triggerBuilder: (BuildContext ctx, VoidCallback toggle, bool isOpen) {
        final Color borderColor = widget.disabled
            ? c.border
            : (hasError
                  ? c.error
                  : (hasWarning
                        ? c.warning
                        : (isOpen || _focused
                              ? c.primary
                              : (_hovered ? c.borderHover : c.borderStrong))));

        return MouseRegion(
          cursor: widget.disabled
              ? SystemMouseCursors.forbidden
              : (widget.loading
                    ? SystemMouseCursors.wait
                    : SystemMouseCursors.text),
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: AnimatedContainer(
            duration: motion.fast,
            curve: PiMotion.easeStandard,
            constraints: BoxConstraints(minHeight: height, maxHeight: height),
            height: height,
            decoration: BoxDecoration(
              color: widget.disabled
                  ? c.bgDisabled
                  : (widget.readOnly ? c.bgSubtle : c.surface),
              borderRadius: BorderRadius.circular(theme.radii.md),
              border: Border.all(
                color: borderColor,
                width:
                    (isOpen || _focused) && !widget.disabled && theme.isPixel
                    ? theme.borders.focusRingWidth
                    : theme.borders.thin,
              ),
              boxShadow:
                  (isOpen || _focused) && !widget.disabled && !theme.isPixel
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
                // Dial-code trigger backed by PiSelect overlay
                Semantics(
                  button: true,
                  enabled: !widget.disabled,
                  expanded: isOpen,
                  label: PiGeoStrings.text(
                    effectiveLocale,
                    'phoneCountryButtonLabel',
                  ),
                  value: '${activeCountry.code} ${activeCountry.dialCode}',
                  child: MouseRegion(
                    cursor: _isInteractive
                        ? SystemMouseCursors.click
                        : SystemMouseCursors.basic,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _isInteractive ? toggle : null,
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
                              textHeightBehavior:
                                  piNormalizedTextHeightBehavior,
                              style: theme.typography.body.copyWith(
                                fontSize: widget.size == PiInputSize.sm
                                    ? 12.5
                                    : 13.5,
                                fontWeight: FontWeight.w600,
                                color: widget.disabled
                                    ? c.textDisabled
                                    : c.text,
                              ),
                            ),
                            const SizedBox(width: 4),
                            if (widget.loading)
                              PiSpinner(pixelSize: 13, color: c.primary)
                            else
                              AnimatedRotation(
                                duration: motion.fast,
                                curve: PiMotion.easeStandard,
                                turns: isOpen ? 0.5 : 0.0,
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
                // Vertical divider
                Container(
                  width: theme.borders.thin,
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  color: c.border,
                ),
                // Phone EditableText
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _isInteractive
                        ? () => _numberFocusNode.requestFocus()
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: PiSpacing.md,
                      ),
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
                                      style: textStyle.copyWith(
                                        color: c.textMuted,
                                      ),
                                    ),
                                  ),
                                EditableText(
                                  controller: _numberController,
                                  focusNode: _numberFocusNode,
                                  style: textStyle,
                                  cursorColor: c.primary,
                                  backgroundCursorColor: c.bgMuted,
                                  selectionColor: c.primary.withValues(
                                    alpha: 0.22,
                                  ),
                                  readOnly: !_isInteractive,
                                  keyboardType: TextInputType.phone,
                                  onChanged: _isInteractive
                                      ? _processInput
                                      : null,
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
                                  semanticLabel: PiLocalizations.of(
                                    context,
                                  ).selectClearSelection,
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
      },
    );
  }
}
