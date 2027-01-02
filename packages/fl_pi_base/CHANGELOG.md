## 0.2.1

* Updated package version to `0.2.1` and aligned internal `^0.2.1` constraints with UTC-safe `PiTimePicker` ISO 8601 tests.

## 0.2.0

* Added `PiMotion` reduced-motion helpers, shared ISO 8601 date-time utilities (`PiDateValueFormat`, `formatIsoWithOffset`, `formatDateValue`, `parseIsoOrDate`), `PiButton` max `40.0px` height cap, `PiCard` `12.0px` default padding, `PiSpinner` (`PiSpin`) smooth opacity fade, and removed `flutter/material.dart` imports.

## 0.1.2

* Added `PiLocalizations` and `PiLocalizationsScope` with built-in English and Vietnamese strings, plus hardened localization resolution and widget test coverage.
* Achieved 100% public API Dartdoc coverage, added a runnable `example/lib/main.dart`, and polished pub.dev metadata and accessibility semantics.

## 0.1.1

* Refined theme constants, `PiButton`, `PiCard`, and `PiOverlay` with preset-aware animations and layout polish.
* Fixed pubspec metadata and dependency constraint warnings for pub.dev publishing.

## 0.1.0

* Initial release of `fl_pi_base`.
* Core design tokens, theme engine (`PiTheme`, `PiThemeScope`, `PiPreset.modern` & `PiPreset.pixel`, light/dark, density scales), and base UI primitives.
