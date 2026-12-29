import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'pi_localizations_constants.dart';

/// Built-in localization strings and [LocalizationsDelegate] for `fl-pi`.
///
/// Ships English (`en`) and Vietnamese (`vi`) translations covering pagination,
/// empty states, transfer lists, schedule labels, onboarding tours, and
/// Vietnamese geographic placeholders.
///
/// Calling [PiLocalizations.of] falls back gracefully to [PiLocalizations.en]
/// even when an application does not register [PiLocalizations.delegate].
@immutable
class PiLocalizations {
  /// Creates a [PiLocalizations] bundle for [locale] backed by [strings] and
  /// [shortWeekdays].
  const PiLocalizations({
    required this.locale,
    required Map<String, String> strings,
    required this.shortWeekdays,
  }) : _strings = strings;

  /// Creates the built-in localization bundle matching [locale], defaulting to
  /// [en] for unsupported language codes.
  factory PiLocalizations.forLocale(Locale locale) {
    if (locale.languageCode.toLowerCase() == 'vi') {
      return vi;
    }
    return en;
  }

  /// Built-in English (`en`) localization bundle.
  static const PiLocalizations en = PiLocalizations(
    locale: Locale('en'),
    strings: piEnStrings,
    shortWeekdays: piEnShortWeekdays,
  );

  /// Built-in Vietnamese (`vi`) localization bundle.
  static const PiLocalizations vi = PiLocalizations(
    locale: Locale('vi'),
    strings: piViStrings,
    shortWeekdays: piViShortWeekdays,
  );

  /// The [LocalizationsDelegate] to register in `WidgetsApp.localizationsDelegates`
  /// or `Localizations(delegates: ...)`.
  static const LocalizationsDelegate<PiLocalizations> delegate =
      _PiLocalizationsDelegate();

  /// Supported locales provided out of the box (`en`, `vi`).
  static const List<Locale> supportedLocales = piSupportedLocales;

  /// The active [Locale] for this string bundle.
  final Locale locale;

  /// Monday-first short weekday labels (7 entries).
  final List<String> shortWeekdays;

  final Map<String, String> _strings;

  /// Whether this bundle uses Vietnamese (`vi`).
  bool get isVietnamese => locale.languageCode.toLowerCase() == 'vi';

  /// Returns the nearest [PiLocalizations] from an enclosing [Localizations]
  /// widget, or `null` if [delegate] has not been registered.
  static PiLocalizations? maybeOf(BuildContext context) {
    return Localizations.of<PiLocalizations>(context, PiLocalizations);
  }

  /// Returns the active [PiLocalizations] for [context], falling back
  /// gracefully to [PiLocalizations.en] if [delegate] is not registered.
  static PiLocalizations of(BuildContext context) {
    return maybeOf(context) ?? en;
  }

  String _get(String key) => _strings[key] ?? piEnStrings[key] ?? key;

  /// Default empty-state headline for `PiEmpty`.
  String get emptyTitle => _get('emptyTitle');

  /// Default empty-state headline for `PiTable`.
  String get tableEmptyTitle => _get('tableEmptyTitle');

  /// Semantic label for previous-page pagination controls.
  String get paginationPrevious => _get('paginationPrevious');

  /// Semantic label for next-page pagination controls.
  String get paginationNext => _get('paginationNext');

  /// Formats a pagination range summary for [start]..[end] out of [total].
  String paginationSummary(int start, int end, int total) {
    if (isVietnamese) {
      return 'Hiển thị $start–$end trong $total';
    }
    return 'Showing $start–$end of $total';
  }

  /// Default placeholder for `PiSelect`.
  String get selectPlaceholder => _get('selectPlaceholder');

  /// Default search input placeholder inside `PiSelect`.
  String get selectSearchPlaceholder => _get('selectSearchPlaceholder');

  /// Default empty-match message inside `PiSelect`.
  String get selectEmptyText => _get('selectEmptyText');

  /// Semantic label for clear-selection buttons.
  String get selectClearSelection => _get('selectClearSelection');

  /// Default placeholder for `PiCommandPalette`.
  String get commandPlaceholder => _get('commandPlaceholder');

  /// Default empty-state label for `PiCommandPalette`.
  String get commandEmptyText => _get('commandEmptyText');

  /// Keyboard legend label for arrow navigation in `PiCommandPalette`.
  String get commandNavigateHint => _get('commandNavigateHint');

  /// Keyboard legend label for selection in `PiCommandPalette`.
  String get commandSelectHint => _get('commandSelectHint');

  /// Keyboard legend label for closing `PiCommandPalette`.
  String get commandCloseHint => _get('commandCloseHint');

  /// Default left-panel header for `PiTransfer`.
  String get transferSourceTitle => _get('transferSourceTitle');

  /// Default right-panel header for `PiTransfer`.
  String get transferTargetTitle => _get('transferTargetTitle');

  /// Default search input placeholder for `PiTransfer`.
  String get transferSearchPlaceholder => _get('transferSearchPlaceholder');

  /// Default empty list label for `PiTransfer`.
  String get transferEmptyText => _get('transferEmptyText');

  /// Semantic label for moving selected items to the target panel.
  String get transferMoveToTarget => _get('transferMoveToTarget');

  /// Semantic label for moving selected items back to the source panel.
  String get transferMoveToSource => _get('transferMoveToSource');

  /// Button label jumping to today's date in `PiSchedule`.
  String get scheduleToday => _get('scheduleToday');

  /// Semantic label for stepping backward in `PiSchedule`.
  String get schedulePrevious => _get('schedulePrevious');

  /// Semantic label for stepping forward in `PiSchedule`.
  String get scheduleNext => _get('scheduleNext');

  /// Day view toggle label in `PiSchedule`.
  String get scheduleDay => _get('scheduleDay');

  /// Week view toggle label in `PiSchedule`.
  String get scheduleWeek => _get('scheduleWeek');

  /// Month view toggle label in `PiSchedule`.
  String get scheduleMonth => _get('scheduleMonth');

  /// Agenda view toggle label in `PiSchedule`.
  String get scheduleAgenda => _get('scheduleAgenda');

  /// All-day row label in `PiSchedule`.
  String get scheduleAllDay => _get('scheduleAllDay');

  /// Empty agenda message in `PiSchedule`.
  String get scheduleNoUpcomingEvents => _get('scheduleNoUpcomingEvents');

  /// Overflow counter label in `PiSchedule` month cells (e.g., `+2 more`).
  String scheduleMoreEvents(int count) {
    if (isVietnamese) {
      return '+$count thêm';
    }
    return '+$count more';
  }

  /// Field label for Province/City selection in `PiAddressPicker`.
  String get geoProvinceLabel => _get('geoProvinceLabel');

  /// Placeholder for Province/City selection in `PiAddressPicker`.
  String get geoProvincePlaceholder => _get('geoProvincePlaceholder');

  /// Field label for Ward/Commune selection in `PiAddressPicker`.
  String get geoWardLabel => _get('geoWardLabel');

  /// Placeholder for Ward/Commune selection in `PiAddressPicker`.
  String get geoWardPlaceholder => _get('geoWardPlaceholder');

  /// Placeholder shown when no province is selected yet in `PiAddressPicker`.
  String get geoSelectProvinceFirst => _get('geoSelectProvinceFirst');

  /// Field label for street address input in `PiAddressPicker`.
  String get geoStreetLabel => _get('geoStreetLabel');

  /// Placeholder for street address input in `PiAddressPicker`.
  String get geoStreetPlaceholder => _get('geoStreetPlaceholder');

  /// Default placeholder for `PiCascader`.
  String get geoCascaderPlaceholder => _get('geoCascaderPlaceholder');

  /// Card title for `PiGeoPicker`.
  String get geoPickerTitle => _get('geoPickerTitle');

  /// Filter label showing all regions in `PiGeoPicker`.
  String get geoAllRegions => _get('geoAllRegions');

  /// Map hint caption in `PiGeoPicker`.
  String get geoMapHint => _get('geoMapHint');

  /// Latitude input label in `PiGeoPicker`.
  String get geoLatitude => _get('geoLatitude');

  /// Longitude input label in `PiGeoPicker`.
  String get geoLongitude => _get('geoLongitude');

  /// Generic confirmation button label.
  String get confirm => _get('confirm');

  /// Generic cancellation button label.
  String get cancel => _get('cancel');

  /// Generic close button label.
  String get close => _get('close');

  /// Previous-step button label for `PiTour`.
  String get tourPrevious => _get('tourPrevious');

  /// Next-step button label for `PiTour`.
  String get tourNext => _get('tourNext');

  /// Final-step button label for `PiTour`.
  String get tourFinish => _get('tourFinish');

  /// Semantic label for closing `PiTour`.
  String get tourClose => _get('tourClose');

  /// Formats the step badge text in `PiTour` (e.g., `Step 1 / 3`).
  String tourStepCounter(int current, int total) {
    if (isVietnamese) {
      return 'Bước $current / $total';
    }
    return 'Step $current / $total';
  }

  /// Semantic label for selecting a specific [stepNumber] dot in `PiTour`.
  String tourGoToStep(int stepNumber) {
    if (isVietnamese) {
      return 'Đi tới bước $stepNumber';
    }
    return 'Go to step $stepNumber';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is PiLocalizations &&
        other.locale == locale &&
        identical(other._strings, _strings);
  }

  @override
  int get hashCode => Object.hash(locale, _strings);
}

class _PiLocalizationsDelegate extends LocalizationsDelegate<PiLocalizations> {
  const _PiLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      piSupportedLanguageCodes.contains(locale.languageCode.toLowerCase());

  @override
  Future<PiLocalizations> load(Locale locale) {
    return SynchronousFuture<PiLocalizations>(
      PiLocalizations.forLocale(locale),
    );
  }

  @override
  bool shouldReload(_PiLocalizationsDelegate old) => false;
}

/// Ergonomic `context.piL10n` accessor for [PiLocalizations].
extension PiLocalizationsContextExtension on BuildContext {
  /// Resolves the active [PiLocalizations] for this [BuildContext].
  PiLocalizations get piL10n => PiLocalizations.of(this);
}
