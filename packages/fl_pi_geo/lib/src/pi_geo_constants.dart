import 'package:flutter/widgets.dart';

/// Supported display locales for Vietnamese geographic names.
enum PiGeoLocale {
  vi,
  en,
}

/// Macro geographic regions of Vietnam.
enum PiVnRegion {
  north('North Vietnam', 'Miền Bắc'),
  central('Central Vietnam', 'Miền Trung'),
  south('South Vietnam', 'Miền Nam');

  const PiVnRegion(this.nameEn, this.nameVi);

  final String nameEn;
  final String nameVi;
}

/// Geographic coordinate pair (WGS-84 latitude / longitude).
@immutable
class PiGeoCoordinate {
  const PiGeoCoordinate({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;
}

/// Vietnam post-2025 2-tier ward / commune unit mirroring `@ng-pi/geo` `PiVnWard`.
@immutable
class PiVnWard {
  const PiVnWard({
    required this.code,
    required this.name,
    required this.nameEn,
    required this.provinceCode,
  });

  final String code;
  final String name;
  final String nameEn;
  final String provinceCode;
}

/// Vietnam post-2025 2-tier province / municipality mirroring `@ng-pi/geo`
/// `PiVnProvince`, enriched with region and representative coordinates.
@immutable
class PiVnProvince {
  const PiVnProvince({
    required this.code,
    required this.name,
    required this.nameEn,
    required this.region,
    required this.coordinate,
    required this.wards,
  });

  final String code;
  final String name;
  final String nameEn;
  final PiVnRegion region;
  final PiGeoCoordinate coordinate;
  final List<PiVnWard> wards;
}

/// Vietnam legacy 3-tier ward descriptor mirroring `@ng-pi/geo` `PiVnOldWard`.
@immutable
class PiVnOldWard {
  const PiVnOldWard({
    required this.code,
    required this.name,
  });

  final String code;
  final String name;
}

/// Vietnam legacy 3-tier district descriptor mirroring `@ng-pi/geo`.
@immutable
class PiVnOldDistrict {
  const PiVnOldDistrict({
    required this.code,
    required this.name,
    required this.wards,
  });

  final String code;
  final String name;
  final List<PiVnOldWard> wards;
}

/// Vietnam legacy 3-tier province descriptor mirroring `@ng-pi/geo`.
@immutable
class PiVnOldProvince {
  const PiVnOldProvince({
    required this.code,
    required this.name,
    required this.districts,
  });

  final String code;
  final String name;
  final List<PiVnOldDistrict> districts;
}

/// Mapping from legacy 3-tier administrative unit to 2-tier unit.
@immutable
class PiVnAddressMapping {
  const PiVnAddressMapping({
    required this.oldProvinceCode,
    required this.oldDistrictCode,
    required this.oldWardCode,
    required this.newProvinceCode,
    required this.newWardCode,
    this.note,
  });

  final String oldProvinceCode;
  final String oldDistrictCode;
  final String oldWardCode;
  final String newProvinceCode;
  final String newWardCode;
  final String? note;
}

/// Selected structured address value mirroring `@ng-pi/geo` `PiAddressValue`.
@immutable
class PiAddressValue {
  const PiAddressValue({
    this.countryCode = 'VN',
    this.provinceCode,
    this.provinceName,
    this.wardCode,
    this.wardName,
    this.street = '',
  });

  final String countryCode;
  final String? provinceCode;
  final String? provinceName;
  final String? wardCode;
  final String? wardName;
  final String street;

  PiAddressValue copyWith({
    String? countryCode,
    String? provinceCode,
    String? provinceName,
    String? wardCode,
    String? wardName,
    String? street,
    bool clearWard = false,
  }) {
    return PiAddressValue(
      countryCode: countryCode ?? this.countryCode,
      provinceCode: provinceCode ?? this.provinceCode,
      provinceName: provinceName ?? this.provinceName,
      wardCode: clearWard ? null : (wardCode ?? this.wardCode),
      wardName: clearWard ? null : (wardName ?? this.wardName),
      street: street ?? this.street,
    );
  }
}

/// Generic hierarchical option node for [PiCascader].
@immutable
class PiCascaderOption {
  const PiCascaderOption({
    required this.value,
    required this.label,
    this.children = const <PiCascaderOption>[],
    this.disabled = false,
  });

  final String value;
  final String label;
  final List<PiCascaderOption> children;
  final bool disabled;
}

/// Bounding box constants for Vietnam interactive coordinate projection.
abstract final class PiGeoBounds {
  static const double minLat = 8.4;
  static const double maxLat = 23.4;
  static const double minLng = 102.1;
  static const double maxLng = 109.6;
}

/// Vietnam 2-tier administrative division dataset ported from
/// `@ng-pi/geo` (`PI_VN_NEW_SAMPLE`) with regional coordinates.
const List<PiVnProvince> piVnNewProvinces = <PiVnProvince>[
  PiVnProvince(
    code: '79',
    name: 'Thành phố Hồ Chí Minh',
    nameEn: 'Ho Chi Minh City',
    region: PiVnRegion.south,
    coordinate: PiGeoCoordinate(latitude: 10.7769, longitude: 106.7009),
    wards: <PiVnWard>[
      PiVnWard(
        code: '26734',
        name: 'Phường Sài Gòn',
        nameEn: 'Sai Gon Ward',
        provinceCode: '79',
      ),
      PiVnWard(
        code: '26740',
        name: 'Phường Bến Thành',
        nameEn: 'Ben Thanh Ward',
        provinceCode: '79',
      ),
      PiVnWard(
        code: '26746',
        name: 'Phường Tân Định',
        nameEn: 'Tan Dinh Ward',
        provinceCode: '79',
      ),
      PiVnWard(
        code: '26833',
        name: 'Phường Xuân Hòa',
        nameEn: 'Xuan Hoa Ward',
        provinceCode: '79',
      ),
      PiVnWard(
        code: '27001',
        name: 'Phường Thảo Điền',
        nameEn: 'Thao Dien Ward',
        provinceCode: '79',
      ),
    ],
  ),
  PiVnProvince(
    code: '01',
    name: 'Thành phố Hà Nội',
    nameEn: 'Ha Noi',
    region: PiVnRegion.north,
    coordinate: PiGeoCoordinate(latitude: 21.0285, longitude: 105.8542),
    wards: <PiVnWard>[
      PiVnWard(
        code: '00001',
        name: 'Phường Ba Đình',
        nameEn: 'Ba Dinh Ward',
        provinceCode: '01',
      ),
      PiVnWard(
        code: '00037',
        name: 'Phường Hoàn Kiếm',
        nameEn: 'Hoan Kiem Ward',
        provinceCode: '01',
      ),
      PiVnWard(
        code: '00070',
        name: 'Phường Cửa Nam',
        nameEn: 'Cua Nam Ward',
        provinceCode: '01',
      ),
      PiVnWard(
        code: '00166',
        name: 'Phường Cầu Giấy',
        nameEn: 'Cau Giay Ward',
        provinceCode: '01',
      ),
    ],
  ),
  PiVnProvince(
    code: '48',
    name: 'Thành phố Đà Nẵng',
    nameEn: 'Da Nang',
    region: PiVnRegion.central,
    coordinate: PiGeoCoordinate(latitude: 16.0544, longitude: 108.2022),
    wards: <PiVnWard>[
      PiVnWard(
        code: '20194',
        name: 'Phường Hải Châu',
        nameEn: 'Hai Chau Ward',
        provinceCode: '48',
      ),
      PiVnWard(
        code: '20224',
        name: 'Phường Sơn Trà',
        nameEn: 'Son Tra Ward',
        provinceCode: '48',
      ),
      PiVnWard(
        code: '20254',
        name: 'Phường Ngũ Hành Sơn',
        nameEn: 'Ngu Hanh Son Ward',
        provinceCode: '48',
      ),
    ],
  ),
  PiVnProvince(
    code: '31',
    name: 'Thành phố Hải Phòng',
    nameEn: 'Hai Phong',
    region: PiVnRegion.north,
    coordinate: PiGeoCoordinate(latitude: 20.8449, longitude: 106.6881),
    wards: <PiVnWard>[
      PiVnWard(
        code: '11302',
        name: 'Phường Hồng Bàng',
        nameEn: 'Hong Bang Ward',
        provinceCode: '31',
      ),
      PiVnWard(
        code: '11347',
        name: 'Phường Ngô Quyền',
        nameEn: 'Ngo Quyen Ward',
        provinceCode: '31',
      ),
    ],
  ),
  PiVnProvince(
    code: '46',
    name: 'Thành phố Huế',
    nameEn: 'Hue City',
    region: PiVnRegion.central,
    coordinate: PiGeoCoordinate(latitude: 16.4637, longitude: 107.5909),
    wards: <PiVnWard>[
      PiVnWard(
        code: '19753',
        name: 'Phường Phú Xuân',
        nameEn: 'Phu Xuan Ward',
        provinceCode: '46',
      ),
      PiVnWard(
        code: '19789',
        name: 'Phường Thuận Hóa',
        nameEn: 'Thuan Hoa Ward',
        provinceCode: '46',
      ),
    ],
  ),
  PiVnProvince(
    code: '92',
    name: 'Thành phố Cần Thơ',
    nameEn: 'Can Tho',
    region: PiVnRegion.south,
    coordinate: PiGeoCoordinate(latitude: 10.0452, longitude: 105.7469),
    wards: <PiVnWard>[
      PiVnWard(
        code: '31117',
        name: 'Phường Ninh Kiều',
        nameEn: 'Ninh Kieu Ward',
        provinceCode: '92',
      ),
      PiVnWard(
        code: '31150',
        name: 'Phường Cái Răng',
        nameEn: 'Cai Rang Ward',
        provinceCode: '92',
      ),
    ],
  ),
];

/// Vietnam legacy 3-tier sample dataset ported from `@ng-pi/geo`
/// (`PI_VN_OLD_SAMPLE`).
const List<PiVnOldProvince> piVnOldProvinces = <PiVnOldProvince>[
  PiVnOldProvince(
    code: '79',
    name: 'Thành phố Hồ Chí Minh',
    districts: <PiVnOldDistrict>[
      PiVnOldDistrict(
        code: '760',
        name: 'Quận 1',
        wards: <PiVnOldWard>[
          PiVnOldWard(code: '26734', name: 'Phường Bến Nghé'),
          PiVnOldWard(code: '26740', name: 'Phường Bến Thành'),
          PiVnOldWard(code: '26743', name: 'Phường Nguyễn Thái Bình'),
          PiVnOldWard(code: '26746', name: 'Phường Tân Định'),
        ],
      ),
      PiVnOldDistrict(
        code: '770',
        name: 'Quận 3',
        wards: <PiVnOldWard>[
          PiVnOldWard(code: '27127', name: 'Phường Võ Thị Sáu'),
          PiVnOldWard(code: '27130', name: 'Phường 04'),
        ],
      ),
      PiVnOldDistrict(
        code: '769',
        name: 'Thành phố Thủ Đức',
        wards: <PiVnOldWard>[
          PiVnOldWard(code: '27001', name: 'Phường Thảo Điền'),
        ],
      ),
    ],
  ),
  PiVnOldProvince(
    code: '01',
    name: 'Thành phố Hà Nội',
    districts: <PiVnOldDistrict>[
      PiVnOldDistrict(
        code: '001',
        name: 'Quận Ba Đình',
        wards: <PiVnOldWard>[
          PiVnOldWard(code: '00001', name: 'Phường Phúc Xá'),
          PiVnOldWard(code: '00004', name: 'Phường Trúc Bạch'),
        ],
      ),
      PiVnOldDistrict(
        code: '002',
        name: 'Quận Hoàn Kiếm',
        wards: <PiVnOldWard>[
          PiVnOldWard(code: '00037', name: 'Phường Hàng Bạc'),
          PiVnOldWard(code: '00070', name: 'Phường Cửa Nam'),
        ],
      ),
    ],
  ),
  PiVnOldProvince(
    code: '48',
    name: 'Thành phố Đà Nẵng',
    districts: <PiVnOldDistrict>[
      PiVnOldDistrict(
        code: '492',
        name: 'Quận Hải Châu',
        wards: <PiVnOldWard>[
          PiVnOldWard(code: '20194', name: 'Phường Thạch Thang'),
        ],
      ),
    ],
  ),
];

/// Old 3-tier to new 2-tier administrative reform mappings ported from
/// `@ng-pi/geo` (`PI_VN_MAPPING_SAMPLE`).
const List<PiVnAddressMapping> piVnAddressMappings = <PiVnAddressMapping>[
  PiVnAddressMapping(
    oldProvinceCode: '79',
    oldDistrictCode: '760',
    oldWardCode: '26734',
    newProvinceCode: '79',
    newWardCode: '26734',
    note: 'Merged into Phường Sài Gòn (2-tier administrative reform)',
  ),
  PiVnAddressMapping(
    oldProvinceCode: '79',
    oldDistrictCode: '760',
    oldWardCode: '26740',
    newProvinceCode: '79',
    newWardCode: '26740',
  ),
  PiVnAddressMapping(
    oldProvinceCode: '79',
    oldDistrictCode: '760',
    oldWardCode: '26743',
    newProvinceCode: '79',
    newWardCode: '26740',
    note: 'Merged into Phường Bến Thành',
  ),
  PiVnAddressMapping(
    oldProvinceCode: '79',
    oldDistrictCode: '760',
    oldWardCode: '26746',
    newProvinceCode: '79',
    newWardCode: '26746',
  ),
  PiVnAddressMapping(
    oldProvinceCode: '79',
    oldDistrictCode: '770',
    oldWardCode: '27127',
    newProvinceCode: '79',
    newWardCode: '26833',
    note: 'Merged into Phường Xuân Hòa',
  ),
  PiVnAddressMapping(
    oldProvinceCode: '79',
    oldDistrictCode: '769',
    oldWardCode: '27001',
    newProvinceCode: '79',
    newWardCode: '27001',
  ),
  PiVnAddressMapping(
    oldProvinceCode: '01',
    oldDistrictCode: '001',
    oldWardCode: '00001',
    newProvinceCode: '01',
    newWardCode: '00001',
    note: 'Merged into Phường Ba Đình',
  ),
  PiVnAddressMapping(
    oldProvinceCode: '01',
    oldDistrictCode: '002',
    oldWardCode: '00037',
    newProvinceCode: '01',
    newWardCode: '00037',
    note: 'Merged into Phường Hoàn Kiếm',
  ),
  PiVnAddressMapping(
    oldProvinceCode: '01',
    oldDistrictCode: '002',
    oldWardCode: '00070',
    newProvinceCode: '01',
    newWardCode: '00070',
  ),
  PiVnAddressMapping(
    oldProvinceCode: '48',
    oldDistrictCode: '492',
    oldWardCode: '20194',
    newProvinceCode: '48',
    newWardCode: '20194',
    note: 'Merged into Phường Hải Châu',
  ),
];
