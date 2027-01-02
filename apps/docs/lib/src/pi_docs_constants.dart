import 'package:fl_pi/fl_pi.dart';

/// Top-level documentation sections mirroring `@ng-pi` (`Docs` vs `Widgets`).
enum PiDocsTab {
  docs('Docs', PiIcons.fileText),
  widgets('Widgets', PiIcons.layers);

  const PiDocsTab(this.label, this.icon);

  final String label;
  final PiIconData icon;
}

/// Sidebar navigation category headers for both `Docs` and `Widgets` tabs.
enum PiDocsCategory {
  introduction('Introduction', PiDocsTab.docs, PiIcons.home),
  customization('Customization', PiDocsTab.docs, PiIcons.palette),
  templates('Templates', PiDocsTab.docs, PiIcons.layers),
  releases('Releases', PiDocsTab.docs, PiIcons.clock),
  general('General', PiDocsTab.widgets, PiIcons.box),
  layout('Layout', PiDocsTab.widgets, PiIcons.layers),
  navigation('Navigation', PiDocsTab.widgets, PiIcons.compass),
  dataEntry('Data Entry', PiDocsTab.widgets, PiIcons.edit),
  dataDisplay('Data Display', PiDocsTab.widgets, PiIcons.table),
  feedback('Feedback', PiDocsTab.widgets, PiIcons.bell),
  geo('Geo', PiDocsTab.widgets, PiIcons.globe),
  standalone('Standalone', PiDocsTab.widgets, PiIcons.sparkles);

  const PiDocsCategory(this.label, this.tab, this.icon);

  final String label;
  final PiDocsTab tab;
  final PiIconData icon;
}

/// Every dedicated route in `apps/docs`: 7 Docs guides + 54 individual
/// widget pages mirroring `@ng-pi`'s information architecture.
enum PiDocsPage {
  // ── Docs Tab ───────────────────────────────────────────────────────────────
  overview(
    id: 'docs-overview',
    title: 'Overview',
    subtitle: 'Platform-independent Flutter Design System with Modern & Pixel presets, strict 4px density grid, and 10 modular packages.',
    icon: PiIcons.home,
    category: PiDocsCategory.introduction,
    packageName: 'fl_pi',
  ),
  gettingStarted(
    id: 'docs-getting-started',
    title: 'Getting Started',
    subtitle: 'Install fl_pi via pubspec.yaml, wire up PiThemeScope, and start building consistent cross-platform UIs in minutes.',
    icon: PiIcons.sparkles,
    category: PiDocsCategory.introduction,
    packageName: 'fl_pi',
  ),
  themeDensity(
    id: 'docs-theme',
    title: 'Theme & Density',
    subtitle: 'Interactive token playground for Light/Dark palettes, Modern/Pixel presets, 4px spacing scale, radii, shadows, and density metrics.',
    icon: PiIcons.palette,
    category: PiDocsCategory.customization,
    packageName: 'fl_pi_base',
  ),
  themeBuilder(
    id: 'docs-theme-builder',
    title: 'Theme Builder',
    subtitle: 'Customize Modern/Pixel presets, density, primary/surface seed colors, and corner radii live and copy ready-to-paste PiThemeData Dart code.',
    icon: PiIcons.sliders,
    category: PiDocsCategory.customization,
    packageName: 'fl_pi_base',
    badge: 'Live',
    keywords: 'PiThemeData PiTheme fromSeed color palette radii builder',
  ),
  i18n(
    id: 'docs-i18n',
    title: 'Localization (i18n)',
    subtitle: 'Built-in PiLocalizations delegate (en/vi) with graceful English fallback, currency formatting, and Vietnamese geographic placeholders.',
    icon: PiIcons.globe,
    category: PiDocsCategory.customization,
    packageName: 'fl_pi_base',
    keywords: 'PiLocalizations LocalizationsDelegate en vi i18n locale',
  ),
  templates(
    id: 'docs-templates',
    title: 'Screen Templates',
    subtitle: 'Complete multi-package screen recipes: Admin Dashboard, Mobile Checkout with PiGeo, and Onboarding Flow with PiTour.',
    icon: PiIcons.layers,
    category: PiDocsCategory.templates,
    packageName: 'fl_pi',
    badge: '3',
    keywords: 'template admin dashboard checkout pigeo onboarding pitour',
  ),
  changelog(
    id: 'docs-changelog',
    title: 'Changelog',
    subtitle:
        'Release history, design-system parity milestones, and CI/CD updates.',
    icon: PiIcons.clock,
    category: PiDocsCategory.releases,
    packageName: 'fl_pi',
    badge: 'v0.2.3',
  ),

  // ── General (4) ────────────────────────────────────────────────────────────
  button(
    id: 'button',
    title: 'Button',
    subtitle: 'Tactile action button with 7 semantic variants, 3 density-scaled sizes, icon slots, shapes, and loading states.',
    icon: PiIcons.box,
    category: PiDocsCategory.general,
    packageName: 'fl_pi_base',
    keywords: 'PiButton primary secondary outline ghost danger dashed link',
  ),
  iconWidget(
    id: 'icon',
    title: 'Icon',
    subtitle: 'Pure-Flutter CustomPainter Lucide vector icon registry with cached SVG path geometry and RepaintBoundary isolation.',
    icon: PiIcons.sparkles,
    category: PiDocsCategory.general,
    packageName: 'fl_pi_base',
    keywords: 'PiIcon PiIcons svg vector lucide glyph',
  ),
  typography(
    id: 'typography',
    title: 'Typography',
    subtitle: 'Semantic 4px-grid type ramp (h1–h5, s1–s3, b1–b3, c1–c2, code) with automatic Modern sans and Pixel monospace switching.',
    icon: PiIcons.fileText,
    category: PiDocsCategory.general,
    packageName: 'fl_pi_base',
    keywords: 'PiText heading subtitle body caption code font',
  ),
  floatButton(
    id: 'float-button',
    title: 'Float Button',
    subtitle: 'Floating action button and expandable speed-dial group with badge counts, tooltips, and semantic tones.',
    icon: PiIcons.plus,
    category: PiDocsCategory.general,
    packageName: 'fl_pi_navigation',
    keywords: 'PiFloatButton PiFloatButtonGroup fab action',
  ),

  // ── Layout (5) ─────────────────────────────────────────────────────────────
  divider(
    id: 'divider',
    title: 'Divider',
    subtitle: 'Horizontal and vertical separators supporting solid, dashed, and dotted strokes with aligned labels.',
    icon: PiIcons.minus,
    category: PiDocsCategory.layout,
    packageName: 'fl_pi_base',
    keywords: 'PiDivider separator horizontal vertical dashed dotted',
  ),
  flex(
    id: 'flex',
    title: 'Flex',
    subtitle: '4px-grid flex container with density-aware gaps, wrapping, padding, and directional alignment.',
    icon: PiIcons.layers,
    category: PiDocsCategory.layout,
    packageName: 'fl_pi_base',
    keywords: 'PiFlex row column layout alignment wrap',
  ),
  grid(
    id: 'grid',
    title: 'Grid',
    subtitle: 'Responsive multi-column grid adapting automatically across mobile, tablet, and desktop breakpoints on the 4px grid.',
    icon: PiIcons.table,
    category: PiDocsCategory.layout,
    packageName: 'fl_pi_base',
    keywords: 'PiGrid columns responsive breakpoint layout',
  ),
  space(
    id: 'space',
    title: 'Space',
    subtitle: 'Consistent density-scaled spacing helper with optional split dividers and joined PiSpaceCompact groups.',
    icon: PiIcons.sliders,
    category: PiDocsCategory.layout,
    packageName: 'fl_pi_base',
    keywords: 'PiSpace PiSpaceCompact gap split group',
  ),
  card(
    id: 'card',
    title: 'Card',
    subtitle: 'Structured surface container with cover, header, extra, body, and footer slots plus hover elevation feedback.',
    icon: PiIcons.box,
    category: PiDocsCategory.layout,
    packageName: 'fl_pi_base',
    keywords: 'PiCard surface container panel header footer',
  ),

  // ── Navigation (6) ─────────────────────────────────────────────────────────
  tabs(
    id: 'tabs',
    title: 'Tabs',
    subtitle: 'Horizontal and vertical tab panels in underline or pill variants with roving keyboard arrow navigation.',
    icon: PiIcons.layers,
    category: PiDocsCategory.navigation,
    packageName: 'fl_pi_navigation',
    keywords: 'PiTabs PiTabItem underline pill vertical horizontal',
  ),
  breadcrumb(
    id: 'breadcrumb',
    title: 'Breadcrumb',
    subtitle: 'Hierarchical navigation trail with icons, interactive parent links, and automatic middle-item collapsing.',
    icon: PiIcons.chevronRight,
    category: PiDocsCategory.navigation,
    packageName: 'fl_pi_navigation',
    keywords: 'PiBreadcrumb PiBreadcrumbItem path trail',
  ),
  dropdown(
    id: 'dropdown',
    title: 'Dropdown',
    subtitle: 'Anchored action menu with recursive cascading submenus, keyboard shortcuts, icons, dividers, disabled items, and danger actions.',
    icon: PiIcons.chevronDown,
    category: PiDocsCategory.navigation,
    packageName: 'fl_pi_navigation',
    keywords: 'PiDropdown PiDropdownItem menu popover actions cascading submenu children',
  ),
  contextMenu(
    id: 'context-menu',
    title: 'Context Menu',
    subtitle: 'Right-click and long-press floating context menu with symmetric float-in and float-out exit animations.',
    icon: PiIcons.menu,
    category: PiDocsCategory.navigation,
    packageName: 'fl_pi_navigation',
    keywords: 'PiContextMenu showPiContextMenu right click menu',
  ),
  menu(
    id: 'menu',
    title: 'Menu',
    subtitle: 'Collapsible sidebar tree navigation with crisp active indicator bars, nested expandable groups, badges, and rail mode.',
    icon: PiIcons.menu,
    category: PiDocsCategory.navigation,
    packageName: 'fl_pi_navigation',
    keywords: 'PiMenu PiMenuItem sidebar navigation tree rail',
  ),
  pageHeader(
    id: 'page-header',
    title: 'Page Header',
    subtitle: 'Structured page header with back button, title, subtitle, status tags, action slot, and footer metadata.',
    icon: PiIcons.compass,
    category: PiDocsCategory.navigation,
    packageName: 'fl_pi_navigation',
    keywords: 'PiPageHeader header back actions title',
  ),
  anchor(
    id: 'anchor',
    title: 'Anchor',
    subtitle: 'In-page section navigation rail supporting line, pill, and dot indicators with nested subsections.',
    icon: PiIcons.externalLink,
    category: PiDocsCategory.navigation,
    packageName: 'fl_pi_navigation',
    keywords: 'PiAnchor PiAnchorItem toc outline scrollspy',
  ),

  // ── Data Entry (12) ────────────────────────────────────────────────────────
  input(
    id: 'input',
    title: 'Input',
    subtitle: 'Pure-Flutter text input built on EditableText with variants, clear button, password toggle, counter, and validation rings.',
    icon: PiIcons.edit,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    keywords: 'PiInput textfield form password clear validation',
  ),
  textarea(
    id: 'textarea',
    title: 'Textarea',
    subtitle: 'Multi-line text input with auto-resizing height, live character counters, and validation feedback.',
    icon: PiIcons.fileText,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    keywords: 'PiTextarea multiline form notes description',
  ),
  inputNumber(
    id: 'input-number',
    title: 'Input Number',
    subtitle: 'Precision numeric stepper with stacked or split +/- controls, min/max clamping, step increments, and affixes.',
    icon: PiIcons.plus,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    keywords: 'PiInputNumber stepper numeric quantity',
  ),
  currencyInput(
    id: 'currency-input',
    title: 'Currency Input',
    subtitle: 'Locale-aware currency input and formatter supporting VND, USD, EUR, JPY, KRW with format-on-input or format-on-blur.',
    icon: PiIcons.tag,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    keywords: 'PiCurrencyInput PiCurrencyFormatter money vnd usd eur',
  ),
  select(
    id: 'select',
    title: 'Select',
    subtitle: 'Searchable single and multi-select dropdown with option groups, removable tag chips, inline loading, and clear action.',
    icon: PiIcons.chevronsUpDown,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    keywords: 'PiSelect PiSelectOption combobox dropdown multiselect',
  ),
  autocomplete(
    id: 'autocomplete',
    title: 'Autocomplete',
    subtitle: 'Live-filtering text input with full trigger-width 40px suggestion rows and keyboard support.',
    icon: PiIcons.search,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    keywords: 'PiAutocomplete PiAutocompleteOption suggestions typeahead',
  ),
  datePicker(
    id: 'date-picker',
    title: 'Date Picker',
    subtitle: 'Calendar date selector emitting full ISO 8601 timestamps (YYYY-MM-DDTHH:mm:ss±HH:mm) by default with readable YYYY-MM-DD input display.',
    icon: PiIcons.calendar,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    keywords: 'PiDatePicker PiDateValueFormat iso8601 calendar date',
  ),
  dateRangePicker(
    id: 'date-range-picker',
    title: 'Date Range Picker',
    subtitle: 'Dual decoupled calendar range selector with full ISO 8601 output, inline editing, arrow-right separator, auto-close, and responsive layout.',
    icon: PiIcons.calendar,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    keywords: 'PiDateRangePicker PiDateRangeValue iso8601 range calendar',
  ),
  timePicker(
    id: 'time-picker',
    title: 'Time Picker',
    subtitle: 'Scrollable hour/minute/second selector emitting full ISO 8601 timestamps by default while keeping visible HH:mm text readable.',
    icon: PiIcons.clock,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    keywords: 'PiTimePicker PiDateValueFormat iso8601 time clock',
  ),
  treeSelect(
    id: 'tree-select',
    title: 'Tree Select',
    subtitle: 'Searchable hierarchical tree selector with reliable parent collapse and configurable allowSelectParent.',
    icon: PiIcons.folder,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    keywords: 'PiTreeSelect PiTreeSelectNode allowSelectParent hierarchy',
  ),
  colorPicker(
    id: 'color-picker',
    title: 'Color Picker',
    subtitle: 'Exact 40px color swatch selector with curated presets and hex code entry.',
    icon: PiIcons.palette,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    keywords: 'PiColorPicker hex swatch palette color',
  ),
  tagInput(
    id: 'tag-input',
    title: 'Tag Input',
    subtitle: 'Wrapping multi-tag chip input with 40px minimum height and Enter/comma entry.',
    icon: PiIcons.tag,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    keywords: 'PiTagInput chips tokens tags',
  ),
  checkbox(
    id: 'checkbox',
    title: 'Checkbox',
    subtitle: 'Boolean and tri-state indeterminate checkboxes with accessible PiCheckboxGroup collections.',
    icon: PiIcons.check,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    keywords: 'PiCheckbox PiCheckboxGroup indeterminate check',
  ),
  radio(
    id: 'radio',
    title: 'Radio',
    subtitle: 'Single-choice radio buttons with optional descriptions and segmented button-group styling.',
    icon: PiIcons.circleAlert,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    keywords: 'PiRadio PiRadioGroup segmented option',
  ),
  switchControl(
    id: 'switch',
    title: 'Switch',
    subtitle: 'Animated binary toggle switch with checked/unchecked labels, sizes, and inline loading spinner state.',
    icon: PiIcons.sliders,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    keywords: 'PiSwitch toggle boolean on off',
  ),
  slider(
    id: 'slider',
    title: 'Slider',
    subtitle: 'Single-value and dual-thumb range slider with step snapping, mark labels, and keyboard adjustment.',
    icon: PiIcons.sliders,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    keywords: 'PiSlider PiSliderMark range thumb track',
  ),
  editor(
    id: 'editor',
    title: 'Editor',
    subtitle: 'Rich text formatting editor with toolbar, safe http/https link validation, and live HTML/block output.',
    icon: PiIcons.fileText,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    badge: 'Rich',
    keywords: 'PiEditor wysiwyg markdown html toolbar',
  ),
  otpInput(
    id: 'otp-input',
    title: 'OTP Input',
    subtitle: 'Multi-box PIN/OTP input with auto-advance focus, full-code paste distribution, separator, and masking.',
    icon: PiIcons.lock,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    badge: 'OTP',
    keywords: 'PiOtpInput pin verification code paste',
  ),
  rate(
    id: 'rate',
    title: 'Rate',
    subtitle: 'Interactive star rating widget with half-star precision, hover previews, custom tooltips, and keyboard arrows.',
    icon: PiIcons.star,
    category: PiDocsCategory.dataEntry,
    packageName: 'fl_pi_data_entry',
    badge: 'Star',
    keywords: 'PiRate rating stars review half',
  ),

  // ── Data Display (12) ──────────────────────────────────────────────────────
  avatar(
    id: 'avatar',
    title: 'Avatar',
    subtitle: 'User profile avatar supporting initials, icons, images with URL safety checks, status dots, and overlapping PiAvatarGroup.',
    icon: PiIcons.user,
    category: PiDocsCategory.dataDisplay,
    packageName: 'fl_pi_data_display',
    keywords: 'PiAvatar PiAvatarGroup profile initials status',
  ),
  badgeWidget(
    id: 'badge',
    title: 'Badge',
    subtitle: 'Semantic status pills, numeric overflow counters (99+), and attached corner notification dots.',
    icon: PiIcons.tag,
    category: PiDocsCategory.dataDisplay,
    packageName: 'fl_pi_base',
    keywords: 'PiBadge pill counter dot status notification',
  ),
  tag(
    id: 'tag',
    title: 'Tag',
    subtitle: 'Categorization chips with semantic tones, leading icons, closable dismiss buttons, and checkable filter states.',
    icon: PiIcons.tag,
    category: PiDocsCategory.dataDisplay,
    packageName: 'fl_pi_data_display',
    keywords: 'PiTag chip closable checkable filter',
  ),
  tooltip(
    id: 'tooltip',
    title: 'Tooltip',
    subtitle: 'Anchored hover and focus tooltip with directional pointer arrow and automatic viewport clamping.',
    icon: PiIcons.info,
    category: PiDocsCategory.dataDisplay,
    packageName: 'fl_pi_data_display',
    keywords: 'PiTooltip hint hover overlay arrow',
  ),
  popover(
    id: 'popover',
    title: 'Popover',
    subtitle: 'Click-triggered floating surface card with title, rich body content, optional footer, and Escape dismissal.',
    icon: PiIcons.layers,
    category: PiDocsCategory.dataDisplay,
    packageName: 'fl_pi_data_display',
    keywords: 'PiPopover overlay portal card popup',
  ),
  collapse(
    id: 'collapse',
    title: 'Collapse',
    subtitle: 'Smooth animated accordion and multi-expand disclosure panels with icons, extra labels, and disabled rows.',
    icon: PiIcons.chevronDown,
    category: PiDocsCategory.dataDisplay,
    packageName: 'fl_pi_data_display',
    keywords: 'PiCollapse PiCollapseItem accordion disclosure panel',
  ),
  timeline(
    id: 'timeline',
    title: 'Timeline',
    subtitle: 'Chronological event feed with semantic tone nodes, custom icons, timestamps, and step statuses.',
    icon: PiIcons.clock,
    category: PiDocsCategory.dataDisplay,
    packageName: 'fl_pi_data_display',
    keywords: 'PiTimeline PiTimelineItem history activity feed',
  ),
  table(
    id: 'table',
    title: 'Table',
    subtitle: 'Typed data table with sortable columns, numeric alignment, responsive PiPagination, striped/bordered modes, loading, and empty states.',
    icon: PiIcons.table,
    category: PiDocsCategory.dataDisplay,
    packageName: 'fl_pi_data_display',
    keywords: 'PiTable PiTableColumn datatable sort paginate',
  ),
  pagination(
    id: 'pagination',
    title: 'Pagination',
    subtitle: 'Responsive pagination bar keeping total and page-size metadata visible across breakpoints while adapting controls on lg, md, and sm.',
    icon: PiIcons.chevronRight,
    category: PiDocsCategory.dataDisplay,
    packageName: 'fl_pi_data_display',
    keywords: 'PiPagination page size pager responsive',
  ),
  carousel(
    id: 'carousel',
    title: 'Carousel',
    subtitle: 'Smooth slide carousel with 450ms default transitionDuration, configurable curve, autoplay with pause-on-hover, arrows, and dots.',
    icon: PiIcons.layers,
    category: PiDocsCategory.dataDisplay,
    packageName: 'fl_pi_data_display',
    keywords: 'PiCarousel slider transitionDuration curve autoplay',
  ),
  tree(
    id: 'tree',
    title: 'Tree',
    subtitle: 'Hierarchical expandable tree view with selectable and checkable modes (suppressing single-row highlight when checkable).',
    icon: PiIcons.folder,
    category: PiDocsCategory.dataDisplay,
    packageName: 'fl_pi_data_display',
    keywords: 'PiTree PiTreeNode checkable hierarchy',
  ),
  empty(
    id: 'empty',
    title: 'Empty',
    subtitle: 'Zero-data placeholder state with icon, explanatory copy, and primary recovery action slot.',
    icon: PiIcons.inbox,
    category: PiDocsCategory.dataDisplay,
    packageName: 'fl_pi_data_display',
    keywords: 'PiEmpty placeholder nodata blank state',
  ),
  qrCode(
    id: 'qr-code',
    title: 'QR Code',
    subtitle: 'Pure-Flutter ISO/IEC 18004 QR code renderer with cached matrix encoding, Modern rounded & Pixel square modules, and overlays.',
    icon: PiIcons.layers,
    category: PiDocsCategory.dataDisplay,
    packageName: 'fl_pi_data_display',
    badge: 'QR',
    keywords: 'PiQr qrcode barcode scanner ecc',
  ),
  schedule(
    id: 'schedule',
    title: 'Schedule',
    subtitle: 'Multi-view event scheduler (Day, Week, Month, Agenda) with all-day strips, overlapping column packing, and live time line.',
    icon: PiIcons.clock,
    category: PiDocsCategory.dataDisplay,
    packageName: 'fl_pi_data_display',
    badge: 'Grid',
    keywords: 'PiSchedule PiScheduleEvent timetable agenda week',
  ),
  watermark(
    id: 'watermark',
    title: 'Watermark',
    subtitle: 'Click-through diagonal repeating CustomPainter watermark overlay with theme-aware ink color and RepaintBoundary isolation.',
    icon: PiIcons.eye,
    category: PiDocsCategory.dataDisplay,
    packageName: 'fl_pi_data_display',
    badge: 'Canvas',
    keywords: 'PiWatermark overlay confidential diagonal',
  ),

  // ── Feedback (7) ───────────────────────────────────────────────────────────
  alert(
    id: 'alert',
    title: 'Alert',
    subtitle: 'Inline feedback banners in info, success, warning, and danger tones with optional close action.',
    icon: PiIcons.info,
    category: PiDocsCategory.feedback,
    packageName: 'fl_pi_feedback',
    keywords: 'PiAlert banner info success warning danger',
  ),
  toast(
    id: 'toast',
    title: 'Toast',
    subtitle: 'Imperative PiToast and rich PiNotification queue with pause-on-hover, auto-dismiss timers, and stack caps.',
    icon: PiIcons.bell,
    category: PiDocsCategory.feedback,
    packageName: 'fl_pi_feedback',
    keywords: 'PiToast PiNotification snackbar message queue',
  ),
  dialog(
    id: 'dialog',
    title: 'Dialog',
    subtitle: 'Accessible modal dialogs and showPiConfirmDialog helpers with Escape key dismissal and danger modes.',
    icon: PiIcons.layers,
    category: PiDocsCategory.feedback,
    packageName: 'fl_pi_feedback',
    keywords: 'PiModal showPiDialog showPiConfirmDialog modal popup',
  ),
  drawer(
    id: 'drawer',
    title: 'Drawer',
    subtitle: 'Multi-edge slide-in panels supporting left, right, top, and bottom placements with backdrop scrim.',
    icon: PiIcons.menu,
    category: PiDocsCategory.feedback,
    packageName: 'fl_pi_feedback',
    keywords: 'PiDrawer showPiDrawer sheet panel slide',
  ),
  progress(
    id: 'progress',
    title: 'Progress',
    subtitle: 'Linear and circular progress indicators with determinate animation, indeterminate sweep, and semantic tones.',
    icon: PiIcons.refresh,
    category: PiDocsCategory.feedback,
    packageName: 'fl_pi_feedback',
    keywords: 'PiProgress PiSpinner loading bar ring',
  ),
  popconfirm(
    id: 'popconfirm',
    title: 'Popconfirm',
    subtitle: 'Lightweight anchored confirmation popover for inline destructive or reversible actions.',
    icon: PiIcons.circleAlert,
    category: PiDocsCategory.feedback,
    packageName: 'fl_pi_feedback',
    keywords: 'PiPopconfirm confirm popover delete prompt',
  ),
  skeleton(
    id: 'skeleton',
    title: 'Skeleton',
    subtitle: 'Repaint-isolated animated shimmer placeholders for avatars, buttons, inputs, and multi-line paragraphs plus PiSpinner.',
    icon: PiIcons.box,
    category: PiDocsCategory.feedback,
    packageName: 'fl_pi_base',
    keywords: 'PiSkeleton PiSpinner shimmer loading placeholder',
  ),

  // ── Geo (5) ────────────────────────────────────────────────────────────────
  countrySelect(
    id: 'country-select',
    title: 'Country Select',
    subtitle:
        'Searchable ISO-3166-1 country selector with all 249 countries, flag emojis, EN/VI names, dial codes, and preferred country pinning.',
    icon: PiIcons.globe,
    category: PiDocsCategory.geo,
    packageName: 'fl_pi_geo',
    keywords: 'PiCountrySelect country flag iso dialCode preferredCountries',
  ),
  nationalitySelect(
    id: 'nationality-select',
    title: 'Nationality Select',
    subtitle:
        'Searchable nationality & demonym selector across 243 citizenships with flag emojis, EN/VI demonyms, and alpha-2/alpha-3 binding.',
    icon: PiIcons.users,
    category: PiDocsCategory.geo,
    packageName: 'fl_pi_geo',
    keywords: 'PiNationalitySelect nationality demonym citizenship flag alpha3',
  ),
  phoneInput(
    id: 'phone-input',
    title: 'Phone Input',
    subtitle:
        'Composite international phone input with searchable dial-code trigger, offline AsYouType formatting, E.164 normalization, and PiPhoneValue metadata.',
    icon: PiIcons.mail,
    category: PiDocsCategory.geo,
    packageName: 'fl_pi_geo',
    keywords: 'PiPhoneInput PiPhoneValue e164 phone dialCode AsYouType',
  ),
  address(
    id: 'address',
    title: 'Address',
    subtitle:
        'Structured Vietnam post-2025 2-tier address input across all 34 provinces and 3,321 wards, plus international mode, PiAddressPicker, and PiGeoPicker.',
    icon: PiIcons.mapPin,
    category: PiDocsCategory.geo,
    packageName: 'fl_pi_geo',
    keywords:
        'PiAddressInput PiAddressPicker PiGeoPicker PiCascader vietnam province ward',
  ),
  vnAddressConverter(
    id: 'vn-address-converter',
    title: 'VN Address Converter',
    subtitle:
        'Legacy 63-province 3-tier (Province / District / Ward) to post-2025 2-tier administrative unit converter backed by all 10,035 real merger mappings.',
    icon: PiIcons.refresh,
    category: PiDocsCategory.geo,
    packageName: 'fl_pi_geo',
    keywords:
        'PiVnAddressConverter PiVnConvertResult legacy 3-tier 2-tier merger vietnam',
  ),

  // ── Standalone (3) ─────────────────────────────────────────────────────────
  command(
    id: 'command',
    title: 'Command',
    subtitle: 'Fuzzy-searchable Cmd+K / Ctrl+K command palette with grouped actions, keyboard arrows, and global shortcut wrapper.',
    icon: PiIcons.search,
    category: PiDocsCategory.standalone,
    packageName: 'fl_pi_command',
    badge: '⌘K',
    keywords: 'PiCommandPalette PiCommandShortcut showPiCommandPalette search',
  ),
  transfer(
    id: 'transfer',
    title: 'Transfer',
    subtitle: 'Dual-list searchable transfer control with select-all checkboxes, one-way mode, and responsive layout.',
    icon: PiIcons.arrowRight,
    category: PiDocsCategory.standalone,
    packageName: 'fl_pi_transfer',
    badge: 'Dual',
    keywords: 'PiTransfer dual list move shuttle',
  ),
  tour(
    id: 'tour',
    title: 'Tour',
    subtitle: 'Spotlight cutout onboarding walkthrough with smooth RectTween transitions, clickable progress dots, and Escape exit.',
    icon: PiIcons.sparkles,
    category: PiDocsCategory.standalone,
    packageName: 'fl_pi_tour',
    badge: 'Guide',
    keywords: 'PiTour PiTourStep onboarding spotlight walkthrough',
  );

  const PiDocsPage({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.category,
    required this.packageName,
    this.badge,
    this.keywords = '',
  });

  final String id;
  final String title;
  final String subtitle;
  final PiIconData icon;
  final PiDocsCategory category;
  final String packageName;
  final String? badge;
  final String keywords;

  PiDocsTab get tab => category.tab;

  /// Canonical clean path-based URL for this page (zero `#/` hash routing).
  String get routePath {
    return switch (this) {
      PiDocsPage.overview => '/',
      PiDocsPage.gettingStarted => '/docs/getting-started',
      PiDocsPage.themeDensity => '/docs/theme',
      PiDocsPage.themeBuilder => '/theme-builder',
      PiDocsPage.i18n => '/docs/i18n',
      PiDocsPage.templates => '/templates',
      PiDocsPage.changelog => '/docs/changelog',
      _ => '/widgets/$id',
    };
  }

  /// Browser `<title>` for this page.
  String get documentTitle {
    if (this == PiDocsPage.overview) {
      return 'fl-pi — Platform-Independent Flutter Design System';
    }
    if (tab == PiDocsTab.widgets) {
      return '$title Widget ($packageName) — fl-pi Flutter Design System';
    }
    return '$title — fl-pi Flutter Design System';
  }
}

/// Breakpoint & layout dimension constants for the responsive docs shell.
abstract final class PiDocsLayoutConstants {
  static const double tabletBreakpoint = 768;
  static const double desktopBreakpoint = 960;
  static const double wideHeaderBreakpoint = 1080;
  static const double sidebarWidth = 264;
  static const double collapsedSidebarWidth = 68;
  static const double headerHeight = 56;
  static const double maxContentWidth = 1040;
  static const double indicatorWidth = 3;
  static const double indicatorIconGap = 9;
  static const String appTitle = 'fl-pi — Flutter Design System';
  static const String appVersion = 'v0.2.3';
  static const String searchPlaceholder = 'Search docs & widgets...';
}

/// Spacing bar entries displayed on the Theme & Density page.
const List<({String token, double value})> piDocsSpacingEntries =
    <({String token, double value})>[
      (token: 'xs (1x)', value: PiSpacing.xs),
      (token: 'sm (2x)', value: PiSpacing.sm),
      (token: 'md (3x)', value: PiSpacing.md),
      (token: 'lg (4x)', value: PiSpacing.lg),
      (token: 'xl (6x)', value: PiSpacing.xl),
      (token: 'xxl (8x)', value: PiSpacing.xxl),
    ];

/// Package catalog matrix shown in Getting Started.
const List<({String name, String role, String deps})>
piDocsPackageMatrix = <({String name, String role, String deps})>[
  (
    name: 'fl_pi',
    role: 'Umbrella re-export of all 9 sub-packages',
    deps: 'all',
  ),
  (
    name: 'fl_pi_base',
    role: 'Theme engine, tokens, Button, Icon, Text, Card, Layout, Skeleton',
    deps: 'none',
  ),
  (
    name: 'fl_pi_navigation',
    role: 'Tabs, Breadcrumb, Dropdown, Menu, PageHeader, Anchor, FloatButton',
    deps: 'fl_pi_base',
  ),
  (
    name: 'fl_pi_data_entry',
    role: 'Input, Textarea, InputNumber, Currency, Select, Checkbox, Radio, Switch, Slider, Editor, OtpInput, Rate',
    deps: 'fl_pi_base',
  ),
  (
    name: 'fl_pi_data_display',
    role: 'Avatar, Tag, Tooltip, Popover, Segmented, Collapse, Timeline, Table, Empty, Qr, Schedule, Watermark',
    deps: 'fl_pi_base, fl_pi_data_entry',
  ),
  (
    name: 'fl_pi_feedback',
    role: 'Alert, Toast, Notification, Dialog, Drawer, Progress, Popconfirm',
    deps: 'fl_pi_base',
  ),
  (
    name: 'fl_pi_geo',
    role:
        'CountrySelect, NationalitySelect, PhoneInput, AddressInput (34 VN provinces / 3,321 wards), VnAddressConverter (10,035 mappings), GeoPicker',
    deps: 'fl_pi_base, fl_pi_data_entry',
  ),
  (
    name: 'fl_pi_* (3 standalone)',
    role: 'command, transfer, tour',
    deps: 'fl_pi_base (+ minimal peers)',
  ),
];

/// Changelog release notes displayed on the Changelog page.
const List<
  ({
    String version,
    String date,
    bool latest,
    String summary,
    List<({String type, String text})> entries,
  })
>
piDocsChangelogReleases =
    <
      ({
        String version,
        String date,
        bool latest,
        String summary,
        List<({String type, String text})> entries,
      })
    >[
      (
        version: 'v0.2.3',
        date: '2027-01-03',
        latest: true,
        summary:
            'Patch release aligning all 5 fl_pi_geo widgets with zero-config built-in datasets by default and optional null-defaulted custom dataset overrides.',
        entries: <({String type, String text})>[
          (
            type: 'fix',
            text: 'Standardized optional null-defaulted overrides (countries, nationalities, provinces, wards, oldProvinces, mappings) and zero-argument instantiation across PiCountrySelect, PiNationalitySelect, PiPhoneInput, PiAddressInput, and PiVnAddressConverter.',
          ),
          (
            type: 'test',
            text: 'Added widget tests verifying zero-config defaults and custom override filtering across all 5 fl_pi_geo widgets.',
          ),
        ],
      ),
      (
        version: 'v0.2.2',
        date: '2027-01-03',
        latest: false,
        summary:
            'Patch release adding multi-level cascading submenu support (PiDropdownItem.children) to PiDropdown and a Cascading Menu docs demo.',
        entries: <({String type, String text})>[
          (
            type: 'feat',
            text: 'Added recursive cascading submenus to PiDropdown with 120ms hover-intent, tap toggle, disabled submenu guards, viewport edge flip, PiMotion animations, and ArrowRight/ArrowLeft keyboard navigation.',
          ),
          (
            type: 'docs',
            text: 'Added the Cascading Menu demo section to /widgets/dropdown and updated fl-pi skill documentation.',
          ),
        ],
      ),
      (
        version: 'v0.2.1',
        date: '2027-01-02',
        latest: false,
        summary:
            'Patch release making PiTimePicker ISO 8601 tests UTC-safe and pub.dev publishing workflows idempotent.',
        entries: <({String type, String text})>[
          (
            type: 'fix',
            text: 'Updated PiTimePicker ISO 8601 test to construct timezone-neutral local timestamps so CI runners in UTC (+00:00) pass cleanly.',
          ),
          (
            type: 'ci',
            text: 'Updated publish-pub.yml to query https://pub.dev/api/packages/<pkg> and skip already-published versions for safe retries.',
          ),
        ],
      ),
      (
        version: 'v0.2.0',
        date: '2027-01-02',
        latest: false,
        summary:
            'Unified 0.2.0 release aligning 40px controls, ISO 8601 date-time emission, PiMotion, widget UX parity, and full fl_pi_geo parity.',
        entries: <({String type, String text})>[
          (
            type: 'feat',
            text: 'Enforced exact 40.0px md control heights across single-line inputs/selects/pickers/geo controls and capped PiButton at 40.0px.',
          ),
          (
            type: 'feat',
            text: 'Added shared ISO 8601 date-time utilities and default YYYY-MM-DDTHH:mm:ss±HH:mm emission across PiDatePicker, PiDateRangePicker, PiTimePicker, and PiSchedule.',
          ),
          (
            type: 'feat',
            text: 'Added PiMotion reduced-motion support, PiContextMenu, PiPagination, PiCarousel, PiTree, PiTreeSelect, PiModal.maskClosable, and side-by-side PiVnAddressConverter.',
          ),
        ],
      ),
      (
        version: 'v0.1.3',
        date: '2027-01-01',
        latest: false,
        summary:
            'Full 5-widget @ng-pi/geo v1.12.0 parity in fl_pi_geo with real pure-Dart datasets (249 countries, offline phone AsYouType/E.164 rules, all 34 post-2025 Vietnam provinces / 3,321 wards, and all 63 legacy provinces / 10,035 merger mappings).',
        entries: <({String type, String text})>[
          (
            type: 'feat',
            text: 'Added PiCountrySelect (249 ISO-3166-1 countries), PiNationalitySelect (243 demonyms), PiPhoneInput (offline AsYouType formatting, E.164 parsing, and PiPhoneValue metadata), and PiAddressInput (Vietnam 2-tier + international mode).',
          ),
          (
            type: 'feat',
            text: 'Replaced sample Vietnam geo records with complete compact-indexed pure-Dart datasets covering all 34 post-2025 provinces, 3,321 wards/communes/special zones, 63 legacy provinces, 696 districts, and 10,035 real merger mappings.',
          ),
          (
            type: 'feat',
            text: 'Upgraded PiVnAddressConverter to searchable 3-tier selectors with live conversion status banners, clipboard copy, and Apply to Address callbacks.',
          ),
          (
            type: 'docs',
            text: 'Expanded apps/docs Geo section to all 5 dedicated pages with VI/EN toggles, live PiPhoneValue JSON preview, route aliases for legacy links, and synced SEO/LLM metadata to v0.1.3.',
          ),
        ],
      ),
      (
        version: 'v0.1.2',
        date: '2026-12-30',
        latest: false,
        summary:
            'Per-route static HTML SEO & AI crawler optimization, PiLocalizations integration across packages, 100% public Dartdoc coverage, and pana audit fixes.',
        entries: <({String type, String text})>[
          (
            type: 'feat',
            text: 'Generated per-route semantic HTML shells, JSON-LD structured data, sitemap.xml, and AI crawler directives for all Flutter Web docs routes.',
          ),
          (
            type: 'fix',
            text: 'Resolved pana score deductions across all 10 packages with runnable examples and complete API documentation.',
          ),
        ],
      ),
      (
        version: 'v0.1.0',
        date: '2026-12-28',
        latest: false,
        summary: 'Full @ng-pi parity documentation architecture, 51 dedicated widget pages across 10 modular packages with interactive Dart code demos, web rendering optimizations, and CI/CD automation.',
        entries: <({String type, String text})>[
          (
            type: 'feat',
            text: 'Restructured apps/docs into Docs & Widgets tabs with 5 guide pages, 51 individual widget pages, and expandable PiDemoBox Dart code examples.',
          ),
          (
            type: 'feat',
            text: 'Consolidated the monorepo into 10 focused packages (fl_pi umbrella + 6 core + 3 standalone) by merging Editor, OTP Input, Rate into fl_pi_data_entry and Watermark, Schedule, QR Code into fl_pi_data_display.',
          ),
          (
            type: 'feat',
            text: 'Added responsive PiGrid layout primitive in fl_pi_base and custom π brand favicons across web manifest assets.',
          ),
          (
            type: 'perf',
            text: 'Cached parsed SVG Path geometry in PiIcon, memoized QR matrix encoding in PiQr, added PiTheme value equality, and isolated CustomPainters with RepaintBoundary.',
          ),
          (
            type: 'fix',
            text: 'Added clean 9px spacing between active vertical indicator bars and icons in PiMenu and docs sidebar; prevented caption clipping on PiInput and PiCurrencyInput.',
          ),
          (
            type: 'ci',
            text: 'Added GitHub Actions workflows for Cloudflare deployment (fl-pi.tfe.id.vn) and OIDC-authenticated pub.dev publishing.',
          ),
        ],
      ),
      (
        version: 'v0.0.1',
        date: '2026-12-15',
        latest: false,
        summary: 'Initial Dart Pub Workspace monorepo bootstrap with platform-independent Flutter packages built directly on package:flutter/widgets.dart.',
        entries: <({String type, String text})>[
          (
            type: 'feat',
            text: 'Shipped fl_pi_base theme engine supporting Light/Dark modes, Modern & Pixel presets, and Compact/Default/Comfortable 4px density scaling.',
          ),
          (
            type: 'feat',
            text: 'Implemented core packages (navigation, data_entry, data_display, feedback, geo) and standalone packages mirroring @ng-pi.',
          ),
        ],
      ),
    ];
