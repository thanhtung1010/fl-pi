import 'dart:math' as math;

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/widgets.dart';

/// Responsive pagination control keeping total / page-size metadata visible
/// across all breakpoints while adapting page controls:
/// - Wide (`>= 1024px`): `< Prev [1] [2] ... [N] Next >`
/// - Medium (`640px..1023px`): `< Prev {page}/{total} Next >`
/// - Compact (`< 640px`): `< {page}/{total} >`
class PiPagination extends StatelessWidget {
  /// Creates a [PiPagination].
  const PiPagination({
    super.key,
    required this.currentPage,
    required this.totalItems,
    required this.onPageChanged,
    this.pageSize = 10,
    this.pageSizeOptions = const <int>[],
    this.onPageSizeChanged,
    this.showTotal = true,
  });

  /// Current 1-indexed page number.
  final int currentPage;

  /// Total number of records across all pages.
  final int totalItems;

  /// Callback invoked when the user selects a new page.
  final ValueChanged<int> onPageChanged;

  /// Number of items shown per page.
  final int pageSize;

  /// Optional list of selectable page sizes (e.g. `[10, 20, 50]`).
  final List<int> pageSizeOptions;

  /// Callback invoked when the user changes page size.
  final ValueChanged<int>? onPageSizeChanged;

  /// Whether the range/total summary is shown (defaults to `true`).
  final bool showTotal;

  List<int?> _pageTokens(int safePage, int totalPages) {
    if (totalPages <= 7) {
      return List<int?>.generate(totalPages, (int i) => i + 1);
    }
    final List<int?> tokens = <int?>[1];
    if (safePage <= 4) {
      tokens.addAll(<int?>[2, 3, 4, 5, null, totalPages]);
    } else if (safePage >= totalPages - 3) {
      tokens.addAll(<int?>[
        null,
        totalPages - 4,
        totalPages - 3,
        totalPages - 2,
        totalPages - 1,
        totalPages,
      ]);
    } else {
      tokens.addAll(<int?>[
        null,
        safePage - 1,
        safePage,
        safePage + 1,
        null,
        totalPages,
      ]);
    }
    return tokens;
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiLocalizations l10n = PiLocalizations.of(context);
    final int safePageSize = math.max(1, pageSize);
    final int totalPages = math.max(1, (totalItems / safePageSize).ceil());
    final int safePage = currentPage.clamp(1, totalPages);
    final int start = totalItems == 0 ? 0 : (safePage - 1) * safePageSize + 1;
    final int end = math.min(safePage * safePageSize, totalItems);

    return LayoutBuilder(
      builder: (BuildContext ctx, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(ctx).width;
        final bool isWide = width >= 1024;
        final bool isMedium = width >= 640 && width < 1024;

        final Widget infoSlot = Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (showTotal)
              Text(
                l10n.paginationSummary(start, end, totalItems),
                style: theme.typography.caption.copyWith(color: c.textMuted),
              ),
            if (pageSizeOptions.isNotEmpty &&
                onPageSizeChanged != null) ...<Widget>[
              if (showTotal) const SizedBox(width: PiSpacing.sm),
              SizedBox(
                width: 96,
                child: PiSelect<int>(
                  size: PiInputSize.sm,
                  value: safePageSize,
                  options: pageSizeOptions
                      .map(
                        (int s) =>
                            PiSelectOption<int>(value: s, label: '$s / pg'),
                      )
                      .toList(growable: false),
                  onChanged: (int? next) {
                    if (next != null) {
                      onPageSizeChanged!(next);
                    }
                  },
                ),
              ),
            ],
          ],
        );

        final Widget controls;
        if (isWide) {
          final List<int?> tokens = _pageTokens(safePage, totalPages);
          controls = Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              PiButton(
                label: 'Prev',
                variant: PiButtonVariant.outline,
                size: PiButtonSize.sm,
                leadingIcon: const PiIcon(PiIcons.chevronLeft),
                semanticLabel: l10n.paginationPrevious,
                disabled: safePage <= 1,
                onPressed: () => onPageChanged(safePage - 1),
              ),
              const SizedBox(width: 4),
              for (final int? token in tokens) ...<Widget>[
                if (token == null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      '…',
                      style: theme.typography.caption.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  )
                else
                  PiButton(
                    label: '$token',
                    size: PiButtonSize.sm,
                    variant: token == safePage
                        ? PiButtonVariant.primary
                        : PiButtonVariant.ghost,
                    onPressed: () => onPageChanged(token),
                  ),
                const SizedBox(width: 2),
              ],
              const SizedBox(width: 2),
              PiButton(
                label: 'Next',
                variant: PiButtonVariant.outline,
                size: PiButtonSize.sm,
                trailingIcon: const PiIcon(PiIcons.chevronRight),
                semanticLabel: l10n.paginationNext,
                disabled: safePage >= totalPages,
                onPressed: () => onPageChanged(safePage + 1),
              ),
            ],
          );
        } else if (isMedium) {
          controls = Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              PiButton(
                label: 'Prev',
                variant: PiButtonVariant.outline,
                size: PiButtonSize.sm,
                leadingIcon: const PiIcon(PiIcons.chevronLeft),
                semanticLabel: l10n.paginationPrevious,
                disabled: safePage <= 1,
                onPressed: () => onPageChanged(safePage - 1),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '$safePage/$totalPages',
                  style: theme.typography.code.copyWith(
                    fontSize: 12.5,
                    color: c.text,
                  ),
                ),
              ),
              PiButton(
                label: 'Next',
                variant: PiButtonVariant.outline,
                size: PiButtonSize.sm,
                trailingIcon: const PiIcon(PiIcons.chevronRight),
                semanticLabel: l10n.paginationNext,
                disabled: safePage >= totalPages,
                onPressed: () => onPageChanged(safePage + 1),
              ),
            ],
          );
        } else {
          controls = Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              PiButton(
                variant: PiButtonVariant.outline,
                size: PiButtonSize.sm,
                leadingIcon: const PiIcon(PiIcons.chevronLeft),
                semanticLabel: l10n.paginationPrevious,
                disabled: safePage <= 1,
                onPressed: () => onPageChanged(safePage - 1),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '$safePage/$totalPages',
                  style: theme.typography.code.copyWith(
                    fontSize: 12.5,
                    color: c.text,
                  ),
                ),
              ),
              PiButton(
                variant: PiButtonVariant.outline,
                size: PiButtonSize.sm,
                leadingIcon: const PiIcon(PiIcons.chevronRight),
                semanticLabel: l10n.paginationNext,
                disabled: safePage >= totalPages,
                onPressed: () => onPageChanged(safePage + 1),
              ),
            ],
          );
        }

        return Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[infoSlot, controls],
        );
      },
    );
  }
}
