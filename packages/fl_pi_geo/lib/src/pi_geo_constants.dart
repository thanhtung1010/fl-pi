import 'package:flutter/widgets.dart';

/// Supported display locales for geographic labels and administrative names.
enum PiGeoLocale {
  /// Vietnamese (`vi`) labels.
  vi,

  /// English (`en`) labels.
  en,
}

/// Validation status tones for geographic form controls.
enum PiGeoStatus {
  /// Neutral standard state.
  standard,

  /// Error validation state.
  error,

  /// Warning validation state.
  warning,
}

/// Macro geographic regions of Vietnam.
enum PiVnRegion {
  /// Northern Vietnam (`Miền Bắc`).
  north('North Vietnam', 'Miền Bắc'),

  /// Central Vietnam (`Miền Trung`).
  central('Central Vietnam', 'Miền Trung'),

  /// Southern Vietnam (`Miền Nam`).
  south('South Vietnam', 'Miền Nam');

  /// Creates a [PiVnRegion].
  const PiVnRegion(this.nameEn, this.nameVi);

  /// English display name.
  final String nameEn;

  /// Vietnamese display name.
  final String nameVi;
}

/// Geographic coordinate pair (WGS-84 latitude / longitude).
@immutable
class PiGeoCoordinate {
  /// Creates a [PiGeoCoordinate].
  const PiGeoCoordinate({required this.latitude, required this.longitude});

  /// Geographic latitude in decimal degrees.
  final double latitude;

  /// Geographic longitude in decimal degrees.
  final double longitude;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PiGeoCoordinate &&
            other.latitude == latitude &&
            other.longitude == longitude);
  }

  @override
  int get hashCode => Object.hash(latitude, longitude);
}

/// ISO-3166-1 country and nationality metadata mirroring `@ng-pi/geo`
/// `PiCountry`.
@immutable
class PiCountry {
  /// Creates a [PiCountry] metadata entry.
  const PiCountry({
    required this.code,
    required this.dialCode,
    required this.flag,
    required this.nameEn,
    required this.nameVi,
    required this.nationalityEn,
    required this.nationalityVi,
    this.alpha3,
    this.isNationality = true,
  });

  /// ISO-3166-1 alpha-2 country code (e.g. `VN`, `SG`, `US`).
  final String code;

  /// Optional ISO-3166-1 alpha-3 country code (e.g. `VNM`, `SGP`, `USA`).
  final String? alpha3;

  /// International calling prefix including leading `+` (e.g. `+84`).
  final String dialCode;

  /// Regional indicator Unicode flag emoji (e.g. `🇻🇳`).
  final String flag;

  /// English country display name.
  final String nameEn;

  /// Vietnamese country display name.
  final String nameVi;

  /// English nationality / demonym label.
  final String nationalityEn;

  /// Vietnamese nationality / demonym label.
  final String nationalityVi;

  /// Whether this entry represents a selectable nationality/citizenship.
  final bool isNationality;

  /// Localized country name for [locale].
  String localizedName(PiGeoLocale locale) =>
      locale == PiGeoLocale.vi ? nameVi : nameEn;

  /// Localized nationality / demonym for [locale].
  String localizedNationality(PiGeoLocale locale) =>
      locale == PiGeoLocale.vi ? nationalityVi : nationalityEn;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PiCountry &&
            other.code == code &&
            other.alpha3 == alpha3 &&
            other.dialCode == dialCode &&
            other.flag == flag &&
            other.nameEn == nameEn &&
            other.nameVi == nameVi &&
            other.nationalityEn == nationalityEn &&
            other.nationalityVi == nationalityVi &&
            other.isNationality == isNationality);
  }

  @override
  int get hashCode => Object.hash(
    code,
    alpha3,
    dialCode,
    flag,
    nameEn,
    nameVi,
    nationalityEn,
    nationalityVi,
    isNationality,
  );
}

/// Alias for [PiCountry] representing a selectable nationality / demonym entry.
typedef PiNationality = PiCountry;

/// Structured international phone metadata emitted by `PiPhoneInput`.
@immutable
class PiPhoneValue {
  /// Creates a [PiPhoneValue].
  const PiPhoneValue({
    required this.e164,
    required this.nationalNumber,
    required this.countryCode,
    required this.dialCode,
    required this.isValid,
    required this.isPossible,
    this.internationalNumber = '',
  });

  /// Empty phone value for [countryCode] and [dialCode].
  const PiPhoneValue.empty({this.countryCode = 'VN', this.dialCode = '+84'})
    : e164 = '',
      nationalNumber = '',
      internationalNumber = '',
      isValid = false,
      isPossible = false;

  /// Canonical E.164 representation (e.g. `+84901234567`) or raw fallback.
  final String e164;

  /// Formatted national phone number (e.g. `090 123 4567`).
  final String nationalNumber;

  /// Formatted international phone number (e.g. `+84 90 123 4567`).
  final String internationalNumber;

  /// ISO-3166-1 alpha-2 country code (e.g. `VN`).
  final String countryCode;

  /// International calling code with leading `+` (e.g. `+84`).
  final String dialCode;

  /// Whether the number satisfies the country's length and prefix rules.
  final bool isValid;

  /// Whether the number has a plausible national digit length for the country.
  final bool isPossible;

  /// Serializes this metadata to a JSON-compatible map for debugging or forms.
  Map<String, Object> toJson() {
    return <String, Object>{
      'e164': e164,
      'nationalNumber': nationalNumber,
      'internationalNumber': internationalNumber,
      'countryCode': countryCode,
      'dialCode': dialCode,
      'isValid': isValid,
      'isPossible': isPossible,
    };
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PiPhoneValue &&
            other.e164 == e164 &&
            other.nationalNumber == nationalNumber &&
            other.internationalNumber == internationalNumber &&
            other.countryCode == countryCode &&
            other.dialCode == dialCode &&
            other.isValid == isValid &&
            other.isPossible == isPossible);
  }

  @override
  int get hashCode => Object.hash(
    e164,
    nationalNumber,
    internationalNumber,
    countryCode,
    dialCode,
    isValid,
    isPossible,
  );
}

/// Pure-Dart phone formatting and validation rule for a country dial code.
@immutable
class PiPhoneCountryRule {
  /// Creates a [PiPhoneCountryRule].
  const PiPhoneCountryRule({
    required this.countryCode,
    required this.dialCode,
    this.nationalPrefix = '0',
    required this.minLength,
    required this.maxLength,
    this.validLengths = const <int>[],
    this.validLeadingDigits = const <String>[],
    this.formatGroups = const <int>[3, 3, 4],
    this.trunkFormatGroups = const <int>[],
    this.nanpParentheses = false,
    this.exampleNational = '',
  });

  /// ISO-3166-1 alpha-2 country code.
  final String countryCode;

  /// Dial code with leading `+` (e.g. `+84`).
  final String dialCode;

  /// Domestic trunk prefix stripped when forming E.164 (e.g. `0`, or `''`).
  final String nationalPrefix;

  /// Minimum national significant number (NSN) length (excluding trunk prefix).
  final int minLength;

  /// Maximum national significant number (NSN) length (excluding trunk prefix).
  final int maxLength;

  /// Exact valid NSN lengths; when empty, any length in `[minLength, maxLength]`
  /// is considered valid.
  final List<int> validLengths;

  /// Allowed leading digit prefixes for the NSN (empty allows any non-zero).
  final List<String> validLeadingDigits;

  /// Digit group sizes when formatting NSN without trunk prefix.
  final List<int> formatGroups;

  /// Optional digit group sizes when formatting with [nationalPrefix] prepended.
  final List<int> trunkFormatGroups;

  /// Whether to format as NANP `(XXX) XXX-XXXX` for national display.
  final bool nanpParentheses;

  /// Example national phone placeholder string.
  final String exampleNational;
}

/// Vietnam post-2025 2-tier ward / commune / special-zone unit mirroring
/// `@ng-pi/geo` `PiVnWard`.
@immutable
class PiVnWard {
  /// Creates a [PiVnWard].
  const PiVnWard({
    required this.code,
    required this.name,
    required this.nameEn,
    required this.provinceCode,
  });

  /// Unique 5-digit administrative ward/commune code.
  final String code;

  /// Official Vietnamese display name.
  final String name;

  /// English / ASCII display name.
  final String nameEn;

  /// Parent post-2025 2-digit province code.
  final String provinceCode;

  /// Localized label for [locale].
  String localizedName(PiGeoLocale locale) =>
      locale == PiGeoLocale.vi ? name : nameEn;
}

/// Lightweight metadata descriptor for a Vietnam post-2025 province/city.
@immutable
class PiVnProvinceMeta {
  /// Creates a [PiVnProvinceMeta].
  const PiVnProvinceMeta({
    required this.code,
    required this.name,
    required this.nameEn,
    required this.region,
    required this.coordinate,
  });

  /// Official 2-digit administrative province/city code.
  final String code;

  /// Official Vietnamese display name.
  final String name;

  /// English display name.
  final String nameEn;

  /// Macro geographic region of Vietnam.
  final PiVnRegion region;

  /// Representative WGS-84 coordinate for map plotting.
  final PiGeoCoordinate coordinate;

  /// Localized label for [locale].
  String localizedName(PiGeoLocale locale) =>
      locale == PiGeoLocale.vi ? name : nameEn;
}

/// Vietnam post-2025 2-tier province / municipality mirroring `@ng-pi/geo`
/// `PiVnProvince`, enriched with region and representative coordinates.
@immutable
class PiVnProvince {
  /// Creates a [PiVnProvince].
  const PiVnProvince({
    required this.code,
    required this.name,
    required this.nameEn,
    required this.region,
    required this.coordinate,
    required this.wards,
  });

  /// Official 2-digit administrative province/city code.
  final String code;

  /// Official Vietnamese display name.
  final String name;

  /// English display name.
  final String nameEn;

  /// Macro geographic region classification.
  final PiVnRegion region;

  /// Representative WGS-84 latitude and longitude pair.
  final PiGeoCoordinate coordinate;

  /// Child wards, communes, or special zones belonging to this province.
  final List<PiVnWard> wards;

  /// Localized label for [locale].
  String localizedName(PiGeoLocale locale) =>
      locale == PiGeoLocale.vi ? name : nameEn;
}

/// Vietnam legacy 3-tier ward descriptor mirroring `@ng-pi/geo` `PiVnOldWard`.
@immutable
class PiVnOldWard {
  /// Creates a [PiVnOldWard].
  const PiVnOldWard({required this.code, required this.name});

  /// Legacy 5-digit ward/commune code.
  final String code;

  /// Legacy Vietnamese display name.
  final String name;
}

/// Vietnam legacy 3-tier district descriptor mirroring `@ng-pi/geo`.
@immutable
class PiVnOldDistrict {
  /// Creates a [PiVnOldDistrict].
  const PiVnOldDistrict({
    required this.code,
    required this.name,
    required this.wards,
  });

  /// Legacy 3-digit district code.
  final String code;

  /// Legacy Vietnamese display name.
  final String name;

  /// Child legacy wards/communes belonging to this district.
  final List<PiVnOldWard> wards;
}

/// Vietnam legacy 3-tier province descriptor mirroring `@ng-pi/geo`.
@immutable
class PiVnOldProvince {
  /// Creates a [PiVnOldProvince].
  const PiVnOldProvince({
    required this.code,
    required this.name,
    required this.districts,
  });

  /// Legacy 2-digit province code.
  final String code;

  /// Legacy Vietnamese display name.
  final String name;

  /// Child legacy districts belonging to this province.
  final List<PiVnOldDistrict> districts;
}

/// Mapping from a legacy 3-tier administrative unit to its post-2025 2-tier
/// administrative unit.
@immutable
class PiVnAddressMapping {
  /// Creates a [PiVnAddressMapping].
  const PiVnAddressMapping({
    required this.oldProvinceCode,
    required this.oldDistrictCode,
    required this.oldWardCode,
    required this.newProvinceCode,
    required this.newWardCode,
    this.note,
  });

  /// Legacy 2-digit province code.
  final String oldProvinceCode;

  /// Legacy 3-digit district code.
  final String oldDistrictCode;

  /// Legacy 5-digit ward/commune code.
  final String oldWardCode;

  /// Post-2025 2-digit province/city code.
  final String newProvinceCode;

  /// Post-2025 5-digit ward/commune code.
  final String newWardCode;

  /// Optional human-readable merger or split note.
  final String? note;
}

/// Resolved legacy 3-tier address descriptor in a [PiVnConvertResult].
@immutable
class PiVnOldAddressSummary {
  /// Creates a [PiVnOldAddressSummary].
  const PiVnOldAddressSummary({
    required this.provinceCode,
    required this.provinceName,
    required this.districtCode,
    required this.districtName,
    required this.wardCode,
    required this.wardName,
    this.street = '',
  });

  /// Legacy province code.
  final String provinceCode;

  /// Legacy province name.
  final String provinceName;

  /// Legacy district code.
  final String districtCode;

  /// Legacy district name.
  final String districtName;

  /// Legacy ward code.
  final String wardCode;

  /// Legacy ward name.
  final String wardName;

  /// Optional street or house number.
  final String street;
}

/// Resolved post-2025 2-tier address descriptor in a [PiVnConvertResult].
@immutable
class PiVnNewAddressSummary {
  /// Creates a [PiVnNewAddressSummary].
  const PiVnNewAddressSummary({
    required this.provinceCode,
    required this.provinceName,
    required this.wardCode,
    required this.wardName,
    this.street = '',
  });

  /// Post-2025 province code.
  final String provinceCode;

  /// Post-2025 province name.
  final String provinceName;

  /// Post-2025 ward code.
  final String wardCode;

  /// Post-2025 ward name.
  final String wardName;

  /// Optional street or house number.
  final String street;
}

/// Result of converting a legacy 3-tier Vietnam address to a post-2025 2-tier
/// administrative unit, mirroring `@ng-pi/geo` `PiVnConvertResult`.
@immutable
class PiVnConvertResult {
  /// Creates a [PiVnConvertResult].
  const PiVnConvertResult({
    required this.oldAddress,
    required this.matched,
    this.newAddress,
    this.note,
  });

  /// Source legacy 3-tier administrative unit.
  final PiVnOldAddressSummary oldAddress;

  /// Mapped post-2025 2-tier administrative unit, or `null` if unmatched.
  final PiVnNewAddressSummary? newAddress;

  /// Whether a post-2025 2-tier match was found.
  final bool matched;

  /// Optional merger/split note explaining the mapping.
  final String? note;

  /// Converts [newAddress] into a [PiAddressValue] when matched.
  PiAddressValue? toAddressValue() {
    final PiVnNewAddressSummary? target = newAddress;
    if (!matched || target == null) {
      return null;
    }
    return PiAddressValue(
      countryCode: 'VN',
      provinceCode: target.provinceCode,
      provinceName: target.provinceName,
      wardCode: target.wardCode,
      wardName: target.wardName,
      street: target.street,
    );
  }
}

/// Selected structured address value mirroring `@ng-pi/geo` `PiAddressValue`.
@immutable
class PiAddressValue {
  /// Creates a [PiAddressValue].
  const PiAddressValue({
    this.countryCode = 'VN',
    this.provinceCode,
    this.provinceName,
    this.wardCode,
    this.wardName,
    this.street = '',
    this.addressLine2,
    this.city,
    this.stateOrRegion,
    this.postalCode,
  });

  /// ISO-3166-1 alpha-2 country code (defaults to `VN`).
  final String countryCode;

  /// Vietnam post-2025 2-digit province/city code.
  final String? provinceCode;

  /// Vietnam post-2025 province/city display name.
  final String? provinceName;

  /// Vietnam post-2025 5-digit ward/commune code.
  final String? wardCode;

  /// Vietnam post-2025 ward/commune display name.
  final String? wardName;

  /// Street name / house number (primary address line).
  final String street;

  /// Optional apartment, suite, floor, or building detail.
  final String? addressLine2;

  /// City name for non-Vietnam international addresses.
  final String? city;

  /// State, prefecture, or region for non-Vietnam international addresses.
  final String? stateOrRegion;

  /// Postal or ZIP code for non-Vietnam international addresses.
  final String? postalCode;

  /// Alias for [street] matching `@ng-pi/geo` `addressLine1`.
  String get addressLine1 => street;

  /// Returns a copy of this address with selected fields overridden.
  PiAddressValue copyWith({
    String? countryCode,
    String? provinceCode,
    String? provinceName,
    String? wardCode,
    String? wardName,
    String? street,
    String? addressLine2,
    String? city,
    String? stateOrRegion,
    String? postalCode,
    bool clearProvince = false,
    bool clearWard = false,
    bool clearAddressLine2 = false,
    bool clearInternational = false,
  }) {
    return PiAddressValue(
      countryCode: countryCode ?? this.countryCode,
      provinceCode: clearProvince ? null : (provinceCode ?? this.provinceCode),
      provinceName: clearProvince ? null : (provinceName ?? this.provinceName),
      wardCode: (clearProvince || clearWard)
          ? null
          : (wardCode ?? this.wardCode),
      wardName: (clearProvince || clearWard)
          ? null
          : (wardName ?? this.wardName),
      street: street ?? this.street,
      addressLine2: clearAddressLine2
          ? null
          : (addressLine2 ?? this.addressLine2),
      city: clearInternational ? null : (city ?? this.city),
      stateOrRegion: clearInternational
          ? null
          : (stateOrRegion ?? this.stateOrRegion),
      postalCode: clearInternational ? null : (postalCode ?? this.postalCode),
    );
  }

  /// Serializes this address to a JSON-compatible map.
  Map<String, Object?> toJson() {
    return <String, Object?>{
      'countryCode': countryCode,
      if (provinceCode != null) 'provinceCode': provinceCode,
      if (provinceName != null) 'provinceName': provinceName,
      if (wardCode != null) 'wardCode': wardCode,
      if (wardName != null) 'wardName': wardName,
      if (city != null && city!.isNotEmpty) 'city': city,
      if (stateOrRegion != null && stateOrRegion!.isNotEmpty)
        'stateOrRegion': stateOrRegion,
      if (postalCode != null && postalCode!.isNotEmpty)
        'postalCode': postalCode,
      'street': street,
      if (addressLine2 != null && addressLine2!.isNotEmpty)
        'addressLine2': addressLine2,
    };
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PiAddressValue &&
            other.countryCode == countryCode &&
            other.provinceCode == provinceCode &&
            other.provinceName == provinceName &&
            other.wardCode == wardCode &&
            other.wardName == wardName &&
            other.street == street &&
            other.addressLine2 == addressLine2 &&
            other.city == city &&
            other.stateOrRegion == stateOrRegion &&
            other.postalCode == postalCode);
  }

  @override
  int get hashCode => Object.hash(
    countryCode,
    provinceCode,
    provinceName,
    wardCode,
    wardName,
    street,
    addressLine2,
    city,
    stateOrRegion,
    postalCode,
  );
}

/// Generic hierarchical option node for `PiCascader`.
@immutable
class PiCascaderOption {
  /// Creates a [PiCascaderOption].
  const PiCascaderOption({
    required this.value,
    required this.label,
    this.children = const <PiCascaderOption>[],
    this.disabled = false,
  });

  /// Current value represented by this option node.
  final String value;

  /// Display text label.
  final String label;

  /// Nested child options for subsequent cascader columns.
  final List<PiCascaderOption> children;

  /// Whether this option ignores interaction.
  final bool disabled;
}

/// Bounding box constants for Vietnam interactive coordinate projection.
abstract final class PiGeoBounds {
  /// Southernmost bounding latitude of Vietnam.
  static const double minLat = 8.4;

  /// Northernmost bounding latitude of Vietnam.
  static const double maxLat = 23.4;

  /// Westernmost bounding longitude of Vietnam.
  static const double minLng = 102.1;

  /// Easternmost bounding longitude of Vietnam.
  static const double maxLng = 109.6;
}

/// Default preferred country codes pinned to the top of geo selectors.
const List<String> piGeoDefaultPreferredCountries = <String>['VN', 'SG'];

/// Default English and Vietnamese copy for `fl_pi_geo` widgets when
/// caller-provided labels/placeholders are omitted.
abstract final class PiGeoStrings {
  /// Resolves a localized string by [key] for [locale].
  static String text(PiGeoLocale locale, String key) {
    final Map<String, String> table = locale == PiGeoLocale.vi ? _vi : _en;
    return table[key] ?? _en[key] ?? key;
  }

  static const Map<String, String> _en = <String, String>{
    'countryLabel': 'Country / Region',
    'countryPlaceholder': 'Select country',
    'countrySearchPlaceholder': 'Search country, code, or dial code...',
    'countryEmptyText': 'No country found',
    'countryClearLabel': 'Clear country',
    'nationalityLabel': 'Nationality',
    'nationalityPlaceholder': 'Select nationality',
    'nationalitySearchPlaceholder': 'Search nationality or country...',
    'nationalityEmptyText': 'No nationality found',
    'nationalityClearLabel': 'Clear nationality',
    'phoneLabel': 'Phone Number',
    'phonePlaceholder': 'Enter phone number',
    'phoneSearchPlaceholder': 'Search country or dial code...',
    'phoneCountryButtonLabel': 'Select country code',
    'addressLine1Label': 'Address Line 1',
    'addressLine1Placeholder': 'Street address, P.O. box',
    'addressLine2Label': 'Building / Unit (Optional)',
    'addressLine2Placeholder': 'Apartment, suite, floor, building',
    'cityLabel': 'City',
    'cityPlaceholder': 'Enter city',
    'stateLabel': 'State / Region',
    'statePlaceholder': 'Enter state or region',
    'postalCodeLabel': 'Postal Code',
    'postalCodePlaceholder': 'Enter postal code',
    'converterSourceTitle': 'Legacy 3-Tier Address',
    'converterResultTitle': 'Post-2025 2-Tier Address',
    'oldProvinceLabel': 'Province / City (Old)',
    'oldProvincePlaceholder': 'Select old province',
    'oldDistrictLabel': 'District (Old)',
    'oldDistrictPlaceholder': 'Select old district',
    'oldWardLabel': 'Ward / Commune (Old)',
    'oldWardPlaceholder': 'Select old ward (optional)',
    'newProvinceLabel': 'Province / City (Post-2025)',
    'newWardLabel': 'Ward / Commune (Post-2025)',
    'selectDistrictFirst': 'Select district first',
    'convertButton': 'Convert',
    'converterPlaceholder': 'Select at least a legacy province and district, then click Convert to map to the post-2025 2-tier unit.',
    'converterUnmatched': 'No matching post-2025 2-tier administrative unit was found for this selection.',
    'converterMatchedPrefix': 'Mapped 2-Tier Unit',
    'converterDistrictFallbackNote': 'District maps to multiple post-2025 wards; select a legacy ward for exact ward precision.',
    'copy': 'Copy',
    'copied': 'Copied',
    'applyToAddress': 'Apply to Address',
  };

  static const Map<String, String> _vi = <String, String>{
    'countryLabel': 'Quốc gia / Khu vực',
    'countryPlaceholder': 'Chọn quốc gia',
    'countrySearchPlaceholder': 'Tìm quốc gia, mã ISO hoặc mã vùng...',
    'countryEmptyText': 'Không tìm thấy quốc gia',
    'countryClearLabel': 'Xóa quốc gia',
    'nationalityLabel': 'Quốc tịch',
    'nationalityPlaceholder': 'Chọn quốc tịch',
    'nationalitySearchPlaceholder': 'Tìm quốc tịch hoặc quốc gia...',
    'nationalityEmptyText': 'Không tìm thấy quốc tịch',
    'nationalityClearLabel': 'Xóa quốc tịch',
    'phoneLabel': 'Số điện thoại',
    'phonePlaceholder': 'Nhập số điện thoại',
    'phoneSearchPlaceholder': 'Tìm quốc gia hoặc mã vùng...',
    'phoneCountryButtonLabel': 'Chọn mã quốc gia',
    'addressLine1Label': 'Địa chỉ dòng 1',
    'addressLine1Placeholder': 'Số nhà, tên đường',
    'addressLine2Label': 'Tòa nhà / Căn hộ (Tùy chọn)',
    'addressLine2Placeholder': 'Căn hộ, tầng, tòa nhà',
    'cityLabel': 'Thành phố',
    'cityPlaceholder': 'Nhập thành phố',
    'stateLabel': 'Bang / Khu vực',
    'statePlaceholder': 'Nhập bang hoặc khu vực',
    'postalCodeLabel': 'Mã bưu chính',
    'postalCodePlaceholder': 'Nhập mã bưu chính',
    'converterSourceTitle': 'Địa chỉ cũ (3 cấp)',
    'converterResultTitle': 'Địa chỉ mới sau 2025 (2 cấp)',
    'oldProvinceLabel': 'Tỉnh / Thành phố (Cũ)',
    'oldProvincePlaceholder': 'Chọn tỉnh/thành phố cũ',
    'oldDistrictLabel': 'Quận / Huyện (Cũ)',
    'oldDistrictPlaceholder': 'Chọn quận/huyện cũ',
    'oldWardLabel': 'Phường / Xã (Cũ)',
    'oldWardPlaceholder': 'Chọn phường/xã cũ (tùy chọn)',
    'newProvinceLabel': 'Tỉnh / Thành phố (Sau 2025)',
    'newWardLabel': 'Phường / Xã (Sau 2025)',
    'selectDistrictFirst': 'Chọn quận/huyện trước',
    'convertButton': 'Chuyển đổi',
    'converterPlaceholder': 'Chọn tối thiểu Tỉnh/Thành phố và Quận/Huyện cũ, sau đó nhấn Chuyển đổi để tra cứu đơn vị hành chính 2 cấp mới.',
    'converterUnmatched':
        'Không tìm thấy đơn vị hành chính 2 cấp tương ứng trong bộ dữ liệu.',
    'converterMatchedPrefix': 'Đơn vị 2 cấp mới',
    'converterDistrictFallbackNote':
        'Quận/Huyện được chia thành nhiều phường/xã mới; chọn phường/xã cũ để chuyển đổi chính xác.',
    'copy': 'Sao chép',
    'copied': 'Đã chép',
    'applyToAddress': 'Áp dụng địa chỉ',
  };
}
