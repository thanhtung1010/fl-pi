import 'package:flutter/widgets.dart';

import 'pi_docs_url_launcher_stub.dart'
    if (dart.library.js_interop) 'pi_docs_url_launcher_web.dart'
    as impl;

/// Validates that [rawUrl] uses an allowed external scheme (`https` with a
/// non-empty host, or `mailto` with a non-empty recipient path).
bool isSafePiDocsExternalUrl(String rawUrl) {
  final String trimmed = rawUrl.trim();
  if (trimmed.isEmpty) {
    return false;
  }
  final Uri? uri = Uri.tryParse(trimmed);
  if (uri == null) {
    return false;
  }
  final String scheme = uri.scheme.toLowerCase();
  if (scheme == 'https') {
    return uri.hasAuthority && uri.host.isNotEmpty;
  }
  if (scheme == 'mailto') {
    return uri.path.isNotEmpty && uri.path.contains('@');
  }
  return false;
}

/// Opens a validated external `https://` or `mailto:` [url] in a new browser
/// tab on Web (both JS and Wasm), or copies it to the clipboard with a toast
/// confirmation on non-web platforms.
///
/// Rejects unsafe schemes (`javascript:`, `file:`, `data:`, `http:`, etc.).
Future<bool> launchPiDocsExternalUrl(BuildContext context, String url) async {
  if (!isSafePiDocsExternalUrl(url)) {
    return false;
  }
  await impl.launchPiDocsExternalUrlImpl(context, url.trim());
  return true;
}
