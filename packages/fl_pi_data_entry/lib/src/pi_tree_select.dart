import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_input.dart';

/// Hierarchical tree node descriptor for [PiTreeSelect].
@immutable
class PiTreeSelectNode {
  /// Creates a [PiTreeSelectNode].
  const PiTreeSelectNode({
    required this.key,
    required this.label,
    this.children = const <PiTreeSelectNode>[],
    this.disabled = false,
  });

  /// Unique string key identifying this node.
  final String key;

  /// Human-readable display label.
  final String label;

  /// Nested child nodes.
  final List<PiTreeSelectNode> children;

  /// Whether this node ignores interaction.
  final bool disabled;

  /// Whether this node has nested children.
  bool get hasChildren => children.isNotEmpty;
}

/// Hierarchical tree selector backed by [PiOverlay] with exact `40px` `md`
/// trigger height, live search, reliable parent expand/collapse, and
/// `allowSelectParent` guard (defaults to `false`, so tapping a parent node
/// toggles expansion unless `allowSelectParent: true` is passed).
class PiTreeSelect extends StatefulWidget {
  /// Creates a [PiTreeSelect].
  const PiTreeSelect({
    super.key,
    required this.nodes,
    this.value,
    this.onChanged,
    this.multiple = false,
    this.values = const <String>[],
    this.onMultiChanged,
    this.allowSelectParent = false,
    this.defaultExpandAll = false,
    this.searchable = true,
    this.allowClear = true,
    this.label,
    this.placeholder = 'Select node...',
    this.searchPlaceholder = 'Search...',
    this.emptyText = 'No matching nodes',
    this.hintText,
    this.errorText,
    this.size = PiInputSize.md,
    this.status = PiInputStatus.standard,
    this.disabled = false,
    this.readOnly = false,
  });

  /// Top-level tree nodes.
  final List<PiTreeSelectNode> nodes;

  /// Selected node key in single-select mode.
  final String? value;

  /// Callback invoked when the selected node key changes.
  final ValueChanged<String?>? onChanged;

  /// Whether multiple nodes can be selected.
  final bool multiple;

  /// Selected node keys in multi-select mode.
  final List<String> values;

  /// Callback invoked when multi-select node keys change.
  final ValueChanged<List<String>>? onMultiChanged;

  /// Whether tapping a parent node selects it instead of expanding/collapsing.
  /// Defaults to `false` (parent tap toggles expand/collapse).
  final bool allowSelectParent;

  /// Whether all parent nodes start expanded on initial mount.
  final bool defaultExpandAll;

  /// Whether a live filter search box is rendered inside the dropdown.
  final bool searchable;

  /// Whether a clear button is displayed when a selection exists.
  final bool allowClear;

  /// Optional field label rendered above the trigger.
  final String? label;

  /// Placeholder shown when no node is selected.
  final String placeholder;

  /// Search input placeholder.
  final String searchPlaceholder;

  /// Empty-results caption.
  final String emptyText;

  /// Optional helper caption below the control.
  final String? hintText;

  /// Optional error message below the control.
  final String? errorText;

  /// Control height variant (`sm: 32`, `md: 40`, `lg: 44`).
  final PiInputSize size;

  /// Semantic validation status tone.
  final PiInputStatus status;

  /// Whether the control ignores interaction.
  final bool disabled;

  /// Whether interaction is blocked while keeping readable contrast.
  final bool readOnly;

  @override
  State<PiTreeSelect> createState() => _PiTreeSelectState();
}

class _PiTreeSelectState extends State<PiTreeSelect> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  bool _open = false;
  bool _hovered = false;
  String _query = '';
  bool _defaultExpandSeeded = false;
  final Set<String> _expandedKeys = <String>{};

  bool get _isInteractive => !widget.disabled && !widget.readOnly;

  @override
  void initState() {
    super.initState();
    _seedDefaultExpandedIfNeeded();
  }

  @override
  void didUpdateWidget(PiTreeSelect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.defaultExpandAll && !_defaultExpandSeeded) {
      _seedDefaultExpandedIfNeeded();
    }
  }

  void _seedDefaultExpandedIfNeeded() {
    if (!widget.defaultExpandAll || _defaultExpandSeeded) {
      return;
    }
    _collectParentKeys(widget.nodes, _expandedKeys);
    _defaultExpandSeeded = true;
  }

  void _collectParentKeys(List<PiTreeSelectNode> nodes, Set<String> out) {
    for (final PiTreeSelectNode node in nodes) {
      if (node.hasChildren) {
        out.add(node.key);
        _collectParentKeys(node.children, out);
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _toggleExpand(String key) {
    setState(() {
      if (_expandedKeys.contains(key)) {
        _expandedKeys.remove(key);
      } else {
        _expandedKeys.add(key);
      }
    });
  }

  void _handleNodeTap(PiTreeSelectNode node) {
    if (node.disabled || !_isInteractive) {
      return;
    }
    if (node.hasChildren && !widget.allowSelectParent) {
      _toggleExpand(node.key);
      return;
    }
    if (widget.multiple) {
      final List<String> next = List<String>.from(widget.values);
      if (next.contains(node.key)) {
        next.remove(node.key);
      } else {
        next.add(node.key);
      }
      widget.onMultiChanged?.call(next);
    } else {
      widget.onChanged?.call(node.key);
      _close();
    }
  }

  void _close() {
    if (!_open) {
      return;
    }
    setState(() {
      _open = false;
      _query = '';
      _searchController.clear();
    });
  }

  void _clear() {
    if (!_isInteractive) {
      return;
    }
    if (widget.multiple) {
      widget.onMultiChanged?.call(const <String>[]);
    } else {
      widget.onChanged?.call(null);
    }
  }

  PiTreeSelectNode? _findNode(List<PiTreeSelectNode> nodes, String key) {
    for (final PiTreeSelectNode n in nodes) {
      if (n.key == key) {
        return n;
      }
      final PiTreeSelectNode? child = _findNode(n.children, key);
      if (child != null) {
        return child;
      }
    }
    return null;
  }

  List<PiTreeSelectNode> _filterNodes(
    List<PiTreeSelectNode> nodes,
    String lowerQuery,
  ) {
    if (lowerQuery.isEmpty) {
      return nodes;
    }
    final List<PiTreeSelectNode> out = <PiTreeSelectNode>[];
    for (final PiTreeSelectNode node in nodes) {
      final List<PiTreeSelectNode> matchedChildren = _filterNodes(
        node.children,
        lowerQuery,
      );
      if (node.label.toLowerCase().contains(lowerQuery) ||
          matchedChildren.isNotEmpty) {
        out.add(
          PiTreeSelectNode(
            key: node.key,
            label: node.label,
            disabled: node.disabled,
            children: matchedChildren,
          ),
        );
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiMotionTokens motion = theme.motion.resolved(context);

    final double height = switch (widget.size) {
      PiInputSize.sm => theme.densityMetrics.controlSm,
      PiInputSize.md => theme.densityMetrics.inputHeight,
      PiInputSize.lg => theme.densityMetrics.controlLg,
    };

    final bool hasError =
        (widget.errorText != null && widget.errorText!.isNotEmpty) ||
        widget.status == PiInputStatus.error;
    final bool hasWarning =
        !hasError && widget.status == PiInputStatus.warning;

    final PiTreeSelectNode? selectedSingle =
        !widget.multiple && widget.value != null
        ? _findNode(widget.nodes, widget.value!)
        : null;
    final List<PiTreeSelectNode> selectedMulti = widget.multiple
        ? widget.values
              .map((String k) => _findNode(widget.nodes, k))
              .whereType<PiTreeSelectNode>()
              .toList(growable: false)
        : const <PiTreeSelectNode>[];
    final bool hasSelection = widget.multiple
        ? selectedMulti.isNotEmpty
        : selectedSingle != null;

    final Color focusColor = hasError
        ? c.error
        : (hasWarning ? c.warning : c.primary);
    final Color borderColor = widget.disabled
        ? c.border
        : (hasError
              ? c.error
              : (hasWarning
                    ? c.warning
                    : (_open
                          ? c.primary
                          : (_hovered ? c.borderHover : c.borderStrong))));

    final BoxConstraints triggerConstraints = widget.multiple
        ? BoxConstraints(minHeight: height)
        : BoxConstraints(minHeight: height, maxHeight: height);

    final Widget trigger = MouseRegion(
      cursor: widget.disabled
          ? SystemMouseCursors.forbidden
          : (widget.readOnly
                ? SystemMouseCursors.basic
                : SystemMouseCursors.click),
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _isInteractive
            ? () {
                setState(() => _open = !_open);
                if (_open && widget.searchable) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && _open) {
                      _searchFocusNode.requestFocus();
                    }
                  });
                }
              }
            : null,
        child: AnimatedContainer(
          duration: motion.fast,
          curve: PiMotion.easeStandard,
          constraints: triggerConstraints,
          padding: EdgeInsets.symmetric(
            horizontal: PiSpacing.md,
            vertical: widget.multiple ? PiSpacing.xs : 0,
          ),
          decoration: BoxDecoration(
            color: widget.disabled
                ? c.bgDisabled
                : (widget.readOnly ? c.bgSubtle : c.surface),
            borderRadius: BorderRadius.circular(theme.radii.md),
            border: Border.all(
              color: borderColor,
              width: _open && !widget.disabled && theme.isPixel
                  ? theme.borders.focusRingWidth
                  : theme.borders.thin,
            ),
            boxShadow: _open && !widget.disabled && !theme.isPixel
                ? <BoxShadow>[
                    BoxShadow(
                      color: focusColor.withValues(alpha: 0.22),
                      spreadRadius: 2,
                    ),
                  ]
                : const <BoxShadow>[],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: widget.multiple && selectedMulti.isNotEmpty
                    ? Wrap(
                        spacing: PiSpacing.xs,
                        runSpacing: PiSpacing.xs,
                        children: <Widget>[
                          for (final PiTreeSelectNode item in selectedMulti)
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: c.primarySubtle,
                                borderRadius: BorderRadius.circular(
                                  theme.radii.xs,
                                ),
                                border: Border.all(
                                  color: c.sweetBorder,
                                  width: theme.borders.thin,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                child: Text(
                                  item.label,
                                  style: theme.typography.caption.copyWith(
                                    fontSize: 12,
                                    color: c.onSweet,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      )
                    : Text(
                        selectedSingle?.label ?? widget.placeholder,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textHeightBehavior: piNormalizedTextHeightBehavior,
                        style: theme.typography.body.copyWith(
                          fontSize: widget.size == PiInputSize.sm ? 13 : 14,
                          color: hasSelection
                              ? (widget.disabled ? c.textDisabled : c.text)
                              : c.textMuted,
                        ),
                      ),
              ),
              if (widget.allowClear &&
                  hasSelection &&
                  _isInteractive) ...<Widget>[
                const SizedBox(width: PiSpacing.xs),
                Semantics(
                  button: true,
                  label: 'Clear tree selection',
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: _clear,
                      child: PiIcon(
                        PiIcons.error,
                        size: 15,
                        color: c.textMuted,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(width: PiSpacing.sm),
              AnimatedRotation(
                duration: motion.fast,
                curve: PiMotion.easeStandard,
                turns: _open ? 0.5 : 0.0,
                child: PiIcon(
                  PiIcons.chevronDown,
                  size: 15,
                  color: widget.disabled ? c.textDisabled : c.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.label != null && widget.label!.isNotEmpty) ...<Widget>[
          Text(
            widget.label!,
            textHeightBehavior: piNormalizedTextHeightBehavior,
            style: theme.typography.caption.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.text,
            ),
          ),
          SizedBox(height: theme.spacing(1.5)),
        ],
        PiOverlay(
          open: _open,
          onDismiss: _close,
          placement: PiOverlayPlacement.bottomStart,
          offset: 6,
          matchTargetWidth: true,
          overlayBuilder:
              (BuildContext overlayContext, PiOverlayPlacement resolved) {
                return _buildPanel(overlayContext);
              },
          child: trigger,
        ),
        if ((widget.errorText != null && widget.errorText!.isNotEmpty) ||
            (widget.hintText != null &&
                widget.hintText!.isNotEmpty)) ...<Widget>[
          SizedBox(height: theme.spacing(1)),
          Text(
            widget.errorText != null && widget.errorText!.isNotEmpty
                ? widget.errorText!
                : widget.hintText!,
            textHeightBehavior: piNormalizedTextHeightBehavior,
            style: theme.typography.caption.copyWith(
              color: hasError
                  ? c.errorText
                  : (hasWarning ? c.warningText : c.textMuted),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPanel(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final String lowerQuery = _query.trim().toLowerCase();
    final List<PiTreeSelectNode> visibleNodes = _filterNodes(
      widget.nodes,
      lowerQuery,
    );
    final bool forceExpandForSearch = lowerQuery.isNotEmpty;

    final List<Widget> rows = <Widget>[];
    void addRows(List<PiTreeSelectNode> list, int depth) {
      for (final PiTreeSelectNode node in list) {
        final bool expanded =
            forceExpandForSearch || _expandedKeys.contains(node.key);
        rows.add(
          _buildNodeRow(
            theme: theme,
            node: node,
            depth: depth,
            expanded: expanded,
          ),
        );
        if (node.hasChildren && expanded) {
          addRows(node.children, depth + 1);
        }
      }
    }

    addRows(visibleNodes, 0);

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(theme.radii.lg),
        border: Border.all(color: c.borderStrong, width: theme.borders.thin),
        boxShadow: theme.shadows.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (widget.searchable) ...<Widget>[
            PiInput(
              controller: _searchController,
              focusNode: _searchFocusNode,
              size: PiInputSize.sm,
              prefixIcon: PiIcons.search,
              placeholder: widget.searchPlaceholder,
              allowClear: true,
              onChanged: (String v) => setState(() => _query = v),
            ),
            const SizedBox(height: 6),
          ],
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
              child: Center(
                child: Text(
                  widget.emptyText,
                  style: theme.typography.caption.copyWith(color: c.textMuted),
                ),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 260),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: rows,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNodeRow({
    required PiTheme theme,
    required PiTreeSelectNode node,
    required int depth,
    required bool expanded,
  }) {
    final PiColorPalette c = theme.colors;
    final bool isSelected = widget.multiple
        ? widget.values.contains(node.key)
        : widget.value == node.key;

    return Semantics(
      button: true,
      selected: isSelected,
      expanded: node.hasChildren ? expanded : null,
      label: node.label,
      child: MouseRegion(
        cursor: node.disabled
            ? SystemMouseCursors.forbidden
            : SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: node.disabled ? null : () => _handleNodeTap(node),
          child: Container(
            height: 36,
            padding: EdgeInsets.only(left: 8.0 + depth * 18.0, right: 10),
            decoration: BoxDecoration(
              color: isSelected ? c.bgSelected : c.surface.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(theme.radii.sm),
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
                          duration: theme.motion.resolved(context).fast,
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
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    node.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: piNormalizedTextHeightBehavior,
                    style: theme.typography.body.copyWith(
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : (node.hasChildren
                                ? FontWeight.w500
                                : FontWeight.w400),
                      color: node.disabled
                          ? c.textDisabled
                          : (isSelected ? c.primary : c.text),
                    ),
                  ),
                ),
                if (isSelected) ...<Widget>[
                  const SizedBox(width: PiSpacing.sm),
                  PiIcon(PiIcons.check, size: 14, color: c.primary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
