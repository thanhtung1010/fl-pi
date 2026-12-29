import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Visual indicator style for [PiAnchor].
enum PiAnchorVariant {
  /// The line option for [PiAnchorVariant].
  line,

  /// The pill option for [PiAnchorVariant].
  pill,

  /// The dot option for [PiAnchorVariant].
  dot,
}

/// Anchor navigation link descriptor (supports nested items in vertical mode).
@immutable
class PiAnchorItem {
  /// Creates a [PiAnchorItem].
  const PiAnchorItem({
    required this.id,
    required this.title,
    this.children = const <PiAnchorItem>[],
  });

  /// Unique identifier for this item.
  final String id;

  /// Primary heading text.
  final String title;

  /// Child widgets arranged inside this container.
  final List<PiAnchorItem> children;
}

/// Table-of-contents anchor navigation rail with `line`, `pill`, and `dot`
/// active indicator styles.
class PiAnchor extends StatefulWidget {
  /// Creates a [PiAnchor].
  const PiAnchor({
    super.key,
    required this.items,
    required this.activeId,
    required this.onSelect,
    this.direction = Axis.vertical,
    this.variant = PiAnchorVariant.line,
  });

  /// Ordered list of item descriptors.
  final List<PiAnchorItem> items;

  /// Identifier of the currently active item.
  final String activeId;

  /// Callback invoked when an item is selected.
  final ValueChanged<String> onSelect;

  /// Primary layout axis direction.
  final Axis direction;

  /// Visual style variant.
  final PiAnchorVariant variant;

  @override
  State<PiAnchor> createState() => _PiAnchorState();
}

class _PiAnchorState extends State<PiAnchor> {
  String? _hoveredId;

  List<({PiAnchorItem item, bool isChild})> _flattenedItems() {
    final List<({PiAnchorItem item, bool isChild})> result =
        <({PiAnchorItem item, bool isChild})>[];
    for (final PiAnchorItem item in widget.items) {
      result.add((item: item, isChild: false));
      if (widget.direction == Axis.vertical) {
        for (final PiAnchorItem child in item.children) {
          result.add((item: child, isChild: true));
        }
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final List<({PiAnchorItem item, bool isChild})> flat = _flattenedItems();

    if (widget.direction == Axis.horizontal) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final ({PiAnchorItem item, bool isChild}) entry in flat)
              _buildHorizontalItem(theme: theme, item: entry.item),
          ],
        ),
      );
    }

    return DecoratedBox(
      decoration: widget.variant == PiAnchorVariant.pill
          ? const BoxDecoration()
          : BoxDecoration(
              border: Border(left: BorderSide(color: c.border, width: 2)),
            ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final ({PiAnchorItem item, bool isChild}) entry in flat)
            _buildVerticalItem(
              theme: theme,
              item: entry.item,
              isChild: entry.isChild,
            ),
        ],
      ),
    );
  }

  Widget _buildVerticalItem({
    required PiTheme theme,
    required PiAnchorItem item,
    required bool isChild,
  }) {
    final PiColorPalette c = theme.colors;
    final bool isActive = item.id == widget.activeId;
    final bool isHovered = _hoveredId == item.id;

    final Color fg = isActive
        ? c.primary
        : (isHovered ? c.text : c.textSecondary);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hoveredId = item.id),
      onExit: (_) => setState(() {
        if (_hoveredId == item.id) {
          _hoveredId = null;
        }
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onSelect(item.id),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.centerLeft,
          children: <Widget>[
            AnimatedContainer(
              duration: theme.motion.fast,
              curve: theme.motion.easeOut,
              height: 32,
              alignment: Alignment.centerLeft,
              padding: EdgeInsets.only(left: isChild ? 24 : 14, right: 12),
              decoration: BoxDecoration(
                color: widget.variant == PiAnchorVariant.pill && isActive
                    ? c.primary.withValues(alpha: 0.14)
                    : (isHovered
                          ? c.surfaceHover.withValues(alpha: 0.5)
                          : c.surface.withValues(alpha: 0)),
                borderRadius: BorderRadius.circular(theme.radii.md),
              ),
              child: Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textHeightBehavior: piNormalizedTextHeightBehavior,
                style: theme.typography.body.copyWith(
                  fontSize: isChild ? 12 : 13,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: fg,
                ),
              ),
            ),
            if (widget.variant == PiAnchorVariant.line && isActive)
              Positioned(
                left: -2,
                top: 4,
                bottom: 4,
                child: Container(width: 2, color: c.primary),
              ),
            if (widget.variant == PiAnchorVariant.dot && isActive)
              Positioned(
                left: -4,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: c.primary,
                    borderRadius: BorderRadius.circular(
                      theme.isPixel ? 0 : theme.radii.full,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalItem({
    required PiTheme theme,
    required PiAnchorItem item,
  }) {
    final PiColorPalette c = theme.colors;
    final bool isActive = item.id == widget.activeId;
    final bool isHovered = _hoveredId == item.id;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hoveredId = item.id),
      onExit: (_) => setState(() {
        if (_hoveredId == item.id) {
          _hoveredId = null;
        }
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onSelect(item.id),
        child: AnimatedContainer(
          duration: theme.motion.fast,
          curve: theme.motion.easeOut,
          height: 32,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: widget.variant == PiAnchorVariant.pill && isActive
                ? c.primary.withValues(alpha: 0.14)
                : c.surface.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(theme.radii.md),
            border: widget.variant == PiAnchorVariant.line
                ? Border(
                    bottom: BorderSide(
                      color: isActive ? c.primary : c.border,
                      width: 2,
                    ),
                  )
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              if (widget.variant == PiAnchorVariant.dot &&
                  isActive) ...<Widget>[
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: c.primary,
                    borderRadius: BorderRadius.circular(
                      theme.isPixel ? 0 : theme.radii.full,
                    ),
                  ),
                ),
                const SizedBox(width: PiSpacing.xs),
              ],
              Text(
                item.title,
                textHeightBehavior: piNormalizedTextHeightBehavior,
                style: theme.typography.body.copyWith(
                  fontSize: 13,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: isActive
                      ? c.primary
                      : (isHovered ? c.text : c.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
