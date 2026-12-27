import 'package:fl_pi/fl_pi.dart';

/// Categorized navigation destinations in the `fl-pi` docs showcase.
enum PiDocsSection {
  foundations(
    'foundations',
    'Foundations',
    'Tokens, semantic colors, 4px spacing, typography & vector icons',
    PiIcons.palette,
    isStandalone: false,
  ),
  base(
    'base',
    'Base',
    'PiButton, PiIcon, PiSpinner, PiSkeleton, PiOverlay, PiCard, PiBadge & PiSpace',
    PiIcons.box,
    isStandalone: false,
  ),
  navigation(
    'navigation',
    'Navigation',
    'PiTabs, PiBreadcrumb, PiDropdown, PiMenu, PiPageHeader, PiFloatButton & PiAnchor',
    PiIcons.compass,
    isStandalone: false,
  ),
  dataEntry(
    'data-entry',
    'Data Entry',
    'PiInput, PiTextarea, PiInputNumber, PiSelect, PiCheckbox, PiRadio, PiSwitch & PiSlider',
    PiIcons.sliders,
    isStandalone: false,
  ),
  dataDisplay(
    'data-display',
    'Data Display',
    'PiAvatar, PiTag, PiTooltip, PiPopover, PiCollapse, PiTimeline, PiEmpty & PiTable',
    PiIcons.table,
    isStandalone: false,
  ),
  feedback(
    'feedback',
    'Feedback',
    'PiAlert, PiToast, PiNotification, PiDialog, PiDrawer, PiProgress & PiPopconfirm',
    PiIcons.bell,
    isStandalone: false,
  ),
  geo(
    'geo',
    'Geo',
    'Vietnamese administrative divisions, PiAddressPicker, PiCascader & PiGeoPicker',
    PiIcons.globe,
    isStandalone: false,
  ),
  commandTour(
    'command-tour',
    'Command & Tour',
    'PiCommandPalette (Cmd+K fuzzy search) and PiTour spotlight walkthrough',
    PiIcons.sparkles,
    isStandalone: true,
  ),
  otpRateTransfer(
    'otp-rate-transfer',
    'OTP, Rate & Transfer',
    'PiOtpInput, PiRate half-star rating, and PiTransfer dual-list selector',
    PiIcons.lock,
    isStandalone: true,
  ),
  qrWatermark(
    'qr-watermark',
    'QR & Watermark',
    'Pure-Flutter PiQr encoder/renderer and PiWatermark diagonal overlay',
    PiIcons.layers,
    isStandalone: true,
  ),
  calculator(
    'calculator',
    'Calculator',
    'Standard & scientific PiCalculator with safe recursive-descent parser',
    PiIcons.code,
    isStandalone: true,
  ),
  calendarSchedule(
    'calendar-schedule',
    'Calendar & Schedule',
    'PiCalendar month/year date-range picker and PiSchedule day/week grid',
    PiIcons.calendar,
    isStandalone: true,
  ),
  editor(
    'editor',
    'Rich Text Editor',
    'PiEditor formatting toolbar, safe link validation, and HTML/Block output',
    PiIcons.fileText,
    isStandalone: true,
  );

  const PiDocsSection(
    this.id,
    this.title,
    this.subtitle,
    this.icon, {
    required this.isStandalone,
  });

  final String id;
  final String title;
  final String subtitle;
  final PiIconData icon;
  final bool isStandalone;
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
