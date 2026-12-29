import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Panel descriptor for [PiCollapse].
@immutable
class PiCollapseItem {
  const PiCollapseItem({
    required this.id,
    required this.header,
    required this.body,
    this.extra,
    this.icon,
    this.disabled = false,
  });

  final String id;
  final String header;
  final Widget body;
  final String? extra;
  final PiIconData? icon;
  final bool disabled;
}

/// Accordion / collapsible panel container with smooth animated height
/// expansion and optional single-open accordion mode.
class PiCollapse extends StatefulWidget {
  const PiCollapse({
    super.key,
    required this.items,
    this.initialExpandedIds = const <String>{},
    this.expandedIds,
    this.accordion = false,
    this.ghost = false,
    this.showDividers = true,
    this.headerPadding,
    this.bodyPadding,
    this.headerTextStyle,
    this.onChanged,
  });

  final List<PiCollapseItem> items;
  final Set<String> initialExpandedIds;
  final Set<String>? expandedIds;
  final bool accordion;
  final bool ghost;
  final bool showDividers;
  final EdgeInsetsGeometry? headerPadding;
  final EdgeInsetsGeometry? bodyPadding;
  final TextStyle? headerTextStyle;
  final ValueChanged<Set<String>>? onChanged;

  @override
  State<PiCollapse> createState() => _PiCollapseState();
}

class _PiCollapseState extends State<PiCollapse> {
  late Set<String> _expanded;

  Set<String> get _activeExpanded => widget.expandedIds ?? _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = Set<String>.from(widget.expandedIds ?? widget.initialExpandedIds);
  }

  void _toggle(PiCollapseItem item) {
    if (item.disabled) {
      return;
    }
    final Set<String> next = Set<String>.from(_activeExpanded);
    if (next.contains(item.id)) {
      next.remove(item.id);
    } else {
      if (widget.accordion) {
        next
          ..clear()
          ..add(item.id);
      } else {
        next.add(item.id);
      }
    }
    if (widget.expandedIds == null) {
      setState(() => _expanded = next);
    }
    widget.onChanged?.call(Set<String>.unmodifiable(next));
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final Set<String> active = _activeExpanded;

    return AnimatedContainer(
      duration: theme.motion.normal,
      curve: theme.motion.easeOut,
      decoration: widget.ghost
          ? const BoxDecoration()
          : BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(theme.radii.lg),
              border: Border.all(
                color: theme.isPixel ? c.borderStrong : c.border,
                width: theme.borders.thin,
              ),
              boxShadow: theme.isPixel ? theme.shadows.sm : const <BoxShadow>[],
            ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.ghost ? 0 : theme.radii.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < widget.items.length; i++) ...<Widget>[
              _PiCollapsePanel(
                key: ValueKey<String>(widget.items[i].id),
                item: widget.items[i],
                isOpen: active.contains(widget.items[i].id),
                ghost: widget.ghost,
                headerPadding: widget.headerPadding,
                bodyPadding: widget.bodyPadding,
                headerTextStyle: widget.headerTextStyle,
                onToggle: () => _toggle(widget.items[i]),
              ),
              if (widget.showDividers && i < widget.items.length - 1)
                const PiDivider(),
            ],
          ],
        ),
      ),
    );
  }
}

class _PiCollapsePanel extends StatefulWidget {
  const _PiCollapsePanel({
    super.key,
    required this.item,
    required this.isOpen,
    required this.ghost,
    required this.headerPadding,
    required this.bodyPadding,
    required this.headerTextStyle,
    required this.onToggle,
  });

  final PiCollapseItem item;
  final bool isOpen;
  final bool ghost;
  final EdgeInsetsGeometry? headerPadding;
  final EdgeInsetsGeometry? bodyPadding;
  final TextStyle? headerTextStyle;
  final VoidCallback onToggle;

  @override
  State<_PiCollapsePanel> createState() => _PiCollapsePanelState();
}

class _PiCollapsePanelState extends State<_PiCollapsePanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late CurvedAnimation _curvedAnimation;
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: PiMotion.normal,
      value: widget.isOpen ? 1.0 : 0.0,
    );
    _curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: PiMotion.easeOut,
      reverseCurve: PiMotion.easeInOut,
    );
    _controller.addStatusListener(_onStatusChanged);
  }

  void _onStatusChanged(AnimationStatus status) {
    if (mounted &&
        (status == AnimationStatus.dismissed ||
            status == AnimationStatus.completed)) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(_PiCollapsePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isOpen != widget.isOpen) {
      final PiMotionTokens motion = context.piTheme.motion;
      _controller.duration = motion.normal;
      _controller.reverseDuration = motion.normal;
      _curvedAnimation.curve = motion.easeOut;
      _curvedAnimation.reverseCurve = motion.easeInOut;
      if (widget.isOpen) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onStatusChanged);
    _curvedAnimation.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiMotionTokens motion = theme.motion;
    final PiCollapseItem item = widget.item;
    final bool isHovered = (_hovered || _focused) && !item.disabled;
    final bool showBody = widget.isOpen || !_controller.isDismissed;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FocusableActionDetector(
          enabled: !item.disabled,
          mouseCursor: item.disabled
              ? SystemMouseCursors.forbidden
              : SystemMouseCursors.click,
          onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
          onShowFocusHighlight: (bool v) => setState(() => _focused = v),
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                if (!item.disabled) {
                  widget.onToggle();
                }
                return null;
              },
            ),
            ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
              onInvoke: (_) {
                if (!item.disabled) {
                  widget.onToggle();
                }
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: item.disabled ? null : widget.onToggle,
            onTapDown: item.disabled
                ? null
                : (_) => setState(() => _pressed = true),
            onTapUp: item.disabled
                ? null
                : (_) => setState(() => _pressed = false),
            onTapCancel: item.disabled
                ? null
                : () => setState(() => _pressed = false),
            child: AnimatedContainer(
              duration: motion.fast,
              curve: motion.easeOut,
              padding: widget.headerPadding ??
                  const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
              decoration: BoxDecoration(
                color: _pressed && !item.disabled
                    ? c.bgPressed.withValues(alpha: 0.7)
                    : (isHovered
                        ? c.surfaceHover.withValues(alpha: 0.65)
                        : (widget.ghost
                            ? c.surface.withValues(alpha: 0)
                            : c.surface)),
                borderRadius: widget.ghost
                    ? BorderRadius.circular(theme.radii.md)
                    : null,
                border: _focused && !item.disabled
                    ? Border.all(
                        color: c.primary,
                        width: theme.borders.focusRingWidth,
                      )
                    : null,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  AnimatedRotation(
                    duration: motion.normal,
                    curve: motion.easeOut,
                    turns: widget.isOpen ? 0.5 : 0.0,
                    child: PiIcon(
                      PiIcons.chevronDown,
                      size: 15,
                      color: item.disabled ? c.textDisabled : c.textMuted,
                    ),
                  ),
                  const SizedBox(width: PiSpacing.sm),
                  if (item.icon != null) ...<Widget>[
                    PiIcon(
                      item.icon!,
                      size: 16,
                      color: item.disabled ? c.textDisabled : c.primary,
                    ),
                    const SizedBox(width: PiSpacing.sm),
                  ],
                  Expanded(
                    child: Text(
                      item.header,
                      textHeightBehavior: piNormalizedTextHeightBehavior,
                      style: widget.headerTextStyle ??
                          theme.typography.body.copyWith(
                            fontWeight: FontWeight.w600,
                            color: item.disabled ? c.textDisabled : c.text,
                          ),
                    ),
                  ),
                  if (item.extra != null) ...<Widget>[
                    const SizedBox(width: PiSpacing.sm),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.bgSubtle,
                        borderRadius: BorderRadius.circular(
                          theme.isPixel ? 0 : theme.radii.full,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        child: Text(
                          item.extra!,
                          textHeightBehavior: piNormalizedTextHeightBehavior,
                          style: theme.typography.code.copyWith(
                            fontSize: 10.5,
                            height: 1.1,
                            color: c.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (showBody)
          ClipRect(
            child: SizeTransition(
              sizeFactor: _curvedAnimation,
              alignment: AlignmentDirectional.topCenter,
              child: FadeTransition(
                opacity: _curvedAnimation,
                child: Container(
                  width: double.infinity,
                  padding: widget.bodyPadding ??
                      const EdgeInsets.fromLTRB(44, 10, 18, 18),
                  color:
                      widget.ghost ? null : c.bgSubtle.withValues(alpha: 0.4),
                  child: DefaultTextStyle.merge(
                    style: theme.typography.body.copyWith(
                      color: c.textSecondary,
                    ),
                    textHeightBehavior: piNormalizedTextHeightBehavior,
                    child: item.body,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
