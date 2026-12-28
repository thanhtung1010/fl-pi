import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

import 'pi_demo_box.dart';
import 'pi_docs_constants.dart';

// ── General (4): Button, Icon, Typography, Float Button ──────────────────────

class PiButtonPage extends StatefulWidget {
  const PiButtonPage({super.key});

  @override
  State<PiButtonPage> createState() => _PiButtonPageState();
}

class _PiButtonPageState extends State<PiButtonPage> {
  int _clicks = 0;
  bool _loading = false;

  void _tap() => setState(() => _clicks++);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.button),
        PiDemoBox(
          title: 'Semantic Variants',
          description:
              'Primary, secondary, outline, ghost, danger, dashed, link, and danger-outline styles adapting to Modern and Pixel presets.',
          extra: PiBadge(
            label: 'Clicks: $_clicks',
            variant: PiBadgeVariant.primary,
          ),
          code: '''PiSpace(
  wrap: true,
  gap: 2,
  children: <Widget>[
    PiButton(label: 'Primary', onPressed: onTap),
    PiButton(label: 'Secondary', variant: PiButtonVariant.secondary, onPressed: onTap),
    PiButton(label: 'Outline', variant: PiButtonVariant.outline, onPressed: onTap),
    PiButton(label: 'Ghost', variant: PiButtonVariant.ghost, onPressed: onTap),
    PiButton(label: 'Danger', variant: PiButtonVariant.danger, onPressed: onTap),
    PiButton(label: 'Dashed', variant: PiButtonVariant.dashed, onPressed: onTap),
    PiButton(label: 'Link', variant: PiButtonVariant.link, onPressed: onTap),
  ],
)''',
          child: PiSpace(
            wrap: true,
            gap: 2,
            children: <Widget>[
              PiButton(label: 'Primary', onPressed: _tap),
              PiButton(
                label: 'Secondary',
                variant: PiButtonVariant.secondary,
                onPressed: _tap,
              ),
              PiButton(
                label: 'Outline',
                variant: PiButtonVariant.outline,
                onPressed: _tap,
              ),
              PiButton(
                label: 'Ghost',
                variant: PiButtonVariant.ghost,
                onPressed: _tap,
              ),
              PiButton(
                label: 'Danger',
                variant: PiButtonVariant.danger,
                onPressed: _tap,
              ),
              PiButton(
                label: 'Dashed',
                variant: PiButtonVariant.dashed,
                onPressed: _tap,
              ),
              PiButton(
                label: 'Link',
                variant: PiButtonVariant.link,
                onPressed: _tap,
              ),
              PiButton(
                label: 'Outline Danger',
                variant: PiButtonVariant.outline,
                danger: true,
                onPressed: _tap,
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiDemoBox(
          title: 'Sizes, Shapes, Icons & Loading',
          description:
              'Modern buttons scale gently on press; Pixel buttons translate 2px into their hard offset shadow.',
          code: '''PiSpace(
  wrap: true,
  gap: 2,
  children: <Widget>[
    PiButton(label: 'Small', size: PiButtonSize.sm, onPressed: onTap),
    PiButton(label: 'Medium', size: PiButtonSize.md, onPressed: onTap),
    PiButton(label: 'Large', size: PiButtonSize.lg, onPressed: onTap),
    PiButton(
      label: 'With Icons',
      variant: PiButtonVariant.outline,
      leadingIcon: const PiIcon(PiIcons.sparkles),
      trailingIcon: const PiIcon(PiIcons.arrowRight),
      onPressed: onTap,
    ),
    PiButton(
      label: 'Pill',
      shape: PiButtonShape.round,
      variant: PiButtonVariant.secondary,
      onPressed: onTap,
    ),
    PiButton(
      shape: PiButtonShape.circle,
      variant: PiButtonVariant.outline,
      leadingIcon: const PiIcon(PiIcons.plus),
      semanticLabel: 'Add',
      onPressed: onTap,
    ),
    PiButton(label: 'Loading', loading: isLoading, onPressed: toggleLoading),
    const PiButton(label: 'Disabled', disabled: true),
  ],
)''',
          child: PiSpace(
            wrap: true,
            gap: 2,
            children: <Widget>[
              PiButton(label: 'Small', size: PiButtonSize.sm, onPressed: _tap),
              PiButton(label: 'Medium', size: PiButtonSize.md, onPressed: _tap),
              PiButton(label: 'Large', size: PiButtonSize.lg, onPressed: _tap),
              PiButton(
                label: 'With Icons',
                variant: PiButtonVariant.outline,
                leadingIcon: const PiIcon(PiIcons.sparkles),
                trailingIcon: const PiIcon(PiIcons.arrowRight),
                onPressed: _tap,
              ),
              PiButton(
                label: 'Pill',
                shape: PiButtonShape.round,
                variant: PiButtonVariant.secondary,
                onPressed: _tap,
              ),
              PiButton(
                shape: PiButtonShape.circle,
                variant: PiButtonVariant.outline,
                leadingIcon: const PiIcon(PiIcons.plus),
                semanticLabel: 'Add',
                onPressed: _tap,
              ),
              PiButton(
                label: _loading ? 'Saving...' : 'Toggle Loading',
                loading: _loading,
                onPressed: () => setState(() => _loading = !_loading),
              ),
              const PiButton(label: 'Disabled', disabled: true),
            ],
          ),
        ),
      ],
    );
  }
}

class PiIconPage extends StatefulWidget {
  const PiIconPage({super.key});

  @override
  State<PiIconPage> createState() => _PiIconPageState();
}

class _PiIconPageState extends State<PiIconPage> {
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final String query = _filter.trim().toLowerCase();
    final List<MapEntry<String, PiIconData>> icons = PiIcons.registry.entries
        .where(
          (MapEntry<String, PiIconData> e) =>
              query.isEmpty || e.key.toLowerCase().contains(query),
        )
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.iconWidget),
        PiDemoBox(
          title: 'Vector Icon Gallery (${icons.length} Icons)',
          description:
              'Rendered via cached SVG Path geometry inside RepaintBoundary-isolated CustomPaint.',
          extra: SizedBox(
            width: 240,
            child: PiInput(
              placeholder: 'Filter icons...',
              prefixIcon: PiIcons.search,
              allowClear: true,
              size: PiInputSize.sm,
              onChanged: (String v) => setState(() => _filter = v),
            ),
          ),
          code: '''PiSpace(
  gap: 3,
  children: <Widget>[
    const PiIcon(PiIcons.sparkles, size: 20),
    PiIcon(PiIcons.check, size: 20, color: context.piTheme.colors.success),
    const PiIcon(PiIcons.arrowRight, size: 20, rotate: 45),
  ],
)''',
          child: Wrap(
            spacing: PiSpacing.sm,
            runSpacing: PiSpacing.sm,
            children: <Widget>[
              for (final MapEntry<String, PiIconData> entry in icons)
                RepaintBoundary(
                  child: Container(
                    width: 108,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: c.surface,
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
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiTypographyPage extends StatelessWidget {
  const PiTypographyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PiDocsPageHeader(page: PiDocsPage.typography),
        PiDemoBox(
          title: 'Type Scale & Semantic Tones',
          description:
              'Aligned to the 4px baseline grid across Modern (sans) and Pixel (monospace) presets.',
          code: '''const Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: <Widget>[
    PiText('Heading 1 — 36 / 44', variant: PiTextVariant.h1),
    PiText('Heading 2 — 28 / 36', variant: PiTextVariant.h2),
    PiText('Heading 3 — 20 / 28', variant: PiTextVariant.h3),
    PiText('Subtitle 1 — 16 / 24 (600)', variant: PiTextVariant.s1),
    PiText('Body — 14 / 20 regular copy', variant: PiTextVariant.body),
    PiText('Caption — 12 / 16 muted', variant: PiTextVariant.caption, tone: PiTextTone.muted),
    PiText('context.piTheme.colors.primary', variant: PiTextVariant.code),
  ],
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PiText('Heading 1 — 36 / 44', variant: PiTextVariant.h1),
              SizedBox(height: PiSpacing.sm),
              PiText('Heading 2 — 28 / 36', variant: PiTextVariant.h2),
              SizedBox(height: PiSpacing.sm),
              PiText('Heading 3 — 20 / 28', variant: PiTextVariant.h3),
              SizedBox(height: PiSpacing.sm),
              PiText('Subtitle S1 — 16 / 24 (600)', variant: PiTextVariant.s1),
              SizedBox(height: PiSpacing.md),
              PiDivider(),
              SizedBox(height: PiSpacing.md),
              PiText(
                'Body B2 — 14 / 20 regular copy designed for crisp cross-platform legibility.',
              ),
              SizedBox(height: PiSpacing.sm),
              PiSpace(
                wrap: true,
                gap: 3,
                children: <Widget>[
                  PiText('Primary', tone: PiTextTone.primary),
                  PiText('Secondary', tone: PiTextTone.secondary),
                  PiText('Muted', tone: PiTextTone.muted),
                  PiText('Highlight', tone: PiTextTone.highlight),
                  PiText('Success', tone: PiTextTone.success),
                  PiText('Warning', tone: PiTextTone.warning),
                  PiText('Danger', tone: PiTextTone.danger),
                ],
              ),
              SizedBox(height: PiSpacing.md),
              PiText(
                'context.piTheme.colors.primary',
                variant: PiTextVariant.code,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiFloatButtonPage extends StatefulWidget {
  const PiFloatButtonPage({super.key});

  @override
  State<PiFloatButtonPage> createState() => _PiFloatButtonPageState();
}

class _PiFloatButtonPageState extends State<PiFloatButtonPage> {
  String _lastAction = 'Tap any floating action';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.floatButton),
        PiDemoBox(
          title: 'PiFloatButton & Speed-Dial Group',
          description:
              'Primary, sweet, default, badged, and collapsible PiFloatButtonGroup triggers.',
          extra: PiBadge(label: _lastAction, variant: PiBadgeVariant.outline),
          code: '''PiSpace(
  gap: 4,
  children: <Widget>[
    PiFloatButton(
      icon: PiIcons.sparkles,
      type: PiFloatButtonType.primary,
      tooltip: 'AI Assistant',
      onPressed: () {},
    ),
    PiFloatButton(
      icon: PiIcons.bell,
      type: PiFloatButtonType.sweet,
      badgeCount: 12,
      tooltip: 'Notifications',
      onPressed: () {},
    ),
    PiFloatButtonGroup(
      tooltip: 'Quick Actions',
      children: <Widget>[
        PiFloatButton(icon: PiIcons.edit, size: PiFloatButtonSize.sm, onPressed: () {}),
        PiFloatButton(icon: PiIcons.search, size: PiFloatButtonSize.sm, onPressed: () {}),
      ],
    ),
  ],
)''',
          child: PiSpace(
            wrap: true,
            gap: 4,
            children: <Widget>[
              PiFloatButton(
                icon: PiIcons.sparkles,
                type: PiFloatButtonType.primary,
                tooltip: 'AI Assistant',
                onPressed: () =>
                    setState(() => _lastAction = 'AI Assistant tapped'),
              ),
              PiFloatButton(
                icon: PiIcons.bell,
                type: PiFloatButtonType.sweet,
                badgeCount: 12,
                tooltip: 'Notifications',
                onPressed: () =>
                    setState(() => _lastAction = 'Notifications (12)'),
              ),
              PiFloatButton(
                icon: PiIcons.arrowUp,
                tooltip: 'Back to Top',
                onPressed: () => setState(() => _lastAction = 'Back to Top'),
              ),
              PiFloatButtonGroup(
                tooltip: 'Quick Actions',
                children: <Widget>[
                  PiFloatButton(
                    icon: PiIcons.edit,
                    size: PiFloatButtonSize.sm,
                    tooltip: 'New Note',
                    onPressed: () =>
                        setState(() => _lastAction = 'New Note tapped'),
                  ),
                  PiFloatButton(
                    icon: PiIcons.search,
                    size: PiFloatButtonSize.sm,
                    tooltip: 'Quick Find',
                    onPressed: () =>
                        setState(() => _lastAction = 'Quick Find tapped'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Layout (5): Divider, Flex, Grid, Space, Card ─────────────────────────────

class PiDividerPage extends StatelessWidget {
  const PiDividerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PiDocsPageHeader(page: PiDocsPage.divider),
        PiDemoBox(
          title: 'Horizontal & Vertical Dividers',
          description:
              'Supports solid, dashed, and dotted strokes with start, center, or end label alignments.',
          code: '''const Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: <Widget>[
    PiDivider(),
    SizedBox(height: 16),
    PiDivider(label: 'Centered Label', variant: PiDividerVariant.dashed),
    SizedBox(height: 16),
    PiDivider(
      label: 'Start Aligned',
      labelAlignment: PiDividerLabelAlignment.start,
      variant: PiDividerVariant.dotted,
    ),
    SizedBox(height: 16),
    PiSpace(
      gap: 3,
      children: <Widget>[
        PiText('Tokens'),
        PiDivider(orientation: PiDividerOrientation.vertical, verticalLength: 14),
        PiText('Widgets'),
        PiDivider(orientation: PiDividerOrientation.vertical, verticalLength: 14),
        PiText('Themes'),
      ],
    ),
  ],
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PiDivider(),
              SizedBox(height: PiSpacing.lg),
              PiDivider(
                label: 'Centered Dashed',
                variant: PiDividerVariant.dashed,
              ),
              SizedBox(height: PiSpacing.lg),
              PiDivider(
                label: 'Start Dotted',
                labelAlignment: PiDividerLabelAlignment.start,
                variant: PiDividerVariant.dotted,
              ),
              SizedBox(height: PiSpacing.lg),
              PiSpace(
                gap: 3,
                children: <Widget>[
                  PiText('Tokens', variant: PiTextVariant.s3),
                  PiDivider(
                    orientation: PiDividerOrientation.vertical,
                    verticalLength: 14,
                  ),
                  PiText('Primitives', variant: PiTextVariant.s3),
                  PiDivider(
                    orientation: PiDividerOrientation.vertical,
                    verticalLength: 14,
                  ),
                  PiText('Themes', variant: PiTextVariant.s3),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiFlexPage extends StatefulWidget {
  const PiFlexPage({super.key});

  @override
  State<PiFlexPage> createState() => _PiFlexPageState();
}

class _PiFlexPageState extends State<PiFlexPage> {
  Axis _direction = Axis.horizontal;
  double _gap = 3;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.flex),
        PiDemoBox(
          title: 'Directional PiFlex with Density Gaps',
          extra: PiSpace(
            gap: 2,
            children: <Widget>[
              PiRadioGroup<Axis>(
                style: PiRadioGroupStyle.button,
                value: _direction,
                onChanged: (Axis v) => setState(() => _direction = v),
                options: const <PiRadioOption<Axis>>[
                  PiRadioOption<Axis>(value: Axis.horizontal, label: 'Row'),
                  PiRadioOption<Axis>(value: Axis.vertical, label: 'Column'),
                ],
              ),
              PiButton(
                label: 'Gap ${_gap.toInt()}x',
                size: PiButtonSize.sm,
                variant: PiButtonVariant.outline,
                onPressed: () =>
                    setState(() => _gap = _gap >= 6 ? 1 : _gap + 1),
              ),
            ],
          ),
          code: '''PiFlex(
  direction: Axis.${_direction.name},
  gap: ${_gap.toInt()},
  wrap: true,
  children: <Widget>[
    PiBadge(label: 'Block A', variant: PiBadgeVariant.primary),
    PiBadge(label: 'Block B', variant: PiBadgeVariant.success),
    PiBadge(label: 'Block C', variant: PiBadgeVariant.warning),
  ],
)''',
          child: PiFlex(
            direction: _direction,
            gap: _gap,
            wrap: _direction == Axis.horizontal,
            crossAxisAlignment: _direction == Axis.vertical
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.center,
            children: <Widget>[
              for (int i = 1; i <= 4; i++)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: i.isOdd ? c.sweet : c.surface,
                    borderRadius: BorderRadius.circular(theme.radii.md),
                    border: Border.all(
                      color: i.isOdd ? c.sweetBorder : c.borderStrong,
                      width: theme.borders.thin,
                    ),
                  ),
                  child: PiText(
                    'Flex Item $i',
                    variant: PiTextVariant.s3,
                    color: i.isOdd ? c.onSweet : c.text,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiGridPage extends StatelessWidget {
  const PiGridPage({super.key});

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.grid),
        PiDemoBox(
          title: 'Responsive PiGrid (1 → 2 → 4 Columns)',
          description:
              'Adapts automatically from 1 column on mobile to 2 on tablet and 4 on wide viewports.',
          code: '''PiGrid(
  columns: 1,
  smColumns: 2,
  mdColumns: 4,
  gap: 3,
  children: <Widget>[
    for (int i = 1; i <= 8; i++)
      PiCard(
        size: PiCardSize.sm,
        body: PiText('Cell \$i'),
      ),
  ],
)''',
          child: PiGrid(
            columns: 1,
            smColumns: 2,
            mdColumns: 4,
            gap: 3,
            children: <Widget>[
              for (int i = 1; i <= 8; i++)
                Container(
                  padding: const EdgeInsets.all(PiSpacing.md),
                  decoration: BoxDecoration(
                    color: i.isOdd ? c.surface : c.sweet,
                    borderRadius: BorderRadius.circular(theme.radii.md),
                    border: Border.all(
                      color: i.isOdd ? c.borderStrong : c.sweetBorder,
                      width: theme.borders.thin,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      PiText(
                        'Col $i',
                        variant: PiTextVariant.s2,
                        color: i.isOdd ? c.text : c.onSweet,
                      ),
                      const SizedBox(height: 2),
                      const PiText(
                        '4px Grid',
                        variant: PiTextVariant.caption,
                        tone: PiTextTone.muted,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiSpacePage extends StatelessWidget {
  const PiSpacePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.space),
        PiDemoBox(
          title: 'PiSpace, Split Dividers & PiSpaceCompact',
          code: '''PiSpace(
  wrap: true,
  gap: 4,
  children: <Widget>[
    PiSpaceCompact(
      children: <Widget>[
        PiButton(label: 'Left', size: PiButtonSize.sm, variant: PiButtonVariant.ghost, onPressed: () {}),
        const PiDivider(orientation: PiDividerOrientation.vertical, verticalLength: 24),
        PiButton(label: 'Center', size: PiButtonSize.sm, variant: PiButtonVariant.ghost, onPressed: () {}),
        const PiDivider(orientation: PiDividerOrientation.vertical, verticalLength: 24),
        PiButton(label: 'Right', size: PiButtonSize.sm, variant: PiButtonVariant.ghost, onPressed: () {}),
      ],
    ),
    const PiSpace(
      gap: 2,
      split: PiDivider(orientation: PiDividerOrientation.vertical, verticalLength: 14),
      children: <Widget>[
        PiText('Design'),
        PiText('Tokens'),
        PiText('Flutter'),
      ],
    ),
  ],
)''',
          child: PiSpace(
            wrap: true,
            gap: 4,
            children: <Widget>[
              PiSpaceCompact(
                children: <Widget>[
                  PiButton(
                    label: 'Left',
                    size: PiButtonSize.sm,
                    variant: PiButtonVariant.ghost,
                    onPressed: () {},
                  ),
                  const PiDivider(
                    orientation: PiDividerOrientation.vertical,
                    verticalLength: 24,
                  ),
                  PiButton(
                    label: 'Center',
                    size: PiButtonSize.sm,
                    variant: PiButtonVariant.ghost,
                    onPressed: () {},
                  ),
                  const PiDivider(
                    orientation: PiDividerOrientation.vertical,
                    verticalLength: 24,
                  ),
                  PiButton(
                    label: 'Right',
                    size: PiButtonSize.sm,
                    variant: PiButtonVariant.ghost,
                    onPressed: () {},
                  ),
                ],
              ),
              const PiSpace(
                gap: 2,
                split: PiDivider(
                  orientation: PiDividerOrientation.vertical,
                  verticalLength: 14,
                ),
                children: <Widget>[
                  PiText('Design', variant: PiTextVariant.s3),
                  PiText('Tokens', variant: PiTextVariant.s3),
                  PiText('Flutter', variant: PiTextVariant.s3),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiCardPage extends StatelessWidget {
  const PiCardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.card),
        PiDemoBox(
          title: 'Structured Card Slots & Hover Elevation',
          code: '''PiCard(
  title: 'Workspace Release',
  extra: const PiBadge(label: 'Ready', variant: PiBadgeVariant.success),
  elevated: true,
  hoverable: true,
  body: const PiText(
    'Adapts automatically between rounded Modern surfaces and sharp 2px Pixel frames.',
  ),
  footer: Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: <Widget>[
      PiButton(label: 'Cancel', size: PiButtonSize.sm, variant: PiButtonVariant.ghost, onPressed: () {}),
      const SizedBox(width: 8),
      PiButton(label: 'Deploy', size: PiButtonSize.sm, onPressed: () {}),
    ],
  ),
)''',
          child: PiGrid(
            columns: 1,
            mdColumns: 2,
            gap: 4,
            children: <Widget>[
              PiCard(
                title: 'Standard Card',
                extra: PiBadge(
                  label: theme.isPixel ? 'Pixel Frame' : 'Modern Surface',
                  variant: PiBadgeVariant.primary,
                ),
                hoverable: true,
                elevated: true,
                body: const PiText(
                  'Hover to preview border highlight and elevation feedback across Modern and Pixel presets.',
                ),
                footer: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    PiButton(
                      label: 'Cancel',
                      size: PiButtonSize.sm,
                      variant: PiButtonVariant.ghost,
                      onPressed: () {},
                    ),
                    const SizedBox(width: PiSpacing.sm),
                    PiButton(
                      label: 'Confirm',
                      size: PiButtonSize.sm,
                      onPressed: () =>
                          PiToast.success(context, 'Card action confirmed'),
                    ),
                  ],
                ),
              ),
              const PiCard(
                size: PiCardSize.sm,
                title: 'Compact Size Card',
                extra: PiBadge(label: 'SM', variant: PiBadgeVariant.outline),
                body: PiText(
                  'Use PiCardSize.sm for dense metric summaries, sidebar callouts, and compact dashboard panels.',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
