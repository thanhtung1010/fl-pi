import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_command/fl_pi_command.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('piFuzzyScore ranks exact > prefix > substring > subsequence', () {
    expect(
      piFuzzyScore('Settings', 'settings'),
      greaterThan(piFuzzyScore('Settings Panel', 'settings')),
    );
    expect(
      piFuzzyScore('Settings Panel', 'settings'),
      greaterThan(piFuzzyScore('Open Settings', 'settings')),
    );
    expect(piFuzzyScore('Design Tokens', 'dt'), greaterThan(0));
    expect(piFuzzyScore('Design Tokens', 'xyz'), 0);
  });

  testWidgets('PiCommandPalette filters, displays groups, and selects item', (
    WidgetTester tester,
  ) async {
    PiCommandItem? selected;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: PiThemeScope(
          theme: PiTheme.light(),
          child: PiCommandPalette(
            autofocus: false,
            onSelect: (PiCommandItem item) => selected = item,
            items: const <PiCommandItem>[
              PiCommandItem(
                id: 'theme',
                label: 'Toggle Dark Theme',
                group: 'Theme',
                shortcut: '⌘T',
              ),
              PiCommandItem(
                id: 'docs',
                label: 'Open Geo Package',
                group: 'Navigation',
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('THEME'), findsOneWidget);
    expect(find.text('Toggle Dark Theme'), findsOneWidget);

    await tester.tap(find.text('Open Geo Package'));
    await tester.pump();
    expect(selected?.id, 'docs');
  });
}
