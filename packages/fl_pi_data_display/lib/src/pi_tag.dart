import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Semantic color tones for [PiTag].
enum PiTagVariant {
  /// The standard option for [PiTagVariant].
  standard,

  /// The primary option for [PiTagVariant].
  primary,

  /// The success option for [PiTagVariant].
  success,

  /// The warning option for [PiTagVariant].
  warning,

  /// The danger option for [PiTagVariant].
  danger,

  /// The info option for [PiTagVariant].
  info,
}

/// Sizes for [PiTag].
enum PiTagSize {
  /// The sm option for [PiTagSize].
  sm,

  /// The md option for [PiTagSize].
  md,
}

/// Compact semantic tag with optional icon, bordered styling, close action,
/// and checkable toggle mode.
class PiTag extends StatefulWidget {
  /// Creates a [PiTag].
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

  /// Display text label.
  final String label;

  /// Visual style variant.
  final PiTagVariant variant;

  /// Visual control size variant.
  final PiTagSize size;

  /// Whether bordered is enabled.
  final bool bordered;

  /// Vector icon data rendered by this widget or entry.
  final PiIconData? icon;

  /// Whether closable is enabled.
  final bool closable;

  /// Callback invoked when dismissed or closed.
  final VoidCallback? onClose;

  /// Whether checkable is enabled.
  final bool checkable;

  /// Whether checked is enabled.
  final bool checked;

  /// Callback invoked when checked changed occurs.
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

    final (
      Color bg,
      Color fg,
      Color border,
    ) = widget.checkable && widget.checked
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
            PiTagVariant.success => (
              c.successBg,
              c.successText,
              c.successBorder,
            ),
            PiTagVariant.warning => (
              c.warningBg,
              c.warningText,
              c.warningBorder,
            ),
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
          Flexible(
            child: Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textHeightBehavior: piNormalizedTextHeightBehavior,
              style: theme.typography.caption.copyWith(
                fontSize: widget.size == PiTagSize.sm ? 11.5 : 12.5,
                height: 1.15,
                fontWeight: FontWeight.w500,
                color: fg,
              ),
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
