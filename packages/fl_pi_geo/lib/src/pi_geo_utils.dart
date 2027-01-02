import 'dart:math' as math;

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'data/countries_data.dart';
import 'data/phone_rules_data.dart';
import 'data/vn_admin_data.dart';
import 'pi_geo_constants.dart';

List<PiVnProvince>? _cachedVnNewProvinces;
final Map<String, List<PiVnWard>> _cachedVnNewWards =
    <String, List<PiVnWard>>{};
List<PiVnOldProvince>? _cachedVnOldProvinces;
final Map<String, List<PiVnOldDistrict>> _cachedVnOldDistricts =
    <String, List<PiVnOldDistrict>>{};
final Map<String, List<PiVnOldWard>> _cachedVnOldWards =
    <String, List<PiVnOldWard>>{};
List<PiVnAddressMapping>? _cachedVnMappings;
final Map<String, Map<String, PiVnAddressMapping>> _cachedVnMappingsByProvince =
    <String, Map<String, PiVnAddressMapping>>{};
Map<String, PiCountry>? _cachedCountriesByCode;
Map<String, PiCountry>? _cachedCountriesByAlpha3;

/// Resolves the effective [PiGeoLocale] from an optional explicit [override]
/// or the ambient [PiLocalizations] in [context].
PiGeoLocale resolvePiGeoLocale(
  BuildContext context, {
  PiGeoLocale? override,
  PiGeoLocale fallback = PiGeoLocale.en,
}) {
  if (override != null) {
    return override;
  }
  final PiLocalizations? ambient = PiLocalizations.maybeOf(context);
  if (ambient != null) {
    return ambient.isVietnamese ? PiGeoLocale.vi : PiGeoLocale.en;
  }
  return fallback;
}

/// Complete Vietnam post-2025 2-tier administrative division dataset (all 34
/// provinces/centrally-governed cities and 3,321 wards/communes/special zones),
/// lazily decoded from [piVnNewProvinceCatalog] and [piVnNewWardsIndex].
List<PiVnProvince> get piVnNewProvinces {
  return _cachedVnNewProvinces ??= List<PiVnProvince>.unmodifiable(
    piVnNewProvinceCatalog.map(
      (PiVnProvinceMeta meta) => PiVnProvince(
        code: meta.code,
        name: meta.name,
        nameEn: meta.nameEn,
        region: meta.region,
        coordinate: meta.coordinate,
        wards: getPiVnNewWards(meta.code),
      ),
    ),
  );
}

/// Returns all post-2025 2-tier wards, communes, and special zones belonging
/// to [provinceCode], lazily decoded and cached per province.
List<PiVnWard> getPiVnNewWards(String provinceCode) {
  final List<PiVnWard>? cached = _cachedVnNewWards[provinceCode];
  if (cached != null) {
    return cached;
  }
  final String? packed = piVnNewWardsIndex[provinceCode];
  if (packed == null || packed.isEmpty) {
    return const <PiVnWard>[];
  }
  final List<String> lines = packed.split('\n');
  final List<PiVnWard> wards = <PiVnWard>[];
  for (final String line in lines) {
    if (line.isEmpty) {
      continue;
    }
    final List<String> parts = line.split('|');
    if (parts.length < 3) {
      continue;
    }
    wards.add(
      PiVnWard(
        code: parts[0],
        name: parts[1],
        nameEn: parts[2],
        provinceCode: provinceCode,
      ),
    );
  }
  final List<PiVnWard> unmodifiable = List<PiVnWard>.unmodifiable(wards);
  _cachedVnNewWards[provinceCode] = unmodifiable;
  return unmodifiable;
}

/// Complete Vietnam legacy 63-province 3-tier dataset (`Province -> District ->
/// Ward`), lazily decoded from [piVnOldProvincesIndex],
/// [piVnOldDistrictsIndex], and [piVnOldWardsIndex].
List<PiVnOldProvince> get piVnOldProvinces {
  return _cachedVnOldProvinces ??= List<PiVnOldProvince>.unmodifiable(
    piVnOldProvincesIndex.entries.map(
      (MapEntry<String, String> entry) => PiVnOldProvince(
        code: entry.key,
        name: entry.value,
        districts: getPiVnOldDistricts(entry.key),
      ),
    ),
  );
}

/// Returns legacy 3-tier districts for [oldProvinceCode], lazily decoded and
/// cached per legacy province.
List<PiVnOldDistrict> getPiVnOldDistricts(String oldProvinceCode) {
  final List<PiVnOldDistrict>? cached = _cachedVnOldDistricts[oldProvinceCode];
  if (cached != null) {
    return cached;
  }
  final String? packed = piVnOldDistrictsIndex[oldProvinceCode];
  if (packed == null || packed.isEmpty) {
    return const <PiVnOldDistrict>[];
  }
  final List<PiVnOldDistrict> districts = <PiVnOldDistrict>[];
  for (final String line in packed.split('\n')) {
    if (line.isEmpty) {
      continue;
    }
    final List<String> parts = line.split('|');
    if (parts.length < 2) {
      continue;
    }
    districts.add(
      PiVnOldDistrict(
        code: parts[0],
        name: parts[1],
        wards: getPiVnOldWards(parts[0]),
      ),
    );
  }
  final List<PiVnOldDistrict> unmodifiable = List<PiVnOldDistrict>.unmodifiable(
    districts,
  );
  _cachedVnOldDistricts[oldProvinceCode] = unmodifiable;
  return unmodifiable;
}

/// Returns legacy 3-tier wards/communes for [oldDistrictCode], lazily decoded
/// and cached per legacy district.
List<PiVnOldWard> getPiVnOldWards(String oldDistrictCode) {
  final List<PiVnOldWard>? cached = _cachedVnOldWards[oldDistrictCode];
  if (cached != null) {
    return cached;
  }
  final String? packed = piVnOldWardsIndex[oldDistrictCode];
  if (packed == null || packed.isEmpty) {
    return const <PiVnOldWard>[];
  }
  final List<PiVnOldWard> wards = <PiVnOldWard>[];
  for (final String line in packed.split('\n')) {
    if (line.isEmpty) {
      continue;
    }
    final List<String> parts = line.split('|');
    if (parts.length < 2) {
      continue;
    }
    wards.add(PiVnOldWard(code: parts[0], name: parts[1]));
  }
  final List<PiVnOldWard> unmodifiable = List<PiVnOldWard>.unmodifiable(wards);
  _cachedVnOldWards[oldDistrictCode] = unmodifiable;
  return unmodifiable;
}

/// Complete list of all 10,035 legacy 3-tier to post-2025 2-tier merger
/// mappings, lazily decoded from [piVnAddressMappingsIndex].
List<PiVnAddressMapping> get piVnAddressMappings {
  return _cachedVnMappings ??= List<PiVnAddressMapping>.unmodifiable(
    <PiVnAddressMapping>[
      for (final String oldProvinceCode in piVnAddressMappingsIndex.keys)
        ..._decodeProvinceMappings(oldProvinceCode).values,
    ],
  );
}

Map<String, PiVnAddressMapping> _decodeProvinceMappings(
  String oldProvinceCode,
) {
  final Map<String, PiVnAddressMapping>? cached =
      _cachedVnMappingsByProvince[oldProvinceCode];
  if (cached != null) {
    return cached;
  }
  final String? packed = piVnAddressMappingsIndex[oldProvinceCode];
  if (packed == null || packed.isEmpty) {
    return const <String, PiVnAddressMapping>{};
  }
  final Map<String, PiVnAddressMapping> map = <String, PiVnAddressMapping>{};
  for (final String line in packed.split('\n')) {
    if (line.isEmpty) {
      continue;
    }
    final List<String> parts = line.split('|');
    if (parts.length < 4) {
      continue;
    }
    final String oldDistrictCode = parts[0];
    final String oldWardCode = parts[1];
    final String newProvinceCode = parts[2];
    final String newWardCode = parts[3];
    final String noteFlag = parts.length > 4 ? parts[4] : '';
    final String? note = noteFlag.isEmpty
        ? null
        : piVnMappingNoteCodes[noteFlag];
    map['$oldDistrictCode|$oldWardCode'] = PiVnAddressMapping(
      oldProvinceCode: oldProvinceCode,
      oldDistrictCode: oldDistrictCode,
      oldWardCode: oldWardCode,
      newProvinceCode: newProvinceCode,
      newWardCode: newWardCode,
      note: note,
    );
  }
  _cachedVnMappingsByProvince[oldProvinceCode] = map;
  return map;
}

/// Finds a [PiVnProvince] by its 2-digit administrative code.
///
/// When [provinces] is omitted, looks up directly in [piVnNewProvinceCatalog]
/// and lazily decodes only the matching province's wards.
PiVnProvince? findPiVnProvince(String? code, {List<PiVnProvince>? provinces}) {
  if (code == null || code.isEmpty) {
    return null;
  }
  if (provinces != null) {
    for (final PiVnProvince province in provinces) {
      if (province.code == code) {
        return province;
      }
    }
    return null;
  }
  for (final PiVnProvinceMeta meta in piVnNewProvinceCatalog) {
    if (meta.code == code) {
      return PiVnProvince(
        code: meta.code,
        name: meta.name,
        nameEn: meta.nameEn,
        region: meta.region,
        coordinate: meta.coordinate,
        wards: getPiVnNewWards(meta.code),
      );
    }
  }
  return null;
}

/// Finds a post-2025 [PiVnWard] inside [provinceCode] by its 5-digit [wardCode].
///
/// When [wards] is provided, searches within [wards] (matching empty or exact
/// `provinceCode`). Otherwise, when [provinces] is provided, searches within
/// the matching province's `wards`. When both are omitted, lazily decodes
/// built-in wards for [provinceCode].
PiVnWard? findPiVnWard(
  String? provinceCode,
  String? wardCode, {
  List<PiVnWard>? wards,
  List<PiVnProvince>? provinces,
}) {
  if (provinceCode == null ||
      provinceCode.isEmpty ||
      wardCode == null ||
      wardCode.isEmpty) {
    return null;
  }
  if (wards != null) {
    for (final PiVnWard ward in wards) {
      if (ward.code == wardCode &&
          (ward.provinceCode.isEmpty || ward.provinceCode == provinceCode)) {
        return ward;
      }
    }
    return null;
  }
  if (provinces != null) {
    final PiVnProvince? province = findPiVnProvince(
      provinceCode,
      provinces: provinces,
    );
    if (province == null) {
      return null;
    }
    for (final PiVnWard ward in province.wards) {
      if (ward.code == wardCode) {
        return ward;
      }
    }
    return null;
  }
  for (final PiVnWard ward in getPiVnNewWards(provinceCode)) {
    if (ward.code == wardCode) {
      return ward;
    }
  }
  return null;
}

/// Resolves a legacy 3-tier Vietnamese unit to its post-reform 2-tier mapping.
///
/// When [mappings] is omitted, decodes and caches only [oldProvinceCode] for
/// O(1) lookup without materializing all 10,035 records.
PiVnAddressMapping? findPiVnMapping({
  required String oldProvinceCode,
  required String oldDistrictCode,
  required String oldWardCode,
  List<PiVnAddressMapping>? mappings,
}) {
  if (mappings != null) {
    for (final PiVnAddressMapping m in mappings) {
      if (m.oldProvinceCode == oldProvinceCode &&
          m.oldDistrictCode == oldDistrictCode &&
          m.oldWardCode == oldWardCode) {
        return m;
      }
    }
    return null;
  }
  final Map<String, PiVnAddressMapping> bucket = _decodeProvinceMappings(
    oldProvinceCode,
  );
  return bucket['$oldDistrictCode|$oldWardCode'];
}

/// Converts a legacy 3-tier Vietnam address (`Province / District / Ward`)
/// into a rich [PiVnConvertResult] targeting the post-2025 2-tier hierarchy.
///
/// Supports both exact ward-level conversion (when [oldWardCode] is provided)
/// and district-level fallback conversion (when [oldWardCode] is omitted or
/// empty). Optional [oldProvinces], [provinces], [wards], and [mappings]
/// override the built-in datasets when non-null.
PiVnConvertResult convertPiVnOldToNew({
  required String oldProvinceCode,
  required String oldDistrictCode,
  String? oldWardCode,
  String street = '',
  PiGeoLocale locale = PiGeoLocale.vi,
  List<PiVnOldProvince>? oldProvinces,
  List<PiVnProvince>? provinces,
  List<PiVnWard>? wards,
  List<PiVnAddressMapping>? mappings,
}) {
  final String trimmedWard = (oldWardCode ?? '').trim();
  final String oldProvinceName;
  final PiVnOldDistrict? oldDistrict;
  final PiVnOldWard? oldWard;

  if (oldProvinces != null) {
    final PiVnOldProvince? oldProvince = oldProvinces
        .where((PiVnOldProvince p) => p.code == oldProvinceCode)
        .cast<PiVnOldProvince?>()
        .firstOrNull;
    oldProvinceName = oldProvince?.name ?? oldProvinceCode;
    oldDistrict = oldProvince?.districts
        .where((PiVnOldDistrict d) => d.code == oldDistrictCode)
        .cast<PiVnOldDistrict?>()
        .firstOrNull;
    oldWard = trimmedWard.isEmpty
        ? null
        : oldDistrict?.wards
              .where((PiVnOldWard w) => w.code == trimmedWard)
              .cast<PiVnOldWard?>()
              .firstOrNull;
  } else {
    oldProvinceName = piVnOldProvincesIndex[oldProvinceCode] ?? oldProvinceCode;
    oldDistrict = getPiVnOldDistricts(oldProvinceCode)
        .where((PiVnOldDistrict d) => d.code == oldDistrictCode)
        .cast<PiVnOldDistrict?>()
        .firstOrNull;
    oldWard = trimmedWard.isEmpty
        ? null
        : getPiVnOldWards(oldDistrictCode)
              .where((PiVnOldWard w) => w.code == trimmedWard)
              .cast<PiVnOldWard?>()
              .firstOrNull;
  }
  final String trimmedStreet = street.trim();

  final PiVnOldAddressSummary oldSummary = PiVnOldAddressSummary(
    provinceCode: oldProvinceCode,
    provinceName: oldProvinceName,
    districtCode: oldDistrictCode,
    districtName: oldDistrict?.name ?? oldDistrictCode,
    wardCode: trimmedWard,
    wardName: trimmedWard.isEmpty ? '' : (oldWard?.name ?? trimmedWard),
    street: trimmedStreet,
  );

  PiVnAddressMapping? mapping;
  String? resolvedNote;

  if (trimmedWard.isNotEmpty) {
    mapping = findPiVnMapping(
      oldProvinceCode: oldProvinceCode,
      oldDistrictCode: oldDistrictCode,
      oldWardCode: trimmedWard,
      mappings: mappings,
    );
    resolvedNote = mapping?.note;
  } else {
    // District-level fallback conversion when no legacy ward is chosen.
    final Iterable<PiVnAddressMapping> districtMappings = mappings != null
        ? mappings.where(
            (PiVnAddressMapping m) =>
                m.oldProvinceCode == oldProvinceCode &&
                m.oldDistrictCode == oldDistrictCode,
          )
        : _decodeProvinceMappings(oldProvinceCode).values.where(
            (PiVnAddressMapping m) => m.oldDistrictCode == oldDistrictCode,
          );
    final List<PiVnAddressMapping> candidates = districtMappings.toList(
      growable: false,
    );
    if (candidates.isNotEmpty) {
      mapping = candidates.first;
      final Set<String> distinctNewWards = candidates
          .map((PiVnAddressMapping m) => '${m.newProvinceCode}:${m.newWardCode}')
          .toSet();
      if (distinctNewWards.length > 1) {
        resolvedNote = locale == PiGeoLocale.vi
            ? 'Quận/Huyện được chia thành nhiều phường/xã mới; chọn phường/xã cũ để chuyển đổi chính xác.'
            : 'District maps to multiple post-2025 wards; select a legacy ward for exact ward precision.';
      } else {
        resolvedNote = mapping.note;
      }
    }
  }

  if (mapping == null) {
    return PiVnConvertResult(oldAddress: oldSummary, matched: false);
  }

  final PiVnProvince? newProvince = findPiVnProvince(
    mapping.newProvinceCode,
    provinces: provinces,
  );
  final PiVnWard? newWard = findPiVnWard(
    mapping.newProvinceCode,
    mapping.newWardCode,
    wards: wards,
    provinces: provinces,
  );

  return PiVnConvertResult(
    oldAddress: oldSummary,
    matched: newProvince != null && newWard != null,
    note: resolvedNote,
    newAddress: PiVnNewAddressSummary(
      provinceCode: mapping.newProvinceCode,
      provinceName: newProvince != null
          ? newProvince.localizedName(locale)
          : mapping.newProvinceCode,
      wardCode: mapping.newWardCode,
      wardName: newWard != null
          ? newWard.localizedName(locale)
          : mapping.newWardCode,
      street: trimmedStreet,
    ),
  );
}

/// Formats a [PiAddressValue] into a comma-separated display string mirroring
/// `@ng-pi/geo`'s address formatter for both Vietnam 2-tier and international
/// addresses.
String formatPiAddressValue(
  PiAddressValue value, {
  PiGeoLocale locale = PiGeoLocale.vi,
  List<PiCountry> countries = piCountries,
}) {
  final String cc = value.countryCode.trim().toUpperCase();
  final List<String> parts = <String>[
    if (value.street.trim().isNotEmpty) value.street.trim(),
    if (value.addressLine2 != null && value.addressLine2!.trim().isNotEmpty)
      value.addressLine2!.trim(),
  ];

  if (cc == 'VN') {
    if (value.wardName != null && value.wardName!.isNotEmpty) {
      parts.add(value.wardName!);
    }
    if (value.provinceName != null && value.provinceName!.isNotEmpty) {
      parts.add(value.provinceName!);
    }
    if (parts.isNotEmpty) {
      parts.add(locale == PiGeoLocale.vi ? 'Việt Nam' : 'Vietnam');
    }
  } else {
    if (value.city != null && value.city!.trim().isNotEmpty) {
      parts.add(value.city!.trim());
    }
    if (value.stateOrRegion != null && value.stateOrRegion!.trim().isNotEmpty) {
      parts.add(value.stateOrRegion!.trim());
    }
    if (value.postalCode != null && value.postalCode!.trim().isNotEmpty) {
      parts.add(value.postalCode!.trim());
    }
    if (parts.isNotEmpty && cc.isNotEmpty) {
      final PiCountry? country = findPiCountryByCode(cc, countries: countries);
      if (country != null) {
        parts.add(country.localizedName(locale));
      }
    }
  }
  return parts.join(', ');
}

/// Finds a [PiCountry] by ISO-3166-1 alpha-2 (or alpha-3 when [useAlpha3] is
/// `true`) code, case-insensitively.
PiCountry? findPiCountryByCode(
  String? code, {
  List<PiCountry> countries = piCountries,
  bool useAlpha3 = false,
}) {
  if (code == null || code.trim().isEmpty) {
    return null;
  }
  final String normalized = code.trim().toUpperCase();
  if (identical(countries, piCountries)) {
    if (useAlpha3) {
      final Map<String, PiCountry> index = _cachedCountriesByAlpha3 ??=
          <String, PiCountry>{
            for (final PiCountry c in piCountries)
              if (c.alpha3 != null) c.alpha3!.toUpperCase(): c,
          };
      return index[normalized];
    }
    final Map<String, PiCountry> index = _cachedCountriesByCode ??=
        <String, PiCountry>{
          for (final PiCountry c in piCountries) c.code.toUpperCase(): c,
        };
    return index[normalized];
  }
  for (final PiCountry country in countries) {
    final String? candidate = useAlpha3 ? country.alpha3 : country.code;
    if (candidate?.toUpperCase() == normalized) {
      return country;
    }
  }
  return null;
}

/// Returns a new country list with [preferredCodes] pinned to the top in the
/// exact order specified, followed by all remaining entries.
List<PiCountry> sortPiCountriesWithPreferred(
  List<PiCountry> countries,
  List<String> preferredCodes,
) {
  if (preferredCodes.isEmpty) {
    return countries;
  }
  final Map<String, int> preferredOrder = <String, int>{};
  for (int i = 0; i < preferredCodes.length; i++) {
    preferredOrder[preferredCodes[i].trim().toUpperCase()] = i;
  }
  final List<PiCountry> top = <PiCountry>[];
  final List<PiCountry> rest = <PiCountry>[];
  for (final PiCountry country in countries) {
    final String alpha2 = country.code.toUpperCase();
    final String? alpha3 = country.alpha3?.toUpperCase();
    if (preferredOrder.containsKey(alpha2) ||
        (alpha3 != null && preferredOrder.containsKey(alpha3))) {
      top.add(country);
    } else {
      rest.add(country);
    }
  }
  top.sort((PiCountry a, PiCountry b) {
    final int idxA =
        preferredOrder[a.code.toUpperCase()] ??
        (a.alpha3 != null ? preferredOrder[a.alpha3!.toUpperCase()] : null) ??
        0;
    final int idxB =
        preferredOrder[b.code.toUpperCase()] ??
        (b.alpha3 != null ? preferredOrder[b.alpha3!.toUpperCase()] : null) ??
        0;
    return idxA.compareTo(idxB);
  });
  return <PiCountry>[...top, ...rest];
}

/// Returns all selectable nationalities (excluding uninhabited territories
/// where `isNationality == false`).
List<PiCountry> getPiNationalities({List<PiCountry> countries = piCountries}) {
  return countries
      .where((PiCountry c) => c.isNationality)
      .toList(growable: false);
}

/// Resolves the [PiPhoneCountryRule] for [countryCode], synthesizing a
/// compliant ITU-T E.164 fallback rule for countries without custom entries.
PiPhoneCountryRule findPiPhoneRule(
  String countryCode, {
  List<PiCountry> countries = piCountries,
}) {
  final String upper = countryCode.trim().toUpperCase();
  final PiPhoneCountryRule? exact = piPhoneRulesByCountry[upper];
  if (exact != null) {
    return exact;
  }
  final PiCountry? country = findPiCountryByCode(upper, countries: countries);
  return PiPhoneCountryRule(
    countryCode: country?.code ?? upper,
    dialCode: country?.dialCode ?? '+84',
    nationalPrefix: '0',
    minLength: piPhoneDefaultMinLength,
    maxLength: piPhoneDefaultMaxLength,
    formatGroups: piPhoneDefaultFormatGroups,
  );
}

/// Detects the matching [PiCountry] from a raw international digit string
/// starting with a calling code (e.g. `84901234567` -> `VN`, `6591234567` ->
/// `SG`, `14155552671` -> `US`).
PiCountry? findPiCountryByDialCode(
  String internationalDigits, {
  String? preferredCountryCode,
  List<PiCountry> countries = piCountries,
}) {
  final String digits = internationalDigits.replaceAll(
    piPhoneNonDigitPattern,
    '',
  );
  if (digits.isEmpty) {
    return null;
  }
  final String? preferredUpper = preferredCountryCode?.trim().toUpperCase();
  if (preferredUpper != null && preferredUpper.isNotEmpty) {
    final PiCountry? preferred = findPiCountryByCode(
      preferredUpper,
      countries: countries,
    );
    if (preferred != null) {
      final String prefDial = preferred.dialCode.replaceAll(
        piPhoneNonDigitPattern,
        '',
      );
      if (prefDial.isNotEmpty && digits.startsWith(prefDial)) {
        // Ensure no longer specific dial code matches unless identical length.
        final PiCountry? longest = _matchLongestDialCode(digits, countries);
        if (longest == null ||
            longest.dialCode.replaceAll(piPhoneNonDigitPattern, '').length <=
                prefDial.length) {
          return preferred;
        }
      }
    }
  }
  return _matchLongestDialCode(digits, countries);
}

PiCountry? _matchLongestDialCode(String digits, List<PiCountry> countries) {
  String? bestDial;
  for (final PiCountry country in countries) {
    final String dialDigits = country.dialCode.replaceAll(
      piPhoneNonDigitPattern,
      '',
    );
    if (dialDigits.isNotEmpty && digits.startsWith(dialDigits)) {
      if (bestDial == null || dialDigits.length > bestDial.length) {
        bestDial = dialDigits;
      }
    }
  }
  if (bestDial == null) {
    return null;
  }
  final String dialWithPlus = '+$bestDial';
  final String? primaryCode = piDialCodePrimaryCountry[dialWithPlus];
  if (primaryCode != null) {
    final PiCountry? primary = findPiCountryByCode(
      primaryCode,
      countries: countries,
    );
    if (primary != null) {
      return primary;
    }
  }
  for (final PiCountry country in countries) {
    if (country.dialCode == dialWithPlus) {
      return country;
    }
  }
  return null;
}

/// Applies pure-Dart `AsYouType` national formatting to [raw] for [countryCode].
///
/// Handles domestic trunk prefixes (such as Vietnam's leading `0` in
/// `090 123 4567` and `028 3823 4567`), NANP `(415) 555-2671` formatting, and
/// international `+` prefixed inputs without any external dependencies.
String formatPiPhoneAsYouType(
  String raw,
  String countryCode, {
  List<PiCountry> countries = piCountries,
}) {
  final String cleaned = raw.trim().replaceAll(piPhoneAllowedCharsPattern, '');
  if (cleaned.isEmpty) {
    return '';
  }

  String activeCode = countryCode.trim().toUpperCase();
  String digits = cleaned;
  bool keepInternationalPrefix = false;

  if (digits.startsWith('+')) {
    digits = digits.substring(1).replaceAll(piPhoneNonDigitPattern, '');
    final PiCountry? detected = findPiCountryByDialCode(
      digits,
      preferredCountryCode: activeCode,
      countries: countries,
    );
    if (detected != null) {
      activeCode = detected.code;
      final String dialDigits = detected.dialCode.replaceAll(
        piPhoneNonDigitPattern,
        '',
      );
      final String remainder = digits.substring(dialDigits.length);
      final PiPhoneCountryRule rule = findPiPhoneRule(
        activeCode,
        countries: countries,
      );
      final String grouped = _formatNationalSignificantDigits(remainder, rule);
      return grouped.isEmpty
          ? detected.dialCode
          : '${detected.dialCode} $grouped';
    }
    keepInternationalPrefix = true;
  }

  final String onlyDigits = digits.replaceAll(piPhoneNonDigitPattern, '');
  if (onlyDigits.isEmpty) {
    return keepInternationalPrefix ? '+' : '';
  }
  if (keepInternationalPrefix) {
    return '+$onlyDigits';
  }

  final PiPhoneCountryRule rule = findPiPhoneRule(
    activeCode,
    countries: countries,
  );
  return _formatDomesticDigits(onlyDigits, rule);
}

String _formatDomesticDigits(String digits, PiPhoneCountryRule rule) {
  if (digits.isEmpty) {
    return '';
  }
  if (rule.nanpParentheses) {
    final String stripped = (digits.length == 11 && digits.startsWith('1'))
        ? digits.substring(1)
        : digits;
    if (stripped.length <= 3) {
      return stripped;
    }
    if (stripped.length <= 6) {
      return '(${stripped.substring(0, 3)}) ${stripped.substring(3)}';
    }
    final int end = math.min(10, stripped.length);
    final String main =
        '(${stripped.substring(0, 3)}) ${stripped.substring(3, 6)}-${stripped.substring(6, end)}';
    return stripped.length > 10 ? '$main ${stripped.substring(10)}' : main;
  }

  if (rule.countryCode == 'VN' && digits.startsWith('0')) {
    // Landline (02x -> 11 digits with trunk 0): 028 3823 4567
    if (digits.length >= 2 && digits[1] == '2') {
      return _applyDigitGroups(digits, const <int>[3, 4, 4]);
    }
    // Mobile (03/05/07/08/09 -> 10 digits with trunk 0): 090 123 4567
    return _applyDigitGroups(digits, const <int>[3, 3, 4]);
  }

  if (rule.nationalPrefix.isNotEmpty &&
      digits.startsWith(rule.nationalPrefix) &&
      rule.trunkFormatGroups.isNotEmpty) {
    return _applyDigitGroups(digits, rule.trunkFormatGroups);
  }
  return _formatNationalSignificantDigits(digits, rule);
}

String _formatNationalSignificantDigits(String nsn, PiPhoneCountryRule rule) {
  if (nsn.isEmpty) {
    return '';
  }
  if (rule.countryCode == 'VN' && nsn.startsWith('2')) {
    return _applyDigitGroups(nsn, const <int>[2, 4, 4]);
  }
  return _applyDigitGroups(nsn, rule.formatGroups);
}

String _applyDigitGroups(String digits, List<int> groups) {
  if (digits.isEmpty || groups.isEmpty) {
    return digits;
  }
  final StringBuffer out = StringBuffer();
  int offset = 0;
  for (final int groupSize in groups) {
    if (offset >= digits.length) {
      break;
    }
    if (out.isNotEmpty) {
      out.write(' ');
    }
    final int end = math.min(offset + groupSize, digits.length);
    out.write(digits.substring(offset, end));
    offset = end;
  }
  if (offset < digits.length) {
    if (out.isNotEmpty) {
      out.write(' ');
    }
    out.write(digits.substring(offset));
  }
  return out.toString();
}

/// Parses, normalizes, formats, and validates a phone number in pure Dart.
///
/// Strips domestic trunk prefixes (`0901234567` -> `+84901234567`), auto-detects
/// country codes when prefixed with `+` or `00`, and returns structured
/// [PiPhoneValue] metadata with `e164`, `nationalNumber`,
/// `internationalNumber`, `countryCode`, `dialCode`, `isValid`, and
/// `isPossible`.
PiPhoneValue parsePiPhoneNumber(
  String raw, {
  String defaultCountryCode = 'VN',
  List<PiCountry> countries = piCountries,
}) {
  final String trimmed = raw.trim();
  final String fallbackCode = defaultCountryCode.trim().toUpperCase().isEmpty
      ? 'VN'
      : defaultCountryCode.trim().toUpperCase();
  final PiCountry fallbackCountry =
      findPiCountryByCode(fallbackCode, countries: countries) ??
      findPiCountryByCode('VN', countries: countries) ??
      (countries.isNotEmpty ? countries.first : piCountries.first);

  if (trimmed.isEmpty) {
    return PiPhoneValue.empty(
      countryCode: fallbackCountry.code,
      dialCode: fallbackCountry.dialCode,
    );
  }

  String activeCode = fallbackCountry.code;
  String activeDialCode = fallbackCountry.dialCode;
  String cleaned = trimmed.replaceAll(piPhoneAllowedCharsPattern, '');
  if (cleaned.startsWith('00')) {
    cleaned = '+${cleaned.substring(2)}';
  }

  String nsn = '';
  bool hadInternationalPrefix = false;

  if (cleaned.startsWith('+')) {
    hadInternationalPrefix = true;
    final String intlDigits = cleaned
        .substring(1)
        .replaceAll(piPhoneNonDigitPattern, '');
    final PiCountry? detected = findPiCountryByDialCode(
      intlDigits,
      preferredCountryCode: activeCode,
      countries: countries,
    );
    if (detected != null) {
      activeCode = detected.code;
      activeDialCode = detected.dialCode;
      final String dialDigits = detected.dialCode.replaceAll(
        piPhoneNonDigitPattern,
        '',
      );
      nsn = intlDigits.substring(dialDigits.length);
    } else {
      nsn = intlDigits;
    }
  } else {
    nsn = cleaned.replaceAll(piPhoneNonDigitPattern, '');
  }

  final PiPhoneCountryRule rule = findPiPhoneRule(
    activeCode,
    countries: countries,
  );
  activeDialCode = rule.dialCode;

  // Strip country dial digits if entered without `+` and length clearly
  // includes the dial prefix (e.g. `84901234567`).
  if (!hadInternationalPrefix) {
    final String dialDigits = activeDialCode.replaceAll(
      piPhoneNonDigitPattern,
      '',
    );
    if (dialDigits.isNotEmpty &&
        nsn.startsWith(dialDigits) &&
        nsn.length - dialDigits.length >= rule.minLength &&
        nsn.length - dialDigits.length <= rule.maxLength) {
      nsn = nsn.substring(dialDigits.length);
    }
  }

  // Strip domestic national trunk prefix (e.g. Vietnam leading `0` -> `090...`
  // becomes `90...`, or `+84 090...` becomes `90...`).
  final bool hadTrunkPrefix =
      rule.nationalPrefix.isNotEmpty && nsn.startsWith(rule.nationalPrefix);
  if (hadTrunkPrefix) {
    final String withoutTrunk = nsn.substring(rule.nationalPrefix.length);
    // Avoid stripping `1` from a 10-digit US number unless 11 digits.
    final bool shouldStrip =
        rule.nationalPrefix == '0' ||
        rule.nationalPrefix == '8' ||
        (rule.nationalPrefix == '1' && withoutTrunk.length == rule.maxLength);
    if (shouldStrip) {
      nsn = withoutTrunk;
    }
  }

  final int len = nsn.length;
  final bool isPossible = len >= rule.minLength && len <= rule.maxLength;
  final bool isValid = _validateNationalSignificantNumber(nsn, rule);

  final String e164 = nsn.isNotEmpty
      ? (isPossible ? '$activeDialCode$nsn' : '$activeDialCode$nsn')
      : '';

  final String nationalDigits = rule.nationalPrefix == '0' && nsn.isNotEmpty
      ? '0$nsn'
      : nsn;
  final String nationalNumber = _formatDomesticDigits(nationalDigits, rule);
  final String formattedNsn = _formatNationalSignificantDigits(nsn, rule);
  final String internationalNumber = formattedNsn.isEmpty
      ? activeDialCode
      : '$activeDialCode $formattedNsn';

  return PiPhoneValue(
    e164: e164,
    nationalNumber: nationalNumber,
    internationalNumber: internationalNumber,
    countryCode: activeCode,
    dialCode: activeDialCode,
    isValid: isValid,
    isPossible: isPossible,
  );
}

bool _validateNationalSignificantNumber(String nsn, PiPhoneCountryRule rule) {
  if (nsn.isEmpty) {
    return false;
  }
  final int len = nsn.length;
  if (len < rule.minLength || len > rule.maxLength) {
    return false;
  }
  if (rule.validLengths.isNotEmpty && !rule.validLengths.contains(len)) {
    return false;
  }
  if (rule.validLeadingDigits.isNotEmpty &&
      !rule.validLeadingDigits.any(nsn.startsWith)) {
    return false;
  }
  // Vietnam-specific precision check: landlines (`2xx...`) have 10 NSN digits;
  // mobile numbers (`3/5/7/8/9xx...`) have 9 NSN digits.
  if (rule.countryCode == 'VN') {
    if (nsn.startsWith('2')) {
      return len == 10;
    }
    return len == 9;
  }
  return true;
}

/// Formats a [PiGeoCoordinate] with cardinal hemisphere suffixes.
String formatPiCoordinate(PiGeoCoordinate coord) {
  final String latDir = coord.latitude >= 0 ? 'N' : 'S';
  final String lngDir = coord.longitude >= 0 ? 'E' : 'W';
  return '${coord.latitude.abs().toStringAsFixed(4)}° $latDir, '
      '${coord.longitude.abs().toStringAsFixed(4)}° $lngDir';
}

/// Projects a WGS-84 coordinate inside [PiGeoBounds] onto normalized canvas
/// coordinates `(0..width, 0..height)`.
Offset projectPiGeoCoordinate(PiGeoCoordinate coord, Size canvasSize) {
  final double nx =
      ((coord.longitude - PiGeoBounds.minLng) /
              (PiGeoBounds.maxLng - PiGeoBounds.minLng))
          .clamp(0.05, 0.95);
  final double ny =
      (1.0 -
              (coord.latitude - PiGeoBounds.minLat) /
                  (PiGeoBounds.maxLat - PiGeoBounds.minLat))
          .clamp(0.05, 0.95);
  return Offset(nx * canvasSize.width, ny * canvasSize.height);
}

/// Converts a tapped canvas offset back into a WGS-84 coordinate within
/// [PiGeoBounds].
PiGeoCoordinate unprojectPiGeoOffset(Offset local, Size canvasSize) {
  final double nx = (local.dx / math.max(1.0, canvasSize.width)).clamp(
    0.0,
    1.0,
  );
  final double ny = (local.dy / math.max(1.0, canvasSize.height)).clamp(
    0.0,
    1.0,
  );
  final double lng =
      PiGeoBounds.minLng + nx * (PiGeoBounds.maxLng - PiGeoBounds.minLng);
  final double lat =
      PiGeoBounds.maxLat - ny * (PiGeoBounds.maxLat - PiGeoBounds.minLat);
  return PiGeoCoordinate(
    latitude: double.parse(lat.toStringAsFixed(4)),
    longitude: double.parse(lng.toStringAsFixed(4)),
  );
}
