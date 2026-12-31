import 'package:fl_pi/fl_pi.dart';
import 'package:fl_pi_docs/src/pi_demo_box.dart';
import 'package:fl_pi_docs/src/pi_docs_constants.dart';
import 'package:fl_pi_docs/src/pi_docs_footer.dart';
import 'package:fl_pi_docs/src/pi_docs_routing_utils.dart';
import 'package:fl_pi_docs/src/pi_docs_url_launcher.dart';
import 'package:fl_pi_docs/src/pi_templates_page.dart';
import 'package:fl_pi_docs/src/pi_theme_builder_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrapDocsApp({required PiThemeData theme, required Widget child}) {
  return WidgetsApp(
    color: theme.colors.primary,
    supportedLocales: PiLocalizations.supportedLocales,
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      PiLocalizations.delegate,
      DefaultWidgetsLocalizations.delegate,
    ],
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
      return PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (BuildContext ctx, _, _) => builder(ctx),
      );
    },
    builder: (BuildContext context, Widget? appChild) {
      return PiThemeScope(
        theme: theme,
        child: DefaultTextStyle(
          style: theme.typography.body.copyWith(color: theme.colors.text),
          child: ColoredBox(
            color: theme.colors.bg,
            child: appChild ?? const SizedBox.shrink(),
          ),
        ),
      );
    },
    home: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: child,
    ),
  );
}

void main() {
  group('Path-Based URL Routing & SEO Titles', () {
    test('every PiDocsPage has a unique clean path and document title', () {
      final Set<String> paths = <String>{};
      final Set<String> titles = <String>{};
      for (final PiDocsPage page in PiDocsPage.values) {
        expect(page.routePath.startsWith('/'), isTrue);
        expect(page.routePath.contains('#'), isFalse);
        expect(paths.add(page.routePath), isTrue, reason: page.routePath);
        expect(titles.add(page.documentTitle), isTrue, reason: page.documentTitle);
        expect(resolvePiDocsPageFromPath(page.routePath), page);
      }
    });

    test('resolves canonical routes, aliases, trailing slashes, and rejects unknown routes', () {
      expect(resolvePiDocsPageFromPath('/'), PiDocsPage.overview);
      expect(resolvePiDocsPageFromPath('/docs/overview/'), PiDocsPage.overview);
      expect(resolvePiDocsPageFromPath('/theme-builder'), PiDocsPage.themeBuilder);
      expect(resolvePiDocsPageFromPath('/docs/theme-builder'), PiDocsPage.themeBuilder);
      expect(resolvePiDocsPageFromPath('/templates'), PiDocsPage.templates);
      expect(resolvePiDocsPageFromPath('/docs/templates/'), PiDocsPage.templates);
      expect(resolvePiDocsPageFromPath('/widgets/table'), PiDocsPage.table);
      expect(resolvePiDocsPageFromPath('/widgets/pi-table'), PiDocsPage.table);
      expect(resolvePiDocsPageFromPath('/widgets/country-select'), PiDocsPage.countrySelect);
      expect(resolvePiDocsPageFromPath('/widgets/nationality-select'), PiDocsPage.nationalitySelect);
      expect(resolvePiDocsPageFromPath('/widgets/phone-input'), PiDocsPage.phoneInput);
      expect(resolvePiDocsPageFromPath('/widgets/address'), PiDocsPage.address);
      expect(resolvePiDocsPageFromPath('/widgets/vn-address-converter'), PiDocsPage.vnAddressConverter);
      expect(resolvePiDocsPageFromPath('/widgets/address-picker'), PiDocsPage.address);
      expect(resolvePiDocsPageFromPath('/widgets/geo-picker'), PiDocsPage.address);
      expect(resolvePiDocsPageFromPath('/widgets/qr-code?ref=ai#top'), PiDocsPage.qrCode);
      expect(resolvePiDocsPageFromPath('/widgets/does-not-exist'), isNull);
      expect(resolvePiDocsPageFromPath('/unknown-page'), isNull);
    });
  });

  group('Security — External URL & Feedback URI Builders', () {
    test('isSafePiDocsExternalUrl allows only https and mailto schemes', () {
      expect(
        isSafePiDocsExternalUrl('https://fl-pi.tfe.id.vn/llms.txt'),
        isTrue,
      );
      expect(isSafePiDocsExternalUrl('mailto:tungthedev@gmail.com'), isTrue);
      expect(isSafePiDocsExternalUrl('javascript:alert(1)'), isFalse);
      expect(isSafePiDocsExternalUrl('file:///Users/dev/secret.txt'), isFalse);
      expect(isSafePiDocsExternalUrl('data:text/html,<script>'), isFalse);
      expect(isSafePiDocsExternalUrl('http://insecure.example.com'), isFalse);
      expect(isSafePiDocsExternalUrl('mailto:not-an-email'), isFalse);
      expect(isSafePiDocsExternalUrl('   '), isFalse);
    });

    test('buildPiFeedbackGitHubUrl uses Uri.https, encodes params, and redacts local paths', () {
      final String raw = buildPiFeedbackGitHubUrl(
        category: 'Bug Report',
        rating: 4.5,
        summary: 'Issue with PiSelect & focus',
        details: 'Crash at /Users/alice/project/app.dart and C:\\Users\\alice\\app.dart and file:///tmp/log.txt',
        preset: PiPreset.pixel,
        density: PiDensity.compact,
        brightness: Brightness.dark,
      );
      final Uri uri = Uri.parse(raw);

      expect(uri.scheme, 'https');
      expect(uri.host, 'github.com');
      expect(uri.path, '/thanhtung1010/fl-pi/issues/new');
      expect(isSafePiDocsExternalUrl(raw), isTrue);
      expect(
        uri.queryParameters['title'],
        '[Feedback] Bug Report: Issue with PiSelect & focus',
      );
      final String body = uri.queryParameters['body'] ?? '';
      expect(body, contains('PiPreset.pixel'));
      expect(body, contains('PiDensity.compact'));
      expect(body, contains('4.5 / 5.0'));
      expect(body, isNot(contains('/Users/alice')));
      expect(body, isNot(contains(r'C:\Users\alice')));
      expect(body, isNot(contains('file:///tmp')));
      expect(body, contains('[redacted-path]'));
    });

    test('buildPiFeedbackMailtoUrl uses mailto scheme, encodes params, and redacts local paths', () {
      final String raw = buildPiFeedbackMailtoUrl(
        category: 'Feature Request',
        rating: 5.0,
        summary: 'Add more presets',
        details: 'Tested from /home/dev/fl-pi',
        preset: PiPreset.modern,
        density: PiDensity.comfortable,
        brightness: Brightness.light,
      );
      final Uri uri = Uri.parse(raw);

      expect(uri.scheme, 'mailto');
      expect(uri.path, 'tungthedev@gmail.com');
      expect(isSafePiDocsExternalUrl(raw), isTrue);
      expect(uri.queryParameters['subject'], contains('Feature Request'));
      final String body = uri.queryParameters['body'] ?? '';
      expect(body, contains('PiPreset.modern'));
      expect(body, contains('PiDensity.comfortable'));
      expect(body, isNot(contains('/home/dev/fl-pi')));
      expect(body, contains('[redacted-path]'));
    });
  });

  group('Docs Footer & Feedback PiDialog — Validation & Accessibility', () {
    testWidgets(
      'renders 3 columns, validates empty summary, and dismisses PiDialog on Escape',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _wrapDocsApp(theme: PiThemeData.light(), child: const PiDocsFooter()),
        );
        await tester.pumpAndSettle();

        expect(find.text('Resources'), findsOneWidget);
        expect(find.text('Contact'), findsOneWidget);
        expect(find.text('Help'), findsOneWidget);
        expect(find.text('Made with ❤️ by Pi team'), findsOneWidget);

        // Open Feedback PiDialog
        await tester.tap(find.text('Send Feedback'));
        await tester.pumpAndSettle();
        expect(find.byType(PiDialog), findsOneWidget);
        expect(find.byType(PiSelect<String>), findsOneWidget);
        expect(find.byType(PiRate), findsOneWidget);

        // Submitting empty summary displays validation error and keeps dialog open
        await tester.tap(find.text('Open GitHub Issue'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Please enter a short summary'),
          findsOneWidget,
        );
        expect(find.byType(PiDialog), findsOneWidget);

        // Typing a valid summary clears validation error
        await tester.enterText(
          find.byType(EditableText).first,
          'Great design system',
        );
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Please enter a short summary'),
          findsNothing,
        );

        // Escape key dismisses PiDialog cleanly
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(PiDialog), findsNothing);
      },
    );
  });

  group('Interactive Theme Builder', () {
    testWidgets(
      'updates live preview theme and generated PiThemeData Dart snippet on preset, density, and seed changes',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 960);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _wrapDocsApp(
            theme: PiThemeData.light(),
            child: const PiDocsThemeBuilderPage(
              initialBrightness: Brightness.light,
              initialPreset: PiPreset.modern,
              initialDensity: PiDensity.standard,
            ),
          ),
        );
        await tester.pumpAndSettle();

        String snippetText() {
          final Text codeText = tester.widget<Text>(
            find
                .descendant(
                  of: find.byType(PiCodeBlock),
                  matching: find.byType(Text),
                )
                .last,
          );
          return codeText.textSpan?.toPlainText() ?? codeText.data ?? '';
        }

        expect(snippetText(), contains('PiThemeData('));
        expect(snippetText(), contains('PiPreset.modern'));
        expect(snippetText(), contains('PiDensity.standard'));
        expect(snippetText(), contains('PiRadii.scaled(8)'));

        // Switch to Pixel preset
        await tester.tap(find.text('Pixel'));
        await tester.pumpAndSettle();
        expect(snippetText(), contains('PiPreset.pixel'));
        expect(snippetText(), contains('PiRadii.scaled(0)'));

        // Verify preview stage PiThemeScope reflects Pixel preset
        final PiThemeScope previewScope = tester.widget<PiThemeScope>(
          find.byType(PiThemeScope).last,
        );
        expect(previewScope.theme.isPixel, isTrue);
        expect(previewScope.theme.radii.md, 0);

        // Toggle Density to Comfortable
        await tester.tap(find.text('Comfortable'));
        await tester.pumpAndSettle();
        expect(snippetText(), contains('PiDensity.comfortable'));
        final PiThemeScope comfortableScope = tester.widget<PiThemeScope>(
          find.byType(PiThemeScope).last,
        );
        expect(comfortableScope.theme.density, PiDensity.comfortable);

        // Select Sky Blue primary seed swatch via semantic label
        await tester.tap(find.bySemanticsLabel('Select Sky Blue (#0284C7)'));
        await tester.pumpAndSettle();
        expect(snippetText(), contains('const Color(0xFF0284C7)'));
        final PiThemeScope coloredScope = tester.widget<PiThemeScope>(
          find.byType(PiThemeScope).last,
        );
        expect(coloredScope.theme.colors.primary, const Color(0xFF0284C7));
      },
    );
  });

  group('Responsive UI/UX Matrix (375px / 768px / 1280px × Modern/Pixel × Light/Dark)', () {
    final List<({String label, Size size})> viewports =
        <({String label, Size size})>[
          (label: 'mobile 375px', size: const Size(375, 812)),
          (label: 'tablet 768px', size: const Size(768, 1024)),
          (label: 'desktop 1280px', size: const Size(1280, 900)),
        ];

    final List<({String label, PiThemeData theme})>
    themes = <({String label, PiThemeData theme})>[
      (label: 'Modern Light', theme: PiThemeData.light()),
      (label: 'Modern Dark', theme: PiThemeData.dark(preset: PiPreset.modern)),
      (label: 'Pixel Light', theme: PiThemeData.light(preset: PiPreset.pixel)),
      (label: 'Pixel Dark', theme: PiThemeData.dark(preset: PiPreset.pixel)),
    ];

    for (final ({String label, Size size}) vp in viewports) {
      for (final ({String label, PiThemeData theme}) t in themes) {
        testWidgets(
          'Footer, Theme Builder, and Templates render with zero overflow at ${vp.label} in ${t.label}',
          (WidgetTester tester) async {
            tester.view.physicalSize = vp.size;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);

            await tester.pumpWidget(
              _wrapDocsApp(
                theme: t.theme,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    PiDocsThemeBuilderPage(
                      initialBrightness: t.theme.brightness,
                      initialPreset: t.theme.preset,
                      initialDensity: t.theme.density,
                    ),
                    const SizedBox(height: PiSpacing.xl),
                    const PiDocsTemplatesPage(),
                    const SizedBox(height: PiSpacing.xl),
                    const PiDocsFooter(),
                  ],
                ),
              ),
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}
