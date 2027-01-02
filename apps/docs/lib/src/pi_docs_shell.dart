import 'dart:async';

import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

import 'pi_data_display_pages.dart' deferred as data_display_pages;
import 'pi_data_entry_pages.dart' deferred as data_entry_pages;
import 'pi_docs_browser_history.dart';
import 'pi_docs_constants.dart';
import 'pi_docs_footer.dart';
import 'pi_docs_guides_pages.dart' deferred as docs_guides_pages;
import 'pi_docs_overview_page.dart';
import 'pi_docs_routing_utils.dart';
import 'pi_feedback_geo_pages.dart' deferred as feedback_geo_pages;
import 'pi_general_layout_pages.dart' deferred as general_layout_pages;
import 'pi_navigation_pages.dart' deferred as navigation_pages;
import 'pi_standalone_pages.dart' deferred as standalone_pages;
import 'pi_templates_page.dart' deferred as templates_pages;
import 'pi_theme_builder_page.dart' deferred as theme_builder_pages;

enum _PiDeferredGroup {
  guides,
  themeBuilder,
  templates,
  generalLayout,
  navigation,
  dataEntry,
  dataDisplay,
  feedbackGeo,
  standalone,
}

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

/// Preloads all deferred showcase libraries in the root zone for widget tests
/// so Dart VM's `FakeAsync` zones across consecutive tests never stall on
/// deferred `loadLibrary()` callbacks.
Future<void> preloadPiDocsDeferredPagesForTesting() async {
  await Future.wait<void>(<Future<void>>[
    docs_guides_pages.loadLibrary(),
    theme_builder_pages.loadLibrary(),
    templates_pages.loadLibrary(),
    general_layout_pages.loadLibrary(),
    navigation_pages.loadLibrary(),
    data_entry_pages.loadLibrary(),
    data_display_pages.loadLibrary(),
    feedback_geo_pages.loadLibrary(),
    standalone_pages.loadLibrary(),
  ]);
  _PiDocsShellState._loadedDeferredGroups.addAll(_PiDeferredGroup.values);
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
  final ValueNotifier<bool> _desktopCollapsedNotifier = ValueNotifier<bool>(
    false,
  );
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
  VoidCallback? _disposePopStateListener;
  final Map<_PiDeferredGroup, Future<void>> _deferredLoadFutures =
      <_PiDeferredGroup, Future<void>>{};
  static final Set<_PiDeferredGroup> _loadedDeferredGroups =
      <_PiDeferredGroup>{};

  late final Map<String, PiDocsPage> _pagesById = <String, PiDocsPage>{
    for (final PiDocsPage page in PiDocsPage.values) page.id: page,
  };

  @override
  void initState() {
    super.initState();
    final PiDocsPage initialPage =
        resolvePiDocsPageFromPath(readPiDocsInitialPath()) ??
        PiDocsPage.overview;
    if (initialPage != PiDocsPage.overview) {
      _routeNotifier.value = _PiDocsRouteState(
        activePage: initialPage,
        lastDocsPage: initialPage.tab == PiDocsTab.docs
            ? initialPage
            : PiDocsPage.overview,
        lastWidgetPage: initialPage.tab == PiDocsTab.widgets
            ? initialPage
            : PiDocsPage.button,
      );
      if (initialPage.tab == PiDocsTab.widgets &&
          !_expandedCategoriesNotifier.value.contains(
            initialPage.category.name,
          )) {
        _expandedCategoriesNotifier.value = Set<String>.from(
          _expandedCategoriesNotifier.value,
        )..add(initialPage.category.name);
      }
    }
    syncPiDocsBrowserRoute(
      path: initialPage.routePath,
      title: initialPage.documentTitle,
      replace: true,
    );
    _disposePopStateListener = listenPiDocsBrowserPopState((String path) {
      final PiDocsPage resolved =
          resolvePiDocsPageFromPath(path) ?? PiDocsPage.overview;
      _selectPage(resolved, syncBrowserHistory: false);
      syncPiDocsBrowserRoute(
        path: resolved.routePath,
        title: resolved.documentTitle,
        replace: true,
      );
    });
  }

  @override
  void dispose() {
    _disposePopStateListener?.call();
    _disposePopStateListener = null;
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

  void _applyCustomTheme(PiThemeData customTheme) {
    _themeNotifier.value = _PiDocsThemeState(
      brightness: customTheme.brightness,
      preset: customTheme.preset,
      density: customTheme.density,
      theme: customTheme,
    );
  }

  void _selectPage(PiDocsPage page, {bool syncBrowserHistory = true}) {
    final _PiDocsRouteState current = _routeNotifier.value;
    _routeNotifier.value = _PiDocsRouteState(
      activePage: page,
      lastDocsPage: page.tab == PiDocsTab.docs ? page : current.lastDocsPage,
      lastWidgetPage: page.tab == PiDocsTab.widgets
          ? page
          : current.lastWidgetPage,
    );
    if (syncBrowserHistory) {
      syncPiDocsBrowserRoute(
        path: page.routePath,
        title: page.documentTitle,
      );
    }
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
    final PiDocsPage target = tab == PiDocsTab.docs
        ? current.lastDocsPage
        : current.lastWidgetPage;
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
      builder:
          (BuildContext context, _PiDocsThemeState themeState, Widget? child) {
            final PiTheme theme = themeState.theme;
            return WidgetsApp(
              navigatorKey: _navigatorKey,
              title: PiDocsLayoutConstants.appTitle,
              color: theme.colors.primary,
              debugShowCheckedModeBanner: false,
              supportedLocales: PiLocalizations.supportedLocales,
              localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                PiLocalizations.delegate,
                DefaultWidgetsLocalizations.delegate,
              ],
              pageRouteBuilder:
                  <T>(RouteSettings settings, WidgetBuilder builder) {
                    return PageRouteBuilder<T>(
                      settings: settings,
                      pageBuilder:
                          (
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
                  final bool isDesktop =
                      constraints.maxWidth >=
                      PiDocsLayoutConstants.desktopBreakpoint;
                  final bool isWideHeader =
                      constraints.maxWidth >=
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
                  builder:
                      (
                        BuildContext context,
                        _PiDocsRouteState routeState,
                        Widget? _,
                      ) {
                        return ListView(
                          controller: _contentScrollController,
                          padding: EdgeInsets.zero,
                          children: <Widget>[
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: isDesktop
                                    ? PiSpacing.x48
                                    : PiSpacing.x20,
                                vertical: isDesktop ? 36 : PiSpacing.xl,
                              ),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth:
                                        PiDocsLayoutConstants.maxContentWidth,
                                  ),
                                  child: _buildPage(
                                    context: context,
                                    page: routeState.activePage,
                                    themeState: themeState,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: PiSpacing.xxl),
                            const PiDocsFooter(),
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

  Future<void> _ensureDeferredGroupLoaded(_PiDeferredGroup group) {
    if (_loadedDeferredGroups.contains(group)) {
      return Future<void>.value();
    }
    return _deferredLoadFutures.putIfAbsent(group, () async {
      try {
        switch (group) {
          case _PiDeferredGroup.guides:
            await docs_guides_pages.loadLibrary();
          case _PiDeferredGroup.themeBuilder:
            await theme_builder_pages.loadLibrary();
          case _PiDeferredGroup.templates:
            await templates_pages.loadLibrary();
          case _PiDeferredGroup.generalLayout:
            await general_layout_pages.loadLibrary();
          case _PiDeferredGroup.navigation:
            await navigation_pages.loadLibrary();
          case _PiDeferredGroup.dataEntry:
            await data_entry_pages.loadLibrary();
          case _PiDeferredGroup.dataDisplay:
            await data_display_pages.loadLibrary();
          case _PiDeferredGroup.feedbackGeo:
            await feedback_geo_pages.loadLibrary();
          case _PiDeferredGroup.standalone:
            await standalone_pages.loadLibrary();
        }
        _loadedDeferredGroups.add(group);
      } catch (error) {
        unawaited(_deferredLoadFutures.remove(group));
        rethrow;
      }
    });
  }

  _PiDeferredGroup? _deferredGroupForPage(PiDocsPage page) {
    return switch (page) {
      PiDocsPage.overview => null,
      PiDocsPage.gettingStarted ||
      PiDocsPage.themeDensity ||
      PiDocsPage.i18n ||
      PiDocsPage.changelog => _PiDeferredGroup.guides,
      PiDocsPage.themeBuilder => _PiDeferredGroup.themeBuilder,
      PiDocsPage.templates => _PiDeferredGroup.templates,
      PiDocsPage.button ||
      PiDocsPage.iconWidget ||
      PiDocsPage.typography ||
      PiDocsPage.floatButton ||
      PiDocsPage.divider ||
      PiDocsPage.flex ||
      PiDocsPage.grid ||
      PiDocsPage.space ||
      PiDocsPage.card => _PiDeferredGroup.generalLayout,
      PiDocsPage.tabs ||
      PiDocsPage.breadcrumb ||
      PiDocsPage.dropdown ||
      PiDocsPage.contextMenu ||
      PiDocsPage.menu ||
      PiDocsPage.pageHeader ||
      PiDocsPage.anchor => _PiDeferredGroup.navigation,
      PiDocsPage.input ||
      PiDocsPage.textarea ||
      PiDocsPage.inputNumber ||
      PiDocsPage.currencyInput ||
      PiDocsPage.select ||
      PiDocsPage.autocomplete ||
      PiDocsPage.datePicker ||
      PiDocsPage.dateRangePicker ||
      PiDocsPage.timePicker ||
      PiDocsPage.treeSelect ||
      PiDocsPage.colorPicker ||
      PiDocsPage.tagInput ||
      PiDocsPage.checkbox ||
      PiDocsPage.radio ||
      PiDocsPage.switchControl ||
      PiDocsPage.slider ||
      PiDocsPage.editor ||
      PiDocsPage.otpInput ||
      PiDocsPage.rate => _PiDeferredGroup.dataEntry,
      PiDocsPage.avatar ||
      PiDocsPage.badgeWidget ||
      PiDocsPage.tag ||
      PiDocsPage.tooltip ||
      PiDocsPage.popover ||
      PiDocsPage.collapse ||
      PiDocsPage.timeline ||
      PiDocsPage.table ||
      PiDocsPage.pagination ||
      PiDocsPage.carousel ||
      PiDocsPage.tree ||
      PiDocsPage.empty ||
      PiDocsPage.qrCode ||
      PiDocsPage.schedule ||
      PiDocsPage.watermark => _PiDeferredGroup.dataDisplay,
      PiDocsPage.alert ||
      PiDocsPage.toast ||
      PiDocsPage.dialog ||
      PiDocsPage.drawer ||
      PiDocsPage.progress ||
      PiDocsPage.popconfirm ||
      PiDocsPage.skeleton ||
      PiDocsPage.countrySelect ||
      PiDocsPage.nationalitySelect ||
      PiDocsPage.phoneInput ||
      PiDocsPage.address ||
      PiDocsPage.vnAddressConverter => _PiDeferredGroup.feedbackGeo,
      PiDocsPage.command ||
      PiDocsPage.transfer ||
      PiDocsPage.tour => _PiDeferredGroup.standalone,
    };
  }

  Widget _buildLoadedPage({
    required BuildContext context,
    required PiDocsPage page,
    required _PiDocsThemeState themeState,
  }) {
    return switch (page) {
      // Docs (5)
      PiDocsPage.overview => PiDocsOverviewPage(onNavigate: _selectPage),
      PiDocsPage.gettingStarted => docs_guides_pages.PiDocsGettingStartedPage(),
      PiDocsPage.themeDensity => docs_guides_pages.PiDocsThemeDensityPage(
        brightness: themeState.brightness,
        preset: themeState.preset,
        density: themeState.density,
        onBrightnessChanged: _setBrightness,
        onPresetChanged: _setPreset,
        onDensityChanged: _setDensity,
      ),
      PiDocsPage.themeBuilder => theme_builder_pages.PiDocsThemeBuilderPage(
        initialBrightness: themeState.brightness,
        initialPreset: themeState.preset,
        initialDensity: themeState.density,
        onApplyToShell: _applyCustomTheme,
      ),
      PiDocsPage.i18n => docs_guides_pages.PiDocsLocalizationPage(),
      PiDocsPage.templates => templates_pages.PiDocsTemplatesPage(),
      PiDocsPage.changelog => docs_guides_pages.PiDocsChangelogPage(),
      // General (4)
      PiDocsPage.button => general_layout_pages.PiButtonPage(),
      PiDocsPage.iconWidget => general_layout_pages.PiIconPage(),
      PiDocsPage.typography => general_layout_pages.PiTypographyPage(),
      PiDocsPage.floatButton => general_layout_pages.PiFloatButtonPage(),
      // Layout (5)
      PiDocsPage.divider => general_layout_pages.PiDividerPage(),
      PiDocsPage.flex => general_layout_pages.PiFlexPage(),
      PiDocsPage.grid => general_layout_pages.PiGridPage(),
      PiDocsPage.space => general_layout_pages.PiSpacePage(),
      PiDocsPage.card => general_layout_pages.PiCardPage(),
      // Navigation
      PiDocsPage.tabs => navigation_pages.PiTabsPage(),
      PiDocsPage.breadcrumb => navigation_pages.PiBreadcrumbPage(),
      PiDocsPage.dropdown => navigation_pages.PiDropdownPage(),
      PiDocsPage.contextMenu => navigation_pages.PiContextMenuPage(),
      PiDocsPage.menu => navigation_pages.PiMenuPage(),
      PiDocsPage.pageHeader => navigation_pages.PiPageHeaderPage(),
      PiDocsPage.anchor => navigation_pages.PiAnchorPage(),
      // Data Entry
      PiDocsPage.input => data_entry_pages.PiInputPage(),
      PiDocsPage.textarea => data_entry_pages.PiTextareaPage(),
      PiDocsPage.inputNumber => data_entry_pages.PiInputNumberPage(),
      PiDocsPage.currencyInput => data_entry_pages.PiCurrencyInputPage(),
      PiDocsPage.select => data_entry_pages.PiSelectPage(),
      PiDocsPage.autocomplete => data_entry_pages.PiAutocompletePage(),
      PiDocsPage.datePicker => data_entry_pages.PiDatePickerPage(),
      PiDocsPage.dateRangePicker => data_entry_pages.PiDateRangePickerPage(),
      PiDocsPage.timePicker => data_entry_pages.PiTimePickerPage(),
      PiDocsPage.treeSelect => data_entry_pages.PiTreeSelectPage(),
      PiDocsPage.colorPicker => data_entry_pages.PiColorPickerPage(),
      PiDocsPage.tagInput => data_entry_pages.PiTagInputPage(),
      PiDocsPage.checkbox => data_entry_pages.PiCheckboxPage(),
      PiDocsPage.radio => data_entry_pages.PiRadioPage(),
      PiDocsPage.switchControl => data_entry_pages.PiSwitchPage(),
      PiDocsPage.slider => data_entry_pages.PiSliderPage(),
      PiDocsPage.editor => data_entry_pages.PiEditorPage(),
      PiDocsPage.otpInput => data_entry_pages.PiOtpInputPage(),
      PiDocsPage.rate => data_entry_pages.PiRatePage(),
      // Data Display
      PiDocsPage.avatar => data_display_pages.PiAvatarPage(),
      PiDocsPage.badgeWidget => data_display_pages.PiBadgePage(),
      PiDocsPage.tag => data_display_pages.PiTagPage(),
      PiDocsPage.tooltip => data_display_pages.PiTooltipPage(),
      PiDocsPage.popover => data_display_pages.PiPopoverPage(),
      PiDocsPage.collapse => data_display_pages.PiCollapsePage(),
      PiDocsPage.timeline => data_display_pages.PiTimelinePage(),
      PiDocsPage.table => data_display_pages.PiTablePage(),
      PiDocsPage.pagination => data_display_pages.PiPaginationPage(),
      PiDocsPage.carousel => data_display_pages.PiCarouselPage(),
      PiDocsPage.tree => data_display_pages.PiTreePage(),
      PiDocsPage.empty => data_display_pages.PiEmptyPage(),
      PiDocsPage.qrCode => data_display_pages.PiQrCodePage(),
      PiDocsPage.schedule => data_display_pages.PiSchedulePage(),
      PiDocsPage.watermark => data_display_pages.PiWatermarkPage(),
      // Feedback (7)
      PiDocsPage.alert => feedback_geo_pages.PiAlertPage(),
      PiDocsPage.toast => feedback_geo_pages.PiToastPage(),
      PiDocsPage.dialog => feedback_geo_pages.PiDialogPage(),
      PiDocsPage.drawer => feedback_geo_pages.PiDrawerPage(),
      PiDocsPage.progress => feedback_geo_pages.PiProgressPage(),
      PiDocsPage.popconfirm => feedback_geo_pages.PiPopconfirmPage(),
      PiDocsPage.skeleton => feedback_geo_pages.PiSkeletonPage(),
      // Geo (5)
      PiDocsPage.countrySelect => feedback_geo_pages.PiCountrySelectPage(),
      PiDocsPage.nationalitySelect =>
        feedback_geo_pages.PiNationalitySelectPage(),
      PiDocsPage.phoneInput => feedback_geo_pages.PiPhoneInputPage(),
      PiDocsPage.address => feedback_geo_pages.PiAddressPage(),
      PiDocsPage.vnAddressConverter =>
        feedback_geo_pages.PiVnAddressConverterPage(),
      // Standalone (3)
      PiDocsPage.command => standalone_pages.PiCommandPage(
        onOpenGlobalCommand: () => _openCommandPalette(context),
      ),
      PiDocsPage.transfer => standalone_pages.PiTransferPage(),
      PiDocsPage.tour => standalone_pages.PiTourPage(),
    };
  }

  Widget _buildPage({
    required BuildContext context,
    required PiDocsPage page,
    required _PiDocsThemeState themeState,
  }) {
    final _PiDeferredGroup? group = _deferredGroupForPage(page);
    if (group == null || _loadedDeferredGroups.contains(group)) {
      return KeyedSubtree(
        key: ValueKey<PiDocsPage>(page),
        child: _buildLoadedPage(
          context: context,
          page: page,
          themeState: themeState,
        ),
      );
    }

    return _PiDeferredPageHost(
      key: ValueKey<PiDocsPage>(page),
      page: page,
      loadFuture: _ensureDeferredGroupLoaded(group),
      onRetry: () {
        setState(() {
          unawaited(_deferredLoadFutures.remove(group));
        });
      },
      builder: (BuildContext ctx) =>
          _buildLoadedPage(context: ctx, page: page, themeState: themeState),
    );
  }
}

/// Loads a deferred showcase module on demand and shows a lightweight
/// `PiSkeleton` placeholder while the Wasm/JS chunk streams in.
class _PiDeferredPageHost extends StatelessWidget {
  const _PiDeferredPageHost({
    super.key,
    required this.page,
    required this.loadFuture,
    required this.onRetry,
    required this.builder,
  });

  final PiDocsPage page;
  final Future<void> loadFuture;
  final VoidCallback onRetry;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: loadFuture,
      builder: (BuildContext context, AsyncSnapshot<void> snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.hasError) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                PiAlert(
                  type: PiAlertType.danger,
                  title: 'Failed to load ${page.title}',
                  description: 'Could not download this deferred showcase module. Check your connection and try again.',
                ),
                const SizedBox(height: PiSpacing.md),
                PiButton(
                  label: 'Retry',
                  leadingIcon: const PiIcon(PiIcons.refresh),
                  onPressed: onRetry,
                ),
              ],
            );
          }
          return builder(context);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            PiText(page.title, variant: PiTextVariant.h1),
            const SizedBox(height: PiSpacing.sm),
            PiText(page.subtitle, tone: PiTextTone.secondary),
            const SizedBox(height: PiSpacing.xl),
            const PiSkeleton(height: 160),
            const SizedBox(height: PiSpacing.lg),
            const PiSkeleton(height: 120),
          ],
        );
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
            bottom: BorderSide(color: c.border, width: theme.borders.thin),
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
                            borderRadius: BorderRadius.circular(theme.radii.md),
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
                              borderRadius: BorderRadius.circular(
                                theme.radii.xs,
                              ),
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
                        builder:
                            (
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
                                  final PiDocsTab tab =
                                      id == PiDocsTab.docs.name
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
                      builder: (BuildContext context, bool settingsOpen, Widget? _) {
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
            PiSegmentedOption<PiPreset>(value: PiPreset.pixel, label: 'Pixel'),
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
            for (final PiDocsPage page in PiDocsPage.values.where(
              (PiDocsPage p) => p.category == group,
            ))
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
            right: BorderSide(color: c.border, width: theme.borders.thin),
          ),
        ),
        child: ValueListenableBuilder<_PiDocsRouteState>(
          valueListenable: widget.routeNotifier,
          builder:
              (BuildContext context, _PiDocsRouteState routeState, Widget? _) {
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
                        builder:
                            (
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
                                  onExpandedIdsChanged:
                                      activeTab == PiDocsTab.widgets
                                      ? (Set<String> next) {
                                          widget
                                                  .expandedCategoriesNotifier
                                                  .value =
                                              next;
                                        }
                                      : null,
                                  onCollapsedParentTap:
                                      widget.onCollapsedParentTap,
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
