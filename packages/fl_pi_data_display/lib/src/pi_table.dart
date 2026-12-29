import 'dart:math' as math;

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_empty.dart';

/// Column sort direction for [PiTable].
enum PiSortDirection {
  /// The asc option for [PiSortDirection].
  asc,

  /// The desc option for [PiSortDirection].
  desc,
}

/// Column definition for [PiTable].
@immutable
class PiTableColumn<T> {
  /// Creates a [PiTableColumn].
  const PiTableColumn({
    required this.key,
    required this.title,
    required this.cellBuilder,
    this.sortable = false,
    this.sortCompare,
    this.flex = 1,
    this.isNumeric = false,
    Alignment? alignment,
  }) : _alignment = alignment;

  /// Unique string key identifying this entry.
  final String key;

  /// Primary heading text.
  final String title;

  /// The cell builder configuration value.
  final Widget Function(BuildContext context, T row) cellBuilder;

  /// Whether sortable is enabled.
  final bool sortable;

  /// The sort compare configuration value.
  final int Function(T a, T b)? sortCompare;

  /// The flex configuration value.
  final int flex;

  /// Whether this widget is numeric.
  final bool isNumeric;
  final Alignment? _alignment;

  /// Resolved alignment: explicit override, or `Alignment.centerRight` for
  /// numeric columns and `Alignment.centerLeft` for text columns.
  Alignment get alignment =>
      _alignment ?? (isNumeric ? Alignment.centerRight : Alignment.centerLeft);
}

/// Data table with sortable columns, striped/bordered row styling, loading
/// skeleton rows, [PiEmpty] empty state, and built-in pagination bar.
class PiTable<T> extends StatefulWidget {
  /// Creates a data table widget.
  const PiTable({
    super.key,
    required this.columns,
    required this.rows,
    this.striped = false,
    this.bordered = true,
    this.loading = false,
    this.showPagination = true,
    this.pageSize = 5,
    this.emptyTitle,
    this.emptyDescription,
    this.onRowTap,
  });

  /// Column definitions rendered in order.
  final List<PiTableColumn<T>> columns;

  /// Data records rendered in the table body.
  final List<T> rows;

  /// Whether alternating rows render with a subtle tint.
  final bool striped;

  /// Whether vertical column dividers are drawn.
  final bool bordered;

  /// Whether skeleton rows are rendered instead of data rows.
  final bool loading;

  /// Whether the pagination bar is shown below the table body.
  final bool showPagination;

  /// Maximum number of rows shown per page when [showPagination] is `true`.
  final int pageSize;

  /// Headline shown when [rows] is empty; defaults to
  /// [PiLocalizations.tableEmptyTitle].
  final String? emptyTitle;

  /// Optional supporting copy shown when [rows] is empty.
  final String? emptyDescription;

  /// Optional callback invoked when a data row is tapped.
  final ValueChanged<T>? onRowTap;

  @override
  State<PiTable<T>> createState() => _PiTableState<T>();
}

class _PiTableState<T> extends State<PiTable<T>> {
  String? _sortKey;
  PiSortDirection? _sortDirection;
  int _page = 1;
  int? _hoveredRowIndex;
  int? _pressedRowIndex;

  void _cycleSort(PiTableColumn<T> col) {
    if (!col.sortable) {
      return;
    }
    setState(() {
      if (_sortKey != col.key) {
        _sortKey = col.key;
        _sortDirection = PiSortDirection.asc;
      } else if (_sortDirection == PiSortDirection.asc) {
        _sortDirection = PiSortDirection.desc;
      } else {
        _sortKey = null;
        _sortDirection = null;
      }
      _page = 1;
    });
  }

  List<T> get _sortedRows {
    final List<T> list = List<T>.from(widget.rows);
    if (_sortKey == null || _sortDirection == null) {
      return list;
    }
    final PiTableColumn<T>? col = widget.columns
        .where((PiTableColumn<T> c) => c.key == _sortKey)
        .cast<PiTableColumn<T>?>()
        .firstOrNull;
    if (col?.sortCompare == null) {
      return list;
    }
    list.sort((T a, T b) {
      final int cmp = col!.sortCompare!(a, b);
      return _sortDirection == PiSortDirection.asc ? cmp : -cmp;
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiLocalizations l10n = PiLocalizations.of(context);
    final List<T> sorted = _sortedRows;

    final int totalRows = sorted.length;
    final int totalPages = math.max(1, (totalRows / widget.pageSize).ceil());
    final int safePage = _page.clamp(1, totalPages);

    final List<T> visibleRows;
    if (!widget.showPagination) {
      visibleRows = sorted;
    } else {
      final int start = (safePage - 1) * widget.pageSize;
      final int end = math.min(start + widget.pageSize, totalRows);
      visibleRows = start < totalRows ? sorted.sublist(start, end) : <T>[];
    }

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(theme.radii.lg),
        boxShadow: theme.isPixel ? theme.shadows.sm : const <BoxShadow>[],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(theme.radii.lg),
        border: Border.all(
          color: theme.isPixel ? c.borderStrong : c.border,
          width: theme.borders.thin,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(theme.radii.lg),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double minTableWidth = math.max(
              constraints.maxWidth.isFinite ? constraints.maxWidth : 0,
              widget.columns.length * 120.0,
            );
            final bool needsHorizontalScroll =
                constraints.maxWidth.isFinite &&
                minTableWidth > constraints.maxWidth;

            final Widget tableContent = SizedBox(
              width: needsHorizontalScroll ? minTableWidth : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Header row
                  Container(
                    color: c.bgSubtle,
                    child: Row(
                      children: <Widget>[
                        for (int i = 0; i < widget.columns.length; i++)
                          Expanded(
                            flex: widget.columns[i].flex,
                            child: _buildHeaderCell(
                              theme: theme,
                              col: widget.columns[i],
                              isLast: i == widget.columns.length - 1,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const PiDivider(),
                  // Body
                  if (widget.loading)
                    for (int i = 0; i < 4; i++)
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: PiSkeleton(height: 16),
                      )
                  else if (visibleRows.isEmpty)
                    PiEmpty(
                      title: widget.emptyTitle ?? l10n.tableEmptyTitle,
                      description: widget.emptyDescription,
                      compact: true,
                    )
                  else
                    for (int r = 0; r < visibleRows.length; r++) ...<Widget>[
                      _buildDataRow(
                        context: context,
                        theme: theme,
                        row: visibleRows[r],
                        index: r,
                      ),
                      if (r < visibleRows.length - 1) const PiDivider(),
                    ],
                ],
              ),
            );

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (needsHorizontalScroll)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: tableContent,
                  )
                else
                  tableContent,
                // Pagination footer
                if (widget.showPagination &&
                    !widget.loading &&
                    totalRows > 0) ...<Widget>[
                  const PiDivider(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    color: c.bgSubtle.withValues(alpha: 0.5),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          l10n.paginationSummary(
                            (safePage - 1) * widget.pageSize + 1,
                            math.min(safePage * widget.pageSize, totalRows),
                            totalRows,
                          ),
                          style: theme.typography.caption.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            PiButton(
                              variant: PiButtonVariant.outline,
                              size: PiButtonSize.sm,
                              leadingIcon: const PiIcon(PiIcons.chevronLeft),
                              semanticLabel: l10n.paginationPrevious,
                              disabled: safePage <= 1,
                              onPressed: () =>
                                  setState(() => _page = safePage - 1),
                            ),
                            const SizedBox(width: 4),
                            for (int p = 1; p <= totalPages; p++) ...<Widget>[
                              PiButton(
                                label: '$p',
                                size: PiButtonSize.sm,
                                variant: p == safePage
                                    ? PiButtonVariant.primary
                                    : PiButtonVariant.ghost,
                                onPressed: () => setState(() => _page = p),
                              ),
                              const SizedBox(width: 2),
                            ],
                            const SizedBox(width: 2),
                            PiButton(
                              variant: PiButtonVariant.outline,
                              size: PiButtonSize.sm,
                              leadingIcon: const PiIcon(PiIcons.chevronRight),
                              semanticLabel: l10n.paginationNext,
                              disabled: safePage >= totalPages,
                              onPressed: () =>
                                  setState(() => _page = safePage + 1),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderCell({
    required PiTheme theme,
    required PiTableColumn<T> col,
    required bool isLast,
  }) {
    final PiColorPalette c = theme.colors;
    final bool isSorted = _sortKey == col.key && _sortDirection != null;
    final PiIconData sortIcon = !isSorted
        ? PiIcons.chevronsUpDown
        : (_sortDirection == PiSortDirection.asc
              ? PiIcons.chevronUp
              : PiIcons.chevronDown);

    return MouseRegion(
      cursor: col.sortable
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: col.sortable ? () => _cycleSort(col) : null,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: PiSpacing.lg,
            vertical: PiSpacing.md,
          ),
          decoration: widget.bordered && !isLast
              ? BoxDecoration(
                  border: Border(
                    right: BorderSide(
                      color: c.border,
                      width: theme.borders.thin,
                    ),
                  ),
                )
              : null,
          child: Align(
            alignment: col.alignment,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Flexible(
                  child: Text(
                    col.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: piNormalizedTextHeightBehavior,
                    style: theme.typography.caption.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isSorted ? c.primary : c.textSecondary,
                    ),
                  ),
                ),
                if (col.sortable) ...<Widget>[
                  const SizedBox(width: PiSpacing.xs),
                  PiIcon(
                    sortIcon,
                    size: 13,
                    color: isSorted ? c.primary : c.textMuted,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDataRow({
    required BuildContext context,
    required PiTheme theme,
    required T row,
    required int index,
  }) {
    final PiColorPalette c = theme.colors;
    final bool isHovered = _hoveredRowIndex == index;
    final bool isPressed = _pressedRowIndex == index && widget.onRowTap != null;
    final Color bg = isPressed
        ? c.bgPressed
        : (isHovered
              ? c.surfaceHover.withValues(alpha: 0.75)
              : (widget.striped && index.isOdd
                    ? c.bgSubtle.withValues(alpha: 0.6)
                    : c.surface));

    return MouseRegion(
      cursor: widget.onRowTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hoveredRowIndex = index),
      onExit: (_) => setState(() {
        if (_hoveredRowIndex == index) {
          _hoveredRowIndex = null;
        }
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onRowTap != null ? () => widget.onRowTap!(row) : null,
        onTapDown: widget.onRowTap != null
            ? (_) => setState(() => _pressedRowIndex = index)
            : null,
        onTapUp: widget.onRowTap != null
            ? (_) => setState(() => _pressedRowIndex = null)
            : null,
        onTapCancel: widget.onRowTap != null
            ? () => setState(() => _pressedRowIndex = null)
            : null,
        child: AnimatedContainer(
          duration: theme.motion.fast,
          curve: theme.motion.easeOut,
          color: bg,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              for (int i = 0; i < widget.columns.length; i++)
                Expanded(
                  flex: widget.columns[i].flex,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: PiSpacing.lg,
                      vertical: 14,
                    ),
                    decoration: widget.bordered && i < widget.columns.length - 1
                        ? BoxDecoration(
                            border: Border(
                              right: BorderSide(
                                color: c.border,
                                width: theme.borders.thin,
                              ),
                            ),
                          )
                        : null,
                    child: Align(
                      alignment: widget.columns[i].alignment,
                      child: DefaultTextStyle.merge(
                        style: theme.typography.body.copyWith(
                          fontSize: 13.5,
                          color: c.text,
                        ),
                        textHeightBehavior: piNormalizedTextHeightBehavior,
                        child: widget.columns[i].cellBuilder(context, row),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
