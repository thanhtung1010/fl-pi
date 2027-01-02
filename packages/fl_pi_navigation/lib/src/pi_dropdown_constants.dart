/// Layout and interaction constants for [PiDropdown] and its cascading submenus.
abstract final class PiDropdownConstants {
  /// Hover-intent delay before opening or switching a cascading submenu.
  static const Duration hoverIntentDelay = Duration(milliseconds: 120);

  /// Horizontal gap between a parent menu panel and its child submenu panel.
  static const double submenuHorizontalGap = 4.0;

  /// Vertical offset aligning a child submenu panel beside its parent row.
  static const double submenuVerticalOffset = -4.0;

  /// Minimum padding kept between a submenu panel and viewport edges.
  static const double viewportPadding = 8.0;

  /// Default row height for dropdown menu items.
  static const double itemHeight = 36.0;

  /// Inner padding of dropdown menu panels.
  static const double panelPadding = 8.0;
}
