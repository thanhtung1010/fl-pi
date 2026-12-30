import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

@JS('window')
external _PiWindow get _window;

@JS('document')
external _PiDocument get _document;

extension type _PiWindow(JSObject _) implements JSObject {
  external _PiLocation get location;
  external _PiHistory get history;
  external void addEventListener(String type, JSFunction listener);
  external void removeEventListener(String type, JSFunction listener);
}

extension type _PiLocation(JSObject _) implements JSObject {
  external String get pathname;
}

extension type _PiHistory(JSObject _) implements JSObject {
  external void pushState(JSAny? data, String unused, String url);
  external void replaceState(JSAny? data, String unused, String url);
}

extension type _PiDocument(JSObject _) implements JSObject {
  external set title(String value);
}

/// Enables clean History API path URLs (zero `#/` hash routing) on Flutter Web.
void configurePiDocsUrlStrategyImpl() {
  usePathUrlStrategy();
}

/// Reads the current browser `window.location.pathname`.
String readPiDocsInitialPathImpl() {
  return _window.location.pathname;
}

/// Updates the browser URL using History API and syncs `document.title`.
void syncPiDocsBrowserRouteImpl({
  required String path,
  required String title,
  bool replace = false,
}) {
  _document.title = title;
  final String currentPath = _window.location.pathname;
  if (currentPath == path) {
    return;
  }
  if (replace) {
    _window.history.replaceState(null, '', path);
  } else {
    _window.history.pushState(null, '', path);
  }
}

/// Subscribes to browser Back/Forward (`popstate`) navigation and returns a
/// cleanup callback that removes the listener.
VoidCallback listenPiDocsBrowserPopStateImpl(
  void Function(String path) onPathChanged,
) {
  final JSFunction listener = ((JSAny? _) {
    onPathChanged(_window.location.pathname);
  }).toJS;
  _window.addEventListener('popstate', listener);
  return () {
    _window.removeEventListener('popstate', listener);
  };
}
