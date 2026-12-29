import 'dart:async';

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_command/fl_pi_command.dart';
import 'package:flutter/widgets.dart';

void main() {
  runApp(const FlPiCommandExampleApp());
}

/// Minimal example demonstrating `PiCommandShortcut` and `showPiCommandPalette`
/// from `fl_pi_command`.
class FlPiCommandExampleApp extends StatelessWidget {
  const FlPiCommandExampleApp({super.key});

  void _openPalette(BuildContext context) {
    unawaited(
      showPiCommandPalette(
        context: context,
        items: <PiCommandItem>[
          PiCommandItem(
            id: 'new-doc',
            label: 'Create Document',
            group: 'Actions',
            shortcut: '⌘N',
            icon: PiIcons.plus,
            onSelect: () {},
          ),
          PiCommandItem(
            id: 'search',
            label: 'Search Workspace',
            group: 'Navigation',
            shortcut: '⌘K',
            icon: PiIcons.search,
            onSelect: () {},
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = PiTheme.light();
    return WidgetsApp(
      title: 'fl_pi_command Example',
      color: theme.colors.primary,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
        return PageRouteBuilder<T>(
          settings: settings,
          pageBuilder:
              (
                BuildContext ctx,
                Animation<double> anim,
                Animation<double> secondary,
              ) {
                return builder(ctx);
              },
        );
      },
      builder: (BuildContext context, Widget? child) {
        return PiThemeScope(
          theme: theme,
          child: ColoredBox(
            color: theme.colors.bg,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: Builder(
        builder: (BuildContext context) {
          return PiCommandShortcut(
            onTrigger: () => _openPalette(context),
            child: Center(
              child: PiButton(
                label: 'Open Command Palette (⌘K)',
                leadingIcon: const PiIcon(PiIcons.search),
                onPressed: () => _openPalette(context),
              ),
            ),
          );
        },
      ),
    );
  }
}
