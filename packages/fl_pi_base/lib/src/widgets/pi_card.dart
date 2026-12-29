import 'package:flutter/widgets.dart';

import '../theme/pi_theme.dart';
import '../theme/pi_theme_constants.dart';

/// Size presets for [PiCard].
enum PiCardSize {
  /// The sm option for [PiCardSize].
  sm,

  /// The md option for [PiCardSize].
  md,
}

/// Surface container with optional cover, header, body, footer slots, and hover
/// elevation feedback.
///
/// Automatically adapts border radius, border stroke, and shadows between
/// [PiPreset.modern] and [PiPreset.pixel].
class PiCard extends StatefulWidget {
  /// Creates a [PiCard].
  const PiCard({
    super.key,
    required this.body,
    this.cover,
    this.header,
    this.title,
    this.extra,
    this.footer,
    this.size = PiCardSize.md,
    this.bordered = true,
    this.elevated = false,
    this.hoverable = false,
    this.onTap,
    this.padding,
  });

  /// Main body content widget.
  final Widget body;

  /// The cover configuration value.
  final Widget? cover;

  /// Optional custom header widget.
  final Widget? header;

  /// Primary heading text.
  final String? title;

  /// Optional trailing widget rendered opposite the header title.
  final Widget? extra;

  /// Optional custom footer widget.
  final Widget? footer;

  /// Visual control size variant.
  final PiCardSize size;

  /// Whether bordered is enabled.
  final bool bordered;

  /// Whether elevated is enabled.
  final bool elevated;

  /// Whether hoverable is enabled.
  final bool hoverable;

  /// Callback invoked when tapped.
  final VoidCallback? onTap;

  /// Interior padding around the content.
  final EdgeInsetsGeometry? padding;

  bool get _hasHeader => header != null || title != null || extra != null;

  @override
  State<PiCard> createState() => _PiCardState();
}

class _PiCardState extends State<PiCard> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;
  Brightness? _lastBrightness;
  PiPreset? _lastPreset;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette colors = theme.colors;
    final PiDensityMetrics metrics = theme.densityMetrics;
    final BorderRadius borderRadius = BorderRadius.circular(theme.radii.lg);
    final bool isClickable = widget.onTap != null;
    final bool interactiveHover = widget.hoverable || isClickable;
    final bool themeChanged =
        (_lastBrightness != null && _lastBrightness != theme.brightness) ||
        (_lastPreset != null && _lastPreset != theme.preset);
    _lastBrightness = theme.brightness;
    _lastPreset = theme.preset;

    final List<BoxShadow> boxShadows = theme.isPixel
        ? (_pressed && isClickable
              ? const <BoxShadow>[]
              : ((_hovered || _focused) && interactiveHover
                    ? theme.shadows.lg
                    : theme.shadows.md))
        : (((_hovered || _focused) && interactiveHover) || widget.elevated
              ? theme.shadows.md
              : theme.shadows.sm);

    final Color borderColor = _focused && isClickable
        ? colors.primary
        : ((_hovered && interactiveHover)
              ? colors.borderHover
              : (theme.isPixel ? colors.borderStrong : colors.border));

    final PiMotionTokens motion = theme.motion;
    final double cardPad = widget.size == PiCardSize.sm
        ? (metrics.cardPadding * 0.75).roundToDouble()
        : metrics.cardPadding;
    final double headerVPad = widget.size == PiCardSize.sm
        ? (metrics.cardHeaderVertical * 0.75).roundToDouble()
        : metrics.cardHeaderVertical;
    final double footerVPad = widget.size == PiCardSize.sm
        ? (metrics.cardFooterVertical * 0.75).roundToDouble()
        : metrics.cardFooterVertical;

    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.cover != null) widget.cover!,
        if (widget._hasHeader)
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: colors.border,
                  width: theme.borders.thin,
                ),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: cardPad,
                vertical: headerVPad,
              ),
              child:
                  widget.header ??
                  Wrap(
                    spacing: theme.spacing(3),
                    runSpacing: theme.spacing(2),
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      if (widget.title != null)
                        Text(
                          widget.title!,
                          textHeightBehavior: piNormalizedTextHeightBehavior,
                          style: theme.typography.body.copyWith(
                            fontSize: widget.size == PiCardSize.sm ? 14 : 15,
                            fontWeight: FontWeight.w600,
                            color: colors.text,
                          ),
                        ),
                      if (widget.extra != null) widget.extra!,
                    ],
                  ),
            ),
          ),
        Padding(
          padding: widget.padding ?? EdgeInsets.all(cardPad),
          child: DefaultTextStyle.merge(
            style: theme.typography.body.copyWith(color: colors.textSecondary),
            textHeightBehavior: piNormalizedTextHeightBehavior,
            child: widget.body,
          ),
        ),
        if (widget.footer != null)
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.bgSubtle,
              border: Border(
                top: BorderSide(
                  color: colors.border,
                  width: theme.borders.thin,
                ),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: cardPad,
                vertical: footerVPad,
              ),
              child: widget.footer,
            ),
          ),
      ],
    );

    final BoxDecoration cardDecoration = BoxDecoration(
      color: _pressed && isClickable ? colors.surfaceHover : colors.surface,
      borderRadius: borderRadius,
      border: widget.bordered
          ? Border.all(color: borderColor, width: theme.borders.thin)
          : null,
      boxShadow: boxShadows,
    );

    final Widget clippedContent = ClipRRect(
      borderRadius: borderRadius,
      child: content,
    );

    Widget card = interactiveHover
        ? AnimatedContainer(
            duration: themeChanged ? Duration.zero : motion.normal,
            curve: motion.easeOut,
            decoration: cardDecoration,
            child: clippedContent,
          )
        : DecoratedBox(decoration: cardDecoration, child: clippedContent);

    if (isClickable) {
      if (theme.isPixel) {
        final Offset pixelOffset = _pressed
            ? motion.pixelPressOffset
            : Offset.zero;
        card = TweenAnimationBuilder<Offset>(
          tween: Tween<Offset>(end: pixelOffset),
          duration: motion.fast,
          curve: motion.easeOut,
          builder: (BuildContext ctx, Offset offset, Widget? child) {
            return Transform.translate(offset: offset, child: child);
          },
          child: card,
        );
      } else {
        card = AnimatedScale(
          scale: _pressed ? 0.99 : 1.0,
          duration: motion.fast,
          curve: motion.easeOut,
          child: card,
        );
      }

      final double ringOutset =
          theme.borders.focusRingOffset + theme.borders.focusRingWidth;
      card = Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          card,
          Positioned(
            left: -ringOutset,
            right: -ringOutset,
            top: -ringOutset,
            bottom: -ringOutset,
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: _focused ? 1.0 : 0.0,
                duration: motion.fast,
                curve: motion.easeOut,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      theme.radii.lg == 0 ? 0 : theme.radii.lg + ringOutset,
                    ),
                    border: Border.all(
                      color: colors.primary,
                      width: theme.borders.focusRingWidth,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );

      return Semantics(
        button: true,
        label: widget.title,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
          onShowFocusHighlight: (bool v) => setState(() => _focused = v),
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onTap?.call();
                return null;
              },
            ),
            ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
              onInvoke: (_) {
                widget.onTap?.call();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            child: card,
          ),
        ),
      );
    }

    if (interactiveHover) {
      return MouseRegion(
        cursor: SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: card,
      );
    }

    return card;
  }
}
