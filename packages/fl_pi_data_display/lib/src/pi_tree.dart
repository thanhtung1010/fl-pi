import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/widgets.dart';

/// Hierarchical tree node descriptor for [PiTree].
@immutable
class PiTreeNode {
  /// Creates a [PiTreeNode].
  const PiTreeNode({
    required this.key,
    required this.label,
    this.icon,
    this.disabled = false,
    this.children = const <PiTreeNode>[],
  });

  /// Unique string key identifying this node.
  final String key;

  /// Human-readable display label.
  final String label;

  /// Optional leading icon rendered before the label.
  final PiIconData? icon;

  /// Whether this node ignores interaction.
  final bool disabled;

  /// Nested child nodes.
  final List<PiTreeNode> children;

  /// Whether this node has nested children.
  bool get hasChildren => children.isNotEmpty;
}

/// Pure-Flutter expandable tree view supporting selection and multi-check
/// modes.
///
/// Mirrors `@ng-pi`'s `PiTree`: when [checkable] is `true`, single-row purple
/// selection highlighting is suppressed so checkboxes carry the sole active
/// state.
class PiTree extends StatefulWidget {
  /// Creates a [PiTree].
  const PiTree({
    super.key,
    required this.nodes,
    this.checkable = false,
    this.selectable = true,
    this.defaultExpandAll = false,
    this.expandedKeys,
    this.selectedKeys = const <String>{},
    this.checkedKeys = const <String>{},
    this.onExpand,
    this.onSelect,
    this.onCheck,
    this.showLine = false,
  });

  /// Top-level tree nodes.
  final List<PiTreeNode> nodes;

  /// Whether checkboxes are rendered on each node. When `true`, single-row
  /// selection highlighting is suppressed.
  final bool checkable;

  /// Whether rows can be selected (ignored when [checkable] is `true`).
  final bool selectable;

  /// Whether all parent nodes start expanded on initial mount.
  final bool defaultExpandAll;

  /// Optional externally controlled expanded node keys.
  final Set<String>? expandedKeys;

  /// Currently selected node keys (used only when `!checkable`).
  final Set<String> selectedKeys;

  /// Currently checked node keys (used when [checkable] is `true`).
  final Set<String> checkedKeys;

  /// Callback invoked when expanded node keys change.
  final ValueChanged<Set<String>>? onExpand;

  /// Callback invoked when selected node keys change.
  final ValueChanged<Set<String>>? onSelect;

  /// Callback invoked when checked node keys change.
  final ValueChanged<Set<String>>? onCheck;

  /// Whether vertical hierarchy guide lines are rendered.
  final bool showLine;

  @override
  State<PiTree> createState() => _PiTreeState();
}

class _PiTreeState extends State<PiTree> {
  final Set<String> _internalExpanded = <String>{};
  bool _defaultExpandSeeded = false;
  String? _hoveredKey;

  Set<String> get _effectiveExpanded =>
      widget.expandedKeys ?? _internalExpanded;

  @override
  void initState() {
    super.initState();
    _seedDefaultExpandedIfNeeded();
  }

  @override
  void didUpdateWidget(PiTree oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.defaultExpandAll && !_defaultExpandSeeded) {
      _seedDefaultExpandedIfNeeded();
    }
  }

  void _seedDefaultExpandedIfNeeded() {
    if (!widget.defaultExpandAll || _defaultExpandSeeded) {
      return;
    }
    _collectParentKeys(widget.nodes, _internalExpanded);
    _defaultExpandSeeded = true;
  }

  void _collectParentKeys(List<PiTreeNode> nodes, Set<String> out) {
    for (final PiTreeNode n in nodes) {
      if (n.hasChildren) {
        out.add(n.key);
        _collectParentKeys(n.children, out);
      }
    }
  }

  void _collectAllKeys(PiTreeNode node, List<String> out) {
    if (!node.disabled) {
      out.add(node.key);
    }
    for (final PiTreeNode child in node.children) {
      _collectAllKeys(child, out);
    }
  }

  void _toggleExpand(String key) {
    final Set<String> next = Set<String>.from(_effectiveExpanded);
    if (next.contains(key)) {
      next.remove(key);
    } else {
      next.add(key);
    }
    if (widget.expandedKeys == null) {
      setState(() {
        _internalExpanded
          ..clear()
          ..addAll(next);
      });
    }
    widget.onExpand?.call(next);
  }

  void _toggleCheck(PiTreeNode node) {
    if (node.disabled) {
      return;
    }
    final List<String> subtreeKeys = <String>[];
    _collectAllKeys(node, subtreeKeys);
    final Set<String> next = Set<String>.from(widget.checkedKeys);
    final bool allChecked = subtreeKeys.every(next.contains);
    if (allChecked) {
      next.removeAll(subtreeKeys);
    } else {
      next.addAll(subtreeKeys);
    }
    widget.onCheck?.call(next);
  }

  void _handleRowTap(PiTreeNode node) {
    if (node.disabled) {
      return;
    }
    if (widget.checkable) {
      _toggleCheck(node);
      return;
    }
    if (!widget.selectable) {
      if (node.hasChildren) {
        _toggleExpand(node.key);
      }
      return;
    }
    widget.onSelect?.call(<String>{node.key});
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: _buildNodes(theme, widget.nodes, 0),
    );
  }

  List<Widget> _buildNodes(
    PiTheme theme,
    List<PiTreeNode> nodes,
    int depth,
  ) {
    final PiColorPalette c = theme.colors;
    final bool isSelectable = widget.selectable && !widget.checkable;
    final List<Widget> out = <Widget>[];

    for (final PiTreeNode node in nodes) {
      final bool expanded = _effectiveExpanded.contains(node.key);
      final bool isSelected =
          isSelectable && widget.selectedKeys.contains(node.key);
      final bool isHovered = _hoveredKey == node.key && !node.disabled;

      bool checked = false;
      bool indeterminate = false;
      if (widget.checkable) {
        final List<String> subtree = <String>[];
        _collectAllKeys(node, subtree);
        final int checkedCount = subtree
            .where(widget.checkedKeys.contains)
            .length;
        checked = subtree.isNotEmpty && checkedCount == subtree.length;
        indeterminate = checkedCount > 0 && checkedCount < subtree.length;
      }

      final Color bg = isSelected
          ? c.bgSelected
          : (isHovered ? c.surfaceHover : c.surface.withValues(alpha: 0));
      final Color fg = node.disabled
          ? c.textDisabled
          : (isSelected ? c.primary : c.text);

      out.add(
        Semantics(
          selected: widget.checkable ? null : isSelected,
          expanded: node.hasChildren ? expanded : null,
          label: node.label,
          child: MouseRegion(
            cursor: node.disabled
                ? SystemMouseCursors.forbidden
                : SystemMouseCursors.click,
            onEnter: (_) => setState(() => _hoveredKey = node.key),
            onExit: (_) => setState(() {
              if (_hoveredKey == node.key) {
                _hoveredKey = null;
              }
            }),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: node.disabled ? null : () => _handleRowTap(node),
              child: Container(
                height: 36,
                padding: EdgeInsets.only(left: 6.0 + depth * 20.0, right: 8),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(theme.radii.sm),
                  border: widget.showLine && depth > 0
                      ? Border(
                          left: BorderSide(
                            color: c.border,
                            width: theme.borders.thin,
                          ),
                        )
                      : null,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    if (node.hasChildren)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _toggleExpand(node.key),
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: Center(
                            child: AnimatedRotation(
                              duration: PiMotion.fastOf(context),
                              curve: PiMotion.easeStandard,
                              turns: expanded ? 0.25 : 0.0,
                              child: PiIcon(
                                PiIcons.chevronRight,
                                size: 13,
                                color: c.textMuted,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 22),
                    if (widget.checkable) ...<Widget>[
                      const SizedBox(width: 4),
                      PiCheckbox(
                        checked: checked,
                        indeterminate: indeterminate,
                        disabled: node.disabled,
                        size: PiCheckboxSize.sm,
                        onChanged: (_) => _toggleCheck(node),
                      ),
                    ],
                    if (node.icon != null) ...<Widget>[
                      const SizedBox(width: 6),
                      PiIcon(node.icon!, size: 14, color: fg),
                    ],
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        node.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textHeightBehavior: piNormalizedTextHeightBehavior,
                        style: theme.typography.body.copyWith(
                          fontSize: 13.5,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: fg,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      if (node.hasChildren && expanded) {
        out.addAll(_buildNodes(theme, node.children, depth + 1));
      }
    }

    return out;
  }
}
