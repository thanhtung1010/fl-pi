import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

import 'pi_docs_constants.dart';

/// Displays live semantic color swatches, 4px spacing bars, typography ramp,
/// radii/shadows, and the pure-Flutter [PiIcons] vector gallery.
class PiTokensView extends StatefulWidget {
  const PiTokensView({super.key});

  @override
  State<PiTokensView> createState() => _PiTokensViewState();
}

class _PiTokensViewState extends State<PiTokensView> {
  String _iconFilter = '';

  String _formatHex(Color color) {
    final String argb =
        color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
    return '#${argb.substring(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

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

    final List<MapEntry<String, PiIconData>> filteredIcons = PiIcons
        .registry.entries
        .where(
          (MapEntry<String, PiIconData> e) =>
              _iconFilter.trim().isEmpty ||
              e.key.toLowerCase().contains(_iconFilter.trim().toLowerCase()),
        )
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText(
          'Foundations & Design Tokens',
          variant: PiTextVariant.h1,
        ),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Live semantic tokens, 4px spacing metrics, typography ramp, and pure-Flutter CustomPainter vector icons mirroring @ng-pi.',
          tone: PiTextTone.secondary,
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'Semantic Color Swatches',
          extra: PiBadge(
            label: theme.isDark ? 'Dark' : 'Light',
            variant: PiBadgeVariant.primary,
          ),
          body: Wrap(
            spacing: PiSpacing.md,
            runSpacing: PiSpacing.md,
            children: <Widget>[
              for (final ({String name, Color color}) item in swatches)
                SizedBox(
                  width: 144,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        height: 48,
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
          title: 'Vector Icon Registry (PiIcon)',
          extra: PiBadge(
            label: '${filteredIcons.length} icons',
            variant: PiBadgeVariant.outline,
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                width: 280,
                child: PiInput(
                  placeholder: 'Filter icons (e.g. chevron, sun, map)...',
                  prefixIcon: PiIcons.search,
                  allowClear: true,
                  size: PiInputSize.sm,
                  onChanged: (String v) => setState(() => _iconFilter = v),
                ),
              ),
              const SizedBox(height: PiSpacing.lg),
              Wrap(
                spacing: PiSpacing.sm,
                runSpacing: PiSpacing.sm,
                children: <Widget>[
                  for (final MapEntry<String, PiIconData> entry in filteredIcons)
                    Container(
                      width: 112,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: c.bgSubtle,
                        borderRadius: BorderRadius.circular(theme.radii.md),
                        border: Border.all(
                          color: c.border,
                          width: theme.borders.thin,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          PiIcon(entry.value, size: 20, color: c.text),
                          const SizedBox(height: 6),
                          PiText(
                            entry.key,
                            variant: PiTextVariant.caption,
                            tone: PiTextTone.muted,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: '4px Spacing Scale & Active Density',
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
                      child: PiText(
                        entry.token,
                        variant: PiTextVariant.code,
                      ),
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
              const PiDivider(label: 'Control Heights & Motion Tokens'),
              const SizedBox(height: PiSpacing.md),
              Wrap(
                spacing: PiSpacing.md,
                runSpacing: PiSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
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
        const PiCard(
          title: 'Typography Ramp',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PiText('Heading 1 — 36 / 44', variant: PiTextVariant.h1),
              SizedBox(height: PiSpacing.sm),
              PiText('Heading 2 — 28 / 36', variant: PiTextVariant.h2),
              SizedBox(height: PiSpacing.sm),
              PiText('Heading 3 — 20 / 28', variant: PiTextVariant.h3),
              SizedBox(height: PiSpacing.md),
              PiDivider(),
              SizedBox(height: PiSpacing.md),
              PiText(
                'Body — 14 / 20 regular copy designed for crisp legibility on the 4px grid.',
              ),
              SizedBox(height: PiSpacing.sm),
              PiText(
                'Caption — 12 / 16 medium metadata & annotations',
                variant: PiTextVariant.caption,
                tone: PiTextTone.muted,
              ),
              SizedBox(height: PiSpacing.sm),
              PiText(
                'context.piTheme.colors.primary',
                variant: PiTextVariant.code,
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
          body: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final List<Widget> previews = <Widget>[
                _buildSurfacePreview(
                  context: context,
                  title: 'Shadow SM',
                  subtitle: 'Radius: ${theme.radii.sm.toInt()}px',
                  radius: theme.radii.sm,
                  shadows: theme.shadows.sm,
                ),
                _buildSurfacePreview(
                  context: context,
                  title: 'Shadow MD',
                  subtitle: 'Radius: ${theme.radii.md.toInt()}px',
                  radius: theme.radii.md,
                  shadows: theme.shadows.md,
                ),
                _buildSurfacePreview(
                  context: context,
                  title: 'Shadow LG',
                  subtitle: 'Radius: ${theme.radii.lg.toInt()}px',
                  radius: theme.radii.lg,
                  shadows: theme.shadows.lg,
                ),
              ];

              if (constraints.maxWidth >= 600) {
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(child: previews[0]),
                      const SizedBox(width: PiSpacing.lg),
                      Expanded(child: previews[1]),
                      const SizedBox(width: PiSpacing.lg),
                      Expanded(child: previews[2]),
                    ],
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  previews[0],
                  const SizedBox(height: PiSpacing.md),
                  previews[1],
                  const SizedBox(height: PiSpacing.md),
                  previews[2],
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSurfacePreview({
    required BuildContext context,
    required String title,
    required String subtitle,
    required double radius,
    required List<BoxShadow> shadows,
  }) {
    final PiTheme theme = context.piTheme;
    return AnimatedContainer(
      duration: theme.motion.normal,
      curve: theme.motion.easeOut,
      padding: const EdgeInsets.all(PiSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: theme.isPixel ? theme.colors.borderStrong : theme.colors.border,
          width: theme.borders.thin,
        ),
        boxShadow: shadows,
      ),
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
    );
  }
}
