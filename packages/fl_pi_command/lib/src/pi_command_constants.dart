import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Descriptor for a single actionable command inside [PiCommandPalette].
@immutable
class PiCommandItem {
  /// Creates a [PiCommandItem].
  const PiCommandItem({
    required this.id,
    required this.label,
    this.description,
    this.icon,
    this.shortcut,
    this.group,
    this.keywords = const <String>[],
    this.disabled = false,
    this.onSelect,
  });

  /// Unique identifier for this item.
  final String id;

  /// Display text label.
  final String label;

  /// Supporting descriptive copy.
  final String? description;

  /// Vector icon data rendered by this widget or entry.
  final PiIconData? icon;

  /// Optional keyboard shortcut display label.
  final String? shortcut;

  /// Optional section group heading name.
  final String? group;

  /// The keywords configuration value.
  final List<String> keywords;

  /// Whether disabled is enabled.
  final bool disabled;

  /// Callback invoked when an item is selected.
  final VoidCallback? onSelect;
}

/// Dimension and scoring constants for [PiCommandPalette], mirroring `@ng-pi/command`.
abstract final class PiCommandConstants {
  /// Default constant for max width.
  static const double maxWidth = 640;

  /// Default constant for max height.
  static const double maxHeight = 520;

  /// Default constant for default placeholder.
  static const String defaultPlaceholder = 'Type a command or search...';

  /// Default constant for default empty text.
  static const String defaultEmptyText = 'No matching commands found';

  /// Default constant for default group key.
  static const String defaultGroupKey = 'General';

  /// Default constant for exact match score.
  static const int exactMatchScore = 1000;

  /// Default constant for prefix match score.
  static const int prefixMatchScore = 500;

  /// Default constant for substring base score.
  static const int substringBaseScore = 300;

  /// Default constant for subsequence base score.
  static const int subsequenceBaseScore = 10;

  /// Default constant for subsequence streak bonus.
  static const int subsequenceStreakBonus = 5;
}
