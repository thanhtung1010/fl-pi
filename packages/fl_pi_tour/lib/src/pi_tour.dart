import 'dart:math' as math;

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pi_tour_constants.dart';

/// Guided onboarding spotlight tour rendering a [CustomPainter] cutout mask
/// over each target [GlobalKey] and an anchored step popover with step counter,
/// Previous/Next/Finish actions, and `Escape` dismissal.
class PiTour extends StatefulWidget {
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
    this.maskClosable = false,
  });

  final bool open;
  final List<PiTourStep> steps;
  final Widget child;
  final int currentStep;
  final ValueChanged<int>? onStepChanged;
  final VoidCallback? onClose;
  final VoidCallback? onFinish;
  final double spotlightPadding;
  final bool maskClosable;

  @override
  State<PiTour> createState() => _PiTourState();
}

class _PiTourState extends State<PiTour> {
  final GlobalKey _cardKey = GlobalKey();
  OverlayEntry? _entry;
  bool _keyRegistered = false;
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
    if (widget.open && widget.steps.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.open) {
          _showEntry();
        }
      });
    }
  }

  @override
  void didUpdateWidget(PiTour oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open && widget.steps.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.open) {
          if (_entry == null) {
            _showEntry();
          } else {
            _entry!.markNeedsBuild();
          }
        }
      });
    } else if (!widget.open && _entry != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !widget.open) {
          _removeEntry();
        }
      });
    }
  }

  @override
  void dispose() {
    _removeEntry();
    super.dispose();
  }

  bool _handleKey(KeyEvent event) {
    if (!widget.open || event is! KeyDownEvent) {
      return false;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      widget.onClose?.call();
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
    if (!_keyRegistered) {
      HardwareKeyboard.instance.addHandler(_handleKey);
      _keyRegistered = true;
    }
    _entry = OverlayEntry(builder: _buildOverlay);
    overlay.insert(_entry!);
  }

  void _removeEntry() {
    if (_keyRegistered) {
      HardwareKeyboard.instance.removeHandler(_handleKey);
      _keyRegistered = false;
    }
    _entry?.remove();
    _entry = null;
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

    return PiThemeScope(
      theme: theme,
      child: DefaultTextStyle(
        style: theme.typography.body.copyWith(color: c.text),
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.maskClosable ? widget.onClose : null,
                child: CustomPaint(
                  painter: _PiTourSpotlightPainter(
                    scrimColor: c.scrim,
                    ringColor: c.primary,
                    spotlightRect: spotlight,
                    radius: theme.isPixel ? 0 : theme.radii.md,
                  ),
                ),
              ),
            ),
            Positioned(
              left: cardOffset.dx,
              top: cardOffset.dy,
              width: cardWidth,
              child: KeyedSubtree(
                key: _cardKey,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(theme.radii.xl),
                    border: Border.all(
                      color: theme.isPixel ? c.borderStrong : c.border,
                      width: theme.borders.thin,
                    ),
                    boxShadow: theme.shadows.lg,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            PiBadge(
                              label: 'Step ${idx + 1} / ${widget.steps.length}',
                              variant: PiBadgeVariant.primary,
                            ),
                            const Spacer(),
                            MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                                onTap: widget.onClose,
                                child: PiIcon(
                                  PiIcons.close,
                                  size: 15,
                                  color: c.textMuted,
                                  semanticLabel: 'Close tour',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          step.title,
                          style: theme.typography.body.copyWith(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: c.text,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          step.description,
                          style: theme.typography.body.copyWith(
                            fontSize: 13.5,
                            color: c.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: <Widget>[
                            // Step progress dots
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                for (int i = 0;
                                    i < widget.steps.length;
                                    i++) ...<Widget>[
                                  AnimatedContainer(
                                    duration: PiMotion.fast,
                                    width: i == idx ? 18 : 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: i == idx
                                          ? c.primary
                                          : (i < idx
                                              ? c.sweetPressed
                                              : c.borderStrong),
                                      borderRadius: BorderRadius.circular(
                                        theme.isPixel ? 0 : theme.radii.full,
                                      ),
                                    ),
                                  ),
                                  if (i < widget.steps.length - 1)
                                    const SizedBox(width: 4),
                                ],
                              ],
                            ),
                            const Spacer(),
                            if (idx > 0) ...<Widget>[
                              PiButton(
                                label: step.prevText ??
                                    PiTourConstants.defaultPrevText,
                                size: PiButtonSize.sm,
                                variant: PiButtonVariant.outline,
                                onPressed: _prev,
                              ),
                              const SizedBox(width: 6),
                            ],
                            PiButton(
                              label: isLast
                                  ? (step.nextText ??
                                      PiTourConstants.defaultFinishText)
                                  : (step.nextText ??
                                      PiTourConstants.defaultNextText),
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
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _PiTourSpotlightPainter extends CustomPainter {
  const _PiTourSpotlightPainter({
    required this.scrimColor,
    required this.ringColor,
    required this.spotlightRect,
    required this.radius,
  });

  final Color scrimColor;
  final Color ringColor;
  final Rect? spotlightRect;
  final double radius;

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

    final Paint outerHalo = Paint()
      ..color = ringColor.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas.drawRRect(hole, outerHalo);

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
        oldDelegate.radius != radius;
  }
}
