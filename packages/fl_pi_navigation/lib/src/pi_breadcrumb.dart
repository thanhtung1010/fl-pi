import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Separator style for [PiBreadcrumb].
enum PiBreadcrumbSeparator {
  /// The chevron option for [PiBreadcrumbSeparator].
  chevron,

  /// The slash option for [PiBreadcrumbSeparator].
  slash,
}

/// Item descriptor for [PiBreadcrumb].
@immutable
class PiBreadcrumbItem {
  /// Creates a [PiBreadcrumbItem].
  const PiBreadcrumbItem({
    required this.label,
    this.icon,
    this.disabled = false,
    this.onTap,
  });

  /// Display text label.
  final String label;

  /// Vector icon data rendered by this widget or entry.
  final PiIconData? icon;

  /// Whether disabled is enabled.
  final bool disabled;

  /// Callback invoked when tapped.
  final VoidCallback? onTap;
}

/// Hierarchical breadcrumb trail with optional `maxItems` collapse and
/// interactive ellipsis expansion.
class PiBreadcrumb extends StatefulWidget {
  /// Creates a [PiBreadcrumb].
  const PiBreadcrumb({
    super.key,
    required this.items,
    this.separator = PiBreadcrumbSeparator.chevron,
    this.customSeparator,
    this.maxItems,
  });

  /// Ordered list of item descriptors.
  final List<PiBreadcrumbItem> items;

  /// The separator configuration value.
  final PiBreadcrumbSeparator separator;

  /// The custom separator configuration value.
  final Widget? customSeparator;

  /// The max items configuration value.
  final int? maxItems;

  @override
  State<PiBreadcrumb> createState() => _PiBreadcrumbState();
}

class _PiBreadcrumbState extends State<PiBreadcrumb> {
  bool _expanded = false;
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    final bool shouldCollapse =
        !_expanded &&
        widget.maxItems != null &&
        widget.maxItems! >= 2 &&
        widget.items.length > widget.maxItems!;

    final List<({PiBreadcrumbItem? item, bool isEllipsis, int index})> entries =
        <({PiBreadcrumbItem? item, bool isEllipsis, int index})>[];

    if (shouldCollapse) {
      entries.add((item: widget.items.first, isEllipsis: false, index: 0));
      entries.add((item: null, isEllipsis: true, index: -1));
      final int tailCount = widget.maxItems! - 1;
      final int start = widget.items.length - tailCount;
      for (int i = start; i < widget.items.length; i++) {
        entries.add((item: widget.items[i], isEllipsis: false, index: i));
      }
    } else {
      for (int i = 0; i < widget.items.length; i++) {
        entries.add((item: widget.items[i], isEllipsis: false, index: i));
      }
    }

    Widget buildSeparator() {
      if (widget.customSeparator != null) {
        return widget.customSeparator!;
      }
      if (widget.separator == PiBreadcrumbSeparator.slash) {
        return Text(
          '/',
          style: theme.typography.body.copyWith(
            fontSize: 13,
            color: c.textMuted,
          ),
        );
      }
      return PiIcon(PiIcons.chevronRight, size: 14, color: c.textMuted);
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: theme.spacing(1.5),
      runSpacing: theme.spacing(1),
      children: <Widget>[
        for (int i = 0; i < entries.length; i++) ...<Widget>[
          if (entries[i].isEllipsis)
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => setState(() => _expanded = true),
                child: Container(
                  width: 28,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.bgSubtle,
                    borderRadius: BorderRadius.circular(theme.radii.sm),
                    border: Border.all(
                      color: c.border,
                      width: theme.borders.thin,
                    ),
                  ),
                  child: PiIcon(
                    PiIcons.ellipsis,
                    size: 14,
                    color: c.textSecondary,
                  ),
                ),
              ),
            )
          else
            _buildEntry(
              theme: theme,
              item: entries[i].item!,
              index: entries[i].index,
              isLast: i == entries.length - 1,
            ),
          if (i < entries.length - 1) buildSeparator(),
        ],
      ],
    );
  }

  Widget _buildEntry({
    required PiTheme theme,
    required PiBreadcrumbItem item,
    required int index,
    required bool isLast,
  }) {
    final PiColorPalette c = theme.colors;
    final bool isInteractive = !isLast && !item.disabled && item.onTap != null;
    final bool isHovered = _hoveredIndex == index && isInteractive;

    final Color textColor = item.disabled
        ? c.textDisabled
        : (isLast ? c.text : (isHovered ? c.text : c.textMuted));

    return MouseRegion(
      cursor: item.disabled
          ? SystemMouseCursors.forbidden
          : (isInteractive
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic),
      onEnter: (_) => setState(() => _hoveredIndex = index),
      onExit: (_) => setState(() {
        if (_hoveredIndex == index) {
          _hoveredIndex = null;
        }
      }),
      child: GestureDetector(
        onTap: isInteractive ? item.onTap : null,
        child: AnimatedContainer(
          duration: theme.motion.fast,
          curve: theme.motion.easeOut,
          padding: const EdgeInsets.symmetric(
            horizontal: PiSpacing.sm,
            vertical: PiSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: isLast || isHovered
                ? c.bgSubtle
                : c.surface.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(theme.radii.sm),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              if (item.icon != null) ...<Widget>[
                PiIcon(
                  item.icon!,
                  size: 14,
                  color: isLast ? c.primary : textColor,
                ),
                const SizedBox(width: PiSpacing.xs),
              ],
              Text(
                item.label,
                textHeightBehavior: piNormalizedTextHeightBehavior,
                style: theme.typography.body.copyWith(
                  fontSize: 13.5,
                  fontWeight: isLast ? FontWeight.w600 : FontWeight.w400,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
