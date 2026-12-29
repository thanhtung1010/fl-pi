import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'isSafePiEditorUrl accepts http/https only and rejects unsafe schemes',
    () {
      expect(isSafePiEditorUrl('https://fl-pi.dev/docs'), isTrue);
      expect(isSafePiEditorUrl('http://localhost:8080'), isTrue);
      expect(isSafePiEditorUrl('javascript:alert(1)'), isFalse);
      expect(isSafePiEditorUrl('data:text/html,<script>1</script>'), isFalse);
      expect(isSafePiEditorUrl('//evil.com'), isFalse);
    },
  );

  test('piEditorToHtml serializes headings, lists, code, and safe links', () {
    const String doc =
        '# Title\n- **Bold** item\n> Quote\n[Docs](https://fl-pi.dev)\n[Bad](javascript:alert(1))';
    final String html = piEditorToHtml(doc);
    expect(html, contains('<h1>Title</h1>'));
    expect(html, contains('<ul><li><strong>Bold</strong> item</li></ul>'));
    expect(html, contains('<blockquote>Quote</blockquote>'));
    expect(
      html,
      contains(
        '<a href="https://fl-pi.dev" rel="noopener noreferrer">Docs</a>',
      ),
    );
    expect(html, isNot(contains('javascript:')));
  });

  testWidgets('PiEditor blocks unsafe link insertion and formats content', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: PiThemeScope(
          theme: PiTheme.light(),
          child: const SingleChildScrollView(
            child: PiEditor(initialValue: 'Hello world'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Link'));
    await tester.pump();

    final Finder urlField = find.byType(EditableText).last;
    await tester.enterText(urlField, 'javascript:alert(1)');
    await tester.tap(find.text('Insert Link'));
    await tester.pump();

    expect(
      find.text('Only http:// and https:// URLs are allowed.'),
      findsOneWidget,
    );
  });
}
