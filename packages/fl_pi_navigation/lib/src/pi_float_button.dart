import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Visual types for [PiFloatButton].
enum PiFloatButtonType {
  standard,
  primary,
  sweet,
}

/// Shape presets for [PiFloatButton].
enum PiFloatButtonShape {
  circle,
  square,
}

/// Sizes for [PiFloatButton].
enum PiFloatButtonSize {
  sm(36, 16),
  md(40, 18);

  const PiFloatButtonSize(this.dimension, this.iconSize);

  final double dimension;
  final double iconSize;
}

/// Floating action button with hover tooltip, badge/dot counter, and preset
/// elevation parity with `@ng-pi`.
class PiFloatButton extends StatefulWidget {
  const PiFloatButton({
    super.key,
    this.icon = PiIcons.sparkles,
    this.type = PiFloatButtonType.standard,
    this.shape = PiFloatButtonShape.circle,
    this.size = PiFloatButtonSize.md,
    this.tooltip,
    this.badgeCount,
    this.showDot = false,
    this.disabled = false,
    this.onPressed,
    this.semanticLabel,
  });

  final PiIconData icon;
  final PiFloatButtonType type;
  final PiFloatButtonShape shape;
  final PiFloatButtonSize size;
  final String? tooltip;
  final int? badgeCount;
  final bool showDot;
  final bool disabled;
  final VoidCallback? onPressed;
  final String? semanticLabel;

  @override
  State<PiFloatButton> createState() => _PiFloatButtonState();
}

class _PiFloatButtonState extends State<PiFloatButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final bool interactive = !widget.disabled && widget.onPressed != null;

    final double radius = theme.isPixel
        ? 0
        : (widget.shape == PiFloatButtonShape.circle
            ? theme.radii.full
            : theme.radii.lg);

    final (Color bg, Color border, Color fg) = widget.disabled
        ? (c.bgDisabled, c.border, c.textDisabled)
        : switch (widget.type) {
            PiFloatButtonType.primary => (
                _pressed
                    ? c.primaryActive
                    : (_hovered ? c.primaryHover : c.primary),
                _hovered ? c.primaryHover : c.primary,
                c.primaryFg,
              ),
            PiFloatButtonType.sweet => (
                _pressed ? c.sweetPressed : (_hovered ? c.sweetHover : c.sweet),
                _hovered ? c.borderHover : c.sweetBorder,
                c.onSweet,
              ),
            PiFloatButtonType.standard => (
                _pressed ? c.bgPressed : (_hovered ? c.surfaceHover : c.surface),
                _hovered ? c.borderHover : c.borderStrong,
                _hovered ? c.highlight : c.text,
              ),
          };

    final String? badgeLabel = widget.badgeCount != null && widget.badgeCount! > 0
        ? (widget.badgeCount! > 99 ? '99+' : '${widget.badgeCount}')
        : null;

    final Widget button = Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        AnimatedContainer(
          duration: theme.motion.fast,
          curve: theme.motion.easeOut,
          width: widget.size.dimension,
          height: widget.size.dimension,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: _focused ? c.primary : border,
              width: _focused ? theme.borders.focusRingWidth : theme.borders.thin,
            ),
            boxShadow: _pressed && theme.isPixel
                ? const <BoxShadow>[]
                : (widget.type == PiFloatButtonType.primary
                    ? theme.shadows.md
                    : theme.shadows.sm),
          ),
          child: PiIcon(widget.icon, size: widget.size.iconSize, color: fg),
        ),
        if (badgeLabel != null)
          Positioned(
            right: -6,
            top: -6,
            child: Container(
              height: 18,
              constraints: const BoxConstraints(minWidth: 18),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.error,
                borderRadius: BorderRadius.circular(
                  theme.isPixel ? 0 : theme.radii.full,
                ),
                border: Border.all(color: c.surface, width: 1.5),
              ),
              child: Text(
                badgeLabel,
                style: theme.typography.caption.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: c.primaryFg,
                ),
              ),
            ),
          )
        else if (widget.showDot)
          Positioned(
            right: -1,
            top: -1,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: c.error,
                borderRadius: BorderRadius.circular(
                  theme.isPixel ? 0 : theme.radii.full,
                ),
                border: Border.all(color: c.surface, width: 2),
              ),
            ),
          ),
      ],
    );

    final Widget interactiveButton = Semantics(
      button: true,
      enabled: interactive,
      label: widget.semanticLabel ?? widget.tooltip,
      child: FocusableActionDetector(
        enabled: interactive,
        mouseCursor: interactive
            ? SystemMouseCursors.click
            : SystemMouseCursors.forbidden,
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              if (interactive) {
                widget.onPressed?.call();
              }
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: interactive ? widget.onPressed : null,
          onTapDown: interactive ? (_) => setState(() => _pressed = true) : null,
          onTapUp: interactive ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: interactive ? () => setState(() => _pressed = false) : null,
          child: Transform.translate(
            offset: _pressed && interactive
                ? Offset(theme.isPixel ? 2 : 0, theme.isPixel ? 2 : 0.5)
                : Offset.zero,
            child: button,
          ),
        ),
      ),
    );

    if (widget.tooltip == null || widget.tooltip!.isEmpty) {
      return interactiveButton;
    }

    return PiOverlay(
      open: _hovered || _focused,
      placement: PiOverlayPlacement.left,
      dismissOnOutsideTap: false,
      dismissOnEscape: false,
      overlayPointerPassThrough: true,
      overlayBuilder: (
        BuildContext overlayContext,
        PiOverlayPlacement resolved,
      ) {
        final PiTheme t = overlayContext.piTheme;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: t.colors.tooltipBg,
            borderRadius: BorderRadius.circular(t.radii.sm),
            boxShadow: t.shadows.sm,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text(
              widget.tooltip!,
              style: t.typography.caption.copyWith(color: t.colors.tooltipFg),
            ),
          ),
        );
      },
      child: interactiveButton,
    );
  }
}

/// Expandable stack of [PiFloatButton] quick actions.
class PiFloatButtonGroup extends StatefulWidget {
  const PiFloatButtonGroup({
    super.key,
    required this.children,
    this.icon = PiIcons.plus,
    this.closeIcon = PiIcons.close,
    this.type = PiFloatButtonType.primary,
    this.shape = PiFloatButtonShape.circle,
    this.size = PiFloatButtonSize.md,
    this.tooltip,
  });

  final List<Widget> children;
  final PiIconData icon;
  final PiIconData closeIcon;
  final PiFloatButtonType type;
  final PiFloatButtonShape shape;
  final PiFloatButtonSize size;
  final String? tooltip;

  @override
  State<PiFloatButtonGroup> createState() => _PiFloatButtonGroupState();
}

class _PiFloatButtonGroupState extends State<PiFloatButtonGroup> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AnimatedSize(
          duration: theme.motion.normal,
          curve: theme.motion.easeOut,
          child: _open
              ? Padding(
                  padding: EdgeInsets.only(bottom: theme.spacing(2)),
                  child: PiSpace(
                    direction: Axis.vertical,
                    gap: 2,
                    children: widget.children,
                  ),
                )
              : const SizedBox.shrink(),
        ),
        PiFloatButton(
          icon: _open ? widget.closeIcon : widget.icon,
          type: widget.type,
          shape: widget.shape,
          size: widget.size,
          tooltip: _open ? 'Close' : widget.tooltip,
          onPressed: () => setState(() => _open = !_open),
        ),
      ],
    );
  }
}
