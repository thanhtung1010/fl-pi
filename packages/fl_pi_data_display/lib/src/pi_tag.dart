import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Semantic color tones for [PiTag].
enum PiTagVariant {
  standard,
  primary,
  success,
  warning,
  danger,
  info,
}

/// Sizes for [PiTag].
enum PiTagSize {
  sm,
  md,
}

/// Compact semantic tag with optional icon, bordered styling, close action,
/// and checkable toggle mode.
class PiTag extends StatefulWidget {
  const PiTag({
    super.key,
    required this.label,
    this.variant = PiTagVariant.standard,
    this.size = PiTagSize.md,
    this.bordered = true,
    this.icon,
    this.closable = false,
    this.onClose,
    this.checkable = false,
    this.checked = false,
    this.onCheckedChanged,
  });

  final String label;
  final PiTagVariant variant;
  final PiTagSize size;
  final bool bordered;
  final PiIconData? icon;
  final bool closable;
  final VoidCallback? onClose;
  final bool checkable;
  final bool checked;
  final ValueChanged<bool>? onCheckedChanged;

  @override
  State<PiTag> createState() => _PiTagState();
}

class _PiTagState extends State<PiTag> {
  bool _closed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    if (_closed) {
      return const SizedBox.shrink();
    }

    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    final (Color bg, Color fg, Color border) = widget.checkable && widget.checked
        ? (
            _hovered ? c.primaryHover : c.primary,
            c.primaryFg,
            _hovered ? c.primaryHover : c.primary,
          )
        : switch (widget.variant) {
            PiTagVariant.standard => (
                _hovered && widget.checkable ? c.surfaceHover : c.bgSubtle,
                c.text,
                _hovered && widget.checkable ? c.borderHover : c.borderStrong,
              ),
            PiTagVariant.primary => (c.primarySubtle, c.primary, c.sweetBorder),
            PiTagVariant.success => (c.successBg, c.successText, c.successBorder),
            PiTagVariant.warning => (c.warningBg, c.warningText, c.warningBorder),
            PiTagVariant.danger => (c.errorBg, c.errorText, c.errorBorder),
            PiTagVariant.info => (c.infoBg, c.infoText, c.infoBorder),
          };

    final double iconSize = widget.size == PiTagSize.sm ? 12 : 14;
    final EdgeInsets padding = widget.size == PiTagSize.sm
        ? const EdgeInsets.symmetric(horizontal: 6, vertical: 2)
        : const EdgeInsets.symmetric(horizontal: 8, vertical: 4);

    final Widget pill = AnimatedContainer(
      duration: theme.motion.fast,
      curve: theme.motion.easeOut,
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(theme.radii.sm),
        border: widget.bordered
            ? Border.all(
                color: theme.isPixel ? c.borderStrong : border,
                width: theme.borders.thin,
              )
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          if (widget.icon != null) ...<Widget>[
            PiIcon(widget.icon!, size: iconSize, color: fg),
            const SizedBox(width: PiSpacing.xs),
          ],
          Text(
            widget.label,
            textHeightBehavior: piNormalizedTextHeightBehavior,
            style: theme.typography.caption.copyWith(
              fontSize: widget.size == PiTagSize.sm ? 11.5 : 12.5,
              height: 1.15,
              fontWeight: FontWeight.w500,
              color: fg,
            ),
          ),
          if (widget.closable) ...<Widget>[
            const SizedBox(width: PiSpacing.xs),
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () {
                  setState(() => _closed = true);
                  widget.onClose?.call();
                },
                child: PiIcon(
                  PiIcons.close,
                  size: iconSize,
                  color: fg,
                  semanticLabel: 'Remove ${widget.label}',
                ),
              ),
            ),
          ],
        ],
      ),
    );

    if (!widget.checkable) {
      return pill;
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => widget.onCheckedChanged?.call(!widget.checked),
        child: pill,
      ),
    );
  }
}
