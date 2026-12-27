import 'package:fl_pi/fl_pi.dart';

/// Categorized navigation destinations in the `fl-pi` docs showcase.
enum PiDocsSection {
  foundations(
    'foundations',
    'Foundations',
    'Tokens, semantic colors, 4px spacing, typography & vector icons',
    PiIcons.palette,
  ),
  base(
    'base',
    'Base',
    'PiButton, PiIcon, PiSpinner, PiSkeleton, PiOverlay, PiCard, PiBadge & PiSpace',
    PiIcons.box,
  ),
  navigation(
    'navigation',
    'Navigation',
    'PiTabs, PiBreadcrumb, PiDropdown, PiMenu, PiPageHeader, PiFloatButton & PiAnchor',
    PiIcons.compass,
  ),
  dataEntry(
    'data-entry',
    'Data Entry',
    'PiInput, PiTextarea, PiInputNumber, PiSelect, PiCheckbox, PiRadio, PiSwitch & PiSlider',
    PiIcons.sliders,
  ),
  dataDisplay(
    'data-display',
    'Data Display',
    'PiAvatar, PiTag, PiTooltip, PiPopover, PiCollapse, PiTimeline, PiEmpty & PiTable',
    PiIcons.table,
  ),
  feedback(
    'feedback',
    'Feedback',
    'PiAlert, PiToast, PiNotification, PiDialog, PiDrawer, PiProgress & PiPopconfirm',
    PiIcons.bell,
  ),
  geo(
    'geo',
    'Geo',
    'Vietnamese administrative divisions, PiAddressPicker, PiCascader & PiGeoPicker',
    PiIcons.globe,
  );

  const PiDocsSection(this.id, this.title, this.subtitle, this.icon);

  final String id;
  final String title;
  final String subtitle;
  final PiIconData icon;
}

/// Breakpoint & layout dimension constants for the responsive docs shell.
abstract final class PiDocsLayoutConstants {
  static const double desktopBreakpoint = 900;
  static const double sidebarWidth = 268;
  static const double maxContentWidth = 1080;
}

/// Spacing bar entries displayed on the Foundations page.
const List<({String token, double value})> piDocsSpacingEntries =
    <({String token, double value})>[
  (token: 'xs (1x)', value: PiSpacing.xs),
  (token: 'sm (2x)', value: PiSpacing.sm),
  (token: 'md (3x)', value: PiSpacing.md),
  (token: 'lg (4x)', value: PiSpacing.lg),
  (token: 'xl (6x)', value: PiSpacing.xl),
  (token: 'xxl (8x)', value: PiSpacing.xxl),
];
