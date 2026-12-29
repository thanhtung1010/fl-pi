import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_geo/fl_pi_geo.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: PiThemeScope(
      theme: PiTheme.light(),
      child: Overlay(
        initialEntries: <OverlayEntry>[
          OverlayEntry(builder: (BuildContext context) => child),
        ],
      ),
    ),
  );
}

void main() {
  test('Vietnamese administrative datasets and helpers work accurately', () {
    expect(piVnNewProvinces.length, greaterThanOrEqualTo(3));
    expect(piVnOldProvinces.length, 3);
    expect(piVnAddressMappings.length, 10);

    final PiVnAddressMapping? mapping = findPiVnMapping(
      oldProvinceCode: '79',
      oldDistrictCode: '760',
      oldWardCode: '26734',
    );
    expect(mapping?.newWardCode, '26734');

    final String formatted = formatPiAddressValue(
      const PiAddressValue(
        provinceCode: '79',
        provinceName: 'Thành phố Hồ Chí Minh',
        wardCode: '26734',
        wardName: 'Phường Sài Gòn',
        street: '123 Lê Lợi',
      ),
    );
    expect(
      formatted,
      '123 Lê Lợi, Phường Sài Gòn, Thành phố Hồ Chí Minh, Việt Nam',
    );
  });

  testWidgets('PiAddressPicker, PiCascader, and PiGeoPicker render cleanly', (
    WidgetTester tester,
  ) async {
    PiAddressValue address = const PiAddressValue(
      provinceCode: '79',
      provinceName: 'Thành phố Hồ Chí Minh',
      wardCode: '26734',
      wardName: 'Phường Sài Gòn',
      street: '100 Nguyễn Huệ',
    );
    PiGeoCoordinate coord = const PiGeoCoordinate(
      latitude: 10.7769,
      longitude: 106.7009,
    );

    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  PiAddressPicker(
                    value: address,
                    onChanged: (PiAddressValue v) =>
                        setState(() => address = v),
                  ),
                  PiCascader(
                    valuePath: const <String>['79', '26734'],
                    onChanged: (_) {},
                    options: const <PiCascaderOption>[
                      PiCascaderOption(
                        value: '79',
                        label: 'Ho Chi Minh City',
                        children: <PiCascaderOption>[
                          PiCascaderOption(
                            value: '26734',
                            label: 'Sai Gon Ward',
                          ),
                        ],
                      ),
                    ],
                  ),
                  PiGeoPicker(
                    coordinate: coord,
                    onCoordinateChanged: (PiGeoCoordinate c) =>
                        setState(() => coord = c),
                  ),
                  const PiVnAddressConverter(),
                ],
              ),
            );
          },
        ),
      ),
    );

    expect(find.textContaining('Phường Sài Gòn'), findsAtLeastNWidgets(1));
    expect(find.text('Ho Chi Minh City / Sai Gon Ward'), findsOneWidget);
    expect(find.text('Vietnam Coordinate & Region Picker'), findsOneWidget);
    expect(find.textContaining('Đơn vị 2 cấp mới'), findsOneWidget);
  });
}
