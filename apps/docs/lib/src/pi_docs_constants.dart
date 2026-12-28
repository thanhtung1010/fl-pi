import 'package:fl_pi/fl_pi.dart';

/// Categorized navigation destinations in the `fl-pi` docs showcase covering
/// Foundations, `fl_pi_base`, all 5 core packages, and all 11 standalone
/// packages individually.
enum PiDocsSection {
  foundations(
    'foundations',
    'Tokens & Foundations',
    'Semantic colors, 4px spacing, typography ramp, radii, shadows & icons',
    PiIcons.palette,
    isStandalone: false,
  ),
  base(
    'base',
    'Base',
    'PiButton, PiBadge, PiCard, PiDivider, PiText, PiIcon, PiSpinner, PiOverlay, PiSkeleton & PiSpace',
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
    'PiInput, PiTextarea, PiInputNumber, PiCurrencyInput, PiSelect, PiCheckbox, PiRadio, PiSwitch & PiSlider',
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
    'PiAddressPicker, PiCascader, PiVnAddressConverter & PiGeoPicker',
    PiIcons.globe,
    isStandalone: false,
  ),
  command(
    'command',
    'Command',
    'fl_pi_command — Fuzzy-searchable Cmd+K command palette & shortcuts',
    PiIcons.search,
    isStandalone: true,
  ),
  editor(
    'editor',
    'Editor',
    'fl_pi_editor — Rich text formatting toolbar, safe links & HTML/Block output',
    PiIcons.fileText,
    isStandalone: true,
  ),
  otpInput(
    'otp-input',
    'OTP Input',
    'fl_pi_otp_input — Multi-box PIN verification with paste distribution',
    PiIcons.lock,
    isStandalone: true,
  ),
  rate(
    'rate',
    'Rate',
    'fl_pi_rate — Half-star rating control with tooltips & keyboard arrows',
    PiIcons.star,
    isStandalone: true,
  ),
  transfer(
    'transfer',
    'Transfer',
    'fl_pi_transfer — Dual-list searchable item transfer control',
    PiIcons.arrowRight,
    isStandalone: true,
  ),
  qr(
    'qr',
    'QR',
    'fl_pi_qr — Pure-Flutter ISO/IEC 18004 QR code renderer (Modern & Pixel)',
    PiIcons.layers,
    isStandalone: true,
  ),
  calendar(
    'calendar',
    'Calendar',
    'fl_pi_calendar — Month/year calendar & date-range picker',
    PiIcons.calendar,
    isStandalone: true,
  ),
  schedule(
    'schedule',
    'Schedule',
    'fl_pi_schedule — Day, Week, Month & Agenda event scheduler',
    PiIcons.clock,
    isStandalone: true,
  ),
  tour(
    'tour',
    'Tour',
    'fl_pi_tour — Spotlight cutout onboarding walkthrough',
    PiIcons.sparkles,
    isStandalone: true,
  ),
  watermark(
    'watermark',
    'Watermark',
    'fl_pi_watermark — Click-through diagonal tiled watermark overlay',
    PiIcons.eye,
    isStandalone: true,
  ),
  calculator(
    'calculator',
    'Calculator',
    'fl_pi_calculator — Standard & scientific expression calculator',
    PiIcons.code,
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
