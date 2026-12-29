import 'dart:js_interop';

import 'package:flutter/widgets.dart';

@JS('window.open')
external JSAny? _windowOpen(String url, String target, String features);

/// Web implementation (compatible with both dart2js and dart2wasm) using
/// `dart:js_interop` without `dart:html`.
Future<void> launchPiDocsExternalUrlImpl(
  BuildContext context,
  String url,
) async {
  final String target = url.startsWith('mailto:') ? '_self' : '_blank';
  final String features = url.startsWith('mailto:')
      ? ''
      : 'noopener,noreferrer';
  _windowOpen(url, target, features);
}
