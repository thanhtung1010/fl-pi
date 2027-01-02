import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/widgets.dart';

import '../data/countries_data.dart';
import '../pi_geo_constants.dart';
import '../pi_geo_utils.dart';
import 'pi_country_select.dart';

/// Structured address input widget mirroring `@ng-pi/geo` `PiAddress`.
///
/// Uses the complete Vietnam post-2025 2-tier administrative division dataset
/// (all 34 provinces/centrally-governed cities and 3,321 wards/communes/special
/// zones) with searchable Province/City and Ward/Commune selectors plus street
/// address input. When [showCountry] is `true` and a non-Vietnam country is
/// selected, automatically adapts to international City / State / Postal Code
/// inputs.
///
/// Emits structured [PiAddressValue] updates via [onChanged] and optional
/// formatted single-line display strings via [onFormattedAddressChanged].
class PiAddressInput extends StatefulWidget {
  /// Creates a structured Vietnam 2-tier / international address input.
  const PiAddressInput({
    super.key,
    this.value,
    this.onChanged,
    this.onFormattedAddressChanged,
    this.onCountryChanged,
    this.countries,
    this.provinces,
    this.wards,
    this.preferredCountries = piGeoDefaultPreferredCountries,
    this.locale,
    this.showCountry = false,
    this.showStreet = true,
    this.showAddressLine2 = false,
    this.showFormattedPreview = true,
    this.size = PiInputSize.md,
    this.status = PiGeoStatus.standard,
    this.loading = false,
    this.disabled = false,
    this.readOnly = false,
    this.errorText,
    this.hintText,
  });

  /// Current structured address value. When `null`, [PiAddressInput] manages
  /// its own internal [PiAddressValue] state starting with Vietnam (`VN`).
  final PiAddressValue? value;

  /// Callback invoked whenever any address field changes.
  final ValueChanged<PiAddressValue>? onChanged;

  /// Optional callback invoked with the formatted single-line address string.
  final ValueChanged<String>? onFormattedAddressChanged;

  /// Optional callback invoked when the selected country code changes.
  final ValueChanged<String>? onCountryChanged;

  /// Optional custom country catalog used when [showCountry] is `true` and for
  /// country-name formatting; when `null`, uses all 249 built-in entries in
  /// [piCountries].
  final List<PiCountry>? countries;

  /// Optional custom Vietnam province list; when `null`, uses all 34 post-2025
  /// provinces in [piVnNewProvinces].
  final List<PiVnProvince>? provinces;

  /// Optional custom Vietnam ward list; when non-null, filters wards matching
  /// the selected province's code (or empty `provinceCode`). When `null`, uses
  /// the selected province's built-in wards (3,321 wards across 34 provinces).
  final List<PiVnWard>? wards;

  /// Preferred country codes pinned to the top of the country selector.
  final List<String> preferredCountries;

  /// Optional locale override; when `null`, follows ambient [PiLocalizations]
  /// (falling back to [PiGeoLocale.vi] when no delegate is registered).
  final PiGeoLocale? locale;

  /// Whether a searchable [PiCountrySelect] is rendered above the address
  /// fields to switch between Vietnam 2-tier and international inputs.
  final bool showCountry;

  /// Whether the primary street / house number input is rendered.
  final bool showStreet;

  /// Whether an optional secondary building / unit line input is rendered.
  final bool showAddressLine2;

  /// Whether a formatted address readout banner is rendered below the form.
  final bool showFormattedPreview;

  /// Density-scaled control height variant.
  final PiInputSize size;

  /// Semantic validation status tone.
  final PiGeoStatus status;

  /// Whether geographic options are loading; renders inline spinners inside
  /// the `40.0` triggers without blocking page rendering.
  final bool loading;

  /// Whether all inputs are disabled.
  final bool disabled;

  /// Whether inputs are read-only while keeping standard readable contrast.
  final bool readOnly;

  /// Optional validation error message displayed below the control.
  final String? errorText;

  /// Optional helper caption displayed below the control.
  final String? hintText;

  @override
  State<PiAddressInput> createState() => _PiAddressInputState();
}

/// Alias for [PiAddressInput] matching `@ng-pi/geo` `PiAddress`.
typedef PiAddress = PiAddressInput;

class _PiAddressInputState extends State<PiAddressInput> {
  late final TextEditingController _streetController;
  late final TextEditingController _line2Controller;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _postalController;
  PiAddressValue _internalValue = const PiAddressValue();

  PiAddressValue get _effectiveValue => widget.value ?? _internalValue;

  List<PiCountry> get _resolvedCountries => widget.countries ?? piCountries;

  bool get _selectDisabled => widget.disabled || widget.readOnly;

  @override
  void initState() {
    super.initState();
    final PiAddressValue initial = _effectiveValue;
    _streetController = TextEditingController(text: initial.street);
    _line2Controller = TextEditingController(text: initial.addressLine2 ?? '');
    _cityController = TextEditingController(text: initial.city ?? '');
    _stateController = TextEditingController(text: initial.stateOrRegion ?? '');
    _postalController = TextEditingController(text: initial.postalCode ?? '');
  }

  @override
  void didUpdateWidget(PiAddressInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    final PiAddressValue current = _effectiveValue;
    _syncController(_streetController, current.street);
    _syncController(_line2Controller, current.addressLine2 ?? '');
    _syncController(_cityController, current.city ?? '');
    _syncController(_stateController, current.stateOrRegion ?? '');
    _syncController(_postalController, current.postalCode ?? '');
  }

  void _syncController(TextEditingController controller, String nextText) {
    if (controller.text != nextText) {
      controller.value = TextEditingValue(
        text: nextText,
        selection: TextSelection.collapsed(offset: nextText.length),
      );
    }
  }

  @override
  void dispose() {
    _streetController.dispose();
    _line2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalController.dispose();
    super.dispose();
  }

  void _emit(PiAddressValue next, PiGeoLocale locale) {
    if (widget.value == null) {
      setState(() => _internalValue = next);
    }
    widget.onChanged?.call(next);
    if (widget.onFormattedAddressChanged != null) {
      widget.onFormattedAddressChanged!(
        formatPiAddressValue(
          next,
          locale: locale,
          countries: _resolvedCountries,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiGeoLocale effectiveLocale = resolvePiGeoLocale(
      context,
      override: widget.locale,
      fallback: PiGeoLocale.vi,
    );
    final PiLocalizations l10n = effectiveLocale == PiGeoLocale.vi
        ? PiLocalizations.vi
        : PiLocalizations.en;

    final bool hasError =
        (widget.errorText != null && widget.errorText!.isNotEmpty) ||
        widget.status == PiGeoStatus.error;
    final PiInputStatus inputStatus = hasError
        ? PiInputStatus.error
        : (widget.status == PiGeoStatus.warning
              ? PiInputStatus.warning
              : PiInputStatus.standard);

    final PiAddressValue currentValue = _effectiveValue;
    final List<PiCountry> activeCountries = _resolvedCountries;
    final String countryCode = currentValue.countryCode.trim().isEmpty
        ? 'VN'
        : currentValue.countryCode.trim().toUpperCase();
    final bool isVnMode = countryCode == 'VN';

    final List<PiVnProvince> activeProvinces =
        widget.provinces ?? piVnNewProvinces;
    final PiVnProvince? selectedProvince = findPiVnProvince(
      currentValue.provinceCode,
      provinces: activeProvinces,
    );

    final List<PiSelectOption<String>> provinceOptions = activeProvinces
        .map(
          (PiVnProvince p) => PiSelectOption<String>(
            value: p.code,
            label: p.localizedName(effectiveLocale),
            group: effectiveLocale == PiGeoLocale.vi
                ? p.region.nameVi
                : p.region.nameEn,
          ),
        )
        .toList(growable: false);

    final List<PiVnWard> resolvedWards = widget.wards != null
        ? (selectedProvince == null
              ? const <PiVnWard>[]
              : widget.wards!
                    .where(
                      (PiVnWard w) =>
                          w.provinceCode.isEmpty ||
                          w.provinceCode == selectedProvince.code,
                    )
                    .toList(growable: false))
        : (selectedProvince?.wards ?? const <PiVnWard>[]);

    final List<PiSelectOption<String>> wardOptions = resolvedWards
        .map(
          (PiVnWard w) => PiSelectOption<String>(
            value: w.code,
            label: w.localizedName(effectiveLocale),
          ),
        )
        .toList(growable: false);

    final String formatted = formatPiAddressValue(
      currentValue,
      locale: effectiveLocale,
      countries: activeCountries,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.showCountry) ...<Widget>[
          PiCountrySelect(
            label: PiGeoStrings.text(effectiveLocale, 'countryLabel'),
            value: countryCode,
            countries: widget.countries,
            preferredCountries: widget.preferredCountries,
            locale: effectiveLocale,
            loading: widget.loading,
            size: widget.size,
            status: widget.status,
            disabled: widget.disabled,
            readOnly: widget.readOnly,
            onChanged: (String? nextCode) {
              final String resolved = (nextCode ?? 'VN').toUpperCase();
              if (resolved == countryCode) {
                return;
              }
              widget.onCountryChanged?.call(resolved);
              _emit(
                currentValue.copyWith(
                  countryCode: resolved,
                  clearProvince: true,
                  clearWard: true,
                  clearInternational: true,
                ),
                effectiveLocale,
              );
            },
          ),
          SizedBox(height: theme.spacing(3)),
        ],
        if (isVnMode) ...<Widget>[
          LayoutBuilder(
            builder: (BuildContext ctx, BoxConstraints constraints) {
              final bool twoColumns = constraints.maxWidth >= 520;
              final Widget provinceField = PiSelect<String>(
                label: l10n.geoProvinceLabel,
                placeholder: l10n.geoProvincePlaceholder,
                searchable: true,
                allowClear: true,
                loading: widget.loading,
                size: widget.size,
                optionHeight: 40.0,
                disabled: _selectDisabled,
                value: currentValue.provinceCode,
                options: provinceOptions,
                onChanged: (String? code) {
                  final PiVnProvince? nextProv = findPiVnProvince(
                    code,
                    provinces: activeProvinces,
                  );
                  _emit(
                    currentValue.copyWith(
                      provinceCode: nextProv?.code,
                      provinceName: nextProv?.localizedName(effectiveLocale),
                      clearProvince: nextProv == null,
                      clearWard: true,
                    ),
                    effectiveLocale,
                  );
                },
              );

              final Widget wardField = PiSelect<String>(
                label: l10n.geoWardLabel,
                placeholder: selectedProvince == null
                    ? l10n.geoSelectProvinceFirst
                    : l10n.geoWardPlaceholder,
                searchable: true,
                allowClear: true,
                loading: widget.loading,
                size: widget.size,
                optionHeight: 40.0,
                disabled: _selectDisabled || selectedProvince == null,
                value: currentValue.wardCode,
                options: wardOptions,
                onChanged: (String? wardCode) {
                  final PiVnWard? nextWard = resolvedWards
                      .where((PiVnWard w) => w.code == wardCode)
                      .cast<PiVnWard?>()
                      .firstOrNull;
                  _emit(
                    currentValue.copyWith(
                      wardCode: nextWard?.code,
                      wardName: nextWard?.localizedName(effectiveLocale),
                      clearWard: nextWard == null,
                    ),
                    effectiveLocale,
                  );
                },
              );

              if (twoColumns) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: provinceField),
                    SizedBox(width: theme.spacing(3)),
                    Expanded(child: wardField),
                  ],
                );
              }
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  provinceField,
                  SizedBox(height: theme.spacing(3)),
                  wardField,
                ],
              );
            },
          ),
          if (widget.showStreet) ...<Widget>[
            SizedBox(height: theme.spacing(3)),
            PiInput(
              controller: _streetController,
              label: l10n.geoStreetLabel,
              placeholder: l10n.geoStreetPlaceholder,
              prefixIcon: PiIcons.home,
              size: widget.size,
              status: inputStatus,
              allowClear: true,
              disabled: widget.disabled,
              readOnly: widget.readOnly,
              onChanged: (String text) =>
                  _emit(currentValue.copyWith(street: text), effectiveLocale),
            ),
          ],
          if (widget.showAddressLine2) ...<Widget>[
            SizedBox(height: theme.spacing(3)),
            PiInput(
              controller: _line2Controller,
              label: PiGeoStrings.text(effectiveLocale, 'addressLine2Label'),
              placeholder: PiGeoStrings.text(
                effectiveLocale,
                'addressLine2Placeholder',
              ),
              size: widget.size,
              status: inputStatus,
              allowClear: true,
              disabled: widget.disabled,
              readOnly: widget.readOnly,
              onChanged: (String text) => _emit(
                currentValue.copyWith(
                  addressLine2: text.isEmpty ? null : text,
                  clearAddressLine2: text.isEmpty,
                ),
                effectiveLocale,
              ),
            ),
          ],
        ] else ...<Widget>[
          if (widget.showStreet) ...<Widget>[
            PiInput(
              controller: _streetController,
              label: PiGeoStrings.text(effectiveLocale, 'addressLine1Label'),
              placeholder: PiGeoStrings.text(
                effectiveLocale,
                'addressLine1Placeholder',
              ),
              prefixIcon: PiIcons.home,
              size: widget.size,
              status: inputStatus,
              allowClear: true,
              disabled: widget.disabled,
              readOnly: widget.readOnly,
              onChanged: (String text) =>
                  _emit(currentValue.copyWith(street: text), effectiveLocale),
            ),
            SizedBox(height: theme.spacing(3)),
          ],
          if (widget.showAddressLine2) ...<Widget>[
            PiInput(
              controller: _line2Controller,
              label: PiGeoStrings.text(effectiveLocale, 'addressLine2Label'),
              placeholder: PiGeoStrings.text(
                effectiveLocale,
                'addressLine2Placeholder',
              ),
              size: widget.size,
              status: inputStatus,
              allowClear: true,
              disabled: widget.disabled,
              readOnly: widget.readOnly,
              onChanged: (String text) => _emit(
                currentValue.copyWith(
                  addressLine2: text.isEmpty ? null : text,
                  clearAddressLine2: text.isEmpty,
                ),
                effectiveLocale,
              ),
            ),
            SizedBox(height: theme.spacing(3)),
          ],
          Wrap(
            spacing: theme.spacing(3),
            runSpacing: theme.spacing(3),
            children: <Widget>[
              SizedBox(
                width: 200,
                child: PiInput(
                  controller: _cityController,
                  label: PiGeoStrings.text(effectiveLocale, 'cityLabel'),
                  placeholder: PiGeoStrings.text(
                    effectiveLocale,
                    'cityPlaceholder',
                  ),
                  size: widget.size,
                  status: inputStatus,
                  disabled: widget.disabled,
                  readOnly: widget.readOnly,
                  onChanged: (String text) =>
                      _emit(currentValue.copyWith(city: text), effectiveLocale),
                ),
              ),
              SizedBox(
                width: 200,
                child: PiInput(
                  controller: _stateController,
                  label: PiGeoStrings.text(effectiveLocale, 'stateLabel'),
                  placeholder: PiGeoStrings.text(
                    effectiveLocale,
                    'statePlaceholder',
                  ),
                  size: widget.size,
                  status: inputStatus,
                  disabled: widget.disabled,
                  readOnly: widget.readOnly,
                  onChanged: (String text) => _emit(
                    currentValue.copyWith(stateOrRegion: text),
                    effectiveLocale,
                  ),
                ),
              ),
              SizedBox(
                width: 160,
                child: PiInput(
                  controller: _postalController,
                  label: PiGeoStrings.text(effectiveLocale, 'postalCodeLabel'),
                  placeholder: PiGeoStrings.text(
                    effectiveLocale,
                    'postalCodePlaceholder',
                  ),
                  size: widget.size,
                  status: inputStatus,
                  disabled: widget.disabled,
                  readOnly: widget.readOnly,
                  onChanged: (String text) => _emit(
                    currentValue.copyWith(postalCode: text),
                    effectiveLocale,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (widget.showFormattedPreview && formatted.isNotEmpty) ...<Widget>[
          SizedBox(height: theme.spacing(3)),
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.bgSubtle,
              borderRadius: BorderRadius.circular(theme.radii.md),
              border: Border.all(
                color: theme.isPixel ? c.borderStrong : c.border,
                width: theme.borders.thin,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: <Widget>[
                  PiIcon(PiIcons.mapPin, size: 15, color: c.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      formatted,
                      style: theme.typography.caption.copyWith(
                        fontSize: 12.5,
                        color: c.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        if ((widget.errorText != null && widget.errorText!.isNotEmpty) ||
            (widget.hintText != null &&
                widget.hintText!.isNotEmpty)) ...<Widget>[
          SizedBox(height: theme.spacing(1.5)),
          Text(
            widget.errorText != null && widget.errorText!.isNotEmpty
                ? widget.errorText!
                : widget.hintText!,
            style: theme.typography.caption.copyWith(
              color: hasError
                  ? c.errorText
                  : (widget.status == PiGeoStatus.warning
                        ? c.warningText
                        : c.textMuted),
            ),
          ),
        ],
      ],
    );
  }
}
