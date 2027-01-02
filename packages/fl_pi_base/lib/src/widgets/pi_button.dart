import 'package:flutter/widgets.dart';

import '../theme/pi_theme.dart';
import '../theme/pi_theme_constants.dart';
import 'pi_spinner.dart';

/// Visual style variants for [PiButton].
enum PiButtonVariant {
  /// The primary option for [PiButtonVariant].
  primary,

  /// The secondary option for [PiButtonVariant].
  secondary,

  /// The outline option for [PiButtonVariant].
  outline,

  /// The ghost option for [PiButtonVariant].
  ghost,

  /// The danger option for [PiButtonVariant].
  danger,

  /// The dashed option for [PiButtonVariant].
  dashed,

  /// The link option for [PiButtonVariant].
  link,
}

/// Control sizes for [PiButton], scaled by active [PiDensity].
enum PiButtonSize {
  /// The sm option for [PiButtonSize].
  sm,

  /// The md option for [PiButtonSize].
  md,

  /// The lg option for [PiButtonSize].
  lg,
}

/// Border shape variants for [PiButton].
enum PiButtonShape {
  /// The standard option for [PiButtonShape].
  standard,

  /// The round option for [PiButtonShape].
  round,

  /// The circle option for [PiButtonShape].
  circle,
}

/// Interactive button primitive built purely on `package:flutter/widgets.dart`.
///
/// Supports smooth hover transitions, tactile active press feedback (subtle
/// scale in Modern, crisp 2px pixel shift in Pixel), keyboard focus ring,
/// `Enter`/`Space` activation, animated [PiSpinner], and disabled state.
class PiButton extends StatefulWidget {
  /// Creates a [PiButton].
  const PiButton({
    super.key,
    this.label,
    this.child,
    this.onPressed,
    this.variant = PiButtonVariant.primary,
    this.size = PiButtonSize.md,
    this.shape = PiButtonShape.standard,
    this.danger = false,
    this.ghost = false,
    this.loading = false,
    this.disabled = false,
    this.expanded = false,
    this.leadingIcon,
    this.trailingIcon,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : assert(
         label != null || child != null || leadingIcon != null,
         'PiButton requires a label, child, or leadingIcon.',
       );

  /// Display text label.
  final String? label;

  /// Primary child widget rendered inside this widget.
  final Widget? child;

  /// Callback invoked when activated via tap or keyboard.
  final VoidCallback? onPressed;

  /// Visual style variant.
  final PiButtonVariant variant;

  /// Visual control size variant.
  final PiButtonSize size;

  /// Corner and silhouette geometry variant.
  final PiButtonShape shape;

  /// Whether danger is enabled.
  final bool danger;

  /// Whether ghost is enabled.
  final bool ghost;

  /// Whether loading is enabled.
  final bool loading;

  /// Whether disabled is enabled.
  final bool disabled;

  /// Whether expanded is enabled.
  final bool expanded;

  /// Optional leading icon widget.
  final Widget? leadingIcon;

  /// Optional trailing icon widget.
  final Widget? trailingIcon;

  /// Optional external focus node for keyboard focus management.
  final FocusNode? focusNode;

  /// Whether autofocus is enabled.
  final bool autofocus;

  /// Accessibility label announced by screen readers.
  final String? semanticLabel;

  bool get _isInteractive => !disabled && !loading && onPressed != null;

  @override
  State<PiButton> createState() => _PiButtonState();
}

class _PiButtonState extends State<PiButton> {
  FocusNode? _ownedFocusNode;
  bool _isHovered = false;
  bool _isPressed = false;
  bool _isFocused = false;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  @override
  void didUpdateWidget(PiButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != null && _ownedFocusNode != null) {
      _ownedFocusNode!.dispose();
      _ownedFocusNode = null;
    }
    if (!widget._isInteractive && (_isHovered || _isPressed)) {
      _isHovered = false;
      _isPressed = false;
    }
  }

  @override
  void dispose() {
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  void _handleActivate() {
    if (widget._isInteractive) {
      widget.onPressed?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette colors = theme.colors;
    final bool isDisabled = widget.disabled || widget.onPressed == null;
    final bool isInteractive = widget._isInteractive;

    final _PiButtonVisuals visuals = _resolveVisuals(
      theme: theme,
      isDisabled: isDisabled,
      isHovered: _isHovered,
      isPressed: _isPressed,
    );

    final double height = switch (widget.size) {
      PiButtonSize.sm => 32.0,
      PiButtonSize.md => 36.0,
      PiButtonSize.lg => 40.0,
    };

    final double horizontalPadding = widget.shape == PiButtonShape.circle
        ? 0
        : switch (widget.size) {
            PiButtonSize.sm => theme.densityMetrics.buttonPaddingSm,
            PiButtonSize.md => theme.densityMetrics.buttonPaddingMd,
            PiButtonSize.lg => theme.densityMetrics.buttonPaddingLg,
          };

    final double fontSize = switch (widget.size) {
      PiButtonSize.sm => 13,
      PiButtonSize.md => 13.5,
      PiButtonSize.lg => 14.5,
    };

    final double gap = switch (widget.size) {
      PiButtonSize.sm => PiSpacing.xs,
      PiButtonSize.md => PiSpacing.sm,
      PiButtonSize.lg => PiSpacing.sm,
    };

    final double iconSize = switch (widget.size) {
      PiButtonSize.sm => 14,
      PiButtonSize.md => 16,
      PiButtonSize.lg => 18,
    };

    final MouseCursor cursor = widget.loading
        ? SystemMouseCursors.wait
        : (isInteractive
              ? SystemMouseCursors.click
              : SystemMouseCursors.forbidden);

    final double resolvedRadius = switch (widget.shape) {
      PiButtonShape.standard => theme.radii.md,
      PiButtonShape.round ||
      PiButtonShape.circle => theme.isPixel ? 0 : theme.radii.full,
    };

    final bool isDanger =
        widget.danger || widget.variant == PiButtonVariant.danger;
    final bool isGhost =
        widget.ghost || widget.variant == PiButtonVariant.ghost;
    final bool isLink = widget.variant == PiButtonVariant.link;
    final bool isDashed = widget.variant == PiButtonVariant.dashed;

    final List<BoxShadow> boxShadows;
    if (theme.isPixel) {
      boxShadows = !isDisabled && !isGhost && !isLink && !_isPressed
          ? theme.shadows.sm
          : const <BoxShadow>[];
    } else if (!isDisabled && !isGhost && !isLink) {
      if (_isHovered && !_isPressed) {
        boxShadows = (widget.variant == PiButtonVariant.primary || isDanger)
            ? theme.shadows.md
            : theme.shadows.sm;
      } else if (!_isPressed &&
          (widget.variant == PiButtonVariant.primary ||
              widget.variant == PiButtonVariant.outline ||
              isDanger)) {
        boxShadows = theme.shadows.sm;
      } else {
        boxShadows = const <BoxShadow>[];
      }
    } else {
      boxShadows = const <BoxShadow>[];
    }

    final BorderRadius borderRadius = BorderRadius.circular(resolvedRadius);
    final bool hasTextContent = widget.child != null || widget.label != null;

    final Widget content = Row(
      mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        if (widget.loading) ...<Widget>[
          PiSpinner(pixelSize: iconSize, color: visuals.foreground),
          if (hasTextContent) SizedBox(width: gap),
        ] else if (widget.leadingIcon != null) ...<Widget>[
          IconTheme(
            data: IconThemeData(size: iconSize, color: visuals.foreground),
            child: widget.leadingIcon!,
          ),
          if (hasTextContent) SizedBox(width: gap),
        ],
        if (hasTextContent)
          Flexible(
            child: DefaultTextStyle.merge(
              style: theme.typography.body.copyWith(
                fontSize: fontSize,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: visuals.foreground,
                decoration: isLink && (_isHovered || _isFocused) && !isDisabled
                    ? TextDecoration.underline
                    : TextDecoration.none,
                decorationColor: visuals.foreground,
              ),
              textHeightBehavior: piNormalizedTextHeightBehavior,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              child:
                  widget.child ??
                  Text(
                    widget.label!,
                    textHeightBehavior: piNormalizedTextHeightBehavior,
                  ),
            ),
          ),
        if (widget.trailingIcon != null) ...<Widget>[
          if (hasTextContent) SizedBox(width: gap),
          IconTheme(
            data: IconThemeData(size: iconSize, color: visuals.foreground),
            child: widget.trailingIcon!,
          ),
        ],
      ],
    );

    final PiMotionTokens motion = theme.motion.resolved(context);
    final Offset pixelOffset = _isPressed && isInteractive && theme.isPixel
        ? motion.pixelPressOffset
        : Offset.zero;

    Widget buttonBody = AnimatedContainer(
      duration: motion.fast,
      curve: motion.easeOut,
      width: widget.shape == PiButtonShape.circle ? height : null,
      constraints: BoxConstraints(minHeight: height, maxHeight: height),
      height: height,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      decoration: BoxDecoration(
        color: visuals.background,
        borderRadius: borderRadius,
        border: isDashed
            ? null
            : Border.all(color: visuals.border, width: theme.borders.thin),
        boxShadow: boxShadows,
      ),
      child: Opacity(opacity: widget.loading ? 0.85 : 1, child: content),
    );

    if (isDashed) {
      buttonBody = CustomPaint(
        foregroundPainter: _PiDashedBorderPainter(
          color: visuals.border,
          strokeWidth: theme.borders.thin,
          radius: resolvedRadius,
        ),
        child: buttonBody,
      );
    }

    if (theme.isPixel) {
      buttonBody = TweenAnimationBuilder<Offset>(
        tween: Tween<Offset>(end: pixelOffset),
        duration: motion.fast,
        curve: motion.easeOut,
        builder: (BuildContext ctx, Offset offset, Widget? child) {
          return Transform.translate(offset: offset, child: child);
        },
        child: buttonBody,
      );
    } else {
      buttonBody = AnimatedScale(
        scale: _isPressed && isInteractive ? motion.buttonPressScale : 1.0,
        duration: motion.fast,
        curve: motion.easeOut,
        child: buttonBody,
      );
    }

    // High-contrast keyboard focus ring rendered outside layout box so button
    // height aligns exactly with inputs, selects, and tabs.
    final double ringOutset =
        theme.borders.focusRingOffset + theme.borders.focusRingWidth;
    final Widget focusRingWrapped = Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        buttonBody,
        Positioned(
          left: -ringOutset,
          right: -ringOutset,
          top: -ringOutset,
          bottom: -ringOutset,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: _isFocused ? 1.0 : 0.0,
              duration: motion.fast,
              curve: motion.easeOut,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    resolvedRadius == 0 ? 0 : resolvedRadius + ringOutset,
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
      enabled: isInteractive,
      label: widget.semanticLabel ?? widget.label,
      child: FocusableActionDetector(
        enabled: isInteractive,
        focusNode: _effectiveFocusNode,
        autofocus: widget.autofocus,
        mouseCursor: cursor,
        onShowHoverHighlight: (bool hovered) {
          if (_isHovered != hovered) {
            setState(() => _isHovered = hovered);
          }
        },
        onShowFocusHighlight: (bool focused) {
          if (_isFocused != focused) {
            setState(() => _isFocused = focused);
          }
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _handleActivate();
              return null;
            },
          ),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) {
              _handleActivate();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: isInteractive ? _handleActivate : null,
          onTapDown: isInteractive
              ? (_) => setState(() => _isPressed = true)
              : null,
          onTapUp: isInteractive
              ? (_) => setState(() => _isPressed = false)
              : null,
          onTapCancel: isInteractive
              ? () => setState(() => _isPressed = false)
              : null,
          child: focusRingWrapped,
        ),
      ),
    );
  }

  _PiButtonVisuals _resolveVisuals({
    required PiTheme theme,
    required bool isDisabled,
    required bool isHovered,
    required bool isPressed,
  }) {
    final PiColorPalette c = theme.colors;
    final Color transparent = c.surface.withValues(alpha: 0);
    final bool isDanger =
        widget.danger || widget.variant == PiButtonVariant.danger;
    final bool isGhostModifier = widget.ghost;

    Color contrastOn(Color bg) =>
        bg.computeLuminance() > 0.35 ? c.bg : c.primaryFg;

    if (isDisabled) {
      if (widget.variant == PiButtonVariant.ghost ||
          widget.variant == PiButtonVariant.link) {
        return _PiButtonVisuals(
          background: transparent,
          border: transparent,
          foreground: c.textDisabled,
        );
      }
      return _PiButtonVisuals(
        background: isGhostModifier ? transparent : c.bgDisabled,
        border: c.border,
        foreground: c.textDisabled,
      );
    }

    if (widget.variant == PiButtonVariant.link) {
      final Color fg = isDanger
          ? (isPressed ? c.errorActive : (isHovered ? c.errorHover : c.error))
          : (isPressed
                ? c.primaryActive
                : (isHovered ? c.primaryHover : c.primary));
      return _PiButtonVisuals(
        background: transparent,
        border: transparent,
        foreground: fg,
      );
    }

    if (isDanger) {
      if (widget.variant == PiButtonVariant.ghost) {
        return _PiButtonVisuals(
          background: isPressed
              ? c.errorBg
              : (isHovered ? c.errorBg.withValues(alpha: 0.7) : transparent),
          border: transparent,
          foreground: isPressed ? c.errorActive : c.error,
        );
      }
      if (widget.variant == PiButtonVariant.outline ||
          widget.variant == PiButtonVariant.dashed ||
          isGhostModifier) {
        return _PiButtonVisuals(
          background: isPressed
              ? c.errorBg
              : (isHovered
                    ? c.errorBg.withValues(alpha: 0.65)
                    : (isGhostModifier ? transparent : c.surface)),
          border: isPressed ? c.errorActive : c.error,
          foreground: isPressed ? c.errorActive : c.error,
        );
      }
      final Color bg = isPressed
          ? c.errorActive
          : (isHovered ? c.errorHover : c.error);
      return _PiButtonVisuals(
        background: bg,
        border: bg,
        foreground: contrastOn(bg),
      );
    }

    if (isGhostModifier && widget.variant == PiButtonVariant.primary) {
      return _PiButtonVisuals(
        background: isPressed
            ? c.primarySubtle
            : (isHovered
                  ? c.primarySubtle.withValues(alpha: 0.6)
                  : transparent),
        border: isPressed ? c.primaryActive : c.primary,
        foreground: isPressed ? c.primaryActive : c.primary,
      );
    }

    return switch (widget.variant) {
      PiButtonVariant.primary => _PiButtonVisuals(
        background: isPressed
            ? c.primaryActive
            : (isHovered ? c.primaryHover : c.primary),
        border: isPressed
            ? c.primaryActive
            : (isHovered ? c.primaryHover : c.primary),
        foreground: c.primaryFg,
      ),
      PiButtonVariant.secondary => _PiButtonVisuals(
        background: isPressed
            ? c.sweetPressed
            : (isHovered ? c.sweetHover : c.sweet),
        border: isPressed
            ? c.primary
            : (isHovered ? c.borderHover : c.sweetBorder),
        foreground: c.onSweet,
      ),
      PiButtonVariant.outline || PiButtonVariant.dashed => _PiButtonVisuals(
        background: isPressed
            ? c.bgPressed
            : (isHovered
                  ? c.surfaceHover
                  : (isGhostModifier ? transparent : c.surface)),
        border: isHovered || isPressed ? c.borderHover : c.borderStrong,
        foreground: isHovered || isPressed ? c.highlight : c.text,
      ),
      PiButtonVariant.ghost => _PiButtonVisuals(
        background: isPressed
            ? c.bgPressed
            : (isHovered ? c.surfaceHover : transparent),
        border: transparent,
        foreground: isHovered || isPressed ? c.highlight : c.text,
      ),
      PiButtonVariant.danger => _PiButtonVisuals(
        background: c.error,
        border: c.error,
        foreground: contrastOn(c.error),
      ),
      PiButtonVariant.link => _PiButtonVisuals(
        background: transparent,
        border: transparent,
        foreground: c.primary,
      ),
    };
  }
}

class _PiDashedBorderPainter extends CustomPainter {
  const _PiDashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.radius,
  });

  final Color color;
  final double strokeWidth;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final Rect rect = Offset.zero & size;
    final RRect rrect = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth / 2),
      Radius.circular(radius),
    );
    final Path path = Path()..addRRect(rrect);

    const double dashLength = 5;
    const double gapLength = 3;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double next = (distance + dashLength).clamp(0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(_PiDashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.radius != radius;
  }
}

@immutable
class _PiButtonVisuals {
  const _PiButtonVisuals({
    required this.background,
    required this.border,
    required this.foreground,
  });

  final Color background;
  final Color border;
  final Color foreground;
}
