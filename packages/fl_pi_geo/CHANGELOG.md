## 0.2.3

* Aligned all 5 `fl_pi_geo` widgets (`PiCountrySelect`, `PiNationalitySelect`, `PiPhoneInput`, `PiAddressInput`, `PiVnAddressConverter`) with zero-config built-in datasets by default and optional `null`-defaulted custom overrides (`countries`, `nationalities`, `provinces`, `wards`, `oldProvinces`, `mappings`).

## 0.2.1

* Updated package version to `0.2.1` and aligned internal `^0.2.1` constraints with UTC-safe `PiTimePicker` ISO 8601 tests.

## 0.2.0

* Refactored all 5 geo widgets (`PiCountrySelect`, `PiNationalitySelect`, `PiPhoneInput`, `PiAddressInput`, `PiVnAddressConverter`) to reuse `PiSelect` with `40.0px` heights, inline `loading`, district-level fallback conversion, and side-by-side `PiVnAddressConverter` layout.

## 0.1.3

* Achieved full 5-widget parity with `@ng-pi/geo` (`v1.12.0`): added `PiCountrySelect`, `PiNationalitySelect`, `PiPhoneInput`, and `PiAddressInput`, upgraded `PiVnAddressConverter` to searchable 3-tier selectors with status banners, copy/apply actions, and preserved `PiAddressPicker`, `PiCascader`, and `PiGeoPicker` non-breaking.
* Added complete pure-Dart offline geo datasets: all 249 ISO-3166-1 countries/nationalities (`countries_data.dart`), offline `AsYouType` phone formatting & E.164 rules (`phone_rules_data.dart`), and compact-indexed Vietnam post-2025 2-tier (all 34 provinces, 3,321 wards) + legacy 3-tier (all 63 provinces, 696 districts, 10,035 wards, and 10,035 real merger mappings) datasets (`vn_admin_data.dart`).

## 0.1.2

* Integrated `PiLocalizations` into `PiAddressPicker` and improved accessibility semantics across geographic picker widgets.
* Achieved 100% public API Dartdoc coverage, added a runnable `example/lib/main.dart`, and updated `fl_pi_base` and `fl_pi_data_entry` constraints to `^0.1.2`.

## 0.1.1

* Updated `fl_pi_base` and `fl_pi_data_entry` constraints to `^0.1.1` and fixed pubspec metadata warnings.

## 0.1.0

* Initial release of `fl_pi_geo`.
* Geographic & Vietnamese administrative address widgets for the fl-pi Flutter design system (PiAddressPicker, PiCascader, PiGeoPicker).
