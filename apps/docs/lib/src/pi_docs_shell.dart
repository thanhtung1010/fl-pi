import 'dart:async';

import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

import 'pi_data_display_pages.dart';
import 'pi_data_entry_pages.dart';
import 'pi_docs_constants.dart';
import 'pi_docs_guides_pages.dart';
import 'pi_feedback_geo_pages.dart';
import 'pi_general_layout_pages.dart';
import 'pi_navigation_pages.dart';
import 'pi_standalone_pages.dart';

@immutable
class _PiDocsThemeState {
  const _PiDocsThemeState({
    required this.brightness,
    required this.preset,
    required this.density,
    required this.theme,
  });

  factory _PiDocsThemeState.create({
    required Brightness brightness,
    required PiPreset preset,
    required PiDensity density,
  }) {
    final PiTheme built = brightness == Brightness.dark
        ? PiTheme.dark(preset: preset, density: density)
        : PiTheme.light(preset: preset, density: density);
    return _PiDocsThemeState(
      brightness: brightness,
      preset: preset,
      density: density,
      theme: built,
    );
  }

  final Brightness brightness;
  final PiPreset preset;
  final PiDensity density;
  final PiTheme theme;
}

@immutable
class _PiDocsRouteState {
  const _PiDocsRouteState({
    required this.activePage,
    required this.lastDocsPage,
    required this.lastComponentPage,
  });

  final PiDocsPage activePage;
  final PiDocsPage lastDocsPage;
  final PiDocsPage lastComponentPage;

  PiDocsTab get activeTab => activePage.tab;
}

/// Responsive `@ng-pi`-parity docs shell with top-level `Docs` & `Components`
/// tabs, collapsible categorized sidebar, scoped ValueNotifier state for smooth
/// Flutter Web rendering, and global `Cmd+K` command palette across all 58 pages.
class PiDocsShell extends StatefulWidget {
  const PiDocsShell({super.key});

  @override
  State<PiDocsShell> createState() => _PiDocsShellState();
}

class _PiDocsShellState extends State<PiDocsShell> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final ValueNotifier<_PiDocsThemeState> _themeNotifier =
      ValueNotifier<_PiDocsThemeState>(
    _PiDocsThemeState.create(
      brightness: Brightness.light,
      preset: PiPreset.modern,
      density: PiDensity.standard,
    ),
  );
  final ValueNotifier<_PiDocsRouteState> _routeNotifier =
      ValueNotifier<_PiDocsRouteState>(
    const _PiDocsRouteState(
      activePage: PiDocsPage.overview,
      lastDocsPage: PiDocsPage.overview,
      lastComponentPage: PiDocsPage.button,
    ),
  );
  final ValueNotifier<bool> _mobileDrawerNotifier = ValueNotifier<bool>(false);
  final ScrollController _contentScrollController = ScrollController();
  bool _commandPaletteOpen = false;

  @override
  void dispose() {
    _themeNotifier.dispose();
    _routeNotifier.dispose();
    _mobileDrawerNotifier.dispose();
    _contentScrollController.dispose();
    super.dispose();
  }

  void _setBrightness(Brightness brightness) {
    final _PiDocsThemeState current = _themeNotifier.value;
    if (current.brightness == brightness) {
      return;
    }
    _themeNotifier.value = _PiDocsThemeState.create(
      brightness: brightness,
      preset: current.preset,
      density: current.density,
    );
  }

  void _setPreset(PiPreset preset) {
    final _PiDocsThemeState current = _themeNotifier.value;
    if (current.preset == preset) {
      return;
    }
    _themeNotifier.value = _PiDocsThemeState.create(
      brightness: current.brightness,
      preset: preset,
      density: current.density,
    );
  }

  void _setDensity(PiDensity density) {
    final _PiDocsThemeState current = _themeNotifier.value;
    if (current.density == density) {
      return;
    }
    _themeNotifier.value = _PiDocsThemeState.create(
      brightness: current.brightness,
      preset: current.preset,
      density: density,
    );
  }

  void _selectPage(PiDocsPage page) {
    final _PiDocsRouteState current = _routeNotifier.value;
    _routeNotifier.value = _PiDocsRouteState(
      activePage: page,
      lastDocsPage:
          page.tab == PiDocsTab.docs ? page : current.lastDocsPage,
      lastComponentPage: page.tab == PiDocsTab.components
          ? page
          : current.lastComponentPage,
    );
    _mobileDrawerNotifier.value = false;
    if (_contentScrollController.hasClients) {
      _contentScrollController.jumpTo(0);
    }
  }

  void _selectTab(PiDocsTab tab) {
    final _PiDocsRouteState current = _routeNotifier.value;
    if (current.activeTab == tab) {
      return;
    }
    final PiDocsPage target = tab == PiDocsTab.docs
        ? current.lastDocsPage
        : current.lastComponentPage;
    _selectPage(target);
  }

  List<PiCommandItem> _buildCommands() {
    final _PiDocsThemeState t = _themeNotifier.value;
    return <PiCommandItem>[
      for (final PiDocsPage page in PiDocsPage.values)
        PiCommandItem(
          id: 'page-${page.id}',
          label: page.title,
          description: page.keywords.isEmpty
              ? '${page.packageName} — ${page.subtitle}'
              : '${page.packageName} · ${page.keywords}',
          icon: page.icon,
          group: page.category.label,
          onSelect: () => _selectPage(page),
        ),
      PiCommandItem(
        id: 'toggle-brightness',
        label: t.brightness == Brightness.dark
            ? 'Switch to Light Mode'
            : 'Switch to Dark Mode',
        icon: t.brightness == Brightness.dark ? PiIcons.sun : PiIcons.moon,
        group: 'THEME ACTIONS',
        shortcut: '⌘L',
        onSelect: () => _setBrightness(
          t.brightness == Brightness.dark ? Brightness.light : Brightness.dark,
        ),
      ),
      PiCommandItem(
        id: 'toggle-preset',
        label: t.preset == PiPreset.modern
            ? 'Switch to Pixel Preset'
            : 'Switch to Modern Preset',
        icon: PiIcons.sparkles,
        group: 'THEME ACTIONS',
        shortcut: '⌘P',
        onSelect: () => _setPreset(
          t.preset == PiPreset.modern ? PiPreset.pixel : PiPreset.modern,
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
    return ValueListenableBuilder<_PiDocsThemeState>(
      valueListenable: _themeNotifier,
      builder: (
        BuildContext context,
        _PiDocsThemeState themeState,
        Widget? child,
      ) {
        final PiTheme theme = themeState.theme;
        return WidgetsApp(
          navigatorKey: _navigatorKey,
          title: PiDocsLayoutConstants.appTitle,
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
          builder: (BuildContext context, Widget? appChild) {
            return PiThemeScope(
              theme: theme,
              child: PiCommandShortcut(
                onTrigger: _openCommandPalette,
                child: DefaultTextStyle(
                  style: theme.typography.body.copyWith(
                    color: theme.colors.text,
                  ),
                  child: ColoredBox(
                    color: theme.colors.bg,
                    child: appChild ?? const SizedBox.shrink(),
                  ),
                ),
              ),
            );
          },
          home: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool isDesktop = constraints.maxWidth >=
                  PiDocsLayoutConstants.desktopBreakpoint;
              final bool isWideHeader = constraints.maxWidth >= 1060;
              final bool showHeaderPreset = constraints.maxWidth >= 560;
              return _buildBody(
                context: context,
                isDesktop: isDesktop,
                isWideHeader: isWideHeader,
                showHeaderPreset: showHeaderPreset,
                themeState: themeState,
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required bool isDesktop,
    required bool isWideHeader,
    required bool showHeaderPreset,
    required _PiDocsThemeState themeState,
  }) {
    final PiTheme theme = context.piTheme;

    final Widget mainArea = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _PiDocsHeaderBar(
          isDesktop: isDesktop,
          isWideHeader: isWideHeader,
          showHeaderPreset: showHeaderPreset,
          routeNotifier: _routeNotifier,
          themeState: themeState,
          onSelectTab: _selectTab,
          onBrandTap: () => _selectPage(PiDocsPage.overview),
          onToggleMenu: () =>
              _mobileDrawerNotifier.value = !_mobileDrawerNotifier.value,
          onOpenCommand: () => _openCommandPalette(context),
          onBrightnessChanged: _setBrightness,
          onPresetChanged: _setPreset,
          onDensityChanged: _setDensity,
        ),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (isDesktop)
                SizedBox(
                  width: PiDocsLayoutConstants.sidebarWidth,
                  child: _PiDocsSidebar(
                    isMobileDrawer: false,
                    routeNotifier: _routeNotifier,
                    themeState: themeState,
                    onSelectTab: _selectTab,
                    onSelectPage: _selectPage,
                    onOpenCommand: () => _openCommandPalette(context),
                    onPresetChanged: _setPreset,
                    onDensityChanged: _setDensity,
                  ),
                ),
              Expanded(
                child: ValueListenableBuilder<_PiDocsRouteState>(
                  valueListenable: _routeNotifier,
                  builder: (
                    BuildContext context,
                    _PiDocsRouteState routeState,
                    Widget? _,
                  ) {
                    return ListView(
                      controller: _contentScrollController,
                      padding: EdgeInsets.symmetric(
                        horizontal: isDesktop ? PiSpacing.xxl : PiSpacing.lg,
                        vertical: isDesktop ? PiSpacing.xl : PiSpacing.lg,
                      ),
                      children: <Widget>[
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: PiDocsLayoutConstants.maxContentWidth,
                            ),
                            child: _buildPage(
                              context: context,
                              page: routeState.activePage,
                              themeState: themeState,
                            ),
                          ),
                        ),
                        const SizedBox(height: PiSpacing.x48),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (isDesktop) {
      return SafeArea(child: mainArea);
    }

    return SafeArea(
      child: Stack(
        children: <Widget>[
          mainArea,
          ValueListenableBuilder<bool>(
            valueListenable: _mobileDrawerNotifier,
            builder: (BuildContext context, bool drawerOpen, Widget? _) {
              return Positioned.fill(
                child: IgnorePointer(
                  ignoring: !drawerOpen,
                  child: Stack(
                    children: <Widget>[
                      Positioned.fill(
                        child: AnimatedOpacity(
                          opacity: drawerOpen ? 1.0 : 0.0,
                          duration: theme.motion.normal,
                          curve: theme.motion.easeOut,
                          child: GestureDetector(
                            onTap: () => _mobileDrawerNotifier.value = false,
                            child: ColoredBox(color: theme.colors.scrim),
                          ),
                        ),
                      ),
                      AnimatedPositioned(
                        duration: theme.motion.normal,
                        curve: theme.motion.easeOut,
                        top: 0,
                        bottom: 0,
                        left: drawerOpen
                            ? 0
                            : -PiDocsLayoutConstants.sidebarWidth,
                        width: PiDocsLayoutConstants.sidebarWidth,
                        child: _PiDocsSidebar(
                          isMobileDrawer: true,
                          routeNotifier: _routeNotifier,
                          themeState: themeState,
                          onSelectTab: _selectTab,
                          onSelectPage: _selectPage,
                          onOpenCommand: () {
                            _mobileDrawerNotifier.value = false;
                            _openCommandPalette(context);
                          },
                          onPresetChanged: _setPreset,
                          onDensityChanged: _setDensity,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPage({
    required BuildContext context,
    required PiDocsPage page,
    required _PiDocsThemeState themeState,
  }) {
    return KeyedSubtree(
      key: ValueKey<PiDocsPage>(page),
      child: switch (page) {
        // Docs (5)
        PiDocsPage.overview => PiDocsOverviewPage(onNavigate: _selectPage),
        PiDocsPage.gettingStarted => const PiDocsGettingStartedPage(),
        PiDocsPage.themeDensity => PiDocsThemeDensityPage(
            brightness: themeState.brightness,
            preset: themeState.preset,
            density: themeState.density,
            onBrightnessChanged: _setBrightness,
            onPresetChanged: _setPreset,
            onDensityChanged: _setDensity,
          ),
        PiDocsPage.i18n => const PiDocsLocalizationPage(),
        PiDocsPage.changelog => const PiDocsChangelogPage(),
        // General (4)
        PiDocsPage.button => const PiButtonPage(),
        PiDocsPage.iconWidget => const PiIconPage(),
        PiDocsPage.typography => const PiTypographyPage(),
        PiDocsPage.floatButton => const PiFloatButtonPage(),
        // Layout (5)
        PiDocsPage.divider => const PiDividerPage(),
        PiDocsPage.flex => const PiFlexPage(),
        PiDocsPage.grid => const PiGridPage(),
        PiDocsPage.space => const PiSpacePage(),
        PiDocsPage.card => const PiCardPage(),
        // Navigation (6)
        PiDocsPage.tabs => const PiTabsPage(),
        PiDocsPage.breadcrumb => const PiBreadcrumbPage(),
        PiDocsPage.dropdown => const PiDropdownPage(),
        PiDocsPage.menu => const PiMenuPage(),
        PiDocsPage.pageHeader => const PiPageHeaderPage(),
        PiDocsPage.anchor => const PiAnchorPage(),
        // Data Entry (9)
        PiDocsPage.input => const PiInputPage(),
        PiDocsPage.textarea => const PiTextareaPage(),
        PiDocsPage.inputNumber => const PiInputNumberPage(),
        PiDocsPage.currencyInput => const PiCurrencyInputPage(),
        PiDocsPage.select => const PiSelectPage(),
        PiDocsPage.checkbox => const PiCheckboxPage(),
        PiDocsPage.radio => const PiRadioPage(),
        PiDocsPage.switchControl => const PiSwitchPage(),
        PiDocsPage.slider => const PiSliderPage(),
        // Data Display (9)
        PiDocsPage.avatar => const PiAvatarPage(),
        PiDocsPage.badgeWidget => const PiBadgePage(),
        PiDocsPage.tag => const PiTagPage(),
        PiDocsPage.tooltip => const PiTooltipPage(),
        PiDocsPage.popover => const PiPopoverPage(),
        PiDocsPage.collapse => const PiCollapsePage(),
        PiDocsPage.timeline => const PiTimelinePage(),
        PiDocsPage.table => const PiTablePage(),
        PiDocsPage.empty => const PiEmptyPage(),
        // Feedback (7)
        PiDocsPage.alert => const PiAlertPage(),
        PiDocsPage.toast => const PiToastPage(),
        PiDocsPage.dialog => const PiDialogPage(),
        PiDocsPage.drawer => const PiDrawerPage(),
        PiDocsPage.progress => const PiProgressPage(),
        PiDocsPage.popconfirm => const PiPopconfirmPage(),
        PiDocsPage.skeleton => const PiSkeletonPage(),
        // Geo (2)
        PiDocsPage.addressPicker => const PiAddressPickerPage(),
        PiDocsPage.geoPicker => const PiGeoPickerPage(),
        // Standalone (11)
        PiDocsPage.command => PiCommandPage(
            onOpenGlobalCommand: () => _openCommandPalette(context),
          ),
        PiDocsPage.editor => const PiEditorPage(),
        PiDocsPage.otpInput => const PiOtpInputPage(),
        PiDocsPage.rate => const PiRatePage(),
        PiDocsPage.transfer => const PiTransferPage(),
        PiDocsPage.qrCode => const PiQrCodePage(),
        PiDocsPage.calendar => const PiCalendarPage(),
        PiDocsPage.schedule => const PiSchedulePage(),
        PiDocsPage.tour => const PiTourPage(),
        PiDocsPage.watermark => const PiWatermarkPage(),
        PiDocsPage.calculator => const PiCalculatorPage(),
      },
    );
  }
}

class _PiDocsHeaderBar extends StatelessWidget {
  const _PiDocsHeaderBar({
    required this.isDesktop,
    required this.isWideHeader,
    required this.showHeaderPreset,
    required this.routeNotifier,
    required this.themeState,
    required this.onSelectTab,
    required this.onBrandTap,
    required this.onToggleMenu,
    required this.onOpenCommand,
    required this.onBrightnessChanged,
    required this.onPresetChanged,
    required this.onDensityChanged,
  });

  final bool isDesktop;
  final bool isWideHeader;
  final bool showHeaderPreset;
  final ValueNotifier<_PiDocsRouteState> routeNotifier;
  final _PiDocsThemeState themeState;
  final ValueChanged<PiDocsTab> onSelectTab;
  final VoidCallback onBrandTap;
  final VoidCallback onToggleMenu;
  final VoidCallback onOpenCommand;
  final ValueChanged<Brightness> onBrightnessChanged;
  final ValueChanged<PiPreset> onPresetChanged;
  final ValueChanged<PiDensity> onDensityChanged;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(
            bottom: BorderSide(
              color: c.border,
              width: theme.borders.thin,
            ),
          ),
        ),
        child: SizedBox(
          height: PiDocsLayoutConstants.headerHeight,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? PiSpacing.lg : PiSpacing.md,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                if (!isDesktop) ...<Widget>[
                  PiButton(
                    leadingIcon: const PiIcon(PiIcons.menu),
                    size: PiButtonSize.sm,
                    variant: PiButtonVariant.ghost,
                    semanticLabel: 'Open navigation menu',
                    onPressed: onToggleMenu,
                  ),
                  const SizedBox(width: PiSpacing.xs),
                ],
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onBrandTap,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.primary,
                            borderRadius:
                                BorderRadius.circular(theme.radii.md),
                            boxShadow: theme.isPixel
                                ? theme.shadows.sm
                                : const <BoxShadow>[],
                          ),
                          child: PiText(
                            'π',
                            variant: PiTextVariant.h3,
                            color: c.primaryFg,
                          ),
                        ),
                        const SizedBox(width: PiSpacing.sm),
                        const PiText(
                          'fl-pi',
                          variant: PiTextVariant.s1,
                          fontWeight: FontWeight.w700,
                        ),
                        if (isDesktop) ...<Widget>[
                          const SizedBox(width: PiSpacing.sm),
                          const PiBadge(
                            label: PiDocsLayoutConstants.appVersion,
                            variant: PiBadgeVariant.outline,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (isDesktop) ...<Widget>[
                  const SizedBox(width: PiSpacing.lg),
                  const PiDivider(
                    orientation: PiDividerOrientation.vertical,
                    verticalLength: 20,
                  ),
                  const SizedBox(width: PiSpacing.md),
                  ValueListenableBuilder<_PiDocsRouteState>(
                    valueListenable: routeNotifier,
                    builder: (
                      BuildContext context,
                      _PiDocsRouteState routeState,
                      Widget? _,
                    ) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (final PiDocsTab tab in PiDocsTab.values)
                            _PiHeaderTabButton(
                              tab: tab,
                              active: routeState.activeTab == tab,
                              onTap: () => onSelectTab(tab),
                            ),
                        ],
                      );
                    },
                  ),
                ],
                const Spacer(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    _PiHeaderCompactButton(
                      icon: PiIcons.search,
                      label: showHeaderPreset ? '⌘K' : null,
                      semanticLabel: 'Search commands',
                      onTap: onOpenCommand,
                    ),
                    if (isWideHeader) ...<Widget>[
                      const SizedBox(width: PiSpacing.sm),
                      _buildSegmented<PiDensity>(
                        context: context,
                        options: const <(PiDensity, String, PiIconData?)>[
                          (PiDensity.compact, 'Compact', null),
                          (PiDensity.standard, 'Default', null),
                          (PiDensity.comfortable, 'Comfortable', null),
                        ],
                        selected: themeState.density,
                        onSelected: onDensityChanged,
                      ),
                    ],
                    if (showHeaderPreset) ...<Widget>[
                      const SizedBox(width: PiSpacing.sm),
                      _buildSegmented<PiPreset>(
                        context: context,
                        options: const <(PiPreset, String, PiIconData?)>[
                          (PiPreset.modern, 'Modern', null),
                          (PiPreset.pixel, 'Pixel', null),
                        ],
                        selected: themeState.preset,
                        onSelected: onPresetChanged,
                      ),
                    ],
                    const SizedBox(width: PiSpacing.sm),
                    if (isDesktop)
                      _buildSegmented<Brightness>(
                        context: context,
                        options: const <(Brightness, String, PiIconData?)>[
                          (Brightness.light, 'Light', PiIcons.sun),
                          (Brightness.dark, 'Dark', PiIcons.moon),
                        ],
                        selected: themeState.brightness,
                        onSelected: onBrightnessChanged,
                      )
                    else
                      _PiHeaderCompactButton(
                        icon: themeState.brightness == Brightness.dark
                            ? PiIcons.sun
                            : PiIcons.moon,
                        semanticLabel: themeState.brightness == Brightness.dark
                            ? 'Switch to Light Mode'
                            : 'Switch to Dark Mode',
                        onTap: () => onBrightnessChanged(
                          themeState.brightness == Brightness.dark
                              ? Brightness.light
                              : Brightness.dark,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSegmented<T>({
    required BuildContext context,
    required List<(T, String, PiIconData?)> options,
    required T selected,
    required ValueChanged<T> onSelected,
  }) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSubtle,
        borderRadius: BorderRadius.circular(theme.radii.md),
        border: Border.all(
          color: theme.isPixel ? c.borderStrong : c.border,
          width: theme.borders.thin,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final (T value, String label, PiIconData? icon) in options)
              _PiHeaderSegmentItem(
                label: label,
                icon: icon,
                selected: selected == value,
                onTap: () => onSelected(value),
              ),
          ],
        ),
      ),
    );
  }
}

class _PiHeaderCompactButton extends StatefulWidget {
  const _PiHeaderCompactButton({
    required this.icon,
    this.label,
    this.semanticLabel,
    required this.onTap,
  });

  final PiIconData icon;
  final String? label;
  final String? semanticLabel;
  final VoidCallback onTap;

  @override
  State<_PiHeaderCompactButton> createState() => _PiHeaderCompactButtonState();
}

class _PiHeaderCompactButtonState extends State<_PiHeaderCompactButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    return Semantics(
      button: true,
      label: widget.semanticLabel ?? widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _hovered ? c.surfaceHover : c.bgSubtle,
              borderRadius: BorderRadius.circular(theme.radii.md),
              border: Border.all(
                color: _hovered
                    ? c.borderHover
                    : (theme.isPixel ? c.borderStrong : c.border),
                width: theme.borders.thin,
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.label != null ? 9 : 7,
                vertical: 6,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  PiIcon(widget.icon, size: 14, color: c.textSecondary),
                  if (widget.label != null) ...<Widget>[
                    const SizedBox(width: 5),
                    Text(
                      widget.label!,
                      textHeightBehavior: piNormalizedTextHeightBehavior,
                      style: theme.typography.code.copyWith(
                        fontSize: 11.5,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PiHeaderSegmentItem extends StatefulWidget {
  const _PiHeaderSegmentItem({
    required this.label,
    this.icon,
    required this.selected,
    this.centered = false,
    required this.onTap,
  });

  final String label;
  final PiIconData? icon;
  final bool selected;
  final bool centered;
  final VoidCallback onTap;

  @override
  State<_PiHeaderSegmentItem> createState() => _PiHeaderSegmentItemState();
}

class _PiHeaderSegmentItemState extends State<_PiHeaderSegmentItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final Color fg = widget.selected
        ? c.primary
        : (_hovered ? c.text : c.textSecondary);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: widget.selected
                ? c.surface
                : (_hovered ? c.surfaceHover : c.surface.withValues(alpha: 0)),
            borderRadius: BorderRadius.circular(theme.radii.sm),
            boxShadow: widget.selected ? theme.shadows.sm : const <BoxShadow>[],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: widget.centered ? 6 : 8,
              vertical: 5,
            ),
            child: Row(
              mainAxisSize:
                  widget.centered ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: widget.centered
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: <Widget>[
                if (widget.icon != null) ...<Widget>[
                  PiIcon(widget.icon!, size: 13, color: fg),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: piNormalizedTextHeightBehavior,
                    style: theme.typography.caption.copyWith(
                      fontSize: 12,
                      fontWeight:
                          widget.selected ? FontWeight.w600 : FontWeight.w500,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PiHeaderTabButton extends StatefulWidget {
  const _PiHeaderTabButton({
    required this.tab,
    required this.active,
    required this.onTap,
  });

  final PiDocsTab tab;
  final bool active;
  final VoidCallback onTap;

  @override
  State<_PiHeaderTabButton> createState() => _PiHeaderTabButtonState();
}

class _PiHeaderTabButtonState extends State<_PiHeaderTabButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final Color fg = widget.active
        ? c.primary
        : (_hovered ? c.text : c.textSecondary);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  PiIcon(widget.tab.icon, size: 15, color: fg),
                  const SizedBox(width: PiSpacing.sm),
                  Text(
                    widget.tab.label,
                    textHeightBehavior: piNormalizedTextHeightBehavior,
                    style: theme.typography.body.copyWith(
                      fontSize: 13.5,
                      fontWeight:
                          widget.active ? FontWeight.w600 : FontWeight.w500,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.active)
              Positioned(
                left: 8,
                right: 8,
                bottom: 0,
                child: Container(
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: c.primary,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(theme.isPixel ? 0 : 3),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

sealed class _PiSidebarRow {
  const _PiSidebarRow();
}

final class _PiSidebarCategoryRow extends _PiSidebarRow {
  const _PiSidebarCategoryRow({
    required this.category,
    required this.count,
    required this.collapsible,
    required this.expanded,
  });

  final PiDocsCategory category;
  final int count;
  final bool collapsible;
  final bool expanded;
}

final class _PiSidebarItemRow extends _PiSidebarRow {
  const _PiSidebarItemRow({required this.page});

  final PiDocsPage page;
}

class _PiDocsSidebar extends StatefulWidget {
  const _PiDocsSidebar({
    required this.isMobileDrawer,
    required this.routeNotifier,
    required this.themeState,
    required this.onSelectTab,
    required this.onSelectPage,
    required this.onOpenCommand,
    required this.onPresetChanged,
    required this.onDensityChanged,
  });

  final bool isMobileDrawer;
  final ValueNotifier<_PiDocsRouteState> routeNotifier;
  final _PiDocsThemeState themeState;
  final ValueChanged<PiDocsTab> onSelectTab;
  final ValueChanged<PiDocsPage> onSelectPage;
  final VoidCallback onOpenCommand;
  final ValueChanged<PiPreset> onPresetChanged;
  final ValueChanged<PiDensity> onDensityChanged;

  @override
  State<_PiDocsSidebar> createState() => _PiDocsSidebarState();
}

class _PiDocsSidebarState extends State<_PiDocsSidebar> {
  final ScrollController _scrollController = ScrollController();
  late Set<PiDocsCategory> _expandedCategories;

  @override
  void initState() {
    super.initState();
    _expandedCategories = PiDocsCategory.values
        .where((PiDocsCategory c) => c.tab == PiDocsTab.components)
        .toSet();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  bool get _allExpanded {
    final Iterable<PiDocsCategory> compCats = PiDocsCategory.values
        .where((PiDocsCategory c) => c.tab == PiDocsTab.components);
    return compCats.every(_expandedCategories.contains);
  }

  void _toggleAll() {
    setState(() {
      if (_allExpanded) {
        _expandedCategories = <PiDocsCategory>{
          widget.routeNotifier.value.activePage.category,
        };
      } else {
        _expandedCategories = PiDocsCategory.values
            .where((PiDocsCategory c) => c.tab == PiDocsTab.components)
            .toSet();
      }
    });
  }

  void _toggleCategory(PiDocsCategory category) {
    setState(() {
      if (_expandedCategories.contains(category)) {
        _expandedCategories.remove(category);
      } else {
        _expandedCategories.add(category);
      }
    });
  }

  List<_PiSidebarRow> _buildRows(PiDocsTab activeTab, PiDocsPage activePage) {
    final List<_PiSidebarRow> rows = <_PiSidebarRow>[];
    final List<PiDocsCategory> categories = PiDocsCategory.values
        .where((PiDocsCategory c) => c.tab == activeTab)
        .toList(growable: false);

    for (final PiDocsCategory category in categories) {
      final List<PiDocsPage> pages = PiDocsPage.values
          .where((PiDocsPage p) => p.category == category)
          .toList(growable: false);
      final bool collapsible = activeTab == PiDocsTab.components;
      final bool expanded = !collapsible ||
          _expandedCategories.contains(category) ||
          activePage.category == category;

      rows.add(
        _PiSidebarCategoryRow(
          category: category,
          count: pages.length,
          collapsible: collapsible,
          expanded: expanded,
        ),
      );

      if (expanded) {
        for (final PiDocsPage page in pages) {
          rows.add(_PiSidebarItemRow(page: page));
        }
      }
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(
            right: BorderSide(
              color: c.border,
              width: theme.borders.thin,
            ),
          ),
        ),
        child: ValueListenableBuilder<_PiDocsRouteState>(
          valueListenable: widget.routeNotifier,
          builder: (
            BuildContext context,
            _PiDocsRouteState routeState,
            Widget? _,
          ) {
            final PiDocsTab activeTab = routeState.activeTab;
            final List<_PiSidebarRow> rows =
                _buildRows(activeTab, routeState.activePage);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (widget.isMobileDrawer) ...<Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      PiSpacing.md,
                      PiSpacing.md,
                      PiSpacing.md,
                      PiSpacing.sm,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.bgSubtle,
                            borderRadius: BorderRadius.circular(theme.radii.md),
                            border: Border.all(
                              color: c.border,
                              width: theme.borders.thin,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: Row(
                              children: <Widget>[
                                for (final PiDocsTab tab in PiDocsTab.values)
                                  Expanded(
                                    child: _PiHeaderSegmentItem(
                                      label: tab.label,
                                      icon: tab.icon,
                                      selected: activeTab == tab,
                                      centered: true,
                                      onTap: () => widget.onSelectTab(tab),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: PiSpacing.sm),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.bgSubtle,
                            borderRadius: BorderRadius.circular(theme.radii.md),
                            border: Border.all(
                              color: c.border,
                              width: theme.borders.thin,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: Row(
                              children: <Widget>[
                                for (final PiPreset p in PiPreset.values)
                                  Expanded(
                                    child: _PiHeaderSegmentItem(
                                      label: p.label,
                                      selected: widget.themeState.preset == p,
                                      centered: true,
                                      onTap: () => widget.onPresetChanged(p),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: PiSpacing.xs),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.bgSubtle,
                            borderRadius: BorderRadius.circular(theme.radii.md),
                            border: Border.all(
                              color: c.border,
                              width: theme.borders.thin,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: Row(
                              children: <Widget>[
                                for (final PiDensity d in PiDensity.values)
                                  Expanded(
                                    child: _PiHeaderSegmentItem(
                                      label: d == PiDensity.comfortable
                                          ? 'Comfy'
                                          : d.label,
                                      selected: widget.themeState.density == d,
                                      centered: true,
                                      onTap: () => widget.onDensityChanged(d),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PiDivider(),
                ],
                if (activeTab == PiDocsTab.components)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      PiSpacing.md,
                      PiSpacing.md,
                      PiSpacing.sm,
                      PiSpacing.xs,
                    ),
                    child: Row(
                      children: <Widget>[
                        const Expanded(
                          child: PiText(
                            'COMPONENTS (53)',
                            variant: PiTextVariant.caption,
                            tone: PiTextTone.muted,
                            fontWeight: FontWeight.w700,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: PiSpacing.xs),
                        _PiHeaderCompactButton(
                          icon: PiIcons.chevronsUpDown,
                          semanticLabel: _allExpanded
                              ? 'Collapse all categories'
                              : 'Expand all categories',
                          onTap: _toggleAll,
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(
                      PiSpacing.sm,
                      PiSpacing.xs,
                      PiSpacing.sm,
                      PiSpacing.lg,
                    ),
                    itemCount: rows.length,
                    itemBuilder: (BuildContext context, int index) {
                      final _PiSidebarRow row = rows[index];
                      return switch (row) {
                        _PiSidebarCategoryRow() => _PiSidebarCategoryHeader(
                            category: row.category,
                            count: row.count,
                            collapsible: row.collapsible,
                            expanded: row.expanded,
                            onToggle: row.collapsible
                                ? () => _toggleCategory(row.category)
                                : null,
                          ),
                        _PiSidebarItemRow() => _PiSidebarNavItem(
                            page: row.page,
                            selected: routeState.activePage == row.page,
                            onTap: () => widget.onSelectPage(row.page),
                          ),
                      };
                    },
                  ),
                ),
                const PiDivider(),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: PiSpacing.md,
                    vertical: PiSpacing.sm,
                  ),
                  child: Row(
                    children: <Widget>[
                      PiIcon(PiIcons.sparkles, size: 13, color: c.primary),
                      const SizedBox(width: PiSpacing.xs),
                      Expanded(
                        child: PiText(
                          '${widget.themeState.preset.label} · ${widget.themeState.density.label}',
                          variant: PiTextVariant.caption,
                          tone: PiTextTone.muted,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const PiBadge(
                        label: '17 pkgs',
                        variant: PiBadgeVariant.outline,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PiSidebarCategoryHeader extends StatelessWidget {
  const _PiSidebarCategoryHeader({
    required this.category,
    required this.count,
    required this.collapsible,
    required this.expanded,
    required this.onToggle,
  });

  final PiDocsCategory category;
  final int count;
  final bool collapsible;
  final bool expanded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    final Widget headerRow = Padding(
      padding: const EdgeInsets.fromLTRB(
        PiSpacing.sm,
        PiSpacing.md,
        PiSpacing.xs,
        PiSpacing.xs,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              category.label,
              textHeightBehavior: piNormalizedTextHeightBehavior,
              style: theme.typography.caption.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: c.textMuted,
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.bgSubtle,
              borderRadius: BorderRadius.circular(
                theme.isPixel ? 0 : theme.radii.full,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text(
                '$count',
                textHeightBehavior: piNormalizedTextHeightBehavior,
                style: theme.typography.code.copyWith(
                  fontSize: 10,
                  height: 1.0,
                  color: c.textMuted,
                ),
              ),
            ),
          ),
          if (collapsible) ...<Widget>[
            const SizedBox(width: 4),
            AnimatedRotation(
              duration: theme.motion.fast,
              curve: theme.motion.easeOut,
              turns: expanded ? 0.25 : 0.0,
              child: PiIcon(
                PiIcons.chevronRight,
                size: 13,
                color: c.textMuted,
              ),
            ),
          ],
        ],
      ),
    );

    if (!collapsible || onToggle == null) {
      return headerRow;
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onToggle,
        child: headerRow,
      ),
    );
  }
}

/// Isolated sidebar item widget with an explicit 9px gap between the active
/// vertical bar (`|`) and the `PiIcon`, wrapped in [RepaintBoundary].
class _PiSidebarNavItem extends StatefulWidget {
  const _PiSidebarNavItem({
    required this.page,
    required this.selected,
    required this.onTap,
  });

  final PiDocsPage page;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_PiSidebarNavItem> createState() => _PiSidebarNavItemState();
}

class _PiSidebarNavItemState extends State<_PiSidebarNavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final bool selected = widget.selected;

    final Color bg = selected
        ? c.bgSelected
        : (_hovered ? c.surfaceHover : c.surface.withValues(alpha: 0));
    final Color fg = selected ? c.primary : (_hovered ? c.text : c.textSecondary);

    return RepaintBoundary(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(theme.radii.md),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: PiSpacing.sm,
                vertical: 7,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: PiDocsLayoutConstants.indicatorWidth,
                    height: 18,
                    decoration: BoxDecoration(
                      color: selected
                          ? c.primary
                          : c.primary.withValues(alpha: 0),
                      borderRadius: BorderRadius.circular(theme.radii.full),
                    ),
                  ),
                  const SizedBox(
                    width: PiDocsLayoutConstants.indicatorIconGap,
                  ),
                  PiIcon(widget.page.icon, size: 15, color: fg),
                  const SizedBox(width: PiSpacing.sm),
                  Expanded(
                    child: Text(
                      widget.page.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: piNormalizedTextHeightBehavior,
                      style: theme.typography.body.copyWith(
                        fontSize: 13,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500,
                        color: fg,
                      ),
                    ),
                  ),
                  if (widget.page.badge != null) ...<Widget>[
                    const SizedBox(width: PiSpacing.xs),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: selected ? c.primary : c.bgSubtle,
                        borderRadius: BorderRadius.circular(theme.radii.sm),
                        border: Border.all(
                          color: selected ? c.primary : c.border,
                          width: theme.borders.thin,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        child: Text(
                          widget.page.badge!,
                          textHeightBehavior: piNormalizedTextHeightBehavior,
                          style: theme.typography.code.copyWith(
                            fontSize: 10,
                            height: 1.0,
                            color: selected ? c.primaryFg : c.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
