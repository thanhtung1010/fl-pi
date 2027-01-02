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
    required this.value,
    required this.onChanged,
    this.onFormattedAddressChanged,
    this.onCountryChanged,
    this.provinces,
    this.countries = piCountries,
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

  /// Current structured address value.
  final PiAddressValue value;

  /// Callback invoked whenever any address field changes.
  final ValueChanged<PiAddressValue> onChanged;

  /// Optional callback invoked with the formatted single-line address string.
  final ValueChanged<String>? onFormattedAddressChanged;

  /// Optional callback invoked when the selected country code changes.
  final ValueChanged<String>? onCountryChanged;

  /// Optional custom Vietnam province list; defaults to all 34 post-2025
  /// provinces in [piVnNewProvinces].
  final List<PiVnProvince>? provinces;

  /// Country catalog used when [showCountry] is `true` and for country-name
  /// formatting.
  final List<PiCountry> countries;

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

  bool get _selectDisabled => widget.disabled || widget.readOnly;

  @override
  void initState() {
    super.initState();
    _streetController = TextEditingController(text: widget.value.street);
    _line2Controller = TextEditingController(
      text: widget.value.addressLine2 ?? '',
    );
    _cityController = TextEditingController(text: widget.value.city ?? '');
    _stateController = TextEditingController(
      text: widget.value.stateOrRegion ?? '',
    );
    _postalController = TextEditingController(
      text: widget.value.postalCode ?? '',
    );
  }

  @override
  void didUpdateWidget(PiAddressInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncController(_streetController, widget.value.street);
    _syncController(_line2Controller, widget.value.addressLine2 ?? '');
    _syncController(_cityController, widget.value.city ?? '');
    _syncController(_stateController, widget.value.stateOrRegion ?? '');
    _syncController(_postalController, widget.value.postalCode ?? '');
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
    widget.onChanged(next);
    if (widget.onFormattedAddressChanged != null) {
      widget.onFormattedAddressChanged!(
        formatPiAddressValue(next, locale: locale, countries: widget.countries),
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

    final String countryCode = widget.value.countryCode.trim().isEmpty
        ? 'VN'
        : widget.value.countryCode.trim().toUpperCase();
    final bool isVnMode = countryCode == 'VN';

    final List<PiVnProvince> activeProvinces =
        widget.provinces ?? piVnNewProvinces;
    final PiVnProvince? selectedProvince = findPiVnProvince(
      widget.value.provinceCode,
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

    final List<PiSelectOption<String>> wardOptions =
        (selectedProvince?.wards ?? const <PiVnWard>[])
            .map(
              (PiVnWard w) => PiSelectOption<String>(
                value: w.code,
                label: w.localizedName(effectiveLocale),
              ),
            )
            .toList(growable: false);

    final String formatted = formatPiAddressValue(
      widget.value,
      locale: effectiveLocale,
      countries: widget.countries,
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
                widget.value.copyWith(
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
                disabled: _selectDisabled,
                value: widget.value.provinceCode,
                options: provinceOptions,
                onChanged: (String? code) {
                  final PiVnProvince? nextProv = findPiVnProvince(
                    code,
                    provinces: activeProvinces,
                  );
                  _emit(
                    widget.value.copyWith(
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
                disabled: _selectDisabled || selectedProvince == null,
                value: widget.value.wardCode,
                options: wardOptions,
                onChanged: (String? wardCode) {
                  final PiVnWard? nextWard = selectedProvince?.wards
                      .where((PiVnWard w) => w.code == wardCode)
                      .cast<PiVnWard?>()
                      .firstOrNull;
                  _emit(
                    widget.value.copyWith(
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
                  _emit(widget.value.copyWith(street: text), effectiveLocale),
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
                widget.value.copyWith(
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
                  _emit(widget.value.copyWith(street: text), effectiveLocale),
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
                widget.value.copyWith(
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
                      _emit(widget.value.copyWith(city: text), effectiveLocale),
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
                    widget.value.copyWith(stateOrRegion: text),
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
                    widget.value.copyWith(postalCode: text),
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
