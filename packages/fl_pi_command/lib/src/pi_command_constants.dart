import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Descriptor for a single actionable command inside [PiCommandPalette].
@immutable
class PiCommandItem {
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

  final String id;
  final String label;
  final String? description;
  final PiIconData? icon;
  final String? shortcut;
  final String? group;
  final List<String> keywords;
  final bool disabled;
  final VoidCallback? onSelect;
}

/// Dimension and scoring constants for [PiCommandPalette], mirroring `@ng-pi/command`.
abstract final class PiCommandConstants {
  static const double maxWidth = 600;
  static const double maxHeight = 480;
  static const String defaultPlaceholder = 'Type a command or search...';
  static const String defaultEmptyText = 'No matching commands found';
  static const String defaultGroupKey = 'General';
  static const int exactMatchScore = 1000;
  static const int prefixMatchScore = 500;
  static const int substringBaseScore = 300;
  static const int subsequenceBaseScore = 10;
  static const int subsequenceStreakBonus = 5;
}
