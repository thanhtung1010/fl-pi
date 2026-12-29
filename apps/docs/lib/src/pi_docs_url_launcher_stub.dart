import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Fallback external URL handler for non-web targets and widget tests.
Future<void> launchPiDocsExternalUrlImpl(
  BuildContext context,
  String url,
) async {
  await Clipboard.setData(ClipboardData(text: url));
  if (context.mounted) {
    PiToast.info(context, 'Link copied: $url');
  }
}
