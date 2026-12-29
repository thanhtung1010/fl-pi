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
    required this.lastWidgetPage,
  });

  final PiDocsPage activePage;
  final PiDocsPage lastDocsPage;
  final PiDocsPage lastWidgetPage;

  PiDocsTab get activeTab => activePage.tab;
}

/// Responsive `@ng-pi`-parity docs shell with left `☰` sidebar collapse toggle,
/// right-aligned `Search (⌘K)` + `Docs | Widgets` tabs + `⚙` Settings popover,
/// `PiMenu` categorized sidebar, and global `Cmd+K` command palette across all
/// 56 pages.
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
      lastWidgetPage: PiDocsPage.button,
    ),
  );
  final ValueNotifier<bool> _mobileDrawerNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _desktopCollapsedNotifier =
      ValueNotifier<bool>(false);
  final ValueNotifier<bool> _settingsOpenNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<Set<String>> _expandedCategoriesNotifier =
      ValueNotifier<Set<String>>(
    PiDocsCategory.values
        .where((PiDocsCategory c) => c.tab == PiDocsTab.widgets)
        .map((PiDocsCategory c) => c.name)
        .toSet(),
  );
  final ScrollController _contentScrollController = ScrollController();
  bool _commandPaletteOpen = false;

  late final Map<String, PiDocsPage> _pagesById = <String, PiDocsPage>{
    for (final PiDocsPage page in PiDocsPage.values) page.id: page,
  };

  @override
  void dispose() {
    _themeNotifier.dispose();
    _routeNotifier.dispose();
    _mobileDrawerNotifier.dispose();
    _desktopCollapsedNotifier.dispose();
    _settingsOpenNotifier.dispose();
    _expandedCategoriesNotifier.dispose();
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

  void _resetThemeDefaults() {
    _themeNotifier.value = _PiDocsThemeState.create(
      brightness: Brightness.light,
      preset: PiPreset.modern,
      density: PiDensity.standard,
    );
  }

  void _selectPage(PiDocsPage page) {
    final _PiDocsRouteState current = _routeNotifier.value;
    _routeNotifier.value = _PiDocsRouteState(
      activePage: page,
      lastDocsPage: page.tab == PiDocsTab.docs ? page : current.lastDocsPage,
      lastWidgetPage:
          page.tab == PiDocsTab.widgets ? page : current.lastWidgetPage,
    );
    if (page.tab == PiDocsTab.widgets &&
        !_expandedCategoriesNotifier.value.contains(page.category.name)) {
      _expandedCategoriesNotifier.value = Set<String>.from(
        _expandedCategoriesNotifier.value,
      )..add(page.category.name);
    }
    _mobileDrawerNotifier.value = false;
    if (_contentScrollController.hasClients) {
      _contentScrollController.jumpTo(0);
    }
  }

  void _selectPageById(String id) {
    final PiDocsPage? page = _pagesById[id];
    if (page != null) {
      _selectPage(page);
    }
  }

  void _selectTab(PiDocsTab tab) {
    final _PiDocsRouteState current = _routeNotifier.value;
    if (current.activeTab == tab) {
      return;
    }
    final PiDocsPage target =
        tab == PiDocsTab.docs ? current.lastDocsPage : current.lastWidgetPage;
    _selectPage(target);
  }

  void _toggleNavigation({required bool isDesktop}) {
    if (isDesktop) {
      _desktopCollapsedNotifier.value = !_desktopCollapsedNotifier.value;
    } else {
      _mobileDrawerNotifier.value = !_mobileDrawerNotifier.value;
    }
  }

  void _handleCollapsedParentTap(PiMenuItem item) {
    _desktopCollapsedNotifier.value = false;
    if (!_expandedCategoriesNotifier.value.contains(item.id)) {
      _expandedCategoriesNotifier.value = Set<String>.from(
        _expandedCategoriesNotifier.value,
      )..add(item.id);
    }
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
        group: 'Theme Actions',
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
        group: 'Theme Actions',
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
    _settingsOpenNotifier.value = false;
    final BuildContext? ctx = triggerContext ?? _navigatorKey.currentContext;
    if (ctx == null) {
      return;
    }
    _commandPaletteOpen = true;
    unawaited(
      showPiCommandPalette(
        context: ctx,
        items: _buildCommands(),
        placeholder: PiDocsLayoutConstants.searchPlaceholder,
        emptyText: 'No matching docs or widgets found',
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
              final bool isWideHeader = constraints.maxWidth >=
                  PiDocsLayoutConstants.wideHeaderBreakpoint;
              final bool showVersionTag = constraints.maxWidth >= 560;
              return _buildBody(
                context: context,
                isDesktop: isDesktop,
                isWideHeader: isWideHeader,
                showVersionTag: showVersionTag,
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
    required bool showVersionTag,
    required _PiDocsThemeState themeState,
  }) {
    final PiTheme theme = context.piTheme;

    final Widget mainArea = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _PiDocsHeaderBar(
          isDesktop: isDesktop,
          isWideHeader: isWideHeader,
          showVersionTag: showVersionTag,
          routeNotifier: _routeNotifier,
          settingsOpenNotifier: _settingsOpenNotifier,
          themeState: themeState,
          onSelectTab: _selectTab,
          onBrandTap: () => _selectPage(PiDocsPage.overview),
          onToggleMenu: () => _toggleNavigation(isDesktop: isDesktop),
          onOpenCommand: () => _openCommandPalette(context),
          onBrightnessChanged: _setBrightness,
          onPresetChanged: _setPreset,
          onDensityChanged: _setDensity,
          onResetTheme: _resetThemeDefaults,
        ),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (isDesktop)
                ValueListenableBuilder<bool>(
                  valueListenable: _desktopCollapsedNotifier,
                  builder: (BuildContext context, bool collapsed, Widget? _) {
                    return AnimatedContainer(
                      duration: theme.motion.normal,
                      curve: theme.motion.easeOut,
                      width: collapsed
                          ? PiDocsLayoutConstants.collapsedSidebarWidth
                          : PiDocsLayoutConstants.sidebarWidth,
                      child: _PiDocsSidebar(
                        isMobileDrawer: false,
                        collapsed: collapsed,
                        routeNotifier: _routeNotifier,
                        expandedCategoriesNotifier: _expandedCategoriesNotifier,
                        onSelectTab: _selectTab,
                        onSelectPageId: _selectPageById,
                        onCollapsedParentTap: _handleCollapsedParentTap,
                      ),
                    );
                  },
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
                        horizontal: isDesktop ? PiSpacing.x48 : PiSpacing.x20,
                        vertical: isDesktop ? 36 : PiSpacing.xl,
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
                        const SizedBox(height: PiSpacing.x64),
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
                          collapsed: false,
                          routeNotifier: _routeNotifier,
                          expandedCategoriesNotifier:
                              _expandedCategoriesNotifier,
                          onSelectTab: _selectTab,
                          onSelectPageId: _selectPageById,
                          onCollapsedParentTap: _handleCollapsedParentTap,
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
        // Data Entry (12)
        PiDocsPage.input => const PiInputPage(),
        PiDocsPage.textarea => const PiTextareaPage(),
        PiDocsPage.inputNumber => const PiInputNumberPage(),
        PiDocsPage.currencyInput => const PiCurrencyInputPage(),
        PiDocsPage.select => const PiSelectPage(),
        PiDocsPage.checkbox => const PiCheckboxPage(),
        PiDocsPage.radio => const PiRadioPage(),
        PiDocsPage.switchControl => const PiSwitchPage(),
        PiDocsPage.slider => const PiSliderPage(),
        PiDocsPage.editor => const PiEditorPage(),
        PiDocsPage.otpInput => const PiOtpInputPage(),
        PiDocsPage.rate => const PiRatePage(),
        // Data Display (12)
        PiDocsPage.avatar => const PiAvatarPage(),
        PiDocsPage.badgeWidget => const PiBadgePage(),
        PiDocsPage.tag => const PiTagPage(),
        PiDocsPage.tooltip => const PiTooltipPage(),
        PiDocsPage.popover => const PiPopoverPage(),
        PiDocsPage.collapse => const PiCollapsePage(),
        PiDocsPage.timeline => const PiTimelinePage(),
        PiDocsPage.table => const PiTablePage(),
        PiDocsPage.empty => const PiEmptyPage(),
        PiDocsPage.qrCode => const PiQrCodePage(),
        PiDocsPage.schedule => const PiSchedulePage(),
        PiDocsPage.watermark => const PiWatermarkPage(),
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
        // Standalone (3)
        PiDocsPage.command => PiCommandPage(
            onOpenGlobalCommand: () => _openCommandPalette(context),
          ),
        PiDocsPage.transfer => const PiTransferPage(),
        PiDocsPage.tour => const PiTourPage(),
      },
    );
  }
}

/// Top navigation bar laid out as:
/// `[ Brand ] ... [ Search ⌘K ] | [ Docs | Widgets ] | [ ⚙ ]`
class _PiDocsHeaderBar extends StatelessWidget {
  const _PiDocsHeaderBar({
    required this.isDesktop,
    required this.isWideHeader,
    required this.showVersionTag,
    required this.routeNotifier,
    required this.settingsOpenNotifier,
    required this.themeState,
    required this.onSelectTab,
    required this.onBrandTap,
    required this.onToggleMenu,
    required this.onOpenCommand,
    required this.onBrightnessChanged,
    required this.onPresetChanged,
    required this.onDensityChanged,
    required this.onResetTheme,
  });

  final bool isDesktop;
  final bool isWideHeader;
  final bool showVersionTag;
  final ValueNotifier<_PiDocsRouteState> routeNotifier;
  final ValueNotifier<bool> settingsOpenNotifier;
  final _PiDocsThemeState themeState;
  final ValueChanged<PiDocsTab> onSelectTab;
  final VoidCallback onBrandTap;
  final VoidCallback onToggleMenu;
  final VoidCallback onOpenCommand;
  final ValueChanged<Brightness> onBrightnessChanged;
  final ValueChanged<PiPreset> onPresetChanged;
  final ValueChanged<PiDensity> onDensityChanged;
  final VoidCallback onResetTheme;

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
              horizontal: isDesktop ? PiSpacing.xl : PiSpacing.md,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                // Far-left ☰ sidebar collapse / mobile drawer toggle
                PiButton(
                  leadingIcon: const PiIcon(PiIcons.menu),
                  size: PiButtonSize.sm,
                  variant: PiButtonVariant.ghost,
                  semanticLabel: 'Toggle navigation menu',
                  onPressed: onToggleMenu,
                ),
                const SizedBox(width: PiSpacing.sm),
                // Brand logo + title + version tag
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
                        if (showVersionTag) ...<Widget>[
                          const SizedBox(width: PiSpacing.sm),
                          const PiTag(
                            label: PiDocsLayoutConstants.appVersion,
                            variant: PiTagVariant.primary,
                            size: PiTagSize.sm,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                // Right header: [ Search ⌘K ] | [ Docs | Widgets ] | [ ⚙ ]
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    PiButton(
                      variant: PiButtonVariant.outline,
                      size: PiButtonSize.sm,
                      leadingIcon: const PiIcon(PiIcons.search),
                      semanticLabel: PiDocsLayoutConstants.searchPlaceholder,
                      onPressed: onOpenCommand,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (isWideHeader) ...<Widget>[
                            Text(
                              'Search',
                              textHeightBehavior:
                                  piNormalizedTextHeightBehavior,
                              style: theme.typography.body.copyWith(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: c.textSecondary,
                              ),
                            ),
                            const SizedBox(width: PiSpacing.sm),
                          ],
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: c.bgSubtle,
                              borderRadius:
                                  BorderRadius.circular(theme.radii.xs),
                              border: Border.all(
                                color: c.borderStrong,
                                width: theme.borders.thin,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              child: Text(
                                '⌘K',
                                textHeightBehavior:
                                    piNormalizedTextHeightBehavior,
                                style: theme.typography.code.copyWith(
                                  fontSize: 10.5,
                                  height: 1.0,
                                  fontWeight: FontWeight.w600,
                                  color: c.textMuted,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isDesktop) ...<Widget>[
                      const SizedBox(width: PiSpacing.sm),
                      const PiDivider(
                        orientation: PiDividerOrientation.vertical,
                        verticalLength: 20,
                      ),
                      const SizedBox(width: PiSpacing.xs),
                      ValueListenableBuilder<_PiDocsRouteState>(
                        valueListenable: routeNotifier,
                        builder: (
                          BuildContext context,
                          _PiDocsRouteState routeState,
                          Widget? _,
                        ) {
                          return PiTabs(
                            variant: PiTabsVariant.underline,
                            size: PiTabsSize.md,
                            showTrackBorder: false,
                            activeId: routeState.activeTab.name,
                            onChanged: (String id) {
                              final PiDocsTab tab = id == PiDocsTab.docs.name
                                  ? PiDocsTab.docs
                                  : PiDocsTab.widgets;
                              onSelectTab(tab);
                            },
                            items: <PiTabItem>[
                              for (final PiDocsTab tab in PiDocsTab.values)
                                PiTabItem(
                                  id: tab.name,
                                  label: tab.label,
                                  icon: tab.icon,
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                    const SizedBox(width: PiSpacing.sm),
                    const PiDivider(
                      orientation: PiDividerOrientation.vertical,
                      verticalLength: 20,
                    ),
                    const SizedBox(width: PiSpacing.sm),
                    ValueListenableBuilder<bool>(
                      valueListenable: settingsOpenNotifier,
                      builder: (
                        BuildContext context,
                        bool settingsOpen,
                        Widget? _,
                      ) {
                        return PiPopover(
                          placement: PiOverlayPlacement.bottomEnd,
                          title: 'Settings',
                          width: 292,
                          open: settingsOpen,
                          onOpenChanged: (bool open) {
                            settingsOpenNotifier.value = open;
                          },
                          body: _PiSettingsPopoverContent(
                            themeState: themeState,
                            onBrightnessChanged: onBrightnessChanged,
                            onDensityChanged: onDensityChanged,
                            onPresetChanged: onPresetChanged,
                          ),
                          footer: Wrap(
                            spacing: PiSpacing.sm,
                            runSpacing: PiSpacing.xs,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              PiTag(
                                label:
                                    '${themeState.preset.label} · ${themeState.density.label}',
                                size: PiTagSize.sm,
                                variant: PiTagVariant.primary,
                              ),
                              PiButton(
                                label: 'Reset',
                                size: PiButtonSize.sm,
                                variant: PiButtonVariant.ghost,
                                leadingIcon: const PiIcon(PiIcons.refresh),
                                onPressed: onResetTheme,
                              ),
                            ],
                          ),
                          child: PiButton(
                            variant: PiButtonVariant.outline,
                            shape: PiButtonShape.circle,
                            size: PiButtonSize.sm,
                            leadingIcon: const PiIcon(PiIcons.settings),
                            semanticLabel: 'Settings',
                            onPressed: () {
                              settingsOpenNotifier.value = !settingsOpen;
                            },
                          ),
                        );
                      },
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
}

class _PiSettingsPopoverContent extends StatelessWidget {
  const _PiSettingsPopoverContent({
    required this.themeState,
    required this.onBrightnessChanged,
    required this.onDensityChanged,
    required this.onPresetChanged,
  });

  final _PiDocsThemeState themeState;
  final ValueChanged<Brightness> onBrightnessChanged;
  final ValueChanged<PiDensity> onDensityChanged;
  final ValueChanged<PiPreset> onPresetChanged;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    Widget sectionLabel(String text) => Text(
          text,
          textHeightBehavior: piNormalizedTextHeightBehavior,
          style: theme.typography.caption.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            color: c.textMuted,
          ),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        sectionLabel('THEME'),
        const SizedBox(height: PiSpacing.xs),
        PiSegmented<Brightness>(
          block: true,
          size: PiSegmentedSize.sm,
          value: themeState.brightness,
          onChanged: onBrightnessChanged,
          options: const <PiSegmentedOption<Brightness>>[
            PiSegmentedOption<Brightness>(
              value: Brightness.light,
              label: 'Light',
              icon: PiIcons.sun,
            ),
            PiSegmentedOption<Brightness>(
              value: Brightness.dark,
              label: 'Dark',
              icon: PiIcons.moon,
            ),
          ],
        ),
        const SizedBox(height: PiSpacing.md),
        sectionLabel('DENSITY'),
        const SizedBox(height: PiSpacing.xs),
        PiSegmented<PiDensity>(
          block: true,
          size: PiSegmentedSize.sm,
          value: themeState.density,
          onChanged: onDensityChanged,
          options: const <PiSegmentedOption<PiDensity>>[
            PiSegmentedOption<PiDensity>(
              value: PiDensity.compact,
              label: 'Compact',
            ),
            PiSegmentedOption<PiDensity>(
              value: PiDensity.standard,
              label: 'Default',
            ),
            PiSegmentedOption<PiDensity>(
              value: PiDensity.comfortable,
              label: 'Comfortable',
            ),
          ],
        ),
        const SizedBox(height: PiSpacing.md),
        sectionLabel('PRESET'),
        const SizedBox(height: PiSpacing.xs),
        PiSegmented<PiPreset>(
          block: true,
          size: PiSegmentedSize.sm,
          value: themeState.preset,
          onChanged: onPresetChanged,
          options: const <PiSegmentedOption<PiPreset>>[
            PiSegmentedOption<PiPreset>(
              value: PiPreset.modern,
              label: 'Modern',
            ),
            PiSegmentedOption<PiPreset>(
              value: PiPreset.pixel,
              label: 'Pixel',
            ),
          ],
        ),
      ],
    );
  }
}

class _PiDocsSidebar extends StatefulWidget {
  const _PiDocsSidebar({
    required this.isMobileDrawer,
    required this.collapsed,
    required this.routeNotifier,
    required this.expandedCategoriesNotifier,
    required this.onSelectTab,
    required this.onSelectPageId,
    required this.onCollapsedParentTap,
  });

  final bool isMobileDrawer;
  final bool collapsed;
  final ValueNotifier<_PiDocsRouteState> routeNotifier;
  final ValueNotifier<Set<String>> expandedCategoriesNotifier;
  final ValueChanged<PiDocsTab> onSelectTab;
  final ValueChanged<String> onSelectPageId;
  final ValueChanged<PiMenuItem> onCollapsedParentTap;

  @override
  State<_PiDocsSidebar> createState() => _PiDocsSidebarState();
}

class _PiDocsSidebarState extends State<_PiDocsSidebar> {
  final ScrollController _scrollController = ScrollController();

  late final List<PiMenuItem> _docsMenuItems = _buildDocsMenuItems();
  late final List<PiMenuItem> _widgetsMenuItems = _buildWidgetsMenuItems();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<PiMenuItem> _buildDocsMenuItems() {
    final List<PiDocsCategory> groups = PiDocsCategory.values
        .where((PiDocsCategory c) => c.tab == PiDocsTab.docs)
        .toList(growable: false);
    return <PiMenuItem>[
      for (final PiDocsCategory group in groups)
        PiMenuItem(
          id: 'docs-group-${group.name}',
          label: group.label,
          type: PiMenuItemType.group,
          children: <PiMenuItem>[
            for (final PiDocsPage page in PiDocsPage.values
                .where((PiDocsPage p) => p.category == group))
              PiMenuItem(
                id: page.id,
                label: page.title,
                icon: page.icon,
                badge: page.badge,
              ),
          ],
        ),
    ];
  }

  List<PiMenuItem> _buildWidgetsMenuItems() {
    final List<PiDocsCategory> categories = PiDocsCategory.values
        .where((PiDocsCategory c) => c.tab == PiDocsTab.widgets)
        .toList(growable: false);
    return <PiMenuItem>[
      for (final PiDocsCategory category in categories)
        _buildCategoryItem(category),
    ];
  }

  PiMenuItem _buildCategoryItem(PiDocsCategory category) {
    final List<PiDocsPage> pages = PiDocsPage.values
        .where((PiDocsPage p) => p.category == category)
        .toList(growable: false);
    return PiMenuItem(
      id: category.name,
      label: category.label,
      icon: category.icon,
      badge: '${pages.length}',
      children: <PiMenuItem>[
        for (final PiDocsPage page in pages)
          PiMenuItem(
            id: page.id,
            label: page.title,
            icon: page.icon,
            badge: page.badge,
          ),
      ],
    );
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
                    child: PiSegmented<PiDocsTab>(
                      block: true,
                      size: PiSegmentedSize.sm,
                      value: activeTab,
                      onChanged: widget.onSelectTab,
                      options: <PiSegmentedOption<PiDocsTab>>[
                        for (final PiDocsTab tab in PiDocsTab.values)
                          PiSegmentedOption<PiDocsTab>(
                            value: tab,
                            label: tab.label,
                            icon: tab.icon,
                          ),
                      ],
                    ),
                  ),
                  const PiDivider(),
                ],
                Expanded(
                  child: ValueListenableBuilder<Set<String>>(
                    valueListenable: widget.expandedCategoriesNotifier,
                    builder: (
                      BuildContext context,
                      Set<String> expandedIds,
                      Widget? _,
                    ) {
                      return SingleChildScrollView(
                        controller: _scrollController,
                        padding: EdgeInsets.symmetric(
                          horizontal: widget.collapsed
                              ? PiSpacing.sm
                              : PiSpacing.md,
                          vertical: PiSpacing.md,
                        ),
                        child: PiMenu(
                          inline: true,
                          collapsed: widget.collapsed,
                          items: activeTab == PiDocsTab.docs
                              ? _docsMenuItems
                              : _widgetsMenuItems,
                          selectedId: routeState.activePage.id,
                          expandedIds: activeTab == PiDocsTab.widgets
                              ? expandedIds
                              : null,
                          onExpandedIdsChanged: activeTab == PiDocsTab.widgets
                              ? (Set<String> next) {
                                  widget.expandedCategoriesNotifier.value =
                                      next;
                                }
                              : null,
                          onCollapsedParentTap: widget.onCollapsedParentTap,
                          onSelect: widget.onSelectPageId,
                        ),
                      );
                    },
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
