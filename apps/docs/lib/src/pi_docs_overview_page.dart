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
  fl_pi: ^0.1.3''',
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
          'Jump straight to any of the 54 dedicated widget pages.',
          tone: PiTextTone.secondary,
        ),
        const SizedBox(height: PiSpacing.x20),
        _buildCategoryMasonry(
          context: context,
          categories: widgetCategories,
          iconColor: c.primary,
        ),
      ],
    );
  }

  Widget _buildCategoryMasonry({
    required BuildContext context,
    required List<PiDocsCategory> categories,
    required Color iconColor,
  }) {
    final List<({PiDocsCategory category, List<PiDocsPage> pages})> entries =
        categories
            .map(
              (PiDocsCategory cat) => (
                category: cat,
                pages: PiDocsPage.values
                    .where((PiDocsPage page) => page.category == cat)
                    .toList(growable: false),
              ),
            )
            .toList(growable: false);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double viewportWidth =
            MediaQuery.maybeSizeOf(context)?.width ?? constraints.maxWidth;
        final bool twoColumns =
            viewportWidth >= PiDocsLayoutConstants.tabletBreakpoint;

        if (!twoColumns) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = 0; i < entries.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: PiSpacing.lg),
                _buildCategoryCard(
                  category: entries[i].category,
                  pages: entries[i].pages,
                  iconColor: iconColor,
                ),
              ],
            ],
          );
        }

        final List<({PiDocsCategory category, List<PiDocsPage> pages})>
        leftEntries = <({PiDocsCategory category, List<PiDocsPage> pages})>[];
        final List<({PiDocsCategory category, List<PiDocsPage> pages})>
        rightEntries = <({PiDocsCategory category, List<PiDocsPage> pages})>[];
        int leftWeight = 0;
        int rightWeight = 0;

        for (final ({PiDocsCategory category, List<PiDocsPage> pages}) entry
            in entries) {
          final int weight = 3 + entry.pages.length;
          if (leftWeight <= rightWeight) {
            leftEntries.add(entry);
            leftWeight += weight;
          } else {
            rightEntries.add(entry);
            rightWeight += weight;
          }
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (int i = 0; i < leftEntries.length; i++) ...<Widget>[
                    if (i > 0) const SizedBox(height: PiSpacing.lg),
                    _buildCategoryCard(
                      category: leftEntries[i].category,
                      pages: leftEntries[i].pages,
                      iconColor: iconColor,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: PiSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (int i = 0; i < rightEntries.length; i++) ...<Widget>[
                    if (i > 0) const SizedBox(height: PiSpacing.lg),
                    _buildCategoryCard(
                      category: rightEntries[i].category,
                      pages: rightEntries[i].pages,
                      iconColor: iconColor,
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCategoryCard({
    required PiDocsCategory category,
    required List<PiDocsPage> pages,
    required Color iconColor,
  }) {
    return PiCard(
      hoverable: true,
      title: category.label,
      extra: PiTag(
        label: '${pages.length}',
        size: PiTagSize.sm,
        variant: PiTagVariant.success,
      ),
      body: Wrap(
        spacing: PiSpacing.sm,
        runSpacing: PiSpacing.sm,
        children: <Widget>[
          for (final PiDocsPage p in pages)
            PiButton(
              label: p.title,
              size: PiButtonSize.sm,
              variant: PiButtonVariant.ghost,
              leadingIcon: PiIcon(p.icon, size: 13, color: iconColor),
              onPressed: () => onNavigate(p),
            ),
        ],
      ),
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
