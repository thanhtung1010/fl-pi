import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/widgets.dart';

import '../data/countries_data.dart';
import '../pi_geo_constants.dart';
import '../pi_geo_utils.dart';

/// Searchable nationality / demonym selector mirroring `@ng-pi/geo`
/// `PiNationalitySelect`.
///
/// Reuses [PiSelect] (`searchable: true`, full trigger-width dropdown panel
/// alignment, `40.0` option row height) and exposes an inline [loading] spinner
/// inside the `40.0` trigger without blocking page rendering.
class PiNationalitySelect extends StatelessWidget {
  /// Creates a searchable nationality / demonym selector.
  const PiNationalitySelect({
    super.key,
    this.value,
    this.onChanged,
    this.countries,
    this.nationalities,
    this.preferredCountries = piGeoDefaultPreferredCountries,
    this.useAlpha3 = false,
    this.locale,
    this.showFlag = true,
    this.clearable = false,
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

  /// Currently selected country code (`VN` or `VNM` when [useAlpha3] is true).
  final String? value;

  /// Callback invoked when the selected nationality changes or is cleared.
  final ValueChanged<String?>? onChanged;

  /// Optional custom source country catalog; uninhabited territories
  /// (`isNationality == false`) are filtered out automatically. When both
  /// [nationalities] and [countries] are `null`, uses all 243 built-in
  /// nationalities derived from [piCountries].
  final List<PiCountry>? countries;

  /// Optional custom nationality list taking precedence over [countries].
  /// Entries with `isNationality == false` are filtered out automatically.
  final List<PiNationality>? nationalities;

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

  /// Whether nationality options are loading; renders an inline spinner inside
  /// the trigger without blocking page rendering.
  final bool loading;

  /// Density-scaled control height variant (`sm: 32`, `md: 40`, `lg: 44`).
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

  String _codeFor(PiCountry country) =>
      useAlpha3 ? (country.alpha3 ?? country.code) : country.code;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiGeoLocale effectiveLocale = resolvePiGeoLocale(
      context,
      override: locale,
    );
    final List<PiCountry> ordered = sortPiCountriesWithPreferred(
      getPiNationalities(countries: nationalities ?? countries ?? piCountries),
      preferredCountries,
    );
    final Map<String, PiCountry> byCode = <String, PiCountry>{
      for (final PiCountry country in ordered)
        _codeFor(country).toUpperCase(): country,
    };

    final String? normalizedValue = value?.trim().toUpperCase();
    final PiInputStatus mappedStatus = switch (status) {
      PiGeoStatus.error => PiInputStatus.error,
      PiGeoStatus.warning => PiInputStatus.warning,
      PiGeoStatus.standard => PiInputStatus.standard,
    };

    final List<PiSelectOption<String>> options = ordered
        .map((PiCountry country) {
          final String code = _codeFor(country).toUpperCase();
          return PiSelectOption<String>(
            value: code,
            label: country.localizedNationality(effectiveLocale),
            searchText:
                '${country.nationalityEn} ${country.nationalityVi} '
                '${country.nameEn} ${country.nameVi} ${country.code} '
                '${country.alpha3 ?? ''}',
          );
        })
        .toList(growable: false);

    return PiSelect<String>(
      options: options,
      value: normalizedValue,
      onChanged: onChanged,
      searchable: true,
      allowClear: clearable,
      clearLabel: PiGeoStrings.text(effectiveLocale, 'nationalityClearLabel'),
      loading: loading,
      disabled: disabled,
      readOnly: readOnly,
      size: size,
      status: mappedStatus,
      optionHeight: 40.0,
      label: label,
      hintText: hintText,
      errorText: errorText,
      placeholder:
          placeholder ??
          PiGeoStrings.text(effectiveLocale, 'nationalityPlaceholder'),
      searchPlaceholder:
          searchPlaceholder ??
          PiGeoStrings.text(effectiveLocale, 'nationalitySearchPlaceholder'),
      emptyText:
          emptyText ??
          PiGeoStrings.text(effectiveLocale, 'nationalityEmptyText'),
      selectedBuilder: (BuildContext ctx, PiSelectOption<String> opt) {
        final PiCountry? country = byCode[opt.value];
        if (country == null) {
          return Text(
            opt.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textHeightBehavior: piNormalizedTextHeightBehavior,
            style: theme.typography.body.copyWith(
              fontSize: size == PiInputSize.sm ? 13 : 14,
              color: disabled ? c.textDisabled : c.text,
            ),
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            if (showFlag) ...<Widget>[
              Text(
                country.flag,
                textHeightBehavior: piNormalizedTextHeightBehavior,
                style: theme.typography.body.copyWith(fontSize: 16),
              ),
              const SizedBox(width: PiSpacing.sm),
            ],
            Expanded(
              child: Text(
                country.localizedNationality(effectiveLocale),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textHeightBehavior: piNormalizedTextHeightBehavior,
                style: theme.typography.body.copyWith(
                  fontSize: size == PiInputSize.sm ? 13 : 14,
                  color: disabled ? c.textDisabled : c.text,
                ),
              ),
            ),
          ],
        );
      },
      optionBuilder:
          (
            BuildContext ctx,
            PiSelectOption<String> opt,
            bool isSelected,
            bool isHighlighted,
          ) {
            final PiCountry? country = byCode[opt.value];
            final String displayLabel =
                country?.localizedNationality(effectiveLocale) ?? opt.label;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                if (showFlag && country != null) ...<Widget>[
                  Text(
                    country.flag,
                    textHeightBehavior: piNormalizedTextHeightBehavior,
                    style: theme.typography.body.copyWith(fontSize: 15),
                  ),
                  const SizedBox(width: PiSpacing.sm),
                ],
                Expanded(
                  child: Text(
                    displayLabel,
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
                const SizedBox(width: PiSpacing.xs),
                Text(
                  opt.value,
                  textHeightBehavior: piNormalizedTextHeightBehavior,
                  style: theme.typography.caption.copyWith(
                    fontSize: 11,
                    color: c.textMuted,
                  ),
                ),
                if (isSelected) ...<Widget>[
                  const SizedBox(width: PiSpacing.sm),
                  PiIcon(PiIcons.check, size: 14, color: c.primary),
                ],
              ],
            );
          },
    );
  }
}
