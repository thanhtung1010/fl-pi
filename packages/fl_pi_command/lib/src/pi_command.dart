import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pi_command_constants.dart';
import 'pi_command_utils.dart';

/// Fuzzy-searchable command palette panel with grouped items, keyboard
/// `ArrowUp`/`ArrowDown`/`Home`/`End`/`Enter`/`Escape` navigation, and empty
/// state.
class PiCommandPalette extends StatefulWidget {
  /// Creates a searchable command palette panel.
  const PiCommandPalette({
    super.key,
    required this.items,
    this.onSelect,
    this.onSearchChanged,
    this.onDismiss,
    this.placeholder,
    this.emptyText,
    this.initialQuery = '',
    this.autofocus = true,
  });

  /// Commands available to filter and execute.
  final List<PiCommandItem> items;

  /// Callback invoked when a command item is activated.
  final ValueChanged<PiCommandItem>? onSelect;

  /// Callback invoked whenever the search query changes.
  final ValueChanged<String>? onSearchChanged;

  /// Callback invoked when the user presses `Escape` or clicks the `ESC` chip.
  final VoidCallback? onDismiss;

  /// Search field placeholder; defaults to [PiLocalizations.commandPlaceholder].
  final String? placeholder;

  /// Message shown when no items match; defaults to
  /// [PiLocalizations.commandEmptyText].
  final String? emptyText;

  /// Initial query pre-filled into the search field.
  final String initialQuery;

  /// Whether the search input automatically requests focus on mount.
  final bool autofocus;

  @override
  State<PiCommandPalette> createState() => _PiCommandPaletteState();
}

class _PiCommandPaletteState extends State<PiCommandPalette> {
  late final TextEditingController _searchController;
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  String _query = '';
  int _activeIndex = 0;
  int? _pressedIndex;

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _searchController = TextEditingController(text: widget.initialQuery);
    _activeIndex = _firstEnabledIndex(
      piFilterCommandItems(widget.items, _query),
    );
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _searchFocusNode.requestFocus();
        }
      });
    }
  }

  @override
  void didUpdateWidget(PiCommandPalette oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items) {
      final List<PiCommandItem> filtered = piFilterCommandItems(
        widget.items,
        _query,
      );
      if (_activeIndex >= filtered.length ||
          (_activeIndex >= 0 && filtered[_activeIndex].disabled)) {
        _activeIndex = _firstEnabledIndex(filtered);
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollActiveIntoView(int index) {
    if (!_scrollController.hasClients || index < 0) {
      return;
    }
    const double estimatedRowHeight = 56;
    final double targetOffset = (index * estimatedRowHeight).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.jumpTo(targetOffset);
  }

  int _firstEnabledIndex(List<PiCommandItem> list) {
    for (int i = 0; i < list.length; i++) {
      if (!list[i].disabled) {
        return i;
      }
    }
    return -1;
  }

  void _moveSelection(List<PiCommandItem> filtered, int delta) {
    final int len = filtered.length;
    if (len == 0) {
      return;
    }
    final int base = _activeIndex < 0
        ? (delta > 0 ? -1 : len)
        : _activeIndex.clamp(0, len - 1);
    for (int step = 1; step <= len; step++) {
      final int raw = (base + delta * step) % len;
      final int idx = raw < 0 ? raw + len : raw;
      if (!filtered[idx].disabled) {
        setState(() => _activeIndex = idx);
        _scrollActiveIntoView(idx);
        return;
      }
    }
  }

  void _selectEdge(List<PiCommandItem> filtered, {required bool first}) {
    final Iterable<int> indices = first
        ? List<int>.generate(filtered.length, (int i) => i)
        : List<int>.generate(
            filtered.length,
            (int i) => filtered.length - 1 - i,
          );
    for (final int idx in indices) {
      if (!filtered[idx].disabled) {
        setState(() => _activeIndex = idx);
        _scrollActiveIntoView(idx);
        return;
      }
    }
  }

  void _execute(PiCommandItem item) {
    if (item.disabled) {
      return;
    }
    item.onSelect?.call();
    widget.onSelect?.call(item);
  }

  KeyEventResult _handleKeyEvent(List<PiCommandItem> filtered, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      widget.onDismiss?.call();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _moveSelection(filtered, 1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _moveSelection(filtered, -1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.home) {
      _selectEdge(filtered, first: true);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.end) {
      _selectEdge(filtered, first: false);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter) {
      if (_activeIndex >= 0 && _activeIndex < filtered.length) {
        _execute(filtered[_activeIndex]);
      } else {
        final int first = _firstEnabledIndex(filtered);
        if (first >= 0) {
          _execute(filtered[first]);
        }
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiLocalizations l10n = PiLocalizations.of(context);
    final String resolvedPlaceholder =
        widget.placeholder ?? l10n.commandPlaceholder;
    final String resolvedEmptyText = widget.emptyText ?? l10n.commandEmptyText;
    final List<PiCommandItem> filtered = piFilterCommandItems(
      widget.items,
      _query,
    );

    // Group items while preserving first-seen group order.
    final Map<String, List<({PiCommandItem item, int flatIndex})>> grouped =
        <String, List<({PiCommandItem item, int flatIndex})>>{};
    for (int i = 0; i < filtered.length; i++) {
      final PiCommandItem item = filtered[i];
      final String groupName =
          (item.group != null && item.group!.trim().isNotEmpty)
          ? item.group!.trim()
          : '';
      grouped
          .putIfAbsent(
            groupName,
            () => <({PiCommandItem item, int flatIndex})>[],
          )
          .add((item: item, flatIndex: i));
    }

    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      label: resolvedPlaceholder,
      child: Focus(
        onKeyEvent: (FocusNode node, KeyEvent event) =>
            _handleKeyEvent(filtered, event),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: PiCommandConstants.maxWidth,
            maxHeight: PiCommandConstants.maxHeight,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(theme.radii.xl),
              border: Border.all(
                color: theme.isPixel ? c.borderStrong : c.border,
                width: theme.borders.thin,
              ),
              boxShadow: theme.shadows.lg,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(theme.radii.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Search header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      PiSpacing.lg,
                      PiSpacing.md,
                      PiSpacing.lg,
                      PiSpacing.md,
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: PiInput(
                            controller: _searchController,
                            focusNode: _searchFocusNode,
                            variant: PiInputVariant.borderless,
                            prefixIcon: PiIcons.search,
                            placeholder: resolvedPlaceholder,
                            allowClear: true,
                            onChanged: (String value) {
                              final List<PiCommandItem> next =
                                  piFilterCommandItems(widget.items, value);
                              setState(() {
                                _query = value;
                                _activeIndex = _firstEnabledIndex(next);
                              });
                              widget.onSearchChanged?.call(value);
                            },
                          ),
                        ),
                        const SizedBox(width: PiSpacing.md),
                        Semantics(
                          button: true,
                          label: l10n.commandCloseHint,
                          child: MouseRegion(
                            cursor: widget.onDismiss != null
                                ? SystemMouseCursors.click
                                : SystemMouseCursors.basic,
                            child: GestureDetector(
                              onTap: widget.onDismiss,
                              child: _buildKeyCap(theme, 'ESC'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PiDivider(),
                  // Results list
                  Flexible(
                    child: filtered.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: PiSpacing.xl,
                              vertical: 44,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                PiIcon(
                                  PiIcons.search,
                                  size: 26,
                                  color: c.textMuted,
                                ),
                                const SizedBox(height: PiSpacing.md),
                                Text(
                                  resolvedEmptyText,
                                  style: theme.typography.body.copyWith(
                                    color: c.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : SingleChildScrollView(
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(
                              PiSpacing.md,
                              PiSpacing.sm,
                              PiSpacing.md,
                              PiSpacing.lg,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                for (
                                  int gIndex = 0;
                                  gIndex < grouped.entries.length;
                                  gIndex++
                                ) ...<Widget>[
                                  if (grouped.entries
                                      .elementAt(gIndex)
                                      .key
                                      .isNotEmpty)
                                    Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        PiSpacing.md,
                                        gIndex == 0
                                            ? PiSpacing.sm
                                            : PiSpacing.lg,
                                        PiSpacing.md,
                                        PiSpacing.sm,
                                      ),
                                      child: Text(
                                        grouped.entries
                                            .elementAt(gIndex)
                                            .key
                                            .toUpperCase(),
                                        style: theme.typography.caption
                                            .copyWith(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.6,
                                              color: c.textMuted,
                                            ),
                                      ),
                                    ),
                                  for (final ({
                                        PiCommandItem item,
                                        int flatIndex,
                                      })
                                      record
                                      in grouped.entries
                                          .elementAt(gIndex)
                                          .value)
                                    _buildCommandRow(
                                      theme: theme,
                                      item: record.item,
                                      index: record.flatIndex,
                                    ),
                                ],
                              ],
                            ),
                          ),
                  ),
                  const PiDivider(),
                  // Keyboard hint footer
                  Container(
                    color: c.bgSubtle,
                    padding: const EdgeInsets.symmetric(
                      horizontal: PiSpacing.lg,
                      vertical: PiSpacing.md,
                    ),
                    child: Wrap(
                      spacing: PiSpacing.x20,
                      runSpacing: PiSpacing.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        _buildHint(theme, '↑↓', l10n.commandNavigateHint),
                        _buildHint(theme, '↵', l10n.commandSelectHint),
                        _buildHint(theme, 'ESC', l10n.commandCloseHint),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCommandRow({
    required PiTheme theme,
    required PiCommandItem item,
    required int index,
  }) {
    final PiColorPalette c = theme.colors;
    final bool isActive = _activeIndex == index && !item.disabled;
    final bool isPressed = _pressedIndex == index && !item.disabled;

    final Color bg = isPressed
        ? c.bgPressed
        : (isActive ? c.bgSelected : c.surface.withValues(alpha: 0));
    final Color fg = item.disabled
        ? c.textDisabled
        : (isActive ? c.highlight : c.text);

    return Semantics(
      button: true,
      selected: isActive,
      enabled: !item.disabled,
      label: item.description != null && item.description!.isNotEmpty
          ? '${item.label}. ${item.description}'
          : item.label,
      child: MouseRegion(
        cursor: item.disabled
            ? SystemMouseCursors.forbidden
            : SystemMouseCursors.click,
        onEnter: (_) {
          if (!item.disabled && _activeIndex != index) {
            setState(() => _activeIndex = index);
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: item.disabled ? null : () => _execute(item),
          onTapDown: item.disabled
              ? null
              : (_) => setState(() => _pressedIndex = index),
          onTapUp: item.disabled
              ? null
              : (_) => setState(() => _pressedIndex = null),
          onTapCancel: item.disabled
              ? null
              : () => setState(() => _pressedIndex = null),
          child: AnimatedScale(
            scale: isPressed && !theme.isPixel ? 0.99 : 1.0,
            duration: theme.motion.fast,
            curve: theme.motion.easeOut,
            child: AnimatedContainer(
              duration: theme.motion.fast,
              curve: theme.motion.easeOut,
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(theme.radii.md),
                border: Border.all(
                  color: isActive
                      ? (theme.isPixel
                            ? c.borderStrong
                            : c.primary.withValues(alpha: 0.45))
                      : c.surface.withValues(alpha: 0),
                  width: isActive && theme.isPixel
                      ? theme.borders.focusRingWidth
                      : theme.borders.thin,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  if (item.icon != null) ...<Widget>[
                    PiIcon(
                      item.icon!,
                      size: 16,
                      color: item.disabled
                          ? c.textDisabled
                          : (isActive ? c.highlight : c.textMuted),
                    ),
                    const SizedBox(width: PiSpacing.md),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior: piNormalizedTextHeightBehavior,
                          style: theme.typography.body.copyWith(
                            fontSize: 13.5,
                            fontWeight: isActive
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: fg,
                          ),
                        ),
                        if (item.description != null &&
                            item.description!.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 3),
                          Text(
                            item.description!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textHeightBehavior: piNormalizedTextHeightBehavior,
                            style: theme.typography.caption.copyWith(
                              color: item.disabled
                                  ? c.textDisabled
                                  : c.textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (item.shortcut != null) ...<Widget>[
                    const SizedBox(width: PiSpacing.md),
                    _buildKeyCap(theme, item.shortcut!),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKeyCap(PiTheme theme, String label) {
    final PiColorPalette c = theme.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(theme.radii.xs),
        border: Border.all(color: c.borderStrong, width: theme.borders.thin),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        child: Text(
          label,
          style: theme.typography.code.copyWith(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: c.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildHint(PiTheme theme, String keyCap, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _buildKeyCap(theme, keyCap),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.typography.caption.copyWith(
            color: theme.colors.textMuted,
          ),
        ),
      ],
    );
  }
}

/// Opens [PiCommandPalette] inside a modal overlay route with backdrop scrim,
/// focus scoping, and `Escape` dismissal.
Future<PiCommandItem?> showPiCommandPalette({
  required BuildContext context,
  required List<PiCommandItem> items,
  ValueChanged<PiCommandItem>? onSelect,
  ValueChanged<String>? onSearchChanged,
  String? placeholder,
  String? emptyText,
  String initialQuery = '',
  bool closeOnSelect = true,
}) {
  final PiTheme theme = context.piTheme;
  final PiMotionTokens motion = theme.motion;

  return Navigator.of(context, rootNavigator: true).push<PiCommandItem>(
    PageRouteBuilder<PiCommandItem>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: theme.colors.scrim,
      barrierLabel: 'Close command palette',
      transitionDuration: motion.normal,
      reverseTransitionDuration: motion.fast,
      pageBuilder:
          (
            BuildContext routeContext,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) {
            return PiThemeScope(
              theme: theme,
              child: DefaultTextStyle(
                style: theme.typography.body.copyWith(color: theme.colors.text),
                textHeightBehavior: piNormalizedTextHeightBehavior,
                child: SafeArea(
                  child: Align(
                    alignment: const Alignment(0, -0.55),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 24,
                      ),
                      child: PiCommandPalette(
                        items: items,
                        placeholder: placeholder,
                        emptyText: emptyText,
                        initialQuery: initialQuery,
                        onSearchChanged: onSearchChanged,
                        onDismiss: () => Navigator.of(routeContext).maybePop(),
                        onSelect: (PiCommandItem item) {
                          onSelect?.call(item);
                          if (closeOnSelect) {
                            Navigator.of(routeContext).pop(item);
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
      transitionsBuilder:
          (
            BuildContext ctx,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) {
            final Animation<double> curved = animation.drive(
              CurveTween(curve: motion.easeOut),
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, -0.04),
                  end: Offset.zero,
                ).animate(curved),
                child: ScaleTransition(
                  scale: Tween<double>(
                    begin: motion.overlayEnterScale,
                    end: 1.0,
                  ).animate(curved),
                  child: child,
                ),
              ),
            );
          },
    ),
  );
}

/// Global keyboard shortcut listener (`Cmd+K` / `Ctrl+K`) that invokes
/// [onTrigger] when pressed.
class PiCommandShortcut extends StatefulWidget {
  /// Creates a [PiCommandShortcut].
  const PiCommandShortcut({
    super.key,
    required this.onTrigger,
    required this.child,
    this.enabled = true,
  });

  /// Callback invoked when trigger occurs.
  final VoidCallback onTrigger;

  /// Primary child widget rendered inside this widget.
  final Widget child;

  /// Whether enabled is enabled.
  final bool enabled;

  @override
  State<PiCommandShortcut> createState() => _PiCommandShortcutState();
}

class _PiCommandShortcutState extends State<PiCommandShortcut> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKey);
    super.dispose();
  }

  bool _handleKey(KeyEvent event) {
    if (!widget.enabled || event is! KeyDownEvent) {
      return false;
    }
    final bool hasModifier =
        HardwareKeyboard.instance.isMetaPressed ||
        HardwareKeyboard.instance.isControlPressed;
    if (hasModifier && event.logicalKey == LogicalKeyboardKey.keyK) {
      widget.onTrigger();
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
