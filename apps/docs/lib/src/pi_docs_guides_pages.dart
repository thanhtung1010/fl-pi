import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

import 'pi_demo_box.dart';
import 'pi_docs_constants.dart';

/// Overview landing page for the `Docs` tab mirroring `@ng-pi`.
class PiDocsOverviewPage extends StatelessWidget {
  const PiDocsOverviewPage({
    super.key,
    required this.onNavigate,
  });

  final ValueChanged<PiDocsPage> onNavigate;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    final List<PiDocsCategory> componentCategories = PiDocsCategory.values
        .where((PiDocsCategory cat) => cat.tab == PiDocsTab.components)
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.overview),
        PiSpace(
          wrap: true,
          gap: 3,
          children: <Widget>[
            PiButton(
              label: 'Getting Started',
              size: PiButtonSize.lg,
              leadingIcon: const PiIcon(PiIcons.sparkles),
              onPressed: () => onNavigate(PiDocsPage.gettingStarted),
            ),
            PiButton(
              label: 'Explore Components',
              size: PiButtonSize.lg,
              variant: PiButtonVariant.outline,
              leadingIcon: const PiIcon(PiIcons.layers),
              onPressed: () => onNavigate(PiDocsPage.button),
            ),
            PiButton(
              label: 'Theme & Density',
              size: PiButtonSize.lg,
              variant: PiButtonVariant.secondary,
              leadingIcon: const PiIcon(PiIcons.palette),
              onPressed: () => onNavigate(PiDocsPage.themeDensity),
            ),
          ],
        ),
        const SizedBox(height: PiSpacing.xl),
        PiGrid(
          columns: 1,
          smColumns: 2,
          lgColumns: 4,
          gap: 3,
          children: <Widget>[
            _buildHighlightCard(
              context: context,
              icon: PiIcons.box,
              title: '17 Modular Packages',
              description:
                  'Install the umbrella fl_pi package or pull individual zero-bloat packages.',
            ),
            _buildHighlightCard(
              context: context,
              icon: PiIcons.layers,
              title: 'Zero Material Coupling',
              description:
                  'Built directly on package:flutter/widgets.dart for identical cross-platform rendering.',
            ),
            _buildHighlightCard(
              context: context,
              icon: PiIcons.palette,
              title: 'Modern & Pixel Presets',
              description:
                  'Switch seamlessly between rounded hairline surfaces and crisp 8-bit 2px frames.',
            ),
            _buildHighlightCard(
              context: context,
              icon: PiIcons.sliders,
              title: '4px Density Grid',
              description:
                  'Compact (3.5px), Default (4.0px), and Comfortable (4.5px) scaling out of the box.',
            ),
          ],
        ),
        const SizedBox(height: PiSpacing.xl),
        const PiAlert(
          type: PiAlertType.info,
          title: 'Full @ng-pi Design System Parity',
          description:
              'Every semantic color token, keyboard shortcut, overlay positioning guard, and standalone module mirrors @ng-pi while staying 100% idiomatic Flutter.',
        ),
        const SizedBox(height: PiSpacing.xl),
        const PiGrid(
          columns: 1,
          mdColumns: 2,
          gap: 4,
          children: <Widget>[
            PiCodeBlock(
              filename: 'pubspec.yaml',
              language: 'YAML',
              code: '''dependencies:
  flutter:
    sdk: flutter
  fl_pi: ^0.1.0''',
            ),
            PiCodeBlock(
              filename: 'main.dart',
              language: 'Dart',
              code: '''PiThemeScope(
  theme: PiTheme.light(
    preset: PiPreset.modern,
    density: PiDensity.standard,
  ),
  child: PiButton(
    label: 'Launch App',
    onPressed: () {},
  ),
)''',
            ),
          ],
        ),
        const SizedBox(height: PiSpacing.xl),
        const PiText('Component Catalog', variant: PiTextVariant.h2),
        const SizedBox(height: PiSpacing.xs),
        const PiText(
          'Jump straight to any of the 53 dedicated component pages.',
          tone: PiTextTone.secondary,
        ),
        const SizedBox(height: PiSpacing.lg),
        PiGrid(
          columns: 1,
          smColumns: 2,
          lgColumns: 3,
          gap: 4,
          children: <Widget>[
            for (final PiDocsCategory cat in componentCategories)
              PiCard(
                title: cat.label,
                extra: PiBadge(
                  label:
                      '${PiDocsPage.values.where((PiDocsPage p) => p.category == cat).length}',
                  variant: PiBadgeVariant.success,
                ),
                body: Wrap(
                  spacing: PiSpacing.xs,
                  runSpacing: PiSpacing.xs,
                  children: <Widget>[
                    for (final PiDocsPage p in PiDocsPage.values
                        .where((PiDocsPage page) => page.category == cat))
                      PiButton(
                        label: p.title,
                        size: PiButtonSize.sm,
                        variant: PiButtonVariant.ghost,
                        leadingIcon: PiIcon(
                          p.icon,
                          size: 13,
                          color: c.primary,
                        ),
                        onPressed: () => onNavigate(p),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildHighlightCard({
    required BuildContext context,
    required PiIconData icon,
    required String title,
    required String description,
  }) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    return PiCard(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.sweet,
              borderRadius: BorderRadius.circular(theme.radii.md),
              border: Border.all(
                color: c.sweetBorder,
                width: theme.borders.thin,
              ),
            ),
            child: PiIcon(icon, size: 18, color: c.onSweet),
          ),
          const SizedBox(height: PiSpacing.md),
          PiText(title, variant: PiTextVariant.s2),
          const SizedBox(height: PiSpacing.xs),
          PiText(
            description,
            variant: PiTextVariant.b3,
            tone: PiTextTone.secondary,
          ),
        ],
      ),
    );
  }
}

/// Getting Started guide page (`pubspec.yaml`, `PiThemeScope`, Material interop).
class PiDocsGettingStartedPage extends StatefulWidget {
  const PiDocsGettingStartedPage({super.key});

  @override
  State<PiDocsGettingStartedPage> createState() =>
      _PiDocsGettingStartedPageState();
}

class _PiDocsGettingStartedPageState extends State<PiDocsGettingStartedPage> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.gettingStarted),
        const PiCard(
          title: '1. Install via pubspec.yaml',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PiText(
                'Add the umbrella fl_pi package to access every primitive, category package, and standalone module, or depend only on individual packages such as fl_pi_base.',
                tone: PiTextTone.secondary,
              ),
              SizedBox(height: PiSpacing.md),
              PiCodeBlock(
                filename: 'pubspec.yaml',
                language: 'YAML',
                code: '''dependencies:
  flutter:
    sdk: flutter
  # Full umbrella package (re-exports all 17 packages)
  fl_pi: ^0.1.0

  # Or install only what you need:
  # fl_pi_base: ^0.1.0
  # fl_pi_data_entry: ^0.1.0
  # fl_pi_qr: ^0.1.0''',
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: '2. Package Architecture Matrix',
          body: PiTable<({String name, String role, String deps})>(
            striped: true,
            bordered: true,
            pageSize: 10,
            rows: piDocsPackageMatrix,
            columns: <PiTableColumn<({String name, String role, String deps})>>[
              PiTableColumn<({String name, String role, String deps})>(
                key: 'name',
                title: 'Package',
                flex: 2,
                cellBuilder: (_, row) => PiText(
                  row.name,
                  variant: PiTextVariant.code,
                ),
              ),
              PiTableColumn<({String name, String role, String deps})>(
                key: 'role',
                title: 'Contents',
                flex: 4,
                cellBuilder: (_, row) => PiText(
                  row.role,
                  variant: PiTextVariant.b3,
                ),
              ),
              PiTableColumn<({String name, String role, String deps})>(
                key: 'deps',
                title: 'Internal Deps',
                flex: 2,
                cellBuilder: (_, row) => PiBadge(
                  label: row.deps,
                  variant: PiBadgeVariant.outline,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        const PiCard(
          title: '3. Wrap Your App with PiThemeScope',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PiText(
                'fl-pi runs purely on WidgetsApp via PiThemeScope—no MaterialApp required. If your existing app uses MaterialApp, pass PiTheme.light() inside ThemeData.extensions for automatic interoperability.',
                tone: PiTextTone.secondary,
              ),
              SizedBox(height: PiSpacing.md),
              PiCodeBlock(
                filename: 'lib/main.dart',
                language: 'Dart',
                code: '''import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = PiTheme.light(
      preset: PiPreset.modern,
      density: PiDensity.standard,
    );

    return WidgetsApp(
      title: 'My fl-pi App',
      color: theme.colors.primary,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
        return PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (_, __, ___) => builder(context),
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
      home: const HomeScreen(),
    );
  }
}''',
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiDemoBox(
          title: '4. Your First Interactive Screen',
          description:
              'Every widget reads semantic tokens from context.piTheme automatically.',
          defaultExpanded: true,
          code: '''PiSpace(
  wrap: true,
  gap: 3,
  children: <Widget>[
    const SizedBox(
      width: 240,
      child: PiInput(
        placeholder: 'Project name...',
        prefixIcon: PiIcons.search,
      ),
    ),
    PiSwitch(
      checked: _notificationsEnabled,
      label: 'Release Alerts',
      onChanged: (bool v) => setState(() => _notificationsEnabled = v),
    ),
    PiButton(
      label: 'Create Workspace',
      onPressed: () => PiToast.success(context, 'Workspace created'),
    ),
  ],
)''',
          child: PiSpace(
            wrap: true,
            gap: 3,
            children: <Widget>[
              const SizedBox(
                width: 240,
                child: PiInput(
                  placeholder: 'Project name...',
                  prefixIcon: PiIcons.search,
                ),
              ),
              PiSwitch(
                checked: _notificationsEnabled,
                label: 'Release Alerts',
                onChanged: (bool v) =>
                    setState(() => _notificationsEnabled = v),
              ),
              PiButton(
                label: 'Create Workspace',
                onPressed: () => PiToast.success(context, 'Workspace created'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Interactive Theme & Density token playground page.
class PiDocsThemeDensityPage extends StatelessWidget {
  const PiDocsThemeDensityPage({
    super.key,
    required this.brightness,
    required this.preset,
    required this.density,
    required this.onBrightnessChanged,
    required this.onPresetChanged,
    required this.onDensityChanged,
  });

  final Brightness brightness;
  final PiPreset preset;
  final PiDensity density;
  final ValueChanged<Brightness> onBrightnessChanged;
  final ValueChanged<PiPreset> onPresetChanged;
  final ValueChanged<PiDensity> onDensityChanged;

  String _formatHex(Color color) {
    final String argb =
        color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
    return '#${argb.substring(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    final String factoryName =
        brightness == Brightness.dark ? 'PiTheme.dark' : 'PiTheme.light';
    final String liveSnippet = '''final PiTheme theme = $factoryName(
  preset: PiPreset.${preset.name},
  density: PiDensity.${density.name},
);

PiThemeScope(
  theme: theme,
  child: child,
)''';

    final List<({String name, Color color})> swatches =
        <({String name, Color color})>[
      (name: 'bg', color: c.bg),
      (name: 'surface', color: c.surface),
      (name: 'bgSubtle', color: c.bgSubtle),
      (name: 'bgMuted', color: c.bgMuted),
      (name: 'primary', color: c.primary),
      (name: 'primaryHover', color: c.primaryHover),
      (name: 'sweet', color: c.sweet),
      (name: 'highlight', color: c.highlight),
      (name: 'text', color: c.text),
      (name: 'textSecondary', color: c.textSecondary),
      (name: 'textMuted', color: c.textMuted),
      (name: 'borderStrong', color: c.borderStrong),
      (name: 'success', color: c.success),
      (name: 'warning', color: c.warning),
      (name: 'error', color: c.error),
      (name: 'info', color: c.info),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.themeDensity),
        PiDemoBox(
          title: 'Live Theme & Density Playground',
          description:
              'Toggle brightness, preset, and density live. The generated Dart configuration updates immediately.',
          defaultExpanded: true,
          code: liveSnippet,
          child: PiGrid(
            columns: 1,
            mdColumns: 2,
            gap: 4,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const PiText(
                    'Color Mode',
                    variant: PiTextVariant.caption,
                    tone: PiTextTone.muted,
                  ),
                  const SizedBox(height: PiSpacing.xs),
                  PiRadioGroup<Brightness>(
                    style: PiRadioGroupStyle.button,
                    value: brightness,
                    onChanged: onBrightnessChanged,
                    options: const <PiRadioOption<Brightness>>[
                      PiRadioOption<Brightness>(
                        value: Brightness.light,
                        label: 'Light',
                      ),
                      PiRadioOption<Brightness>(
                        value: Brightness.dark,
                        label: 'Dark',
                      ),
                    ],
                  ),
                  const SizedBox(height: PiSpacing.md),
                  const PiText(
                    'Visual Preset',
                    variant: PiTextVariant.caption,
                    tone: PiTextTone.muted,
                  ),
                  const SizedBox(height: PiSpacing.xs),
                  PiRadioGroup<PiPreset>(
                    style: PiRadioGroupStyle.button,
                    value: preset,
                    onChanged: onPresetChanged,
                    options: const <PiRadioOption<PiPreset>>[
                      PiRadioOption<PiPreset>(
                        value: PiPreset.modern,
                        label: 'Modern',
                      ),
                      PiRadioOption<PiPreset>(
                        value: PiPreset.pixel,
                        label: 'Pixel',
                      ),
                    ],
                  ),
                  const SizedBox(height: PiSpacing.md),
                  const PiText(
                    'Density Scale',
                    variant: PiTextVariant.caption,
                    tone: PiTextTone.muted,
                  ),
                  const SizedBox(height: PiSpacing.xs),
                  PiRadioGroup<PiDensity>(
                    style: PiRadioGroupStyle.button,
                    value: density,
                    onChanged: onDensityChanged,
                    options: const <PiRadioOption<PiDensity>>[
                      PiRadioOption<PiDensity>(
                        value: PiDensity.compact,
                        label: 'Compact',
                      ),
                      PiRadioOption<PiDensity>(
                        value: PiDensity.standard,
                        label: 'Default',
                      ),
                      PiRadioOption<PiDensity>(
                        value: PiDensity.comfortable,
                        label: 'Comfortable',
                      ),
                    ],
                  ),
                ],
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(theme.radii.lg),
                  border: Border.all(
                    color: theme.isPixel ? c.borderStrong : c.border,
                    width: theme.borders.thin,
                  ),
                  boxShadow: theme.shadows.md,
                ),
                child: Padding(
                  padding: EdgeInsets.all(theme.densityMetrics.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const PiInput(
                        label: 'Sample Input',
                        placeholder: 'Scales with active density...',
                        prefixIcon: PiIcons.sparkles,
                      ),
                      const SizedBox(height: PiSpacing.md),
                      PiSpace(
                        wrap: true,
                        gap: 2,
                        children: <Widget>[
                          PiButton(label: 'Primary', onPressed: () {}),
                          PiButton(
                            label: 'Outline',
                            variant: PiButtonVariant.outline,
                            onPressed: () {},
                          ),
                          PiButton(
                            label: 'Dashed',
                            variant: PiButtonVariant.dashed,
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'Semantic Color Swatches',
          extra: PiBadge(
            label: '${theme.isDark ? 'Dark' : 'Light'} · ${theme.preset.label}',
            variant: PiBadgeVariant.primary,
          ),
          body: Wrap(
            spacing: PiSpacing.md,
            runSpacing: PiSpacing.md,
            children: <Widget>[
              for (final ({String name, Color color}) item in swatches)
                SizedBox(
                  width: 140,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: item.color,
                          borderRadius: BorderRadius.circular(theme.radii.md),
                          border: Border.all(
                            color: c.borderStrong,
                            width: theme.borders.thin,
                          ),
                        ),
                      ),
                      const SizedBox(height: PiSpacing.xs),
                      PiText(
                        item.name,
                        variant: PiTextVariant.caption,
                        fontWeight: FontWeight.w600,
                      ),
                      PiText(
                        _formatHex(item.color),
                        variant: PiTextVariant.caption,
                        tone: PiTextTone.muted,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: '4px Spacing Scale & Density Metrics',
          extra: PiBadge(
            label:
                'Unit: ${theme.densityMetrics.spacingUnit.toStringAsFixed(1)}px',
            variant: PiBadgeVariant.outline,
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final ({String token, double value}) entry
                  in piDocsSpacingEntries) ...<Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    SizedBox(
                      width: 96,
                      child: PiText(entry.token, variant: PiTextVariant.code),
                    ),
                    const SizedBox(width: PiSpacing.md),
                    Container(
                      width: entry.value * 4,
                      height: 16,
                      decoration: BoxDecoration(
                        color: c.primary,
                        borderRadius: BorderRadius.circular(theme.radii.xs),
                      ),
                    ),
                    const SizedBox(width: PiSpacing.md),
                    PiText(
                      '${entry.value.toInt()}px',
                      variant: PiTextVariant.caption,
                      tone: PiTextTone.muted,
                    ),
                  ],
                ),
                const SizedBox(height: PiSpacing.sm),
              ],
              const PiDivider(label: 'Active Control Heights & Motion'),
              const SizedBox(height: PiSpacing.md),
              Wrap(
                spacing: PiSpacing.sm,
                runSpacing: PiSpacing.sm,
                children: <Widget>[
                  PiBadge(
                    label: 'SM: ${theme.densityMetrics.controlSm.toInt()}px',
                  ),
                  PiBadge(
                    label: 'MD: ${theme.densityMetrics.controlMd.toInt()}px',
                    variant: PiBadgeVariant.primary,
                  ),
                  PiBadge(
                    label: 'LG: ${theme.densityMetrics.controlLg.toInt()}px',
                  ),
                  PiBadge(
                    label:
                        'Input: ${theme.densityMetrics.inputHeight.toInt()}px',
                    variant: PiBadgeVariant.outline,
                  ),
                  PiBadge(
                    label:
                        'Motion: ${theme.motion.fast.inMilliseconds}/${theme.motion.normal.inMilliseconds}/${theme.motion.slow.inMilliseconds}ms',
                    variant: PiBadgeVariant.outline,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'Radii & Elevation Shadows',
          extra: PiBadge(
            label: theme.preset.label,
            variant: PiBadgeVariant.primary,
          ),
          body: PiGrid(
            columns: 1,
            smColumns: 3,
            gap: 4,
            children: <Widget>[
              _buildShadowBox(
                context: context,
                title: 'Shadow SM',
                subtitle: 'Radius: ${theme.radii.sm.toInt()}px',
                radius: theme.radii.sm,
                shadows: theme.shadows.sm,
              ),
              _buildShadowBox(
                context: context,
                title: 'Shadow MD',
                subtitle: 'Radius: ${theme.radii.md.toInt()}px',
                radius: theme.radii.md,
                shadows: theme.shadows.md,
              ),
              _buildShadowBox(
                context: context,
                title: 'Shadow LG',
                subtitle: 'Radius: ${theme.radii.lg.toInt()}px',
                radius: theme.radii.lg,
                shadows: theme.shadows.lg,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShadowBox({
    required BuildContext context,
    required String title,
    required String subtitle,
    required double radius,
    required List<BoxShadow> shadows,
  }) {
    final PiTheme theme = context.piTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: theme.isPixel ? theme.colors.borderStrong : theme.colors.border,
          width: theme.borders.thin,
        ),
        boxShadow: shadows,
      ),
      child: Padding(
        padding: const EdgeInsets.all(PiSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            PiText(title, fontWeight: FontWeight.w600),
            const SizedBox(height: PiSpacing.xs),
            PiText(
              subtitle,
              variant: PiTextVariant.caption,
              tone: PiTextTone.muted,
            ),
          ],
        ),
      ),
    );
  }
}

/// Localization (i18n) guide page with live EN/VI currency & geo preview.
class PiDocsLocalizationPage extends StatefulWidget {
  const PiDocsLocalizationPage({super.key});

  @override
  State<PiDocsLocalizationPage> createState() => _PiDocsLocalizationPageState();
}

class _PiDocsLocalizationPageState extends State<PiDocsLocalizationPage> {
  PiGeoLocale _locale = PiGeoLocale.vi;

  @override
  Widget build(BuildContext context) {
    final bool isVi = _locale == PiGeoLocale.vi;
    final String localeTag = isVi ? 'vi-VN' : 'en-US';
    final String vndFormatted = const PiCurrencyFormatter(currency: 'VND')
        .format(1250000);
    final String vndCompact = const PiCurrencyFormatter(
      currency: 'VND',
      notation: PiCurrencyNotation.compact,
    ).format(1250000);
    final String usdFormatted = const PiCurrencyFormatter(currency: 'USD')
        .format(499.95);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.i18n),
        const PiAlert(
          type: PiAlertType.info,
          title: 'Zero Localization Lock-In',
          description:
              'All fl-pi widgets accept plain localized strings for labels, placeholders, and button text, while fl_pi_data_entry and fl_pi_geo ship built-in locale presets for currency formatting and Vietnamese administrative units.',
        ),
        const SizedBox(height: PiSpacing.xl),
        PiDemoBox(
          title: 'Live Language & Currency Locale Preview',
          description:
              'Switch between Vietnamese (vi-VN) and English (en-US) to inspect locale-aware formatting and geo labels.',
          extra: PiRadioGroup<PiGeoLocale>(
            style: PiRadioGroupStyle.button,
            value: _locale,
            onChanged: (PiGeoLocale v) => setState(() => _locale = v),
            options: const <PiRadioOption<PiGeoLocale>>[
              PiRadioOption<PiGeoLocale>(value: PiGeoLocale.vi, label: 'VI'),
              PiRadioOption<PiGeoLocale>(value: PiGeoLocale.en, label: 'EN'),
            ],
          ),
          code: '''final String vnd = const PiCurrencyFormatter(
  currency: 'VND',
  notation: PiCurrencyNotation.compact,
).format(1250000);

PiAddressPicker(
  locale: PiGeoLocale.${_locale.name},
  value: address,
  onChanged: (PiAddressValue next) => setState(() => address = next),
)''',
          child: PiGrid(
            columns: 1,
            smColumns: 3,
            gap: 3,
            children: <Widget>[
              PiCard(
                size: PiCardSize.sm,
                title: 'Active Locale',
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    PiText(localeTag, variant: PiTextVariant.h3),
                    const SizedBox(height: PiSpacing.xs),
                    PiText(
                      isVi ? 'Tiếng Việt (Việt Nam)' : 'English (United States)',
                      variant: PiTextVariant.caption,
                      tone: PiTextTone.muted,
                    ),
                  ],
                ),
              ),
              PiCard(
                size: PiCardSize.sm,
                title: 'VND Format',
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    PiText(vndFormatted, variant: PiTextVariant.h3),
                    const SizedBox(height: PiSpacing.xs),
                    PiText(
                      'Compact: $vndCompact',
                      variant: PiTextVariant.caption,
                      tone: PiTextTone.muted,
                    ),
                  ],
                ),
              ),
              PiCard(
                size: PiCardSize.sm,
                title: 'USD Format',
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    PiText(usdFormatted, variant: PiTextVariant.h3),
                    const SizedBox(height: PiSpacing.xs),
                    const PiText(
                      'Separators: "," group / "." decimal',
                      variant: PiTextVariant.caption,
                      tone: PiTextTone.muted,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        const PiCodeBlock(
          filename: 'lib/l10n/pi_locale_example.dart',
          language: 'Dart',
          code: '''// Pair fl-pi effortlessly with Flutter's AppLocalizations or any i18n package:
PiModal(
  title: l10n.deleteWorkspaceTitle,
  confirmText: l10n.confirmDelete,
  cancelText: l10n.cancel,
  danger: true,
  body: PiText(l10n.deleteWorkspaceWarning),
  onConfirm: handleDelete,
  onCancel: () => Navigator.of(context).pop(),
);''',
        ),
      ],
    );
  }
}

/// Release history / Changelog page mirroring `@ng-pi`.
class PiDocsChangelogPage extends StatelessWidget {
  const PiDocsChangelogPage({super.key});

  PiBadgeVariant _badgeVariantForType(String type) {
    return switch (type) {
      'feat' => PiBadgeVariant.success,
      'fix' => PiBadgeVariant.warning,
      'perf' => PiBadgeVariant.primary,
      _ => PiBadgeVariant.outline,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.changelog),
        for (int i = 0; i < piDocsChangelogReleases.length; i++) ...<Widget>[
          PiCard(
            title: piDocsChangelogReleases[i].version,
            extra: PiSpace(
              gap: 2,
              children: <Widget>[
                if (piDocsChangelogReleases[i].latest)
                  const PiBadge(
                    label: 'Latest',
                    variant: PiBadgeVariant.primary,
                  ),
                PiText(
                  piDocsChangelogReleases[i].date,
                  variant: PiTextVariant.code,
                  tone: PiTextTone.muted,
                ),
              ],
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                PiText(
                  piDocsChangelogReleases[i].summary,
                  tone: PiTextTone.secondary,
                ),
                const SizedBox(height: PiSpacing.md),
                const PiDivider(),
                const SizedBox(height: PiSpacing.md),
                for (final ({String type, String text}) entry
                    in piDocsChangelogReleases[i].entries) ...<Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 64),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: PiBadge(
                            label: entry.type,
                            variant: _badgeVariantForType(entry.type),
                          ),
                        ),
                      ),
                      const SizedBox(width: PiSpacing.sm),
                      Expanded(
                        child: PiText(entry.text, variant: PiTextVariant.b2),
                      ),
                    ],
                  ),
                  const SizedBox(height: PiSpacing.sm),
                ],
              ],
            ),
          ),
          if (i < piDocsChangelogReleases.length - 1)
            const SizedBox(height: PiSpacing.xl),
        ],
      ],
    );
  }
}
