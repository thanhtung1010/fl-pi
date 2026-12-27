import 'package:flutter/widgets.dart';

/// Descriptor for an item inside [PiTransfer].
@immutable
class PiTransferItem {
  const PiTransferItem({
    required this.key,
    required this.title,
    this.description,
    this.disabled = false,
  });

  final String key;
  final String title;
  final String? description;
  final bool disabled;
}

/// Default labels and dimensions for [PiTransfer], mirroring `@ng-pi/transfer`.
abstract final class PiTransferConstants {
  static const String defaultSourceTitle = 'Source';
  static const String defaultTargetTitle = 'Target';
  static const String defaultSearchPlaceholder = 'Search items...';
  static const String defaultEmptyText = 'No items';
  static const double defaultListHeight = 260;
  static const double stackBreakpoint = 560;
}
