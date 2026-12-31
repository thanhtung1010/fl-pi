import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_geo/fl_pi_geo.dart';
import 'package:flutter/widgets.dart';

void main() {
  runApp(const FlPiGeoExampleApp());
}

/// Minimal example demonstrating all 5 `fl_pi_geo` widgets: `PiCountrySelect`,
/// `PiNationalitySelect`, `PiPhoneInput`, `PiAddressInput`, and
/// `PiVnAddressConverter`.
class FlPiGeoExampleApp extends StatefulWidget {
  const FlPiGeoExampleApp({super.key});

  @override
  State<FlPiGeoExampleApp> createState() => _FlPiGeoExampleAppState();
}

class _FlPiGeoExampleAppState extends State<FlPiGeoExampleApp> {
  String? _country = 'VN';
  String? _nationality = 'VN';
  String? _phone = '+84901234567';
  PiAddressValue _address = const PiAddressValue(
    provinceCode: '79',
    provinceName: 'Thành phố Hồ Chí Minh',
    wardCode: '26740',
    wardName: 'Phường Sài Gòn',
    street: '68 Nguyễn Huệ',
  );

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = PiTheme.light();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: PiThemeScope(
        theme: theme,
        child: ColoredBox(
          color: theme.colors.bg,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    PiCountrySelect(
                      label: 'Country',
                      value: _country,
                      showDialCode: true,
                      clearable: true,
                      onChanged: (String? next) =>
                          setState(() => _country = next),
                    ),
                    const SizedBox(height: 16),
                    PiNationalitySelect(
                      label: 'Nationality',
                      value: _nationality,
                      clearable: true,
                      onChanged: (String? next) =>
                          setState(() => _nationality = next),
                    ),
                    const SizedBox(height: 16),
                    PiPhoneInput(
                      label: 'Phone Number',
                      value: _phone,
                      onChanged: (String? next) =>
                          setState(() => _phone = next),
                    ),
                    const SizedBox(height: 16),
                    PiAddressInput(
                      value: _address,
                      locale: PiGeoLocale.vi,
                      onChanged: (PiAddressValue next) =>
                          setState(() => _address = next),
                    ),
                    const SizedBox(height: 16),
                    PiVnAddressConverter(
                      locale: PiGeoLocale.vi,
                      onApplied: (PiAddressValue mapped) =>
                          setState(() => _address = mapped),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
