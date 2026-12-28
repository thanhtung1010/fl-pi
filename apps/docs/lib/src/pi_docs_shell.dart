import 'dart:async';

import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

import 'pi_components_view.dart';
import 'pi_data_display_view.dart';
import 'pi_data_entry_view.dart';
import 'pi_docs_constants.dart';
import 'pi_feedback_view.dart';
import 'pi_geo_view.dart';
import 'pi_navigation_view.dart';
import 'pi_standalone_views.dart';
import 'pi_tokens_view.dart';

/// Responsive docs shell with categorized sidebar navigation, global `Cmd+K`
/// command palette shortcut, and a live Theme Bar (Light/Dark, Modern/Pixel,
/// Compact/Default/Comfortable).
class PiDocsShell extends StatefulWidget {
  const PiDocsShell({super.key});

  @override
  State<PiDocsShell> createState() => _PiDocsShellState();
}

class _PiDocsShellState extends State<PiDocsShell> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  Brightness _brightness = Brightness.light;
  PiPreset _preset = PiPreset.modern;
  PiDensity _density = PiDensity.standard;
  PiDocsSection _section = PiDocsSection.foundations;
  bool _mobileDrawerOpen = false;
  bool _commandPaletteOpen = false;

  PiTheme get _activeTheme => _brightness == Brightness.dark
      ? PiTheme.dark(preset: _preset, density: _density)
      : PiTheme.light(preset: _preset, density: _density);

  void _selectSectionById(String id) {
    final PiDocsSection match = PiDocsSection.values.firstWhere(
      (PiDocsSection s) => s.id == id,
      orElse: () => PiDocsSection.foundations,
    );
    setState(() {
      _section = match;
      _mobileDrawerOpen = false;
    });
  }

  List<PiCommandItem> _buildCommands() {
    return <PiCommandItem>[
      for (final PiDocsSection s in PiDocsSection.values)
        PiCommandItem(
          id: 'nav-${s.id}',
          label: s.title,
          description: s.subtitle,
          icon: s.icon,
          group: s.isStandalone ? 'Standalone Packages' : 'Core Packages',
          onSelect: () => _selectSectionById(s.id),
        ),
      PiCommandItem(
        id: 'toggle-brightness',
        label: _brightness == Brightness.dark
            ? 'Switch to Light Mode'
            : 'Switch to Dark Mode',
        icon: _brightness == Brightness.dark ? PiIcons.sun : PiIcons.moon,
        group: 'Theme Actions',
        shortcut: '⌘L',
        onSelect: () => setState(
          () => _brightness = _brightness == Brightness.dark
              ? Brightness.light
              : Brightness.dark,
        ),
      ),
      PiCommandItem(
        id: 'toggle-preset',
        label: _preset == PiPreset.modern
            ? 'Switch to Pixel Preset'
            : 'Switch to Modern Preset',
        icon: PiIcons.sparkles,
        group: 'Theme Actions',
        shortcut: '⌘P',
        onSelect: () => setState(
          () => _preset =
              _preset == PiPreset.modern ? PiPreset.pixel : PiPreset.modern,
        ),
      ),
    ];
  }

  void _openCommandPalette([BuildContext? triggerContext]) {
    if (_commandPaletteOpen) {
      return;
    }
    final BuildContext? ctx = triggerContext ?? _navigatorKey.currentContext;
    if (ctx == null) {
      return;
    }
    _commandPaletteOpen = true;
    unawaited(
      showPiCommandPalette(
        context: ctx,
        items: _buildCommands(),
      ).whenComplete(() {
        _commandPaletteOpen = false;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = _activeTheme;

    return WidgetsApp(
      navigatorKey: _navigatorKey,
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
          child: PiCommandShortcut(
            onTrigger: _openCommandPalette,
            child: DefaultTextStyle(
              style: theme.typography.body.copyWith(color: theme.colors.text),
              child: ColoredBox(
                color: theme.colors.bg,
                child: child ?? const SizedBox.shrink(),
              ),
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
            padding: EdgeInsets.all(isDesktop ? PiSpacing.xl : PiSpacing.lg),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: PiDocsLayoutConstants.maxContentWidth,
                ),
                child: switch (_section) {
                  PiDocsSection.foundations => const PiTokensView(),
                  PiDocsSection.base => const PiComponentsView(),
                  PiDocsSection.navigation => const PiNavigationView(),
                  PiDocsSection.dataEntry => const PiDataEntryView(),
                  PiDocsSection.dataDisplay => const PiDataDisplayView(),
                  PiDocsSection.feedback => const PiFeedbackView(),
                  PiDocsSection.geo => const PiGeoView(),
                  PiDocsSection.command => PiCommandView(
                      onOpenGlobalCommand: () => _openCommandPalette(context),
                    ),
                  PiDocsSection.editor => const PiEditorView(),
                  PiDocsSection.otpInput => const PiOtpInputView(),
                  PiDocsSection.rate => const PiRateView(),
                  PiDocsSection.transfer => const PiTransferView(),
                  PiDocsSection.qr => const PiQrView(),
                  PiDocsSection.calendar => const PiCalendarView(),
                  PiDocsSection.schedule => const PiScheduleDocsView(),
                  PiDocsSection.tour => const PiTourView(),
                  PiDocsSection.watermark => const PiWatermarkView(),
                  PiDocsSection.calculator => const PiCalculatorView(),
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
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !_mobileDrawerOpen,
              child: AnimatedOpacity(
                opacity: _mobileDrawerOpen ? 1.0 : 0.0,
                duration: theme.motion.normal,
                curve: theme.motion.easeOut,
                child: GestureDetector(
                  onTap: () => setState(() => _mobileDrawerOpen = false),
                  child: ColoredBox(color: theme.colors.scrim),
                ),
              ),
            ),
          ),
          AnimatedPositioned(
            duration: theme.motion.normal,
            curve: theme.motion.easeOut,
            top: 0,
            bottom: 0,
            left: _mobileDrawerOpen ? 0 : -PiDocsLayoutConstants.sidebarWidth,
            width: PiDocsLayoutConstants.sidebarWidth,
            child: IgnorePointer(
              ignoring: !_mobileDrawerOpen,
              child: _buildSidebar(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette colors = theme.colors;

    final List<PiMenuItem> coreNavItems = PiDocsSection.values
        .where((PiDocsSection s) => !s.isStandalone)
        .map(
          (PiDocsSection s) => PiMenuItem(
            id: s.id,
            label: s.title,
            icon: s.icon,
          ),
        )
        .toList(growable: false);

    final List<PiMenuItem> standaloneNavItems = PiDocsSection.values
        .where((PiDocsSection s) => s.isStandalone)
        .map(
          (PiDocsSection s) => PiMenuItem(
            id: s.id,
            label: s.title,
            icon: s.icon,
          ),
        )
        .toList(growable: false);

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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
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
                        '17 Packages',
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
            const SizedBox(height: PiSpacing.md),
            PiButton(
              label: 'Search ⌘K',
              expanded: true,
              size: PiButtonSize.sm,
              variant: PiButtonVariant.outline,
              leadingIcon: const PiIcon(PiIcons.search),
              onPressed: () => _openCommandPalette(context),
            ),
            const SizedBox(height: PiSpacing.md),
            const PiDivider(),
            const SizedBox(height: PiSpacing.md),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const PiText(
                      'CORE PACKAGES',
                      variant: PiTextVariant.caption,
                      tone: PiTextTone.muted,
                    ),
                    const SizedBox(height: PiSpacing.xs),
                    PiMenu(
                      items: coreNavItems,
                      selectedId: _section.id,
                      expandedWidth: PiDocsLayoutConstants.sidebarWidth - 32,
                      bordered: false,
                      onSelect: _selectSectionById,
                    ),
                    const SizedBox(height: PiSpacing.md),
                    const PiText(
                      'STANDALONE (11)',
                      variant: PiTextVariant.caption,
                      tone: PiTextTone.muted,
                    ),
                    const SizedBox(height: PiSpacing.xs),
                    PiMenu(
                      items: standaloneNavItems,
                      selectedId: _section.id,
                      expandedWidth: PiDocsLayoutConstants.sidebarWidth - 32,
                      bordered: false,
                      onSelect: _selectSectionById,
                    ),
                  ],
                ),
              ),
            ),
            const PiDivider(),
            const SizedBox(height: PiSpacing.md),
            PiSpace(
              gap: 1.5,
              children: <Widget>[
                PiIcon(PiIcons.sparkles, size: 13, color: colors.primary),
                Expanded(
                  child: PiText(
                    '${_preset.label} · ${_density.label}',
                    variant: PiTextVariant.caption,
                    tone: PiTextTone.muted,
                  ),
                ),
              ],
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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                if (!isDesktop) ...<Widget>[
                  PiButton(
                    leadingIcon: const PiIcon(PiIcons.menu),
                    label: 'Menu',
                    size: PiButtonSize.sm,
                    variant: PiButtonVariant.outline,
                    onPressed: () =>
                        setState(() => _mobileDrawerOpen = !_mobileDrawerOpen),
                  ),
                  const SizedBox(width: PiSpacing.md),
                ],
                PiIcon(_section.icon, size: 18, color: colors.primary),
                const SizedBox(width: PiSpacing.sm),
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
                PiButton(
                  label: '⌘K',
                  size: PiButtonSize.sm,
                  variant: PiButtonVariant.outline,
                  leadingIcon: const PiIcon(PiIcons.search),
                  onPressed: () => _openCommandPalette(context),
                ),
                _buildSegmentedControl<Brightness>(
                  context: context,
                  options: const <(Brightness, String, PiIconData?)>[
                    (Brightness.light, 'Light', PiIcons.sun),
                    (Brightness.dark, 'Dark', PiIcons.moon),
                  ],
                  selected: _brightness,
                  onSelected: (Brightness value) =>
                      setState(() => _brightness = value),
                ),
                _buildSegmentedControl<PiPreset>(
                  context: context,
                  options: const <(PiPreset, String, PiIconData?)>[
                    (PiPreset.modern, 'Modern', null),
                    (PiPreset.pixel, 'Pixel', null),
                  ],
                  selected: _preset,
                  onSelected: (PiPreset value) =>
                      setState(() => _preset = value),
                ),
                _buildSegmentedControl<PiDensity>(
                  context: context,
                  options: const <(PiDensity, String, PiIconData?)>[
                    (PiDensity.compact, 'Compact', null),
                    (PiDensity.standard, 'Default', null),
                    (PiDensity.comfortable, 'Comfortable', null),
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
    required BuildContext context,
    required List<(T, String, PiIconData?)> options,
    required T selected,
    required ValueChanged<T> onSelected,
  }) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette colors = theme.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bgSubtle,
        borderRadius: BorderRadius.circular(theme.radii.md),
        border: Border.all(
          color: theme.isPixel ? colors.borderStrong : colors.border,
          width: theme.borders.thin,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final (T value, String label, PiIconData? icon) in options)
              PiButton(
                label: label,
                leadingIcon: icon != null ? PiIcon(icon) : null,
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
