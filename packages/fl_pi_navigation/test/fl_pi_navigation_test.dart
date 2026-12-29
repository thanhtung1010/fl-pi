import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_navigation/fl_pi_navigation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: PiThemeScope(
      theme: PiTheme.light(),
      child: Overlay(
        initialEntries: <OverlayEntry>[
          OverlayEntry(builder: (BuildContext context) => child),
        ],
      ),
    ),
  );
}

void main() {
  testWidgets('PiTabs switches tabs and skips disabled tab', (
    WidgetTester tester,
  ) async {
    String active = 'overview';

    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return PiTabs(
              activeId: active,
              onChanged: (String id) => setState(() => active = id),
              items: const <PiTabItem>[
                PiTabItem(
                  id: 'overview',
                  label: 'Overview',
                  content: PiText('Overview Content'),
                ),
                PiTabItem(id: 'locked', label: 'Locked', disabled: true),
                PiTabItem(
                  id: 'settings',
                  label: 'Settings',
                  content: PiText('Settings Content'),
                ),
              ],
            );
          },
        ),
      ),
    );

    expect(find.text('Overview Content'), findsOneWidget);
    await tester.tap(find.text('Locked'));
    await tester.pump();
    expect(active, 'overview');

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(active, 'settings');
    expect(find.text('Settings Content'), findsOneWidget);
  });

  testWidgets(
    'PiBreadcrumb, PiMenu, PiPageHeader, PiFloatButton, PiAnchor render',
    (WidgetTester tester) async {
      String selectedMenu = 'home';
      String selectedAnchor = 'intro';
      int floatClicks = 0;

      await tester.pumpWidget(
        _wrap(
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                PiBreadcrumb(
                  items: <PiBreadcrumbItem>[
                    PiBreadcrumbItem(label: 'Home', onTap: () {}),
                    PiBreadcrumbItem(label: 'Docs', onTap: () {}),
                    const PiBreadcrumbItem(label: 'Navigation'),
                  ],
                ),
                PiPageHeader(
                  title: 'Navigation',
                  subTitle: 'Core navigation patterns',
                  showBack: true,
                  onBack: () {},
                ),
                PiMenu(
                  selectedId: selectedMenu,
                  onSelect: (String id) => selectedMenu = id,
                  items: const <PiMenuItem>[
                    PiMenuItem(id: 'home', label: 'Home', icon: PiIcons.home),
                    PiMenuItem(
                      id: 'team',
                      label: 'Team',
                      icon: PiIcons.users,
                      children: <PiMenuItem>[
                        PiMenuItem(id: 'members', label: 'Members'),
                      ],
                    ),
                  ],
                ),
                PiFloatButton(
                  icon: PiIcons.plus,
                  badgeCount: 5,
                  onPressed: () => floatClicks++,
                ),
                PiAnchor(
                  activeId: selectedAnchor,
                  onSelect: (String id) => selectedAnchor = id,
                  items: const <PiAnchorItem>[
                    PiAnchorItem(id: 'intro', title: 'Introduction'),
                    PiAnchorItem(id: 'api', title: 'API'),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Navigation'), findsNWidgets(2));
      expect(find.text('5'), findsOneWidget);

      await tester.tap(find.byType(PiFloatButton));
      await tester.pump();
      expect(floatClicks, 1);

      await tester.tap(find.text('API'));
      await tester.pump();
      expect(selectedAnchor, 'api');
    },
  );

  testWidgets(
    'PiMenu supports inline groups and auto-expands active category',
    (WidgetTester tester) async {
      String selected = 'overview';

      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  PiButton(
                    label: 'Jump to Slider',
                    onPressed: () => setState(() => selected = 'slider'),
                  ),
                  PiMenu(
                    inline: true,
                    selectedId: selected,
                    onSelect: (String id) => setState(() => selected = id),
                    items: const <PiMenuItem>[
                      PiMenuItem(
                        id: 'intro-group',
                        label: 'Introduction',
                        type: PiMenuItemType.group,
                        children: <PiMenuItem>[
                          PiMenuItem(id: 'overview', label: 'Overview'),
                        ],
                      ),
                      PiMenuItem(
                        id: 'sep',
                        label: '',
                        type: PiMenuItemType.divider,
                      ),
                      PiMenuItem(
                        id: 'data-entry',
                        label: 'Data Entry',
                        icon: PiIcons.edit,
                        badge: '1',
                        children: <PiMenuItem>[
                          PiMenuItem(id: 'slider', label: 'Slider'),
                        ],
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      );

      expect(find.text('Introduction'), findsOneWidget);
      expect(find.text('Slider'), findsNothing);

      await tester.tap(find.text('Jump to Slider'));
      await tester.pumpAndSettle();
      expect(find.text('Slider'), findsOneWidget);
    },
  );
}
