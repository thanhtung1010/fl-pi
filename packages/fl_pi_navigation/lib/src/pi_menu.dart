import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Descriptor for an entry or nested group inside [PiMenu].
@immutable
class PiMenuItem {
  const PiMenuItem({
    required this.id,
    required this.label,
    this.icon,
    this.badge,
    this.disabled = false,
    this.children = const <PiMenuItem>[],
  });

  final String id;
  final String label;
  final PiIconData? icon;
  final String? badge;
  final bool disabled;
  final List<PiMenuItem> children;

  bool get hasChildren => children.isNotEmpty;
}

/// Collapsible sidebar/tree navigation menu with active indicator bar, nested
/// expandable groups, and icon-rail collapsed mode.
class PiMenu extends StatefulWidget {
  const PiMenu({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onSelect,
    this.collapsed = false,
    this.expandedWidth = 240,
    this.collapsedWidth = 56,
    this.initialExpandedIds = const <String>{},
    this.bordered = true,
  });

  final List<PiMenuItem> items;
  final String selectedId;
  final ValueChanged<String> onSelect;
  final bool collapsed;
  final double expandedWidth;
  final double collapsedWidth;
  final Set<String> initialExpandedIds;
  final bool bordered;

  @override
  State<PiMenu> createState() => _PiMenuState();
}

class _PiMenuState extends State<PiMenu> {
  late final Set<String> _expandedIds;
  String? _hoveredId;

  @override
  void initState() {
    super.initState();
    _expandedIds = Set<String>.from(widget.initialExpandedIds);
    // Auto-expand groups containing the currently selected item.
    for (final PiMenuItem item in widget.items) {
      if (_containsId(item, widget.selectedId)) {
        _expandedIds.add(item.id);
      }
    }
  }

  bool _containsId(PiMenuItem item, String target) {
    if (item.id == target) {
      return true;
    }
    for (final PiMenuItem child in item.children) {
      if (_containsId(child, target)) {
        return true;
      }
    }
    return false;
  }

  void _toggleGroup(String id) {
    setState(() {
      if (_expandedIds.contains(id)) {
        _expandedIds.remove(id);
      } else {
        _expandedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    return AnimatedContainer(
      duration: theme.motion.slow,
      curve: theme.motion.easeOut,
      width: widget.collapsed ? widget.collapsedWidth : widget.expandedWidth,
      padding: EdgeInsets.all(widget.collapsed ? 6 : 8),
      decoration: BoxDecoration(
        color: c.bgSubtle,
        borderRadius: BorderRadius.circular(theme.radii.xl),
        border: widget.bordered
            ? Border.all(
                color: c.border,
                width: theme.borders.thin,
              )
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final PiMenuItem item in widget.items)
            _buildItem(theme: theme, item: item, depth: 0),
        ],
      ),
    );
  }

  Widget _buildItem({
    required PiTheme theme,
    required PiMenuItem item,
    required int depth,
  }) {
    final PiColorPalette c = theme.colors;
    final bool isSelected = item.id == widget.selectedId;
    final bool isBranchActive =
        item.hasChildren && _containsId(item, widget.selectedId);
    final bool isExpanded = _expandedIds.contains(item.id) && !widget.collapsed;
    final bool isHovered = _hoveredId == item.id && !item.disabled;

    final Color bg = isSelected
        ? c.bgSelected
        : (isHovered ? c.surfaceHover : c.surface.withValues(alpha: 0));
    final Color fg = item.disabled
        ? c.textDisabled
        : (isSelected || isBranchActive ? c.primary : c.textSecondary);

    final double height = depth == 0 ? 38 : 32;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        MouseRegion(
          cursor: item.disabled
              ? SystemMouseCursors.forbidden
              : SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hoveredId = item.id),
          onExit: (_) => setState(() {
            if (_hoveredId == item.id) {
              _hoveredId = null;
            }
          }),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: item.disabled
                ? null
                : () {
                    if (item.hasChildren && !widget.collapsed) {
                      _toggleGroup(item.id);
                    } else {
                      widget.onSelect(item.id);
                    }
                  },
            child: AnimatedContainer(
              duration: theme.motion.fast,
              curve: theme.motion.easeOut,
              height: height,
              margin: const EdgeInsets.symmetric(vertical: 2),
              padding: EdgeInsets.only(
                left: widget.collapsed ? 0 : (depth == 0 ? 6 : 22),
                right: widget.collapsed ? 0 : 12,
              ),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(theme.radii.md),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  if (isSelected)
                    Positioned(
                      left: widget.collapsed ? 2 : 0,
                      top: 8,
                      bottom: 8,
                      child: Container(
                        width: 3,
                        decoration: BoxDecoration(
                          color: c.primary,
                          borderRadius: BorderRadius.circular(theme.radii.full),
                        ),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.only(
                      left: widget.collapsed ? 0 : 12,
                    ),
                    child: Row(
                      mainAxisAlignment: widget.collapsed
                          ? MainAxisAlignment.center
                          : MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        if (item.icon != null)
                          Padding(
                            padding: EdgeInsets.only(
                              right: widget.collapsed ? 0 : PiSpacing.sm,
                            ),
                            child: PiIcon(item.icon!, size: 16, color: fg),
                          ),
                        if (!widget.collapsed) ...<Widget>[
                          Expanded(
                            child: Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textHeightBehavior:
                                  piNormalizedTextHeightBehavior,
                              style: theme.typography.body.copyWith(
                                fontSize: depth == 0 ? 13 : 12.5,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: fg,
                              ),
                            ),
                          ),
                          if (item.badge != null) ...<Widget>[
                            const SizedBox(width: PiSpacing.sm),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: isSelected ? c.primary : c.bgMuted,
                                borderRadius: BorderRadius.circular(
                                  theme.isPixel ? 0 : theme.radii.full,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                child: Text(
                                  item.badge!,
                                  textHeightBehavior:
                                      piNormalizedTextHeightBehavior,
                                  style: theme.typography.caption.copyWith(
                                    fontSize: 10.5,
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? c.primaryFg
                                        : c.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          if (item.hasChildren) ...<Widget>[
                            const SizedBox(width: PiSpacing.xs),
                            AnimatedRotation(
                              duration: theme.motion.normal,
                              curve: theme.motion.easeOut,
                              turns: isExpanded ? 0.5 : 0.0,
                              child: PiIcon(
                                PiIcons.chevronDown,
                                size: 14,
                                color: c.textMuted,
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (item.hasChildren && !widget.collapsed)
          AnimatedSize(
            duration: theme.motion.normal,
            curve: theme.motion.easeOut,
            alignment: Alignment.topCenter,
            child: isExpanded
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (final PiMenuItem child in item.children)
                        _buildItem(
                          theme: theme,
                          item: child,
                          depth: depth + 1,
                        ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
      ],
    );
  }
}
