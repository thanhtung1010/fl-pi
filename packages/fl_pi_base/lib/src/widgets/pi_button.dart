import 'package:flutter/widgets.dart';

import '../theme/pi_theme.dart';
import '../theme/pi_theme_constants.dart';
import 'pi_spinner.dart';

/// Visual style variants for [PiButton].
enum PiButtonVariant {
  primary,
  secondary,
  outline,
  ghost,
  danger,
}

/// Control sizes for [PiButton], scaled by active [PiDensity].
enum PiButtonSize {
  sm,
  md,
  lg,
}

/// Border shape variants for [PiButton].
enum PiButtonShape {
  standard,
  round,
  circle,
}

/// Interactive button primitive built purely on `package:flutter/widgets.dart`.
///
/// Supports smooth hover transitions, tactile active press feedback (subtle
/// scale in Modern, crisp 2px pixel shift in Pixel), keyboard focus ring,
/// `Enter`/`Space` activation, animated [PiSpinner], and disabled state.
class PiButton extends StatefulWidget {
  const PiButton({
    super.key,
    this.label,
    this.child,
    this.onPressed,
    this.variant = PiButtonVariant.primary,
    this.size = PiButtonSize.md,
    this.shape = PiButtonShape.standard,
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

  final String? label;
  final Widget? child;
  final VoidCallback? onPressed;
  final PiButtonVariant variant;
  final PiButtonSize size;
  final PiButtonShape shape;
  final bool loading;
  final bool disabled;
  final bool expanded;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final FocusNode? focusNode;
  final bool autofocus;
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
      PiButtonSize.sm => theme.densityMetrics.controlSm,
      PiButtonSize.md => theme.densityMetrics.controlMd,
      PiButtonSize.lg => theme.densityMetrics.controlLg,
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
      PiButtonShape.round || PiButtonShape.circle =>
        theme.isPixel ? 0 : theme.radii.full,
    };

    final List<BoxShadow> boxShadows;
    if (theme.isPixel) {
      boxShadows = !isDisabled &&
              !_isPressed &&
              widget.variant != PiButtonVariant.ghost
          ? theme.shadows.sm
          : const <BoxShadow>[];
    } else {
      boxShadows = !isDisabled &&
              _isHovered &&
              !_isPressed &&
              (widget.variant == PiButtonVariant.primary ||
                  widget.variant == PiButtonVariant.danger)
          ? theme.shadows.sm
          : const <BoxShadow>[];
    }

    final BorderRadius borderRadius = BorderRadius.circular(resolvedRadius);
    final bool hasTextContent = widget.child != null || widget.label != null;

    final Widget content = Row(
      mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        if (widget.loading) ...<Widget>[
          PiSpinner(
            pixelSize: iconSize,
            color: visuals.foreground,
          ),
          if (hasTextContent) SizedBox(width: gap),
        ] else if (widget.leadingIcon != null) ...<Widget>[
          IconTheme(
            data: IconThemeData(
              size: iconSize,
              color: visuals.foreground,
            ),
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
              ),
              textHeightBehavior: piNormalizedTextHeightBehavior,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              child: widget.child ??
                  Text(
                    widget.label!,
                    textHeightBehavior: piNormalizedTextHeightBehavior,
                  ),
            ),
          ),
        if (widget.trailingIcon != null) ...<Widget>[
          if (hasTextContent) SizedBox(width: gap),
          IconTheme(
            data: IconThemeData(
              size: iconSize,
              color: visuals.foreground,
            ),
            child: widget.trailingIcon!,
          ),
        ],
      ],
    );

    final PiMotionTokens motion = theme.motion;
    final Offset pixelOffset = _isPressed && isInteractive && theme.isPixel
        ? motion.pixelPressOffset
        : Offset.zero;

    Widget buttonBody = AnimatedContainer(
      duration: motion.fast,
      curve: motion.easeOut,
      width: widget.shape == PiButtonShape.circle ? height : null,
      height: height,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      decoration: BoxDecoration(
        color: visuals.background,
        borderRadius: borderRadius,
        border: Border.all(
          color: visuals.border,
          width: theme.borders.thin,
        ),
        boxShadow: boxShadows,
      ),
      child: Opacity(
        opacity: widget.loading ? 0.85 : 1,
        child: content,
      ),
    );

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

    if (isDisabled) {
      if (widget.variant == PiButtonVariant.ghost) {
        return _PiButtonVisuals(
          background: transparent,
          border: transparent,
          foreground: c.textDisabled,
        );
      }
      return _PiButtonVisuals(
        background: c.bgDisabled,
        border: c.border,
        foreground: c.textDisabled,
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
      PiButtonVariant.outline => _PiButtonVisuals(
          background: isPressed
              ? c.bgPressed
              : (isHovered ? c.surfaceHover : c.surface),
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
          background: isPressed
              ? c.errorActive
              : (isHovered ? c.errorHover : c.error),
          border: isPressed
              ? c.errorActive
              : (isHovered ? c.errorHover : c.error),
          foreground: c.primaryFg,
        ),
    };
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
