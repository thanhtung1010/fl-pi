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
    this.accordion = false,
    this.ghost = false,
    this.onChanged,
  });

  final List<PiCollapseItem> items;
  final Set<String> initialExpandedIds;
  final bool accordion;
  final bool ghost;
  final ValueChanged<Set<String>>? onChanged;

  @override
  State<PiCollapse> createState() => _PiCollapseState();
}

class _PiCollapseState extends State<PiCollapse> {
  late Set<String> _expanded;
  String? _hoveredId;

  @override
  void initState() {
    super.initState();
    _expanded = Set<String>.from(widget.initialExpandedIds);
  }

  void _toggle(PiCollapseItem item) {
    if (item.disabled) {
      return;
    }
    setState(() {
      if (_expanded.contains(item.id)) {
        _expanded.remove(item.id);
      } else {
        if (widget.accordion) {
          _expanded = <String>{item.id};
        } else {
          _expanded.add(item.id);
        }
      }
    });
    widget.onChanged?.call(Set<String>.unmodifiable(_expanded));
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    return DecoratedBox(
      decoration: widget.ghost
          ? const BoxDecoration()
          : BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(theme.radii.lg),
              border: Border.all(
                color: theme.isPixel ? c.borderStrong : c.border,
                width: theme.borders.thin,
              ),
            ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.ghost ? 0 : theme.radii.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < widget.items.length; i++) ...<Widget>[
              _buildPanel(theme: theme, item: widget.items[i]),
              if (i < widget.items.length - 1) const PiDivider(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPanel({
    required PiTheme theme,
    required PiCollapseItem item,
  }) {
    final PiColorPalette c = theme.colors;
    final bool isOpen = _expanded.contains(item.id);
    final bool isHovered = _hoveredId == item.id && !item.disabled;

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
            onTap: item.disabled ? null : () => _toggle(item),
            child: AnimatedContainer(
              duration: PiMotion.fast,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              color: isHovered
                  ? c.surfaceHover.withValues(alpha: 0.6)
                  : (widget.ghost ? c.surface.withValues(alpha: 0) : c.surface),
              child: Row(
                children: <Widget>[
                  AnimatedRotation(
                    duration: PiMotion.fast,
                    turns: isOpen ? 0.25 : 0,
                    child: PiIcon(
                      PiIcons.chevronRight,
                      size: 15,
                      color: item.disabled ? c.textDisabled : c.textMuted,
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (item.icon != null) ...<Widget>[
                    PiIcon(
                      item.icon!,
                      size: 16,
                      color: item.disabled ? c.textDisabled : c.primary,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      item.header,
                      style: theme.typography.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: item.disabled ? c.textDisabled : c.text,
                      ),
                    ),
                  ),
                  if (item.extra != null)
                    Text(
                      item.extra!,
                      style: theme.typography.caption.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: PiMotion.normal,
          curve: PiMotion.standardCurve,
          alignment: Alignment.topCenter,
          child: isOpen
              ? Container(
                  padding: const EdgeInsets.fromLTRB(40, 0, 16, 16),
                  color: widget.ghost ? null : c.bgSubtle.withValues(alpha: 0.4),
                  child: DefaultTextStyle.merge(
                    style: theme.typography.body.copyWith(
                      color: c.textSecondary,
                    ),
                    child: item.body,
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
