import 'dart:math' as math;
import 'dart:ui';

import 'pi_geo_constants.dart';

/// Finds a [PiVnProvince] by its administrative code.
PiVnProvince? findPiVnProvince(
  String? code, {
  List<PiVnProvince> provinces = piVnNewProvinces,
}) {
  if (code == null || code.isEmpty) {
    return null;
  }
  for (final PiVnProvince province in provinces) {
    if (province.code == code) {
      return province;
    }
  }
  return null;
}

/// Formats a [PiAddressValue] into a comma-separated display string mirroring
/// `@ng-pi/geo`'s VN address formatter.
String formatPiAddressValue(
  PiAddressValue value, {
  PiGeoLocale locale = PiGeoLocale.vi,
}) {
  final List<String> parts = <String>[
    if (value.street.trim().isNotEmpty) value.street.trim(),
    if (value.wardName != null && value.wardName!.isNotEmpty) value.wardName!,
    if (value.provinceName != null && value.provinceName!.isNotEmpty)
      value.provinceName!,
    if (value.countryCode == 'VN')
      (locale == PiGeoLocale.vi ? 'Việt Nam' : 'Vietnam'),
  ];
  return parts.join(', ');
}

/// Resolves a legacy 3-tier Vietnamese unit to its post-reform 2-tier mapping.
PiVnAddressMapping? findPiVnMapping({
  required String oldProvinceCode,
  required String oldDistrictCode,
  required String oldWardCode,
  List<PiVnAddressMapping> mappings = piVnAddressMappings,
}) {
  for (final PiVnAddressMapping m in mappings) {
    if (m.oldProvinceCode == oldProvinceCode &&
        m.oldDistrictCode == oldDistrictCode &&
        m.oldWardCode == oldWardCode) {
      return m;
    }
  }
  return null;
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
