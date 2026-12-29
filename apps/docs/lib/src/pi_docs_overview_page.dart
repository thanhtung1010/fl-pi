import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

import 'pi_demo_box.dart';
import 'pi_docs_constants.dart';

/// Overview landing page for the `Docs` tab mirroring `@ng-pi`.
///
/// Kept eager so initial startup downloads only the docs shell and Overview
/// page while all other guide and widget showcase libraries load on demand.
class PiDocsOverviewPage extends StatelessWidget {
  const PiDocsOverviewPage({super.key, required this.onNavigate});

  final ValueChanged<PiDocsPage> onNavigate;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    final List<PiDocsCategory> widgetCategories = PiDocsCategory.values
        .where((PiDocsCategory cat) => cat.tab == PiDocsTab.widgets)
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
              label: 'Explore Widgets',
              size: PiButtonSize.lg,
              variant: PiButtonVariant.outline,
              leadingIcon: const PiIcon(PiIcons.layers),
              onPressed: () => onNavigate(PiDocsPage.button),
            ),
            PiButton(
              label: 'Theme Builder',
              size: PiButtonSize.lg,
              variant: PiButtonVariant.secondary,
              leadingIcon: const PiIcon(PiIcons.palette),
              onPressed: () => onNavigate(PiDocsPage.themeBuilder),
            ),
            PiButton(
              label: 'Templates',
              size: PiButtonSize.lg,
              variant: PiButtonVariant.ghost,
              leadingIcon: const PiIcon(PiIcons.table),
              onPressed: () => onNavigate(PiDocsPage.templates),
            ),
          ],
        ),
        const SizedBox(height: PiSpacing.xxl),
        PiGrid(
          columns: 1,
          smColumns: 2,
          lgColumns: 4,
          gap: 4,
          children: <Widget>[
            _buildHighlightCard(
              context: context,
              icon: PiIcons.box,
              title: '10 Modular Packages',
              description: 'Install the umbrella fl_pi package or pull individual zero-bloat packages.',
            ),
            _buildHighlightCard(
              context: context,
              icon: PiIcons.layers,
              title: 'Zero Material Coupling',
              description: 'Built directly on package:flutter/widgets.dart for identical cross-platform rendering.',
            ),
            _buildHighlightCard(
              context: context,
              icon: PiIcons.palette,
              title: 'Modern & Pixel Presets',
              description: 'Switch seamlessly between rounded hairline surfaces and crisp 8-bit 2px frames.',
            ),
            _buildHighlightCard(
              context: context,
              icon: PiIcons.sliders,
              title: '4px Density Grid',
              description: 'Compact (3.5px), Default (4.0px), and Comfortable (4.5px) scaling out of the box.',
            ),
          ],
        ),
        const SizedBox(height: PiSpacing.xxl),
        const PiAlert(
          type: PiAlertType.info,
          title: 'Full @ng-pi Design System Parity',
          description: 'Every semantic color token, keyboard shortcut, overlay positioning guard, and standalone module mirrors @ng-pi while staying 100% idiomatic Flutter.',
        ),
        const SizedBox(height: PiSpacing.xxl),
        const PiGrid(
          columns: 1,
          mdColumns: 2,
          gap: 5,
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
        const SizedBox(height: PiSpacing.xxl),
        const PiText('Widget Catalog', variant: PiTextVariant.h2),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Jump straight to any of the 51 dedicated widget pages.',
          tone: PiTextTone.secondary,
        ),
        const SizedBox(height: PiSpacing.x20),
        PiGrid(
          columns: 1,
          smColumns: 2,
          lgColumns: 3,
          gap: 5,
          children: <Widget>[
            for (final PiDocsCategory cat in widgetCategories)
              PiCard(
                hoverable: true,
                title: cat.label,
                extra: PiTag(
                  label:
                      '${PiDocsPage.values.where((PiDocsPage p) => p.category == cat).length}',
                  size: PiTagSize.sm,
                  variant: PiTagVariant.success,
                ),
                body: Wrap(
                  spacing: PiSpacing.sm,
                  runSpacing: PiSpacing.sm,
                  children: <Widget>[
                    for (final PiDocsPage p in PiDocsPage.values.where(
                      (PiDocsPage page) => page.category == cat,
                    ))
                      PiButton(
                        label: p.title,
                        size: PiButtonSize.sm,
                        variant: PiButtonVariant.ghost,
                        leadingIcon: PiIcon(p.icon, size: 13, color: c.primary),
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
