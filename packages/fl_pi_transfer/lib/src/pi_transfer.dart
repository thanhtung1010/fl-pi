import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/widgets.dart';

import 'pi_transfer_constants.dart';

/// Dual-list item transfer control with independent panel search, select-all
/// indeterminate checkboxes, move left/right controls, and item counters.
class PiTransfer extends StatefulWidget {
  /// Creates a dual-list transfer control.
  const PiTransfer({
    super.key,
    required this.dataSource,
    required this.targetKeys,
    required this.onChanged,
    this.sourceTitle,
    this.targetTitle,
    this.searchable = true,
    this.showSelectAll = true,
    this.oneWay = false,
    this.disabled = false,
    this.listHeight = PiTransferConstants.defaultListHeight,
    this.searchPlaceholder,
    this.emptyText,
  });

  /// All available transfer items.
  final List<PiTransferItem> dataSource;

  /// Keys of items currently placed in the target (right) list.
  final List<String> targetKeys;

  /// Callback invoked with the updated [targetKeys] list after a move.
  final ValueChanged<List<String>> onChanged;

  /// Title for the source panel; defaults to
  /// [PiLocalizations.transferSourceTitle].
  final String? sourceTitle;

  /// Title for the target panel; defaults to
  /// [PiLocalizations.transferTargetTitle].
  final String? targetTitle;

  /// Whether each panel renders a live search filter input.
  final bool searchable;

  /// Whether each panel header includes a select-all checkbox.
  final bool showSelectAll;

  /// Whether items can only be moved to target and removed individually.
  final bool oneWay;

  /// Whether the entire control is disabled.
  final bool disabled;

  /// Scrollable viewport height for each panel list.
  final double listHeight;

  /// Placeholder for panel search inputs; defaults to
  /// [PiLocalizations.transferSearchPlaceholder].
  final String? searchPlaceholder;

  /// Message shown when a panel has no matching items; defaults to
  /// [PiLocalizations.transferEmptyText].
  final String? emptyText;

  @override
  State<PiTransfer> createState() => _PiTransferState();
}

class _PiTransferState extends State<PiTransfer> {
  final Set<String> _sourceSelected = <String>{};
  final Set<String> _targetSelected = <String>{};
  String _sourceQuery = '';
  String _targetQuery = '';
  String? _hoveredItemKey;

  @override
  void didUpdateWidget(PiTransfer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final Set<String> allKeys = widget.dataSource
        .map((PiTransferItem e) => e.key)
        .toSet();
    final Set<String> targetSet = widget.targetKeys.toSet();
    final Set<String> disabledKeys = widget.dataSource
        .where((PiTransferItem e) => e.disabled)
        .map((PiTransferItem e) => e.key)
        .toSet();
    _sourceSelected.removeWhere(
      (String k) =>
          !allKeys.contains(k) ||
          targetSet.contains(k) ||
          disabledKeys.contains(k),
    );
    _targetSelected.removeWhere(
      (String k) =>
          !allKeys.contains(k) ||
          !targetSet.contains(k) ||
          disabledKeys.contains(k),
    );
  }

  List<PiTransferItem> _filterItems(List<PiTransferItem> items, String query) {
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return items;
    }
    return items
        .where((PiTransferItem item) {
          return item.title.toLowerCase().contains(q) ||
              (item.description?.toLowerCase().contains(q) ?? false);
        })
        .toList(growable: false);
  }

  void _moveRight(List<PiTransferItem> visibleSource) {
    if (widget.disabled) {
      return;
    }
    final List<String> movable = visibleSource
        .where(
          (PiTransferItem e) => !e.disabled && _sourceSelected.contains(e.key),
        )
        .map((PiTransferItem e) => e.key)
        .toList(growable: false);
    if (movable.isEmpty) {
      return;
    }
    final Set<String> nextTarget = <String>{...widget.targetKeys, ...movable};
    setState(() => _sourceSelected.removeAll(movable));
    widget.onChanged(nextTarget.toList(growable: false));
  }

  void _moveLeft(List<PiTransferItem> visibleTarget) {
    if (widget.disabled) {
      return;
    }
    final Set<String> movable = visibleTarget
        .where(
          (PiTransferItem e) => !e.disabled && _targetSelected.contains(e.key),
        )
        .map((PiTransferItem e) => e.key)
        .toSet();
    if (movable.isEmpty) {
      return;
    }
    final List<String> nextTarget = widget.targetKeys
        .where((String k) => !movable.contains(k))
        .toList(growable: false);
    setState(() => _targetSelected.removeAll(movable));
    widget.onChanged(nextTarget);
  }

  void _removeOneWay(String key) {
    if (widget.disabled) {
      return;
    }
    final List<String> next = widget.targetKeys
        .where((String k) => k != key)
        .toList(growable: false);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final PiLocalizations l10n = PiLocalizations.of(context);
    final Set<String> targetSet = widget.targetKeys.toSet();
    final List<PiTransferItem> sourceAll = widget.dataSource
        .where((PiTransferItem e) => !targetSet.contains(e.key))
        .toList(growable: false);
    final List<PiTransferItem> targetAll = widget.dataSource
        .where((PiTransferItem e) => targetSet.contains(e.key))
        .toList(growable: false);

    final List<PiTransferItem> sourceFiltered = _filterItems(
      sourceAll,
      _sourceQuery,
    );
    final List<PiTransferItem> targetFiltered = _filterItems(
      targetAll,
      _targetQuery,
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool stacked =
            constraints.maxWidth < PiTransferConstants.stackBreakpoint;

        final Widget sourcePanel = _buildPanel(
          context: context,
          title: widget.sourceTitle ?? l10n.transferSourceTitle,
          items: sourceFiltered,
          totalCount: sourceAll.length,
          selectedKeys: _sourceSelected,
          isTarget: false,
          onSearchChanged: (String v) => setState(() => _sourceQuery = v),
        );

        final Widget targetPanel = _buildPanel(
          context: context,
          title: widget.targetTitle ?? l10n.transferTargetTitle,
          items: targetFiltered,
          totalCount: targetAll.length,
          selectedKeys: _targetSelected,
          isTarget: true,
          onSearchChanged: (String v) => setState(() => _targetQuery = v),
        );

        final bool canMoveRight =
            !widget.disabled &&
            sourceFiltered.any(
              (PiTransferItem e) =>
                  !e.disabled && _sourceSelected.contains(e.key),
            );
        final bool canMoveLeft =
            !widget.disabled &&
            targetFiltered.any(
              (PiTransferItem e) =>
                  !e.disabled && _targetSelected.contains(e.key),
            );

        final Widget controls = stacked
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  PiButton(
                    size: PiButtonSize.sm,
                    leadingIcon: const PiIcon(PiIcons.arrowDown),
                    disabled: !canMoveRight,
                    semanticLabel: l10n.transferMoveToTarget,
                    onPressed: () => _moveRight(sourceFiltered),
                  ),
                  if (!widget.oneWay) ...<Widget>[
                    const SizedBox(width: 8),
                    PiButton(
                      size: PiButtonSize.sm,
                      variant: PiButtonVariant.outline,
                      leadingIcon: const PiIcon(PiIcons.arrowUp),
                      disabled: !canMoveLeft,
                      semanticLabel: l10n.transferMoveToSource,
                      onPressed: () => _moveLeft(targetFiltered),
                    ),
                  ],
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  PiButton(
                    size: PiButtonSize.sm,
                    leadingIcon: const PiIcon(PiIcons.chevronRight),
                    disabled: !canMoveRight,
                    semanticLabel: l10n.transferMoveToTarget,
                    onPressed: () => _moveRight(sourceFiltered),
                  ),
                  if (!widget.oneWay) ...<Widget>[
                    const SizedBox(height: 8),
                    PiButton(
                      size: PiButtonSize.sm,
                      variant: PiButtonVariant.outline,
                      leadingIcon: const PiIcon(PiIcons.chevronLeft),
                      disabled: !canMoveLeft,
                      semanticLabel: l10n.transferMoveToSource,
                      onPressed: () => _moveLeft(targetFiltered),
                    ),
                  ],
                ],
              );

        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              sourcePanel,
              const SizedBox(height: 12),
              controls,
              const SizedBox(height: 12),
              targetPanel,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(child: sourcePanel),
            const SizedBox(width: 12),
            controls,
            const SizedBox(width: 12),
            Expanded(child: targetPanel),
          ],
        );
      },
    );
  }

  Widget _buildPanel({
    required BuildContext context,
    required String title,
    required List<PiTransferItem> items,
    required int totalCount,
    required Set<String> selectedKeys,
    required bool isTarget,
    required ValueChanged<String> onSearchChanged,
  }) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiLocalizations l10n = PiLocalizations.of(context);
    final bool selectable = !(isTarget && widget.oneWay);

    final List<PiTransferItem> enabledItems = items
        .where((PiTransferItem e) => !e.disabled)
        .toList(growable: false);
    final int enabledSelectedCount = enabledItems
        .where((PiTransferItem e) => selectedKeys.contains(e.key))
        .length;
    final bool allChecked =
        enabledItems.isNotEmpty && enabledSelectedCount == enabledItems.length;
    final bool indeterminate =
        enabledSelectedCount > 0 && enabledSelectedCount < enabledItems.length;

    final String countText = selectedKeys.isNotEmpty && selectable
        ? '${selectedKeys.length}/$totalCount'
        : '$totalCount';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(theme.radii.md),
        border: Border.all(
          color: widget.disabled ? c.border : c.borderStrong,
          width: theme.borders.thin,
        ),
        boxShadow: theme.isPixel ? theme.shadows.sm : const <BoxShadow>[],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(theme.radii.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Header
            Container(
              color: c.bgSubtle,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: <Widget>[
                  if (widget.showSelectAll && selectable) ...<Widget>[
                    PiCheckbox(
                      size: PiCheckboxSize.sm,
                      checked: allChecked,
                      indeterminate: indeterminate,
                      disabled: widget.disabled || enabledItems.isEmpty,
                      onChanged: (bool checked) {
                        setState(() {
                          for (final PiTransferItem item in enabledItems) {
                            if (checked) {
                              selectedKeys.add(item.key);
                            } else {
                              selectedKeys.remove(item.key);
                            }
                          }
                        });
                      },
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      style: theme.typography.body.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: c.text,
                      ),
                    ),
                  ),
                  Text(
                    countText,
                    style: theme.typography.code.copyWith(
                      fontSize: 12,
                      color: c.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const PiDivider(),
            if (widget.searchable)
              Padding(
                padding: const EdgeInsets.all(8),
                child: PiInput(
                  size: PiInputSize.sm,
                  prefixIcon: PiIcons.search,
                  placeholder:
                      widget.searchPlaceholder ??
                      l10n.transferSearchPlaceholder,
                  allowClear: true,
                  disabled: widget.disabled,
                  onChanged: onSearchChanged,
                ),
              ),
            SizedBox(
              height: widget.listHeight,
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        widget.emptyText ?? l10n.transferEmptyText,
                        style: theme.typography.caption.copyWith(
                          color: c.textMuted,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      itemCount: items.length,
                      itemBuilder: (BuildContext ctx, int idx) {
                        final PiTransferItem item = items[idx];
                        final bool isDisabled =
                            widget.disabled || item.disabled;
                        final bool isSelected =
                            selectable && selectedKeys.contains(item.key);
                        final String hoverToken =
                            '${isTarget ? 't' : 's'}:${item.key}';
                        final bool isHovered =
                            !isDisabled && _hoveredItemKey == hoverToken;

                        return MouseRegion(
                          cursor: isDisabled
                              ? SystemMouseCursors.forbidden
                              : (selectable
                                    ? SystemMouseCursors.click
                                    : SystemMouseCursors.basic),
                          onEnter: (_) =>
                              setState(() => _hoveredItemKey = hoverToken),
                          onExit: (_) => setState(() {
                            if (_hoveredItemKey == hoverToken) {
                              _hoveredItemKey = null;
                            }
                          }),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: (!selectable || isDisabled)
                                ? null
                                : () => setState(() {
                                    if (selectedKeys.contains(item.key)) {
                                      selectedKeys.remove(item.key);
                                    } else {
                                      selectedKeys.add(item.key);
                                    }
                                  }),
                            child: AnimatedContainer(
                              duration: theme.motion.fast,
                              curve: theme.motion.easeOut,
                              padding: const EdgeInsets.symmetric(
                                horizontal: PiSpacing.sm,
                                vertical: 7,
                              ),
                              margin: const EdgeInsets.symmetric(vertical: 1),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? c.bgSelected
                                    : (isHovered
                                          ? c.surfaceHover
                                          : c.surface.withValues(alpha: 0)),
                                borderRadius: BorderRadius.circular(
                                  theme.radii.sm,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: <Widget>[
                                  if (selectable) ...<Widget>[
                                    PiCheckbox(
                                      size: PiCheckboxSize.sm,
                                      checked: isSelected,
                                      disabled: isDisabled,
                                      onChanged: (bool checked) => setState(() {
                                        if (checked) {
                                          selectedKeys.add(item.key);
                                        } else {
                                          selectedKeys.remove(item.key);
                                        }
                                      }),
                                    ),
                                    const SizedBox(width: PiSpacing.sm),
                                  ],
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textHeightBehavior:
                                              piNormalizedTextHeightBehavior,
                                          style: theme.typography.body.copyWith(
                                            fontSize: 13,
                                            color: isDisabled
                                                ? c.textDisabled
                                                : c.text,
                                          ),
                                        ),
                                        if (item.description != null &&
                                            item.description!.isNotEmpty)
                                          Text(
                                            item.description!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textHeightBehavior:
                                                piNormalizedTextHeightBehavior,
                                            style: theme.typography.caption
                                                .copyWith(
                                                  fontSize: 11.5,
                                                  color: c.textMuted,
                                                ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  if (isTarget && widget.oneWay && !isDisabled)
                                    Semantics(
                                      button: true,
                                      label: 'Remove ${item.title}',
                                      child: MouseRegion(
                                        cursor: SystemMouseCursors.click,
                                        child: GestureDetector(
                                          onTap: () => _removeOneWay(item.key),
                                          child: PiIcon(
                                            PiIcons.trash,
                                            size: 14,
                                            color: c.error,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
