import 'package:flutter/widgets.dart';

import 'src/pi_docs_browser_history.dart';
import 'src/pi_docs_shell.dart';

void main() {
  configurePiDocsUrlStrategy();
  runApp(const PiDocsApp());
}

/// Root widget for the `fl-pi` interactive showcase application.
class PiDocsApp extends StatelessWidget {
  const PiDocsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const PiDocsShell();
  }
}
