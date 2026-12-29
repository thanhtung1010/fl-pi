import 'package:flutter/widgets.dart';

import 'pi_docs_url_launcher_stub.dart'
    if (dart.library.js_interop) 'pi_docs_url_launcher_web.dart'
    as impl;

/// Opens an external `https://` or `mailto:` [url] in a new browser tab on Web
/// (both JS and Wasm), or copies it to the clipboard with a toast confirmation
/// on non-web platforms.
Future<void> launchPiDocsExternalUrl(BuildContext context, String url) {
  return impl.launchPiDocsExternalUrlImpl(context, url);
}
