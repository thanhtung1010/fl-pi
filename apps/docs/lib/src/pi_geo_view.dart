import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

/// Live interactive showcase for `fl_pi_geo`.
class PiGeoView extends StatefulWidget {
  const PiGeoView({super.key});

  @override
  State<PiGeoView> createState() => _PiGeoViewState();
}

class _PiGeoViewState extends State<PiGeoView> {
  PiGeoLocale _locale = PiGeoLocale.vi;
  PiAddressValue _address = const PiAddressValue(
    provinceCode: '79',
    provinceName: 'Thành phố Hồ Chí Minh',
    wardCode: '26734',
    wardName: 'Phường Sài Gòn',
    street: '45 Lê Lợi',
  );
  List<String> _cascaderPath = <String>['79', '760', '26734'];
  PiGeoCoordinate _coordinate = const PiGeoCoordinate(
    latitude: 10.7769,
    longitude: 106.7009,
  );

  List<PiCascaderOption> get _legacyCascaderOptions => piVnOldProvinces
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
                        (PiVnOldWard w) => PiCascaderOption(
                          value: w.code,
                          label: w.name,
                        ),
                      )
                      .toList(growable: false),
                ),
              )
              .toList(growable: false),
        ),
      )
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final PiVnAddressMapping? mapping = _cascaderPath.length == 3
        ? findPiVnMapping(
            oldProvinceCode: _cascaderPath[0],
            oldDistrictCode: _cascaderPath[1],
            oldWardCode: _cascaderPath[2],
          )
        : null;

    final PiVnProvince? mappedProv =
        mapping != null ? findPiVnProvince(mapping.newProvinceCode) : null;
    final PiVnWard? mappedWard = mapping != null && mappedProv != null
        ? mappedProv.wards
            .where((PiVnWard w) => w.code == mapping.newWardCode)
            .cast<PiVnWard?>()
            .firstOrNull
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText('fl_pi_geo', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Vietnamese post-2025 2-tier administrative division dataset, cascading address picker, legacy 3-tier cascader with reform lookup, and interactive Vietnam coordinate picker.',
          tone: PiTextTone.secondary,
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiAddressPicker (Vietnam 2-Tier)',
          extra: PiRadioGroup<PiGeoLocale>(
            style: PiRadioGroupStyle.button,
            value: _locale,
            onChanged: (PiGeoLocale v) => setState(() => _locale = v),
            options: const <PiRadioOption<PiGeoLocale>>[
              PiRadioOption<PiGeoLocale>(value: PiGeoLocale.vi, label: 'VI'),
              PiRadioOption<PiGeoLocale>(value: PiGeoLocale.en, label: 'EN'),
            ],
          ),
          body: PiAddressPicker(
            value: _address,
            locale: _locale,
            onChanged: (PiAddressValue next) {
              setState(() => _address = next);
              final PiVnProvince? prov = findPiVnProvince(next.provinceCode);
              if (prov != null) {
                setState(() => _coordinate = prov.coordinate);
              }
            },
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiVnAddressConverter (Legacy 3-Tier → 2-Tier Reform)',
          body: PiVnAddressConverter(
            locale: _locale,
            onConverted: (PiAddressValue converted) {
              setState(() {
                _address = _address.copyWith(
                  provinceCode: converted.provinceCode,
                  provinceName: converted.provinceName,
                  wardCode: converted.wardCode,
                  wardName: converted.wardName,
                );
              });
            },
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiCascader (Multi-Level Hierarchy Selector)',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PiCascader(
                label: 'Old Province / District / Ward',
                options: _legacyCascaderOptions,
                valuePath: _cascaderPath,
                allowClear: true,
                onChanged: (List<String> next) =>
                    setState(() => _cascaderPath = next),
              ),
              if (mappedProv != null && mappedWard != null) ...<Widget>[
                const SizedBox(height: PiSpacing.md),
                PiAlert(
                  type: PiAlertType.info,
                  title:
                      'Mapped 2-Tier Unit: ${mappedWard.name}, ${mappedProv.name}',
                  description: mapping?.note ??
                      'Retained administrative boundary (${mappedProv.code}/${mappedWard.code}).',
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiGeoPicker(
          coordinate: _coordinate,
          locale: _locale,
          onCoordinateChanged: (PiGeoCoordinate next) =>
              setState(() => _coordinate = next),
        ),
      ],
    );
  }
}
