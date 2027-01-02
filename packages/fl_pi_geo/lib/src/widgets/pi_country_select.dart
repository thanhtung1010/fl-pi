import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/widgets.dart';

import '../data/countries_data.dart';
import '../pi_geo_constants.dart';
import '../pi_geo_utils.dart';

/// Searchable ISO-3166-1 country selector mirroring `@ng-pi/geo`
/// `PiCountrySelect`.
///
/// Reuses [PiSelect] (`searchable: true`, full trigger-width dropdown alignment,
/// `40.0` option row height) and exposes an inline [loading] spinner inside the
/// `40.0` trigger without blocking outer page rendering.
class PiCountrySelect extends StatelessWidget {
  /// Creates a searchable country selector.
  const PiCountrySelect({
    super.key,
    this.value,
    this.onChanged,
    this.countries,
    this.preferredCountries = piGeoDefaultPreferredCountries,
    this.locale,
    this.showFlag = true,
    this.showDialCode = false,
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

  /// Currently selected ISO-3166-1 alpha-2 country code (e.g. `'VN'`).
  final String? value;

  /// Callback invoked when the selected country changes or is cleared.
  final ValueChanged<String?>? onChanged;

  /// Optional custom country catalog; when `null`, uses all 249 built-in
  /// ISO-3166-1 entries in [piCountries].
  final List<PiCountry>? countries;

  /// Country codes pinned to the top of the dropdown list in order.
  final List<String> preferredCountries;

  /// Optional locale override; when `null`, follows ambient [PiLocalizations].
  final PiGeoLocale? locale;

  /// Whether Unicode flag emojis are displayed in the trigger and options.
  final bool showFlag;

  /// Whether calling dial codes (e.g. `+84`) are displayed alongside names.
  final bool showDialCode;

  /// Whether a clear button is displayed when a country is selected.
  final bool clearable;

  /// Whether country options are loading; renders an inline spinner inside the
  /// trigger without blocking page rendering.
  final bool loading;

  /// Density-scaled control height variant (`sm: 32`, `md: 40`, `lg: 44`).
  final PiInputSize size;

  /// Semantic validation status tone.
  final PiGeoStatus status;

  /// Whether interaction is disabled.
  final bool disabled;

  /// Whether the selector prevents opening or changing selection while keeping
  /// standard text contrast.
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

  /// Empty-results caption when no countries match the query.
  final String? emptyText;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiGeoLocale effectiveLocale = resolvePiGeoLocale(
      context,
      override: locale,
    );
    final List<PiCountry> ordered = sortPiCountriesWithPreferred(
      countries ?? piCountries,
      preferredCountries,
    );
    final Map<String, PiCountry> byCode = <String, PiCountry>{
      for (final PiCountry country in ordered) country.code.toUpperCase(): country,
    };

    final String? normalizedValue = value?.trim().toUpperCase();
    final PiInputStatus mappedStatus = switch (status) {
      PiGeoStatus.error => PiInputStatus.error,
      PiGeoStatus.warning => PiInputStatus.warning,
      PiGeoStatus.standard => PiInputStatus.standard,
    };

    final List<PiSelectOption<String>> options = ordered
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
      options: options,
      value: normalizedValue,
      onChanged: onChanged,
      searchable: true,
      allowClear: clearable,
      clearLabel: PiGeoStrings.text(effectiveLocale, 'countryClearLabel'),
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
          placeholder ?? PiGeoStrings.text(effectiveLocale, 'countryPlaceholder'),
      searchPlaceholder:
          searchPlaceholder ??
          PiGeoStrings.text(effectiveLocale, 'countrySearchPlaceholder'),
      emptyText:
          emptyText ?? PiGeoStrings.text(effectiveLocale, 'countryEmptyText'),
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
                country.localizedName(effectiveLocale),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textHeightBehavior: piNormalizedTextHeightBehavior,
                style: theme.typography.body.copyWith(
                  fontSize: size == PiInputSize.sm ? 13 : 14,
                  color: disabled ? c.textDisabled : c.text,
                ),
              ),
            ),
            if (showDialCode) ...<Widget>[
              const SizedBox(width: PiSpacing.sm),
              Text(
                country.dialCode,
                textHeightBehavior: piNormalizedTextHeightBehavior,
                style: theme.typography.caption.copyWith(color: c.textMuted),
              ),
            ],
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
            final String displayName =
                country?.localizedName(effectiveLocale) ?? opt.label;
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
                  const SizedBox(width: PiSpacing.xs),
                  Text(
                    country.code,
                    textHeightBehavior: piNormalizedTextHeightBehavior,
                    style: theme.typography.caption.copyWith(
                      fontSize: 11,
                      color: c.textMuted,
                    ),
                  ),
                ],
                if (showDialCode && country != null) ...<Widget>[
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
    );
  }
}
