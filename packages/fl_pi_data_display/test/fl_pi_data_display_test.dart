import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_display/fl_pi_data_display.dart';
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
  test('isSafePiAvatarSrc validates safe URLs and rejects unsafe schemes', () {
    expect(isSafePiAvatarSrc('https://example.com/a.png'), isTrue);
    expect(isSafePiAvatarSrc('/images/avatar.png'), isTrue);
    expect(
      isSafePiAvatarSrc('data:image/png;base64,iVBORw0KGgo='),
      isTrue,
    );
    expect(isSafePiAvatarSrc('javascript:alert(1)'), isFalse);
    expect(isSafePiAvatarSrc('data:image/svg+xml;base64,PHN2Zz4='), isFalse);
    expect(isSafePiAvatarSrc('//evil.com/x.png'), isFalse);
    expect(piAvatarInitials('Thanh Tung'), 'TT');
  });

  testWidgets('PiAvatarGroup, PiTag, PiCollapse, PiTimeline, PiTable render', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const PiAvatarGroup(
                max: 2,
                avatars: <PiAvatar>[
                  PiAvatar(text: 'Alice Nguyen', status: PiAvatarStatus.online),
                  PiAvatar(text: 'Bob Tran'),
                  PiAvatar(text: 'Chris Le'),
                ],
              ),
              const PiTag(
                label: 'Flutter',
                variant: PiTagVariant.primary,
                closable: true,
              ),
              const PiCollapse(
                accordion: true,
                items: <PiCollapseItem>[
                  PiCollapseItem(
                    id: '1',
                    header: 'Section One',
                    body: PiText('Panel body one'),
                  ),
                ],
              ),
              const PiTimeline(
                items: <PiTimelineItem>[
                  PiTimelineItem(
                    title: 'Deployed',
                    timestamp: '10:00',
                    status: PiTimelineStatus.process,
                  ),
                ],
              ),
              PiTable<({String name, int score})>(
                striped: true,
                pageSize: 1,
                columns: <PiTableColumn<({String name, int score})>>[
                  PiTableColumn<({String name, int score})>(
                    key: 'name',
                    title: 'Name',
                    sortable: true,
                    sortCompare: (a, b) => a.name.compareTo(b.name),
                    cellBuilder: (_, row) => Text(row.name),
                  ),
                  PiTableColumn<({String name, int score})>(
                    key: 'score',
                    title: 'Score',
                    sortable: true,
                    sortCompare: (a, b) => a.score.compareTo(b.score),
                    cellBuilder: (_, row) => Text('${row.score}'),
                  ),
                ],
                rows: const <({String name, int score})>[
                  (name: 'Beta', score: 20),
                  (name: 'Alpha', score: 90),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('+1'), findsOneWidget);
    expect(find.text('Flutter'), findsOneWidget);
    expect(find.text('Deployed'), findsOneWidget);
    expect(find.text('Beta'), findsOneWidget);

    await tester.tap(find.text('Section One'));
    await tester.pumpAndSettle();
    expect(find.text('Panel body one'), findsOneWidget);

    await tester.tap(find.text('Name'));
    await tester.pump();
    expect(find.text('Alpha'), findsOneWidget);
  });

  testWidgets('PiSegmented switches selection and respects disabled options', (
    WidgetTester tester,
  ) async {
    String selected = 'modern';

    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return PiSegmented<String>(
              block: true,
              size: PiSegmentedSize.sm,
              value: selected,
              onChanged: (String next) => setState(() => selected = next),
              options: const <PiSegmentedOption<String>>[
                PiSegmentedOption<String>(value: 'modern', label: 'Modern'),
                PiSegmentedOption<String>(value: 'pixel', label: 'Pixel'),
                PiSegmentedOption<String>(
                  value: 'retro',
                  label: 'Retro',
                  disabled: true,
                ),
              ],
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Retro'));
    await tester.pump();
    expect(selected, 'modern');

    await tester.tap(find.text('Pixel'));
    await tester.pump();
    expect(selected, 'pixel');
  });
}
