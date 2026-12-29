import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_navigation/fl_pi_navigation.dart';
import 'package:flutter/widgets.dart';

void main() {
  runApp(const FlPiNavigationExampleApp());
}

/// Minimal example demonstrating `PiMenu` and `PiTabs` from `fl_pi_navigation`.
class FlPiNavigationExampleApp extends StatefulWidget {
  const FlPiNavigationExampleApp({super.key});

  @override
  State<FlPiNavigationExampleApp> createState() =>
      _FlPiNavigationExampleAppState();
}

class _FlPiNavigationExampleAppState extends State<FlPiNavigationExampleApp> {
  String _selectedMenuId = 'overview';
  String _activeTabId = 'details';

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = PiTheme.light();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: PiThemeScope(
        theme: theme,
        child: ColoredBox(
          color: theme.colors.bg,
          child: Row(
            children: <Widget>[
              PiMenu(
                selectedId: _selectedMenuId,
                onSelect: (String id) => setState(() => _selectedMenuId = id),
                items: const <PiMenuItem>[
                  PiMenuItem(
                    id: 'overview',
                    label: 'Overview',
                    icon: PiIcons.home,
                  ),
                  PiMenuItem(
                    id: 'settings',
                    label: 'Settings',
                    icon: PiIcons.sliders,
                  ),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(PiSpacing.lg),
                  child: PiTabs(
                    activeId: _activeTabId,
                    onChanged: (String id) => setState(() => _activeTabId = id),
                    items: const <PiTabItem>[
                      PiTabItem(
                        id: 'details',
                        label: 'Details',
                        content: PiText('Active section details.'),
                      ),
                      PiTabItem(
                        id: 'history',
                        label: 'History',
                        content: PiText('Recent navigation activity.'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
