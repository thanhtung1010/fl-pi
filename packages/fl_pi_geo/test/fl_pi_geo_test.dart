import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_geo/fl_pi_geo.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(
  Widget child, {
  PiTheme? theme,
  Locale? locale,
  bool includeDelegate = true,
}) {
  final Widget body = PiThemeScope(
    theme: theme ?? PiTheme.light(),
    child: Overlay(
      initialEntries: <OverlayEntry>[
        OverlayEntry(
          builder: (BuildContext context) =>
              Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ],
    ),
  );

  if (!includeDelegate) {
    return Directionality(textDirection: TextDirection.ltr, child: body);
  }

  return Directionality(
    textDirection: TextDirection.ltr,
    child: Localizations(
      locale: locale ?? const Locale('en'),
      delegates: const <LocalizationsDelegate<dynamic>>[
        PiLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: body,
    ),
  );
}

void main() {
  group('Pure-Dart Geo Datasets & Lookup Helpers', () {
    test(
      'piCountries includes all 249 ISO-3166-1 entries with EN/VI metadata',
      () {
        expect(piCountries.length, 249);
        expect(getPiNationalities().length, 243);

        final PiCountry? vn = findPiCountryByCode('vn');
        expect(vn, isNotNull);
        expect(vn!.code, 'VN');
        expect(vn.alpha3, 'VNM');
        expect(vn.dialCode, '+84');
        expect(vn.flag, '🇻🇳');
        expect(vn.nameEn, 'Vietnam');
        expect(vn.nameVi, 'Việt Nam');
        expect(vn.nationalityEn, 'Vietnamese');
        expect(vn.nationalityVi, 'Người Việt Nam');

        final PiCountry? vnByAlpha3 = findPiCountryByCode(
          'VNM',
          useAlpha3: true,
        );
        expect(vnByAlpha3?.code, 'VN');

        // Antarctica is excluded from selectable nationalities
        final PiCountry? aq = findPiCountryByCode('AQ');
        expect(aq?.isNationality, isFalse);
        expect(
          getPiNationalities().any((PiCountry c) => c.code == 'AQ'),
          isFalse,
        );

        final List<PiCountry> sorted = sortPiCountriesWithPreferred(
          piCountries,
          const <String>['JP', 'VN', 'SG'],
        );
        expect(sorted[0].code, 'JP');
        expect(sorted[1].code, 'VN');
        expect(sorted[2].code, 'SG');
      },
    );

    test(
      'Vietnam post-2025 2-tier and legacy 3-tier datasets are complete',
      () {
        expect(piVnNewProvinceCatalog.length, 34);
        expect(piVnNewProvinces.length, 34);

        final int totalNewWards = piVnNewProvinces.fold<int>(
          0,
          (int sum, PiVnProvince p) => sum + p.wards.length,
        );
        expect(totalNewWards, 3321);

        final PiVnProvince? hcmc = findPiVnProvince('79');
        expect(hcmc, isNotNull);
        expect(hcmc!.name, 'Thành phố Hồ Chí Minh');
        expect(hcmc.wards.length, 168);
        expect(findPiVnWard('79', '26740')?.name, 'Phường Sài Gòn');

        final PiVnProvince? hanoi = findPiVnProvince('01');
        expect(hanoi, isNotNull);
        expect(hanoi!.wards.length, 126);
        expect(findPiVnWard('01', '00004')?.name, 'Phường Ba Đình');

        expect(piVnOldProvincesIndex.length, 63);
        expect(piVnOldProvinces.length, 63);
        expect(piVnOldWardsIndex.length, 696);
        expect(piVnAddressMappings.length, 10035);

        // Real merger verification: Old Q1 Ben Nghe (79/760/26740) -> Sai Gon Ward (79/26740)
        final PiVnConvertResult hcmcConverted = convertPiVnOldToNew(
          oldProvinceCode: '79',
          oldDistrictCode: '760',
          oldWardCode: '26740',
          street: '68 Nguyễn Huệ',
        );
        expect(hcmcConverted.matched, isTrue);
        expect(hcmcConverted.newAddress?.provinceCode, '79');
        expect(hcmcConverted.newAddress?.wardCode, '26740');
        expect(hcmcConverted.newAddress?.wardName, 'Phường Sài Gòn');
        expect(hcmcConverted.newAddress?.street, '68 Nguyễn Huệ');

        // Real merger verification: Old Q1 Tan Dinh (79/760/26734) -> Tan Dinh (79/26737)
        final PiVnAddressMapping? tanDinh = findPiVnMapping(
          oldProvinceCode: '79',
          oldDistrictCode: '760',
          oldWardCode: '26734',
        );
        expect(tanDinh?.newProvinceCode, '79');
        expect(tanDinh?.newWardCode, '26737');

        // District-level fallback conversion (without oldWardCode)
        final PiVnConvertResult districtFallback = convertPiVnOldToNew(
          oldProvinceCode: '79',
          oldDistrictCode: '760',
          street: '10 Đồng Khởi',
          locale: PiGeoLocale.en,
        );
        expect(districtFallback.matched, isTrue);
        expect(districtFallback.newAddress?.provinceCode, '79');
        expect(districtFallback.newAddress?.wardCode, isNotEmpty);
        expect(districtFallback.note, contains('multiple post-2025 wards'));

        // Unmatched code returns matched == false cleanly
        final PiVnConvertResult unmatched = convertPiVnOldToNew(
          oldProvinceCode: '99',
          oldDistrictCode: '999',
          oldWardCode: '99999',
        );
        expect(unmatched.matched, isFalse);
        expect(unmatched.newAddress, isNull);
      },
    );

    test(
      'formatPiAddressValue formats Vietnam and international addresses',
      () {
        final String vnFormatted = formatPiAddressValue(
          const PiAddressValue(
            provinceCode: '79',
            provinceName: 'Thành phố Hồ Chí Minh',
            wardCode: '26740',
            wardName: 'Phường Sài Gòn',
            street: '123 Lê Lợi',
          ),
        );
        expect(
          vnFormatted,
          '123 Lê Lợi, Phường Sài Gòn, Thành phố Hồ Chí Minh, Việt Nam',
        );

        final String intlFormatted = formatPiAddressValue(
          const PiAddressValue(
            countryCode: 'SG',
            street: '10 Marina Blvd',
            addressLine2: 'Tower 2',
            city: 'Singapore',
            postalCode: '018983',
          ),
          locale: PiGeoLocale.en,
        );
        expect(
          intlFormatted,
          '10 Marina Blvd, Tower 2, Singapore, 018983, Singapore',
        );
      },
    );
  });

  group('Pure-Dart Phone Formatting, Parsing & Validation', () {
    test(
      'normalizes Vietnam mobile & landline numbers and strips leading 0',
      () {
        final PiPhoneValue vnMobile = parsePiPhoneNumber(
          '0901234567',
          defaultCountryCode: 'VN',
        );
        expect(vnMobile.e164, '+84901234567');
        expect(vnMobile.nationalNumber, '090 123 4567');
        expect(vnMobile.internationalNumber, '+84 90 123 4567');
        expect(vnMobile.countryCode, 'VN');
        expect(vnMobile.dialCode, '+84');
        expect(vnMobile.isPossible, isTrue);
        expect(vnMobile.isValid, isTrue);

        final PiPhoneValue vnLandline = parsePiPhoneNumber(
          '02838234567',
          defaultCountryCode: 'VN',
        );
        expect(vnLandline.e164, '+842838234567');
        expect(vnLandline.nationalNumber, '028 3823 4567');
        expect(vnLandline.isValid, isTrue);

        // Pasted `+84 090...` strips redundant trunk 0
        final PiPhoneValue redundantZero = parsePiPhoneNumber(
          '+84 090 123 4567',
          defaultCountryCode: 'VN',
        );
        expect(redundantZero.e164, '+84901234567');
        expect(redundantZero.isValid, isTrue);

        // Deprecated 01x prefix: plausible length (9 NSN) but invalid VN prefix
        final PiPhoneValue invalidPrefix = parsePiPhoneNumber(
          '0101234567',
          defaultCountryCode: 'VN',
        );
        expect(invalidPrefix.isPossible, isTrue);
        expect(invalidPrefix.isValid, isFalse);

        // Incomplete number
        final PiPhoneValue tooShort = parsePiPhoneNumber(
          '09012',
          defaultCountryCode: 'VN',
        );
        expect(tooShort.isPossible, isFalse);
        expect(tooShort.isValid, isFalse);
      },
    );

    test(
      'parses, auto-detects, and formats international numbers (SG, US)',
      () {
        final PiPhoneValue sg = parsePiPhoneNumber(
          '+65 9123 4567',
          defaultCountryCode: 'VN',
        );
        expect(sg.countryCode, 'SG');
        expect(sg.dialCode, '+65');
        expect(sg.e164, '+6591234567');
        expect(sg.nationalNumber, '9123 4567');
        expect(sg.isValid, isTrue);

        final PiPhoneValue us = parsePiPhoneNumber(
          '4155552671',
          defaultCountryCode: 'US',
        );
        expect(us.countryCode, 'US');
        expect(us.e164, '+14155552671');
        expect(us.nationalNumber, '(415) 555-2671');
        expect(us.isValid, isTrue);

        expect(formatPiPhoneAsYouType('0901234567', 'VN'), '090 123 4567');
        expect(formatPiPhoneAsYouType('4155552671', 'US'), '(415) 555-2671');
      },
    );
  });

  group('PiCountrySelect & PiNationalitySelect Widgets', () {
    testWidgets(
      'PiCountrySelect searches, selects, and clears across locales',
      (WidgetTester tester) async {
        String? selected = 'VN';
        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return PiCountrySelect(
                  label: 'Country',
                  value: selected,
                  locale: PiGeoLocale.en,
                  showDialCode: true,
                  clearable: true,
                  onChanged: (String? code) => setState(() => selected = code),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Vietnam'), findsOneWidget);
        expect(find.text('+84'), findsOneWidget);

        // Open dropdown and search for Japan
        await tester.tap(find.text('Vietnam'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(EditableText).last, 'Japan');
        await tester.pumpAndSettle();
        expect(find.text('Japan'), findsAtLeastNWidgets(1));

        await tester.tap(find.text('Japan').last);
        await tester.pumpAndSettle();
        expect(selected, 'JP');
        expect(find.text('Japan'), findsOneWidget);

        // Clear selection
        await tester.tap(find.bySemanticsLabel('Clear country'));
        await tester.pumpAndSettle();
        expect(selected, isNull);
      },
    );

    testWidgets(
      'PiNationalitySelect displays EN/VI demonyms and alpha-3 mode',
      (WidgetTester tester) async {
        String? code = 'VNM';
        await tester.pumpWidget(
          _wrap(
            theme: PiTheme.light(preset: PiPreset.pixel),
            locale: const Locale('vi'),
            StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return PiNationalitySelect(
                  label: 'Quốc tịch',
                  value: code,
                  useAlpha3: true,
                  clearable: true,
                  onChanged: (String? next) => setState(() => code = next),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Người Việt Nam'), findsOneWidget);

        await tester.tap(find.text('Người Việt Nam'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(EditableText).last, 'Japanese');
        await tester.pumpAndSettle();
        expect(find.text('Người Nhật Bản'), findsOneWidget);

        await tester.tap(find.text('Người Nhật Bản'));
        await tester.pumpAndSettle();
        expect(code, 'JPN');
      },
    );
  });

  group('PiPhoneInput Widget', () {
    testWidgets(
      'formats AsYouType, strips trunk 0 to E.164, emits metadata, and switches country',
      (WidgetTester tester) async {
        String? e164;
        PiPhoneValue? lastMeta;
        String? switchedCountry;

        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return PiPhoneInput(
                  label: 'Phone',
                  value: e164,
                  defaultCountry: 'VN',
                  allowClear: true,
                  onChanged: (String? v) => setState(() => e164 = v),
                  onPhoneMetaChanged: (PiPhoneValue meta) => lastMeta = meta,
                  onCountryChanged: (String cc) => switchedCountry = cc,
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('+84'), findsOneWidget);

        // Type domestic VN mobile number
        await tester.enterText(find.byType(EditableText).first, '0901234567');
        await tester.pumpAndSettle();

        expect(e164, '+84901234567');
        expect(lastMeta?.e164, '+84901234567');
        expect(lastMeta?.nationalNumber, '090 123 4567');
        expect(lastMeta?.countryCode, 'VN');
        expect(lastMeta?.dialCode, '+84');
        expect(lastMeta?.isValid, isTrue);
        expect(lastMeta?.isPossible, isTrue);

        // Switch country via dial-code trigger to Singapore
        await tester.tap(find.text('+84'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(EditableText).last, 'Singapore');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Singapore').last);
        await tester.pumpAndSettle();

        expect(switchedCountry, 'SG');
        expect(find.text('+65'), findsOneWidget);
        expect(lastMeta?.countryCode, 'SG');
        expect(lastMeta?.dialCode, '+65');
      },
    );
  });

  group('PiAddressInput, PiAddressPicker, PiVnAddressConverter & PiGeoPicker', () {
    testWidgets(
      'PiAddressInput and PiAddressPicker render real VN 2-tier data and emit formatted output',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1024, 960);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        PiAddressValue address = const PiAddressValue(
          provinceCode: '79',
          provinceName: 'Thành phố Hồ Chí Minh',
          wardCode: '26740',
          wardName: 'Phường Sài Gòn',
          street: '100 Nguyễn Huệ',
        );
        String latestFormatted = '';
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
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      PiAddressInput(
                        value: address,
                        locale: PiGeoLocale.vi,
                        onChanged: (PiAddressValue v) =>
                            setState(() => address = v),
                        onFormattedAddressChanged: (String s) =>
                            latestFormatted = s,
                      ),
                      const SizedBox(height: 16),
                      PiAddressPicker(
                        value: address,
                        locale: PiGeoLocale.vi,
                        onChanged: (PiAddressValue v) =>
                            setState(() => address = v),
                      ),
                      const SizedBox(height: 16),
                      PiCascader(
                        valuePath: const <String>['79', '26740'],
                        onChanged: (_) {},
                        options: const <PiCascaderOption>[
                          PiCascaderOption(
                            value: '79',
                            label: 'Ho Chi Minh City',
                            children: <PiCascaderOption>[
                              PiCascaderOption(
                                value: '26740',
                                label: 'Sai Gon Ward',
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      PiGeoPicker(
                        coordinate: coord,
                        onCoordinateChanged: (PiGeoCoordinate c) =>
                            setState(() => coord = c),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('Phường Sài Gòn'), findsAtLeastNWidgets(2));
        expect(find.text('Ho Chi Minh City / Sai Gon Ward'), findsOneWidget);
        expect(find.text('Vietnam Coordinate & Region Picker'), findsOneWidget);

        // Edit street input on PiAddressInput
        await tester.enterText(find.byType(EditableText).first, '45 Lê Lợi');
        await tester.pumpAndSettle();
        expect(address.street, '45 Lê Lợi');
        expect(
          latestFormatted,
          '45 Lê Lợi, Phường Sài Gòn, Thành phố Hồ Chí Minh, Việt Nam',
        );
      },
    );

    testWidgets(
      'PiVnAddressConverter side-by-side layout, showDefaultResult, Convert flow, and onApplied',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 960);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        PiAddressValue? converted;
        PiAddressValue? applied;

        // Default showDefaultResult: false -> waits for explicit Convert tap
        await tester.pumpWidget(
          _wrap(
            SingleChildScrollView(
              child: PiVnAddressConverter(
                initialOldPath: const <String>['79', '760', '26740'],
                initialStreet: '68 Nguyễn Huệ',
                locale: PiGeoLocale.en,
                onConverted: (PiAddressValue value) => converted = value,
                onApplied: (PiAddressValue value) => applied = value,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Legacy 3-Tier Address'), findsOneWidget);
        expect(find.text('Post-2025 2-Tier Address'), findsOneWidget);
        expect(find.text('Convert'), findsOneWidget);
        expect(find.textContaining('Mapped 2-Tier Unit'), findsNothing);
        expect(converted, isNull);

        // Tap Convert -> runs transition and displays mapped 2-tier result
        await tester.tap(find.text('Convert'));
        await tester.pumpAndSettle();

        expect(converted, isNotNull);
        expect(converted!.provinceCode, '79');
        expect(converted!.wardCode, '26740');
        expect(find.textContaining('Mapped 2-Tier Unit'), findsOneWidget);

        await tester.tap(find.text('Apply to Address'));
        await tester.pumpAndSettle();
        expect(applied, isNotNull);
        expect(applied!.provinceCode, '79');
        expect(applied!.wardCode, '26740');
        expect(applied!.street, '68 Nguyễn Huệ');
      },
    );

    testWidgets(
      'All geo controls enforce 40.0px md trigger height and render inline loading spinner',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _wrap(
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  PiCountrySelect(
                    key: const Key('geo-country'),
                    value: 'VN',
                    loading: true,
                    onChanged: (_) {},
                  ),
                  PiNationalitySelect(
                    key: const Key('geo-nat'),
                    value: 'VN',
                    loading: true,
                    onChanged: (_) {},
                  ),
                  const PiPhoneInput(
                    key: Key('geo-phone'),
                    loading: true,
                  ),
                  PiCascader(
                    key: const Key('geo-cascader'),
                    valuePath: const <String>[],
                    options: const <PiCascaderOption>[],
                    loading: true,
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ),
        );

        for (final String k in const <String>[
          'geo-country',
          'geo-nat',
          'geo-phone',
          'geo-cascader',
        ]) {
          expect(
            tester.getSize(find.byKey(Key(k))).height,
            40.0,
            reason: '$k must measure exactly 40.0px in md size',
          );
        }
        expect(find.byType(PiSpinner), findsNWidgets(3));
      },
    );
  });
}
