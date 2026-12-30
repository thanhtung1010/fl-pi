import 'package:flutter/foundation.dart';

import 'pi_docs_browser_history_stub.dart'
    if (dart.library.js_interop) 'pi_docs_browser_history_web.dart'
    as impl;

/// Enables clean path-based URLs (`usePathUrlStrategy()`) on Flutter Web.
void configurePiDocsUrlStrategy() {
  impl.configurePiDocsUrlStrategyImpl();
}

/// Reads the initial browser pathname (`window.location.pathname` on Web).
String readPiDocsInitialPath() {
  return impl.readPiDocsInitialPathImpl();
}

/// Synchronizes the browser URL via the History API (`pushState` / `replaceState`)
/// and updates `document.title` on Web.
void syncPiDocsBrowserRoute({
  required String path,
  required String title,
  bool replace = false,
}) {
  impl.syncPiDocsBrowserRouteImpl(
    path: path,
    title: title,
    replace: replace,
  );
}

/// Subscribes to browser `popstate` events on Web and returns a disposer.
VoidCallback listenPiDocsBrowserPopState(
  void Function(String path) onPathChanged,
) {
  return impl.listenPiDocsBrowserPopStateImpl(onPathChanged);
}
