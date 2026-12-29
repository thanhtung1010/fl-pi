import 'dart:async';
import 'dart:math' as math;

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pi_tour_constants.dart';

/// Guided onboarding spotlight tour rendering a [CustomPainter] cutout mask
/// over each target [GlobalKey] and an anchored step popover with step counter,
/// Previous/Next/Finish actions, and `Escape` dismissal.
class PiTour extends StatefulWidget {
  /// Creates a [PiTour].
  const PiTour({
    super.key,
    required this.open,
    required this.steps,
    required this.child,
    this.currentStep = 0,
    this.onStepChanged,
    this.onClose,
    this.onFinish,
    this.spotlightPadding = PiTourConstants.defaultSpotlightPadding,
    this.mask = true,
    this.closable = true,
    this.keyboard = true,
    this.maskClosable = false,
  });

  /// Whether open is enabled.
  final bool open;

  /// Ordered list of tour step descriptors.
  final List<PiTourStep> steps;

  /// Primary child widget rendered inside this widget.
  final Widget child;

  /// Zero-based index of the active step.
  final int currentStep;

  /// Callback invoked when navigating to another step index.
  final ValueChanged<int>? onStepChanged;

  /// Callback invoked when dismissed or closed.
  final VoidCallback? onClose;

  /// Callback invoked when the final step is completed.
  final VoidCallback? onFinish;

  /// Extra padding around the highlighted target bounds.
  final double spotlightPadding;

  /// Whether mask is enabled.
  final bool mask;

  /// Whether closable is enabled.
  final bool closable;

  /// Whether keyboard is enabled.
  final bool keyboard;

  /// Whether mask closable is enabled.
  final bool maskClosable;

  @override
  State<PiTour> createState() => _PiTourState();
}

class _PiTourState extends State<PiTour> with SingleTickerProviderStateMixin {
  final GlobalKey _cardKey = GlobalKey();
  late final AnimationController _overlayController;
  OverlayEntry? _entry;
  ScrollPosition? _trackedScrollPosition;
  bool _keyRegistered = false;
  bool _isClosing = false;
  Size _cardSize = const Size(
    PiTourConstants.cardWidth,
    PiTourConstants.estimatedCardHeight,
  );

  int get _clampedStep {
    if (widget.steps.isEmpty) {
      return 0;
    }
    return widget.currentStep.clamp(0, widget.steps.length - 1);
  }

  @override
  void initState() {
    super.initState();
    _overlayController = AnimationController(
      vsync: this,
      duration: PiMotion.normal,
      reverseDuration: PiMotion.fast,
    );
    _overlayController.addStatusListener(_handleOverlayStatus);
    if (widget.open && widget.steps.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.open) {
          _ensureCurrentTargetVisible();
          _showEntry();
        }
      });
    }
  }

  void _handleOverlayStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && _isClosing && mounted) {
      _removeEntry();
    }
  }

  @override
  void didUpdateWidget(PiTour oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open && widget.steps.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.open && widget.steps.isNotEmpty) {
          _ensureCurrentTargetVisible();
          if (_entry == null) {
            _showEntry();
          } else {
            _isClosing = false;
            if (!_overlayController.isCompleted) {
              _overlayController.forward();
            }
            _entry!.markNeedsBuild();
          }
        }
      });
    } else if ((!widget.open || widget.steps.isEmpty) && _entry != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && (!widget.open || widget.steps.isEmpty)) {
          _beginClose();
        }
      });
    }
  }

  void _handleScrollPositionChanged() {
    if (mounted && _entry != null) {
      _entry!.markNeedsBuild();
    }
  }

  void _attachScrollTracker(BuildContext? targetCtx) {
    final ScrollPosition? nextPosition = targetCtx != null
        ? Scrollable.maybeOf(targetCtx)?.position
        : null;
    if (_trackedScrollPosition == nextPosition) {
      return;
    }
    _trackedScrollPosition?.removeListener(_handleScrollPositionChanged);
    _trackedScrollPosition = nextPosition;
    _trackedScrollPosition?.addListener(_handleScrollPositionChanged);
  }

  void _detachScrollTracker() {
    _trackedScrollPosition?.removeListener(_handleScrollPositionChanged);
    _trackedScrollPosition = null;
  }

  void _ensureCurrentTargetVisible() {
    if (widget.steps.isEmpty) {
      return;
    }
    final BuildContext? targetCtx =
        widget.steps[_clampedStep].targetKey?.currentContext;
    _attachScrollTracker(targetCtx);
    if (targetCtx != null) {
      unawaited(
        Scrollable.ensureVisible(
          targetCtx,
          alignment: 0.35,
          duration: context.piTheme.motion.normal,
          curve: context.piTheme.motion.easeOut,
        ).whenComplete(() {
          if (mounted && _entry != null) {
            _entry!.markNeedsBuild();
          }
        }),
      );
    }
  }

  @override
  void dispose() {
    _overlayController.removeStatusListener(_handleOverlayStatus);
    _removeEntry(disposing: true);
    _overlayController.dispose();
    super.dispose();
  }

  bool _handleKey(KeyEvent event) {
    if (!widget.open || !widget.keyboard || event is! KeyDownEvent) {
      return false;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      if (widget.closable) {
        widget.onClose?.call();
      }
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      _next();
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _prev();
      return true;
    }
    return false;
  }

  void _prev() {
    if (_clampedStep > 0) {
      widget.onStepChanged?.call(_clampedStep - 1);
    }
  }

  void _next() {
    if (_clampedStep + 1 < widget.steps.length) {
      widget.onStepChanged?.call(_clampedStep + 1);
    } else {
      widget.onFinish?.call();
      widget.onClose?.call();
    }
  }

  void _showEntry() {
    if (!mounted) {
      return;
    }
    final OverlayState? overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      return;
    }
    final PiMotionTokens motion = context.piTheme.motion;
    _overlayController.duration = motion.normal;
    _overlayController.reverseDuration = motion.fast;
    _isClosing = false;

    if (!_keyRegistered) {
      HardwareKeyboard.instance.addHandler(_handleKey);
      _keyRegistered = true;
    }
    _entry = OverlayEntry(builder: _buildOverlay);
    overlay.insert(_entry!);
    _overlayController.forward(from: 0);
  }

  void _beginClose() {
    if (_entry == null) {
      return;
    }
    if (_keyRegistered) {
      HardwareKeyboard.instance.removeHandler(_handleKey);
      _keyRegistered = false;
    }
    _isClosing = true;
    final PiMotionTokens motion = context.piTheme.motion;
    _overlayController.reverseDuration = motion.fast;
    _entry?.markNeedsBuild();
    if (_overlayController.status == AnimationStatus.dismissed) {
      _removeEntry();
    } else {
      _overlayController.reverse();
    }
  }

  void _removeEntry({bool disposing = false}) {
    _detachScrollTracker();
    if (_keyRegistered) {
      HardwareKeyboard.instance.removeHandler(_handleKey);
      _keyRegistered = false;
    }
    _isClosing = false;
    _entry?.remove();
    _entry = null;
    if (!disposing && _overlayController.isAnimating) {
      _overlayController.stop();
    }
  }

  Rect? _measureRect(GlobalKey? key) {
    final BuildContext? ctx = key?.currentContext;
    if (ctx == null) {
      return null;
    }
    final RenderObject? ro = ctx.findRenderObject();
    if (ro is! RenderBox || !ro.hasSize) {
      return null;
    }
    return ro.localToGlobal(Offset.zero) & ro.size;
  }

  Widget _buildOverlay(BuildContext overlayContext) {
    if (!mounted || widget.steps.isEmpty) {
      return const SizedBox.shrink();
    }
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiLocalizations l10n = PiLocalizations.of(context);
    final Size viewport = MediaQuery.sizeOf(overlayContext);
    final int idx = _clampedStep;
    final PiTourStep step = widget.steps[idx];

    final Rect? rawTarget = _measureRect(step.targetKey);
    final Rect? spotlight = rawTarget == null
        ? null
        : Rect.fromLTRB(
            math.max(0, rawTarget.left - widget.spotlightPadding),
            math.max(0, rawTarget.top - widget.spotlightPadding),
            math.min(viewport.width, rawTarget.right + widget.spotlightPadding),
            math.min(
              viewport.height,
              rawTarget.bottom + widget.spotlightPadding,
            ),
          );

    final double cardWidth = math.min(
      PiTourConstants.cardWidth,
      math.max(220, viewport.width - PiTourConstants.viewportPadding * 2),
    );

    final Offset cardOffset;
    if (spotlight != null) {
      final PiOverlayPositionResult pos = computePiOverlayPosition(
        targetRect: spotlight,
        overlaySize: Size(cardWidth, _cardSize.height),
        viewportSize: viewport,
        placement: step.placement,
        offset: 14,
        viewportPadding: PiTourConstants.viewportPadding,
      );
      cardOffset = pos.offset;
    } else {
      cardOffset = Offset(
        math.max(
          PiTourConstants.viewportPadding,
          (viewport.width - cardWidth) / 2,
        ),
        math.max(
          PiTourConstants.viewportPadding,
          (viewport.height - _cardSize.height) / 2,
        ),
      );
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _entry == null) {
        return;
      }
      final Rect? measured = _measureRect(_cardKey);
      if (measured != null && measured.size != _cardSize) {
        _cardSize = measured.size;
        _entry?.markNeedsBuild();
      }
    });

    final bool isLast = idx == widget.steps.length - 1;
    final PiMotionTokens motion = theme.motion;

    return PiThemeScope(
      theme: theme,
      child: DefaultTextStyle(
        style: theme.typography.body.copyWith(color: c.text),
        textHeightBehavior: piNormalizedTextHeightBehavior,
        child: IgnorePointer(
          ignoring: _isClosing,
          child: AnimatedBuilder(
            animation: _overlayController,
            builder: (BuildContext ctx, Widget? child) {
              final double t = motion.easeOut.transform(
                _overlayController.value,
              );
              final double cardScale =
                  motion.overlayEnterScale +
                  (1.0 - motion.overlayEnterScale) * t;

              return Opacity(
                opacity: t.clamp(0.0, 1.0),
                child: Stack(
                  children: <Widget>[
                    if (widget.mask)
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: widget.maskClosable ? widget.onClose : null,
                          child: RepaintBoundary(
                            child: spotlight == null
                                ? CustomPaint(
                                    painter: _PiTourSpotlightPainter(
                                      scrimColor: c.scrim,
                                      ringColor: c.primary,
                                      spotlightRect: null,
                                      radius: theme.isPixel
                                          ? 0
                                          : theme.radii.md,
                                      isPixel: theme.isPixel,
                                    ),
                                  )
                                : TweenAnimationBuilder<Rect?>(
                                    tween: RectTween(end: spotlight),
                                    duration: motion.normal,
                                    curve: motion.easeOut,
                                    builder:
                                        (
                                          BuildContext ctx,
                                          Rect? animatedRect,
                                          Widget? _,
                                        ) {
                                          return CustomPaint(
                                            painter: _PiTourSpotlightPainter(
                                              scrimColor: c.scrim,
                                              ringColor: c.primary,
                                              spotlightRect: animatedRect,
                                              radius: theme.isPixel
                                                  ? 0
                                                  : theme.radii.md,
                                              isPixel: theme.isPixel,
                                            ),
                                          );
                                        },
                                  ),
                          ),
                        ),
                      ),
                    AnimatedPositioned(
                      duration: motion.normal,
                      curve: motion.easeOut,
                      left: cardOffset.dx,
                      top: cardOffset.dy,
                      width: cardWidth,
                      child: Transform.scale(
                        scale: cardScale,
                        child: Semantics(
                          scopesRoute: true,
                          explicitChildNodes: true,
                          label: '${step.title}. ${step.description}',
                          child: FocusScope(
                            autofocus: true,
                            child: KeyedSubtree(
                              key: _cardKey,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: c.surface,
                                  borderRadius: BorderRadius.circular(
                                    theme.radii.xl,
                                  ),
                                  border: Border.all(
                                    color: theme.isPixel
                                        ? c.borderStrong
                                        : c.border,
                                    width: theme.borders.thin,
                                  ),
                                  boxShadow: theme.shadows.lg,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(PiSpacing.lg),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: <Widget>[
                                          PiBadge(
                                            label: l10n.tourStepCounter(
                                              idx + 1,
                                              widget.steps.length,
                                            ),
                                            variant: PiBadgeVariant.primary,
                                          ),
                                          const Spacer(),
                                          if (widget.closable)
                                            PiButton(
                                              size: PiButtonSize.sm,
                                              variant: PiButtonVariant.ghost,
                                              leadingIcon: const PiIcon(
                                                PiIcons.close,
                                                size: 14,
                                              ),
                                              semanticLabel: l10n.tourClose,
                                              onPressed: widget.onClose,
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: PiSpacing.md),
                                      AnimatedSwitcher(
                                        duration: motion.fast,
                                        switchInCurve: motion.easeOut,
                                        child: Column(
                                          key: ValueKey<int>(idx),
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: <Widget>[
                                            Text(
                                              step.title,
                                              textHeightBehavior:
                                                  piNormalizedTextHeightBehavior,
                                              style: theme.typography.body
                                                  .copyWith(
                                                    fontSize: 15.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: c.text,
                                                  ),
                                            ),
                                            const SizedBox(
                                              height: PiSpacing.xs,
                                            ),
                                            Text(
                                              step.description,
                                              textHeightBehavior:
                                                  piNormalizedTextHeightBehavior,
                                              style: theme.typography.body
                                                  .copyWith(
                                                    fontSize: 13.5,
                                                    color: c.textSecondary,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: PiSpacing.lg),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: <Widget>[
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              for (
                                                int i = 0;
                                                i < widget.steps.length;
                                                i++
                                              ) ...<Widget>[
                                                _PiTourProgressDot(
                                                  active: i == idx,
                                                  completed: i < idx,
                                                  semanticLabel: l10n
                                                      .tourGoToStep(i + 1),
                                                  onTap: () => widget
                                                      .onStepChanged
                                                      ?.call(i),
                                                ),
                                                if (i < widget.steps.length - 1)
                                                  const SizedBox(width: 4),
                                              ],
                                            ],
                                          ),
                                          const Spacer(),
                                          if (idx > 0) ...<Widget>[
                                            PiButton(
                                              label:
                                                  step.prevText ??
                                                  l10n.tourPrevious,
                                              size: PiButtonSize.sm,
                                              variant: PiButtonVariant.outline,
                                              onPressed: _prev,
                                            ),
                                            const SizedBox(width: PiSpacing.sm),
                                          ],
                                          PiButton(
                                            label: isLast
                                                ? (step.nextText ??
                                                      l10n.tourFinish)
                                                : (step.nextText ??
                                                      l10n.tourNext),
                                            size: PiButtonSize.sm,
                                            onPressed: _next,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _PiTourProgressDot extends StatefulWidget {
  const _PiTourProgressDot({
    required this.active,
    required this.completed,
    required this.semanticLabel,
    required this.onTap,
  });

  final bool active;
  final bool completed;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  State<_PiTourProgressDot> createState() => _PiTourProgressDotState();
}

class _PiTourProgressDotState extends State<_PiTourProgressDot> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    return Semantics(
      button: true,
      selected: widget.active,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (bool focused) {
          if (_focused != focused) {
            setState(() => _focused = focused);
          }
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: AnimatedContainer(
              duration: theme.motion.fast,
              curve: theme.motion.easeOut,
              width: widget.active ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: widget.active
                    ? c.primary
                    : (widget.completed
                          ? c.sweetPressed
                          : (theme.isPixel ? c.textDisabled : c.borderStrong)),
                borderRadius: BorderRadius.circular(
                  theme.isPixel ? 0 : theme.radii.full,
                ),
                border: _focused
                    ? Border.all(
                        color: c.primary,
                        width: theme.borders.focusRingWidth,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PiTourSpotlightPainter extends CustomPainter {
  const _PiTourSpotlightPainter({
    required this.scrimColor,
    required this.ringColor,
    required this.spotlightRect,
    required this.radius,
    required this.isPixel,
  });

  final Color scrimColor;
  final Color ringColor;
  final Rect? spotlightRect;
  final double radius;
  final bool isPixel;

  @override
  void paint(Canvas canvas, Size size) {
    final Path outer = Path()..addRect(Offset.zero & size);
    final Paint scrimPaint = Paint()..color = scrimColor;

    if (spotlightRect == null) {
      canvas.drawPath(outer, scrimPaint);
      return;
    }

    final RRect hole = RRect.fromRectAndRadius(
      spotlightRect!,
      Radius.circular(radius),
    );
    final Path holePath = Path()..addRRect(hole);
    final Path mask = Path.combine(PathOperation.difference, outer, holePath);
    canvas.drawPath(mask, scrimPaint);

    if (!isPixel) {
      final Paint outerHalo = Paint()
        ..color = ringColor.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6;
      canvas.drawRRect(hole, outerHalo);
    }

    final Paint innerRing = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(hole, innerRing);
  }

  @override
  bool shouldRepaint(_PiTourSpotlightPainter oldDelegate) {
    return oldDelegate.scrimColor != scrimColor ||
        oldDelegate.ringColor != ringColor ||
        oldDelegate.spotlightRect != spotlightRect ||
        oldDelegate.radius != radius ||
        oldDelegate.isPixel != isPixel;
  }
}
