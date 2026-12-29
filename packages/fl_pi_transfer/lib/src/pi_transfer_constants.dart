import 'package:flutter/widgets.dart';

/// Descriptor for an item inside [PiTransfer].
@immutable
class PiTransferItem {
  /// Creates a [PiTransferItem].
  const PiTransferItem({
    required this.key,
    required this.title,
    this.description,
    this.disabled = false,
  });

  /// Unique string key identifying this entry.
  final String key;

  /// Primary heading text.
  final String title;

  /// Supporting descriptive copy.
  final String? description;

  /// Whether disabled is enabled.
  final bool disabled;
}

/// Default labels and dimensions for [PiTransfer], mirroring `@ng-pi/transfer`.
abstract final class PiTransferConstants {
  /// Default constant for default source title.
  static const String defaultSourceTitle = 'Source';

  /// Default constant for default target title.
  static const String defaultTargetTitle = 'Target';

  /// Default constant for default search placeholder.
  static const String defaultSearchPlaceholder = 'Search items...';

  /// Default constant for default empty text.
  static const String defaultEmptyText = 'No items';

  /// Default constant for default list height.
  static const double defaultListHeight = 260;

  /// Default constant for stack breakpoint.
  static const double stackBreakpoint = 560;
}
