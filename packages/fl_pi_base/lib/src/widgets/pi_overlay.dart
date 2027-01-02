import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/pi_theme.dart';
import '../theme/pi_theme_constants.dart';
import 'pi_overlay_constants.dart';
import 'pi_overlay_utils.dart';

/// Builder for [PiOverlay] content receiving the resolved placement after
/// viewport flip/clamp.
typedef PiOverlayContentBuilder = Widget Function(
  BuildContext context,
  PiOverlayPlacement resolvedPlacement,
);

/// Anchored portal overlay primitive with automatic viewport flip/clamp,
/// click-outside dismissal, and `Escape` key dismissal.
class PiOverlay extends StatefulWidget {
  /// Creates a [PiOverlay].
  const PiOverlay({
    super.key,
    required this.open,
    required this.overlayBuilder,
    required this.child,
    this.onDismiss,
    this.placement = PiOverlayPlacement.bottomStart,
    this.offset = PiOverlayConstants.defaultOffset,
    this.viewportPadding = PiOverlayConstants.defaultViewportPadding,
    this.matchTargetWidth = false,
    this.dismissOnOutsideTap = true,
    this.dismissOnEscape = true,
    this.overlayPointerPassThrough = false,
  });

  /// Whether open is enabled.
  final bool open;

  /// The overlay builder configuration value.
  final PiOverlayContentBuilder overlayBuilder;

  /// Primary child widget rendered inside this widget.
  final Widget child;

  /// Callback invoked when the overlay is dismissed.
  final VoidCallback? onDismiss;

  /// Preferred anchor placement for the overlay.
  final PiOverlayPlacement placement;

  /// Pixel gap between anchor and overlay.
  final double offset;

  /// The viewport padding configuration value.
  final double viewportPadding;

  /// Whether match target width is enabled.
  final bool matchTargetWidth;

  /// Whether dismiss on outside tap is enabled.
  final bool dismissOnOutsideTap;

  /// Whether dismiss on escape is enabled.
  final bool dismissOnEscape;

  /// Whether overlay pointer pass through is enabled.
  final bool overlayPointerPassThrough;

  @override
  State<PiOverlay> createState() => _PiOverlayState();
}

/// Alias for [PiOverlay] when used as a composable portal primitive.
typedef PiPortal = PiOverlay;

class _PiOverlayState extends State<PiOverlay>
    with SingleTickerProviderStateMixin {
  final GlobalKey _targetKey = GlobalKey();
  final GlobalKey _overlayKey = GlobalKey();

  late final AnimationController _animController;
  OverlayEntry? _entry;
  Size _measuredOverlaySize = Size.zero;
  bool _keyHandlerRegistered = false;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: PiMotion.fast);
    _animController.addStatusListener(_handleAnimationStatus);
    if (widget.open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.open) {
          _showEntry();
        }
      });
    }
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && _isClosing && mounted) {
      _removeEntry();
    }
  }

  @override
  void didUpdateWidget(PiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open && !oldWidget.open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.open) {
          _showEntry();
        }
      });
    } else if (!widget.open && oldWidget.open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !widget.open) {
          _beginClose();
        }
      });
    } else if (widget.open && _entry != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _entry != null) {
          _entry!.markNeedsBuild();
        }
      });
    }
  }

  @override
  void dispose() {
    _animController.removeStatusListener(_handleAnimationStatus);
    _removeEntry(disposing: true);
    _animController.dispose();
    super.dispose();
  }

  bool _handleHardwareKey(KeyEvent event) {
    if (!widget.open || !widget.dismissOnEscape) {
      return false;
    }
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      widget.onDismiss?.call();
      return true;
    }
    return false;
  }

  void _registerKeyHandler() {
    if (!_keyHandlerRegistered) {
      HardwareKeyboard.instance.addHandler(_handleHardwareKey);
      _keyHandlerRegistered = true;
    }
  }

  void _unregisterKeyHandler() {
    if (_keyHandlerRegistered) {
      HardwareKeyboard.instance.removeHandler(_handleHardwareKey);
      _keyHandlerRegistered = false;
    }
  }

  Rect? _measureRect(GlobalKey key) {
    final BuildContext? ctx = key.currentContext;
    if (ctx == null) {
      return null;
    }
    final RenderObject? renderObject = ctx.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return null;
    }
    final Offset topLeft = renderObject.localToGlobal(Offset.zero);
    return topLeft & renderObject.size;
  }

  void _showEntry() {
    if (!mounted) {
      return;
    }
    final OverlayState? overlayState = Overlay.maybeOf(
      context,
      rootOverlay: true,
    );
    if (overlayState == null) {
      return;
    }
    final PiMotionTokens motion = context.piTheme.motion.resolved(context);
    _animController.duration = motion.fast;
    _animController.reverseDuration = motion.fast;
    _isClosing = false;

    if (_entry != null) {
      _registerKeyHandler();
      if (motion.fast == Duration.zero) {
        _animController.value = 1.0;
      } else {
        _animController.forward();
      }
      _entry!.markNeedsBuild();
      return;
    }

    _registerKeyHandler();
    _entry = OverlayEntry(builder: _buildOverlayEntry);
    overlayState.insert(_entry!);
    if (motion.fast == Duration.zero) {
      _animController.value = 1.0;
    } else {
      _animController.forward(from: 0);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _entry != null) {
        _syncMeasuredSize();
      }
    });
  }

  void _beginClose() {
    if (_entry == null) {
      return;
    }
    _unregisterKeyHandler();
    _isClosing = true;
    final PiMotionTokens motion = context.piTheme.motion.resolved(context);
    _animController.reverseDuration = motion.fast;
    _entry?.markNeedsBuild();
    if (motion.fast == Duration.zero ||
        _animController.status == AnimationStatus.dismissed) {
      _removeEntry();
    } else {
      _animController.reverse();
    }
  }

  void _syncMeasuredSize() {
    final Rect? overlayRect = _measureRect(_overlayKey);
    if (overlayRect != null && overlayRect.size != _measuredOverlaySize) {
      _measuredOverlaySize = overlayRect.size;
      _entry?.markNeedsBuild();
    }
  }

  void _removeEntry({bool disposing = false}) {
    _unregisterKeyHandler();
    _isClosing = false;
    _entry?.remove();
    _entry = null;
    _measuredOverlaySize = Size.zero;
    if (!disposing && _animController.isAnimating) {
      _animController.stop();
    }
  }

  void _handleOutsidePointerDown(PointerDownEvent event) {
    if (!widget.dismissOnOutsideTap || !widget.open) {
      return;
    }
    final Rect? targetRect = _measureRect(_targetKey);
    final Rect? overlayRect = _measureRect(_overlayKey);
    final Offset pos = event.position;
    final bool inTarget = targetRect != null && targetRect.contains(pos);
    final bool inOverlay = overlayRect != null && overlayRect.contains(pos);
    if (!inTarget && !inOverlay) {
      widget.onDismiss?.call();
    }
  }

  Widget _buildOverlayEntry(BuildContext overlayContext) {
    if (!mounted) {
      return const SizedBox.shrink();
    }
    final PiTheme theme = context.piTheme;
    final Rect targetRect = _measureRect(_targetKey) ?? Rect.zero;
    final Size viewportSize = MediaQuery.sizeOf(overlayContext);

    final Size effectiveSize = _measuredOverlaySize == Size.zero
        ? Size(
            widget.matchTargetWidth && targetRect.width > 0
                ? targetRect.width
                : PiOverlayConstants.estimatedWidth,
            PiOverlayConstants.estimatedHeight,
          )
        : _measuredOverlaySize;

    final PiOverlayPositionResult computed = computePiOverlayPosition(
      targetRect: targetRect,
      overlaySize: effectiveSize,
      viewportSize: viewportSize,
      placement: widget.placement,
      offset: widget.offset,
      viewportPadding: widget.viewportPadding,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _entry != null) {
        _syncMeasuredSize();
      }
    });

    Widget overlayContent = KeyedSubtree(
      key: _overlayKey,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widget.matchTargetWidth ? targetRect.width : 0,
          maxWidth: widget.matchTargetWidth
              ? targetRect.width
              : (viewportSize.width - widget.viewportPadding * 2).clamp(
                  120,
                  double.infinity,
                ),
          maxHeight: (viewportSize.height - widget.viewportPadding * 2).clamp(
            120,
            double.infinity,
          ),
        ),
        child: widget.overlayBuilder(overlayContext, computed.placement),
      ),
    );

    if (widget.overlayPointerPassThrough || _isClosing) {
      overlayContent = IgnorePointer(child: overlayContent);
    }

    final Alignment scaleAlignment = switch (computed.placement) {
      PiOverlayPlacement.top => Alignment.bottomCenter,
      PiOverlayPlacement.topStart => Alignment.bottomLeft,
      PiOverlayPlacement.topEnd => Alignment.bottomRight,
      PiOverlayPlacement.bottom => Alignment.topCenter,
      PiOverlayPlacement.bottomStart => Alignment.topLeft,
      PiOverlayPlacement.bottomEnd => Alignment.topRight,
      PiOverlayPlacement.left => Alignment.centerRight,
      PiOverlayPlacement.leftStart => Alignment.topRight,
      PiOverlayPlacement.leftEnd => Alignment.bottomRight,
      PiOverlayPlacement.right => Alignment.centerLeft,
      PiOverlayPlacement.rightStart => Alignment.topLeft,
      PiOverlayPlacement.rightEnd => Alignment.bottomLeft,
    };

    final double slideDist = theme.isPixel ? 2.0 : 5.0;
    final Offset enterSlide = switch (computed.placement) {
      PiOverlayPlacement.top ||
      PiOverlayPlacement.topStart ||
      PiOverlayPlacement.topEnd => Offset(0, slideDist),
      PiOverlayPlacement.bottom ||
      PiOverlayPlacement.bottomStart ||
      PiOverlayPlacement.bottomEnd => Offset(0, -slideDist),
      PiOverlayPlacement.left ||
      PiOverlayPlacement.leftStart ||
      PiOverlayPlacement.leftEnd => Offset(slideDist, 0),
      PiOverlayPlacement.right ||
      PiOverlayPlacement.rightStart ||
      PiOverlayPlacement.rightEnd => Offset(-slideDist, 0),
    };

    final PiMotionTokens motion = theme.motion.resolved(context);
    final Curve activeCurve = _isClosing ? PiMotion.easeExit : PiMotion.easeEnter;

    return PiThemeScope(
      theme: theme,
      child: DefaultTextStyle(
        style: theme.typography.body.copyWith(color: theme.colors.text),
        textHeightBehavior: piNormalizedTextHeightBehavior,
        child: Stack(
          children: <Widget>[
            if (widget.dismissOnOutsideTap && !_isClosing)
              Positioned.fill(
                child: Listener(
                  behavior: HitTestBehavior.translucent,
                  onPointerDown: _handleOutsidePointerDown,
                  child: const SizedBox.expand(),
                ),
              ),
            Positioned(
              left: computed.offset.dx,
              top: computed.offset.dy,
              child: AnimatedBuilder(
                animation: _animController,
                builder: (BuildContext ctx, Widget? child) {
                  final double t = activeCurve.transform(
                    _animController.value,
                  );
                  final double scale =
                      motion.overlayEnterScale +
                      (1.0 - motion.overlayEnterScale) * t;
                  final Offset offset =
                      Offset.lerp(enterSlide, Offset.zero, t) ?? Offset.zero;
                  return Opacity(
                    opacity: t.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: offset,
                      child: Transform.scale(
                        scale: scale,
                        alignment: scaleAlignment,
                        child: child,
                      ),
                    ),
                  );
                },
                child: overlayContent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(key: _targetKey, child: widget.child);
  }
}
