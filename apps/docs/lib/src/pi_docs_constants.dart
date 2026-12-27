import 'package:fl_pi_base/fl_pi_base.dart';

/// Navigation destinations in the `fl-pi` docs showcase.
enum PiDocsSection {
  tokens('Tokens & Foundations', 'Colors, 4px spacing, typography, radii & shadows'),
  components('fl_pi_base Components', 'PiButton, PiBadge, PiCard, PiDivider & PiText');

  const PiDocsSection(this.title, this.subtitle);

  final String title;
  final String subtitle;
}

/// Breakpoint & layout dimension constants for the responsive docs shell.
abstract final class PiDocsLayoutConstants {
  static const double desktopBreakpoint = 840;
  static const double sidebarWidth = 264;
  static const double maxContentWidth = 1040;
}

/// Spacing bar entries displayed on the Tokens & Foundations page.
const List<({String token, double value})> piDocsSpacingEntries =
    <({String token, double value})>[
  (token: 'xs (1x)', value: PiSpacing.xs),
  (token: 'sm (2x)', value: PiSpacing.sm),
  (token: 'md (3x)', value: PiSpacing.md),
  (token: 'lg (4x)', value: PiSpacing.lg),
  (token: 'xl (6x)', value: PiSpacing.xl),
  (token: 'xxl (8x)', value: PiSpacing.xxl),
];
