import 'package:flutter/foundation.dart';

/// No-op URL strategy configuration on non-web platforms.
void configurePiDocsUrlStrategyImpl() {}

/// Returns the default root path on non-web platforms and widget tests.
String readPiDocsInitialPathImpl() => '/';

/// No-op browser history sync on non-web platforms.
void syncPiDocsBrowserRouteImpl({
  required String path,
  required String title,
  bool replace = false,
}) {}

/// No-op popstate subscription on non-web platforms.
VoidCallback listenPiDocsBrowserPopStateImpl(
  void Function(String path) onPathChanged,
) {
  return () {};
}
