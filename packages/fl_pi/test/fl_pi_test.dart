import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _buildLocalizedHarness({
  required Widget child,
  Locale? locale,
  bool includeDelegate = true,
}) {
  final Widget content = PiThemeScope(
    theme: PiThemeData.light(),
    child: Overlay(
      initialEntries: <OverlayEntry>[
        OverlayEntry(
          builder: (BuildContext context) =>
              SingleChildScrollView(child: child),
        ),
      ],
    ),
  );

  if (!includeDelegate) {
    return Directionality(textDirection: TextDirection.ltr, child: content);
  }

  return Directionality(
    textDirection: TextDirection.ltr,
    child: Localizations(
      locale: locale ?? const Locale('en'),
      delegates: const <LocalizationsDelegate<dynamic>>[
        PiLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: content,
    ),
  );
}

Widget _localizedWidgetsShowcase() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      const PiEmpty(),
      PiTable<String>(
        pageSize: 1,
        rows: const <String>['Row 1', 'Row 2'],
        columns: <PiTableColumn<String>>[
          PiTableColumn<String>(
            key: 'name',
            title: 'Name',
            cellBuilder: (_, String row) => Text(row),
          ),
        ],
      ),
      PiTable<String>(
        rows: const <String>[],
        columns: <PiTableColumn<String>>[
          PiTableColumn<String>(
            key: 'name',
            title: 'Name',
            cellBuilder: (_, String row) => Text(row),
          ),
        ],
      ),
      PiTransfer(
        dataSource: const <PiTransferItem>[
          PiTransferItem(key: '1', title: 'Alpha'),
        ],
        targetKeys: const <String>[],
        onChanged: (_) {},
      ),
      const PiSchedule(events: <PiScheduleEvent>[], showCurrentTime: false),
      PiAddressPicker(value: const PiAddressValue(), onChanged: (_) {}),
      PiCascader(
        options: const <PiCascaderOption>[],
        valuePath: const <String>[],
        onChanged: (_) {},
      ),
      PiGeoPicker(
        coordinate: const PiGeoCoordinate(
          latitude: 10.7769,
          longitude: 106.7009,
        ),
        onCoordinateChanged: (_) {},
      ),
    ],
  );
}

void main() {
  test(
    'fl_pi umbrella re-exports base, core, and all 3 standalone packages',
    () {
      expect(PiTheme.light().preset, PiPreset.modern);
      expect(piFuzzyScore('Command', 'cmd'), greaterThan(0));
      expect(sanitizePiOtpText('12a34', PiOtpInputType.numeric), '1234');
      expect(clampPiRateCount(5), 5);
      expect(encodePiQrMatrix('fl-pi').size, greaterThanOrEqualTo(21));
      expect(PiWatermarkConstants.defaultAngleDegrees, -22);
      expect(PiTransferConstants.defaultSourceTitle, 'Source');
      expect(piFormatScheduleHour(9), '09:00');
      expect(PiTourConstants.defaultFinishText, 'Finish');
      expect(isSafePiEditorUrl('https://fl-pi.dev'), isTrue);
      expect(piCountries.length, 249);
      expect(piVnNewProvinceCatalog.length, 34);
      expect(
        parsePiPhoneNumber('0901234567', defaultCountryCode: 'VN').e164,
        '+84901234567',
      );
    },
  );

  group('PiLocalizations cross-package integration', () {
    testWidgets('renders English strings when locale is en', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _buildLocalizedHarness(
          locale: const Locale('en'),
          child: _localizedWidgetsShowcase(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No data available'), findsOneWidget);
      expect(find.text('Showing 1–1 of 2'), findsOneWidget);
      expect(find.text('No matching records'), findsOneWidget);
      expect(find.text('Source'), findsOneWidget);
      expect(find.text('Target'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Week'), findsOneWidget);
      expect(find.text('Province / City'), findsOneWidget);
      expect(find.text('Select hierarchy...'), findsOneWidget);
      expect(find.text('Vietnam Coordinate & Region Picker'), findsOneWidget);
    });

    testWidgets('renders Vietnamese strings when locale is vi', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _buildLocalizedHarness(
          locale: const Locale('vi'),
          child: _localizedWidgetsShowcase(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không có dữ liệu'), findsOneWidget);
      expect(find.text('Hiển thị 1–1 trong 2'), findsOneWidget);
      expect(find.text('Không có bản ghi phù hợp'), findsOneWidget);
      expect(find.text('Nguồn'), findsOneWidget);
      expect(find.text('Đích'), findsOneWidget);
      expect(find.text('Hôm nay'), findsOneWidget);
      expect(find.text('Tuần'), findsOneWidget);
      expect(find.text('Tỉnh / Thành phố'), findsOneWidget);
      expect(find.text('Chọn phân cấp...'), findsOneWidget);
      expect(find.text('Bộ chọn tọa độ & vùng địa lý'), findsOneWidget);
    });

    testWidgets(
      'falls back gracefully to English when PiLocalizations.delegate is omitted',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _buildLocalizedHarness(
            includeDelegate: false,
            child: _localizedWidgetsShowcase(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('No data available'), findsOneWidget);
        expect(find.text('Showing 1–1 of 2'), findsOneWidget);
        expect(find.text('Source'), findsOneWidget);
        expect(find.text('Today'), findsOneWidget);
        expect(find.text('Select hierarchy...'), findsOneWidget);
      },
    );
  });
}
