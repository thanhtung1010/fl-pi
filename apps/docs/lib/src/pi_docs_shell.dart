import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_components_view.dart';
import 'pi_docs_constants.dart';
import 'pi_tokens_view.dart';

/// Responsive docs shell with a live Theme Bar (Light/Dark, Preset, Density).
class PiDocsShell extends StatefulWidget {
  const PiDocsShell({super.key});

  @override
  State<PiDocsShell> createState() => _PiDocsShellState();
}

class _PiDocsShellState extends State<PiDocsShell> {
  Brightness _brightness = Brightness.light;
  PiPreset _preset = PiPreset.modern;
  PiDensity _density = PiDensity.standard;
  PiDocsSection _section = PiDocsSection.tokens;
  bool _mobileDrawerOpen = false;

  PiTheme get _activeTheme => _brightness == Brightness.dark
      ? PiTheme.dark(preset: _preset, density: _density)
      : PiTheme.light(preset: _preset, density: _density);

  void _selectSection(PiDocsSection section) {
    setState(() {
      _section = section;
      _mobileDrawerOpen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = _activeTheme;

    return WidgetsApp(
      title: 'fl-pi Design System',
      color: theme.colors.primary,
      debugShowCheckedModeBanner: false,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
        return PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) {
            return builder(context);
          },
        );
      },
      builder: (BuildContext context, Widget? child) {
        return PiThemeScope(
          theme: theme,
          child: DefaultTextStyle(
            style: theme.typography.body.copyWith(color: theme.colors.text),
            child: ColoredBox(
              color: theme.colors.bg,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
      home: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool isDesktop =
              constraints.maxWidth >= PiDocsLayoutConstants.desktopBreakpoint;
          return _buildScaffold(
            context: context,
            isDesktop: isDesktop,
          );
        },
      ),
    );
  }

  Widget _buildScaffold({
    required BuildContext context,
    required bool isDesktop,
  }) {
    final PiTheme theme = context.piTheme;

    final Widget mainContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _buildTopThemeBar(context: context, isDesktop: isDesktop),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isDesktop ? PiSpacing.xxl : PiSpacing.lg),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: PiDocsLayoutConstants.maxContentWidth,
                ),
                child: switch (_section) {
                  PiDocsSection.tokens => const PiTokensView(),
                  PiDocsSection.components => const PiComponentsView(),
                },
              ),
            ),
          ),
        ),
      ],
    );

    if (isDesktop) {
      return SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              width: PiDocsLayoutConstants.sidebarWidth,
              child: _buildSidebar(context),
            ),
            Expanded(child: mainContent),
          ],
        ),
      );
    }

    return SafeArea(
      child: Stack(
        children: <Widget>[
          mainContent,
          if (_mobileDrawerOpen) ...<Widget>[
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _mobileDrawerOpen = false),
                child: ColoredBox(
                  color: theme.colors.text.withValues(alpha: 0.45),
                ),
              ),
            ),
            Positioned(
              top: 0,
              bottom: 0,
              left: 0,
              width: PiDocsLayoutConstants.sidebarWidth,
              child: _buildSidebar(context),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSidebar(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette colors = theme.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          right: BorderSide(
            color: colors.border,
            width: theme.borders.thin,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(PiSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(theme.radii.md),
                    boxShadow:
                        theme.isPixel ? theme.shadows.sm : const <BoxShadow>[],
                  ),
                  child: PiText(
                    'π',
                    variant: PiTextVariant.h3,
                    color: colors.primaryFg,
                  ),
                ),
                const SizedBox(width: PiSpacing.md),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      PiText(
                        'fl-pi',
                        variant: PiTextVariant.body,
                        fontWeight: FontWeight.w700,
                      ),
                      PiText(
                        'Design System',
                        variant: PiTextVariant.caption,
                        tone: PiTextTone.muted,
                      ),
                    ],
                  ),
                ),
                const PiBadge(
                  label: 'v0.1',
                  variant: PiBadgeVariant.outline,
                ),
              ],
            ),
            const SizedBox(height: PiSpacing.lg),
            const PiDivider(),
            const SizedBox(height: PiSpacing.lg),
            const PiText(
              'NAVIGATION',
              variant: PiTextVariant.caption,
              tone: PiTextTone.muted,
            ),
            const SizedBox(height: PiSpacing.sm),
            for (final PiDocsSection item in PiDocsSection.values) ...<Widget>[
              PiButton(
                label: item.title,
                expanded: true,
                size: PiButtonSize.md,
                variant: _section == item
                    ? PiButtonVariant.secondary
                    : PiButtonVariant.ghost,
                onPressed: () => _selectSection(item),
              ),
              const SizedBox(height: PiSpacing.xs),
            ],
            const Spacer(),
            const PiDivider(),
            const SizedBox(height: PiSpacing.md),
            PiText(
              'Preset: ${_preset.label} · Density: ${_density.label}',
              variant: PiTextVariant.caption,
              tone: PiTextTone.muted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopThemeBar({
    required BuildContext context,
    required bool isDesktop,
  }) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette colors = theme.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(
            color: colors.border,
            width: theme.borders.thin,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: PiSpacing.lg,
          vertical: PiSpacing.md,
        ),
        child: Wrap(
          spacing: PiSpacing.md,
          runSpacing: PiSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (!isDesktop) ...<Widget>[
                  PiButton(
                    label: 'Menu',
                    size: PiButtonSize.sm,
                    variant: PiButtonVariant.outline,
                    onPressed: () =>
                        setState(() => _mobileDrawerOpen = !_mobileDrawerOpen),
                  ),
                  const SizedBox(width: PiSpacing.md),
                ],
                PiText(
                  _section.title,
                  variant: PiTextVariant.h3,
                ),
              ],
            ),
            Wrap(
              spacing: PiSpacing.sm,
              runSpacing: PiSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                _buildSegmentedControl<Brightness>(
                  options: const <(Brightness, String)>[
                    (Brightness.light, 'Light'),
                    (Brightness.dark, 'Dark'),
                  ],
                  selected: _brightness,
                  onSelected: (Brightness value) =>
                      setState(() => _brightness = value),
                ),
                _buildSegmentedControl<PiPreset>(
                  options: const <(PiPreset, String)>[
                    (PiPreset.modern, 'Modern'),
                    (PiPreset.pixel, 'Pixel'),
                  ],
                  selected: _preset,
                  onSelected: (PiPreset value) =>
                      setState(() => _preset = value),
                ),
                _buildSegmentedControl<PiDensity>(
                  options: const <(PiDensity, String)>[
                    (PiDensity.compact, 'Compact'),
                    (PiDensity.standard, 'Default'),
                    (PiDensity.comfortable, 'Comfortable'),
                  ],
                  selected: _density,
                  onSelected: (PiDensity value) =>
                      setState(() => _density = value),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentedControl<T>({
    required List<(T, String)> options,
    required T selected,
    required ValueChanged<T> onSelected,
  }) {
    final PiTheme theme = context.piTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.bgSubtle,
        borderRadius: BorderRadius.circular(theme.radii.md),
        border: Border.all(
          color: theme.colors.border,
          width: theme.borders.thin,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final (T value, String label) in options)
              PiButton(
                label: label,
                size: PiButtonSize.sm,
                variant: selected == value
                    ? PiButtonVariant.primary
                    : PiButtonVariant.ghost,
                onPressed: () => onSelected(value),
              ),
          ],
        ),
      ),
    );
  }
}
