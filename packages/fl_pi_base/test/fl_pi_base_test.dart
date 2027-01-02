import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrapWithTheme(PiTheme theme, Widget child) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: PiThemeScope(theme: theme, child: child),
  );
}

void main() {
  group('PiTheme', () {
    test('builds light/dark themes for modern and pixel presets', () {
      final PiTheme lightModern = PiTheme.light();
      final PiTheme darkModern = PiTheme.dark();
      final PiTheme lightPixel = PiTheme.light(preset: PiPreset.pixel);
      final PiTheme darkPixel = PiTheme.dark(preset: PiPreset.pixel);

      expect(lightModern.isDark, isFalse);
      expect(lightModern.isPixel, isFalse);
      expect(lightModern.radii.md, 8);
      expect(lightModern.borders.thin, 1);

      expect(darkModern.isDark, isTrue);
      expect(darkModern.colors.primary, piDarkModernColors.primary);

      expect(lightPixel.isPixel, isTrue);
      expect(lightPixel.radii.md, 0);
      expect(lightPixel.borders.thin, 2);

      expect(darkPixel.isDark, isTrue);
      expect(darkPixel.isPixel, isTrue);
      expect(darkPixel.colors.primary, piDarkPixelColors.primary);
    });

    test('applies density metrics for compact, standard, and comfortable', () {
      final PiTheme compact = PiTheme.light(density: PiDensity.compact);
      final PiTheme standard = PiTheme.light(density: PiDensity.standard);
      final PiTheme comfortable = PiTheme.light(density: PiDensity.comfortable);

      expect(compact.densityMetrics.controlMd, 32.0);
      expect(compact.densityMetrics.inputHeight, 32.0);
      expect(standard.densityMetrics.controlMd, 40.0);
      expect(standard.densityMetrics.inputHeight, 40.0);
      expect(comfortable.densityMetrics.controlMd, 48.0);
      expect(comfortable.densityMetrics.inputHeight, 48.0);
      expect(compact.spacing(4), 14);
      expect(standard.spacing(4), 16);
      expect(comfortable.spacing(4), 18);
    });

    test('exposes preset-aware motion tokens for modern and pixel', () {
      final PiTheme modern = PiTheme.light(preset: PiPreset.modern);
      final PiTheme pixel = PiTheme.light(preset: PiPreset.pixel);

      expect(PiMotion.fast, const Duration(milliseconds: 120));
      expect(PiMotion.normal, const Duration(milliseconds: 200));
      expect(PiMotion.slow, const Duration(milliseconds: 280));
      expect(modern.motion.fast, const Duration(milliseconds: 120));
      expect(modern.motion.normal, const Duration(milliseconds: 200));
      expect(modern.motion.slow, const Duration(milliseconds: 280));
      expect(modern.motion.easeOut, PiMotion.easeEnter);
      expect(modern.motion.easeInOut, PiMotion.easeStandard);
      expect(modern.motion.overlayEnterScale, 0.96);
      expect(modern.motion.buttonPressScale, 0.98);

      expect(pixel.motion.fast, const Duration(milliseconds: 70));
      expect(pixel.motion.normal, const Duration(milliseconds: 110));
      expect(pixel.motion.slow, const Duration(milliseconds: 150));
      expect(pixel.motion.easeOut, Curves.easeOut);
      expect(pixel.motion.easeInOut, Curves.linear);
      expect(pixel.motion.pixelPressOffset, const Offset(2, 2));
    });

    testWidgets('PiMotion collapses durations when disableAnimations is true', (
      WidgetTester tester,
    ) async {
      late Duration resolvedNormal;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (BuildContext context) {
                resolvedNormal = PiMotion.normalOf(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(resolvedNormal, Duration.zero);
    });

    test('ISO 8601 date-time formatting and strict parsing', () {
      final DateTime dt = DateTime(2026, 5, 10, 14, 30, 45);
      final String iso = formatIsoWithOffset(dt);
      expect(
        RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}[+-]\d{2}:\d{2}$')
            .hasMatch(iso),
        isTrue,
      );
      expect(formatDateValue(dt, PiDateValueFormat.iso), iso);
      expect(formatDateValue(dt, PiDateValueFormat.date), '2026-05-10');

      expect(parseIsoOrDate('2026-05-10'), DateTime(2026, 5, 10));
      expect(parseIsoOrDate('2026-05-10T14:30:45'), dt);
      expect(parseIsoOrDate('2026-05-10T07:30:45Z'), isNotNull);
      expect(parseIsoOrDate('2026-05-10T14:30:45+07:00'), isNotNull);

      // Invalid calendar dates must be rejected
      expect(parseIsoOrDate('2026-02-31'), isNull);
      expect(parseIsoOrDate('2026-02-29'), isNull);
      expect(parseIsoOrDate('2026-04-31'), isNull);
      expect(parseIsoOrDate('2026-13-01'), isNull);
      expect(parseIsoOrDate('2026-05-10T25:00:00'), isNull);
      // Valid leap day accepted
      expect(parseIsoOrDate('2028-02-29'), DateTime(2028, 2, 29));
    });

    test('supports copyWith and lerp', () {
      final PiTheme a = PiTheme.light();
      final PiTheme b = PiTheme.dark(preset: PiPreset.pixel);
      final PiTheme mid = a.lerp(b, 0.5);

      expect(mid.radii.md, 4);
      expect(a.copyWith(density: PiDensity.compact).density, PiDensity.compact);
    });

    test('PiThemeData.fromSeed customizes primary, surface, and radii', () {
      final PiThemeData seeded = PiThemeData.fromSeed(
        brightness: Brightness.light,
        preset: PiPreset.modern,
        density: PiDensity.comfortable,
        primaryColor: const Color(0xFF0EA5E9),
        surfaceColor: const Color(0xFFF8FAFC),
        borderRadius: 12,
      );

      expect(seeded.colors.primary, const Color(0xFF0EA5E9));
      expect(seeded.colors.surface, const Color(0xFFF8FAFC));
      expect(seeded.radii.md, 12);
      expect(seeded.density, PiDensity.comfortable);
    });
  });

  group('PiLocalizations', () {
    testWidgets('falls back gracefully to English without delegate', (
      WidgetTester tester,
    ) async {
      late PiLocalizations resolved;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (BuildContext context) {
              resolved = PiLocalizations.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolved.locale.languageCode, 'en');
      expect(resolved.emptyTitle, 'No data available');
      expect(resolved.paginationSummary(1, 5, 12), 'Showing 1–5 of 12');
      expect(resolved.transferSourceTitle, 'Source');
      expect(resolved.scheduleToday, 'Today');
      expect(resolved.geoProvinceLabel, 'Province / City');
    });

    testWidgets('loads Vietnamese strings when registered with vi locale', (
      WidgetTester tester,
    ) async {
      late PiLocalizations resolved;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Localizations(
            locale: const Locale('vi'),
            delegates: const <LocalizationsDelegate<dynamic>>[
              PiLocalizations.delegate,
              DefaultWidgetsLocalizations.delegate,
            ],
            child: Builder(
              builder: (BuildContext context) {
                resolved = context.piL10n;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(resolved.isVietnamese, isTrue);
      expect(resolved.emptyTitle, 'Không có dữ liệu');
      expect(resolved.paginationSummary(1, 5, 12), 'Hiển thị 1–5 trong 12');
      expect(resolved.transferSourceTitle, 'Nguồn');
      expect(resolved.scheduleToday, 'Hôm nay');
      expect(resolved.geoProvinceLabel, 'Tỉnh / Thành phố');
    });
  });

  group('Core Primitives', () {
    testWidgets('PiButton triggers onPressed and respects disabled/loading', (
      WidgetTester tester,
    ) async {
      int taps = 0;

      await tester.pumpWidget(
        _wrapWithTheme(
          PiTheme.light(),
          Column(
            children: <Widget>[
              PiButton(label: 'Active', onPressed: () => taps++),
              PiButton(
                label: 'Disabled',
                disabled: true,
                onPressed: () => taps++,
              ),
              PiButton(
                label: 'Loading',
                loading: true,
                onPressed: () => taps++,
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Active'));
      await tester.pump();
      expect(taps, 1);

      await tester.tap(find.text('Disabled'));
      await tester.pump();
      expect(taps, 1);

      await tester.tap(find.text('Loading'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('PiButton enforces max height 40.0 (sm: 32, md: 36, lg: 40)', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          PiTheme.light(density: PiDensity.comfortable),
          Column(
            children: <Widget>[
              PiButton(
                key: const Key('btn-sm'),
                label: 'SM',
                size: PiButtonSize.sm,
                onPressed: () {},
              ),
              PiButton(
                key: const Key('btn-md'),
                label: 'MD',
                size: PiButtonSize.md,
                onPressed: () {},
              ),
              PiButton(
                key: const Key('btn-lg'),
                label: 'LG',
                size: PiButtonSize.lg,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      expect(tester.getSize(find.byKey(const Key('btn-sm'))).height, 32.0);
      expect(tester.getSize(find.byKey(const Key('btn-md'))).height, 36.0);
      expect(tester.getSize(find.byKey(const Key('btn-lg'))).height, 40.0);
    });

    testWidgets('PiCard defaults header, body, and footer padding to 12.0', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          PiTheme.light(),
          const PiCard(
            title: 'Header',
            body: Text('Body'),
            footer: Text('Footer'),
          ),
        ),
      );

      final Iterable<Padding> paddings = tester.widgetList<Padding>(
        find.descendant(of: find.byType(PiCard), matching: find.byType(Padding)),
      );
      expect(
        paddings.where((Padding p) => p.padding == const EdgeInsets.all(12)).length,
        3,
      );
    });

    testWidgets('PiBadge renders all variants', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          PiTheme.light(),
          const Wrap(
            children: <Widget>[
              PiBadge(label: 'Default', variant: PiBadgeVariant.standard),
              PiBadge(label: 'Primary', variant: PiBadgeVariant.primary),
              PiBadge(
                label: 'Success',
                variant: PiBadgeVariant.success,
                showDot: true,
              ),
              PiBadge(label: 'Warning', variant: PiBadgeVariant.warning),
              PiBadge(label: 'Danger', variant: PiBadgeVariant.danger),
              PiBadge(label: 'Outline', variant: PiBadgeVariant.outline),
            ],
          ),
        ),
      );

      expect(find.text('Default'), findsOneWidget);
      expect(find.text('Primary'), findsOneWidget);
      expect(find.text('Success'), findsOneWidget);
      expect(find.text('Warning'), findsOneWidget);
      expect(find.text('Danger'), findsOneWidget);
      expect(find.text('Outline'), findsOneWidget);
    });

    testWidgets(
      'PiCard renders header, body, and footer slots and handles tap',
      (WidgetTester tester) async {
        int cardTaps = 0;
        await tester.pumpWidget(
          _wrapWithTheme(
            PiTheme.dark(preset: PiPreset.pixel),
            PiCard(
              title: 'Card Title',
              extra: const PiBadge(
                label: 'Pixel',
                variant: PiBadgeVariant.primary,
              ),
              body: const PiText('Card body content'),
              footer: const PiText(
                'Footer text',
                variant: PiTextVariant.caption,
              ),
              onTap: () => cardTaps++,
            ),
          ),
        );

        expect(find.text('Card Title'), findsOneWidget);
        expect(find.text('Pixel'), findsOneWidget);
        expect(find.text('Card body content'), findsOneWidget);
        expect(find.text('Footer text'), findsOneWidget);

        await tester.tap(find.text('Card body content'));
        await tester.pumpAndSettle();
        expect(cardTaps, 1);
      },
    );

    testWidgets('PiDivider renders horizontal labeled and vertical rules', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          PiTheme.light(),
          const Column(
            children: <Widget>[
              PiDivider(label: 'Section'),
              Row(
                children: <Widget>[
                  PiText('Left'),
                  PiDivider(orientation: PiDividerOrientation.vertical),
                  PiText('Right'),
                ],
              ),
            ],
          ),
        ),
      );

      expect(find.text('Section'), findsOneWidget);
      expect(find.text('Left'), findsOneWidget);
      expect(find.text('Right'), findsOneWidget);
    });

    testWidgets('PiText renders semantic variants including code', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          PiTheme.light(),
          const Column(
            children: <Widget>[
              PiText('Heading 1', variant: PiTextVariant.h1),
              PiText('Heading 2', variant: PiTextVariant.h2),
              PiText('Heading 3', variant: PiTextVariant.h3),
              PiText('Body copy', variant: PiTextVariant.body),
              PiText('Caption text', variant: PiTextVariant.caption),
              PiText('context.piTheme', variant: PiTextVariant.code),
            ],
          ),
        ),
      );

      expect(find.text('Heading 1'), findsOneWidget);
      expect(find.text('context.piTheme'), findsOneWidget);

      final Text heading = tester.widget<Text>(find.text('Heading 1'));
      expect(
        heading.textHeightBehavior,
        const TextHeightBehavior(
          applyHeightToFirstAscent: false,
          applyHeightToLastDescent: false,
        ),
      );
    });

    testWidgets('PiIcon renders vector icons and SVG path parser works', (
      WidgetTester tester,
    ) async {
      final Path path = parsePiSvgPath('M20 6L9 17L4 12');
      expect(path.getBounds().width, greaterThan(0));

      await tester.pumpWidget(
        _wrapWithTheme(
          PiTheme.light(),
          const PiSpace(
            children: <Widget>[
              PiIcon(PiIcons.sparkles, semanticLabel: 'Sparkles'),
              PiIcon(PiIcons.search, size: 20),
              PiIcon(PiIcons.chevronRight, rotate: 90),
            ],
          ),
        ),
      );

      expect(find.byType(PiIcon), findsNWidgets(3));
    });

    testWidgets('PiSpinner, PiSkeleton, and PiFlex render cleanly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          PiTheme.dark(preset: PiPreset.pixel),
          const PiFlex(
            direction: Axis.vertical,
            children: <Widget>[
              PiSpinner(size: PiSpinnerSize.md, tip: 'Syncing'),
              PiSkeleton.paragraph(rows: 2, showAvatar: true),
            ],
          ),
        ),
      );

      expect(find.text('Syncing'), findsOneWidget);
      expect(find.byType(PiSkeleton), findsOneWidget);
    });

    test('computePiOverlayPosition flips and clamps inside viewport', () {
      final PiOverlayPositionResult result = computePiOverlayPosition(
        targetRect: const Rect.fromLTWH(20, 560, 120, 36),
        overlaySize: const Size(200, 140),
        viewportSize: const Size(800, 600),
        placement: PiOverlayPlacement.bottomStart,
      );

      expect(result.flipped, isTrue);
      expect(result.placement, PiOverlayPlacement.topStart);
      expect(result.offset.dy, lessThan(560));
    });
  });
}
