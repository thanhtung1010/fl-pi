import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_address_picker.dart';
import 'pi_geo_constants.dart';
import 'pi_geo_utils.dart';

/// Interactive legacy 3-tier (`Province / District / Ward`) to post-2025 2-tier
/// (`Province / Ward`) Vietnamese address converter widget mirroring
/// `@ng-pi/geo` `PiVnAddressConverter`.
class PiVnAddressConverter extends StatefulWidget {
  /// Creates a [PiVnAddressConverter].
  const PiVnAddressConverter({
    super.key,
    this.initialOldPath = const <String>['79', '760', '26734'],
    this.locale = PiGeoLocale.vi,
    this.onConverted,
  });

  /// The initial old path configuration value.
  final List<String> initialOldPath;

  /// The locale configuration value.
  final PiGeoLocale locale;

  /// Callback invoked when converted occurs.
  final ValueChanged<PiAddressValue>? onConverted;

  @override
  State<PiVnAddressConverter> createState() => _PiVnAddressConverterState();
}

class _PiVnAddressConverterState extends State<PiVnAddressConverter> {
  late List<String> _path;

  @override
  void initState() {
    super.initState();
    _path = List<String>.from(widget.initialOldPath);
  }

  List<PiCascaderOption> get _legacyOptions => piVnOldProvinces
      .map(
        (PiVnOldProvince p) => PiCascaderOption(
          value: p.code,
          label: p.name,
          children: p.districts
              .map(
                (PiVnOldDistrict d) => PiCascaderOption(
                  value: d.code,
                  label: d.name,
                  children: d.wards
                      .map(
                        (PiVnOldWard w) =>
                            PiCascaderOption(value: w.code, label: w.name),
                      )
                      .toList(growable: false),
                ),
              )
              .toList(growable: false),
        ),
      )
      .toList(growable: false);

  void _handlePathChanged(List<String> next) {
    setState(() => _path = next);
    if (next.length == 3) {
      final PiVnAddressMapping? mapping = findPiVnMapping(
        oldProvinceCode: next[0],
        oldDistrictCode: next[1],
        oldWardCode: next[2],
      );
      if (mapping != null) {
        final PiVnProvince? prov = findPiVnProvince(mapping.newProvinceCode);
        final PiVnWard? ward = prov?.wards
            .where((PiVnWard w) => w.code == mapping.newWardCode)
            .cast<PiVnWard?>()
            .firstOrNull;
        if (prov != null && ward != null) {
          widget.onConverted?.call(
            PiAddressValue(
              provinceCode: prov.code,
              provinceName: widget.locale == PiGeoLocale.vi
                  ? prov.name
                  : prov.nameEn,
              wardCode: ward.code,
              wardName: widget.locale == PiGeoLocale.vi
                  ? ward.name
                  : ward.nameEn,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final bool isVi = widget.locale == PiGeoLocale.vi;

    final PiVnAddressMapping? mapping = _path.length == 3
        ? findPiVnMapping(
            oldProvinceCode: _path[0],
            oldDistrictCode: _path[1],
            oldWardCode: _path[2],
          )
        : null;
    final PiVnProvince? mappedProv = mapping != null
        ? findPiVnProvince(mapping.newProvinceCode)
        : null;
    final PiVnWard? mappedWard = mapping != null && mappedProv != null
        ? mappedProv.wards
              .where((PiVnWard w) => w.code == mapping.newWardCode)
              .cast<PiVnWard?>()
              .firstOrNull
        : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PiCascader(
          label: isVi
              ? 'Địa chỉ cũ (Tỉnh / Quận-Huyện / Phường-Xã)'
              : 'Legacy 3-Tier Address (Province / District / Ward)',
          placeholder: isVi
              ? 'Chọn đơn vị hành chính cũ...'
              : 'Select legacy administrative unit...',
          options: _legacyOptions,
          valuePath: _path,
          allowClear: true,
          onChanged: _handlePathChanged,
        ),
        if (mappedProv != null && mappedWard != null) ...<Widget>[
          SizedBox(height: theme.spacing(3)),
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.infoBg,
              borderRadius: BorderRadius.circular(theme.radii.md),
              border: Border.all(
                color: c.infoBorder,
                width: theme.borders.thin,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: PiIcon(PiIcons.arrowRight, size: 15, color: c.info),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          isVi
                              ? 'Đơn vị 2 cấp mới: ${mappedWard.name}, ${mappedProv.name}'
                              : 'Mapped 2-Tier Unit: ${mappedWard.nameEn}, ${mappedProv.nameEn}',
                          style: theme.typography.body.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: c.infoText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          mapping?.note ??
                              '${mappedProv.code}/${mappedWard.code}',
                          style: theme.typography.caption.copyWith(
                            color: c.infoText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
