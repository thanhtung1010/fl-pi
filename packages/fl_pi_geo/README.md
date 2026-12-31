# fl_pi_geo

Geographic, country, nationality, international phone, and Vietnam post-2025 2-tier / legacy 3-tier administrative division widgets (`PiCountrySelect`, `PiNationalitySelect`, `PiPhoneInput`, `PiAddressInput`, `PiVnAddressConverter`, `PiAddressPicker`, `PiCascader`, `PiGeoPicker`) for **fl-pi**.

## Features

- **5 `@ng-pi/geo` parity widgets + non-breaking companions:**
  - `PiCountrySelect` — searchable selector across all 249 ISO-3166-1 countries with flag emojis, EN/VI names, dial codes, and preferred country pinning.
  - `PiNationalitySelect` — searchable demonym selector across 243 nationalities with EN/VI labels and alpha-2/alpha-3 support.
  - `PiPhoneInput` — composite dial-code trigger + offline pure-Dart `AsYouType` national formatter emitting E.164 strings and structured `PiPhoneValue` metadata.
  - `PiAddressInput` (and `PiAddressPicker`) — real Vietnam post-2025 2-tier selector covering all 34 provinces/centrally-governed cities and 3,321 wards/communes/special zones, plus optional international address mode.
  - `PiVnAddressConverter` — real legacy 63-province 3-tier (`Province / District / Ward`) to post-2025 2-tier converter backed by all 10,035 administrative reform merger mappings.
- Pure `package:flutter/widgets.dart` implementation — identical rendering on Android, iOS, macOS, Windows, Linux, and Web (JS & Wasm).
- Dual **Modern** and **Pixel** presets across Light & Dark modes with `4px` density scaling (`compact`, `standard`, `comfortable`).
- Built-in `PiLocalizations` (`en` and `vi`) with graceful English fallback even without delegate registration.

## Installation

```yaml
dependencies:
  fl_pi_geo: ^0.1.3
```

## Quick Example

```dart
import 'package:fl_pi_geo/fl_pi_geo.dart';

PiPhoneInput(
  label: 'Phone Number',
  value: phoneE164,
  defaultCountry: 'VN',
  onChanged: (String? e164) {},
  onPhoneMetaChanged: (PiPhoneValue meta) {},
);

PiAddressInput(
  value: address,
  locale: PiGeoLocale.vi,
  onChanged: (PiAddressValue next) {},
);
```

See the full runnable example in [`example/lib/main.dart`](example/lib/main.dart).

## fl-pi Package Ecosystem

All 10 official packages share the same `4px` density grid, Modern/Pixel visual presets, `PiLocalizations` (`en`/`vi`), and zero `package:flutter/material.dart` widget coupling across Android, iOS, macOS, Windows, Linux, and Web (JS & Wasm).

| Package | Role | Internal Dependencies |
| :--- | :--- | :--- |
| [`fl_pi`](https://pub.dev/packages/fl_pi) | Umbrella re-export of all 9 packages below | All 9 packages |
| [`fl_pi_base`](https://pub.dev/packages/fl_pi_base) | `PiTheme`/`PiThemeData`, `PiThemeScope`, `PiLocalizations`, tokens, icons, layout & core primitives | none |
| [`fl_pi_navigation`](https://pub.dev/packages/fl_pi_navigation) | `PiMenu`, `PiTabs`, `PiBreadcrumb`, `PiDropdown`, `PiPageHeader`, `PiAnchor`, `PiFloatButton` | `fl_pi_base` |
| [`fl_pi_data_entry`](https://pub.dev/packages/fl_pi_data_entry) | `PiInput`, `PiTextarea`, `PiInputNumber`, `PiCurrencyInput`, `PiSelect`, `PiCheckbox`, `PiRadio`, `PiSwitch`, `PiSlider`, `PiSegmented`, `PiEditor`, `PiOtpInput`, `PiRate` | `fl_pi_base` |
| [`fl_pi_data_display`](https://pub.dev/packages/fl_pi_data_display) | `PiAvatar`, `PiTag`, `PiTooltip`, `PiPopover`, `PiCollapse`, `PiTimeline`, `PiTable`, `PiEmpty`, `PiQr`, `PiSchedule`, `PiWatermark` | `fl_pi_base`, `fl_pi_data_entry` |
| [`fl_pi_feedback`](https://pub.dev/packages/fl_pi_feedback) | `PiAlert`, `PiToast`, `PiNotification`, `PiDialog`/`PiModal`, `PiDrawer`, `PiProgress`, `PiPopconfirm` | `fl_pi_base` |
| [`fl_pi_geo`](https://pub.dev/packages/fl_pi_geo) | `PiCountrySelect`, `PiNationalitySelect`, `PiPhoneInput`, `PiAddressInput`, `PiVnAddressConverter`, `PiAddressPicker`, `PiGeoPicker` | `fl_pi_base`, `fl_pi_data_entry` |
| [`fl_pi_command`](https://pub.dev/packages/fl_pi_command) | `PiCommandPalette`, `PiCommandShortcut`, `showPiCommandPalette` (`Cmd+K` / `Ctrl+K`) | `fl_pi_base`, `fl_pi_data_entry` |
| [`fl_pi_transfer`](https://pub.dev/packages/fl_pi_transfer) | `PiTransfer` dual-list searchable shuttle control | `fl_pi_base`, `fl_pi_data_entry` |
| [`fl_pi_tour`](https://pub.dev/packages/fl_pi_tour) | `PiTour`, `PiTourStep` spotlight onboarding overlay | `fl_pi_base` |

## Documentation & Resources

- **Interactive Docs & Theme Builder:** [https://fl-pi.tfe.id.vn](https://fl-pi.tfe.id.vn)
- **Repository:** [https://github.com/thanhtung1010/fl-pi](https://github.com/thanhtung1010/fl-pi)
- **Issue Tracker:** [https://github.com/thanhtung1010/fl-pi/issues](https://github.com/thanhtung1010/fl-pi/issues)
- **AI / LLM Docs:** [https://fl-pi.tfe.id.vn/llms.txt](https://fl-pi.tfe.id.vn/llms.txt)

## License

MIT — see [LICENSE](LICENSE).
