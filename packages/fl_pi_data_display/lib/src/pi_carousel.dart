import 'dart:async';

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_carousel_constants.dart';

/// Pure-Flutter slide carousel with configurable [transitionDuration] (default
/// `450ms`) and [curve], optional autoplay with pause-on-hover, loop wrapping,
/// navigation arrows, and clickable indicator dots.
class PiCarousel extends StatefulWidget {
  /// Creates a [PiCarousel].
  const PiCarousel({
    super.key,
    required this.items,
    this.height = 220,
    this.initialIndex = 0,
    this.transitionDuration = PiCarouselConstants.defaultTransitionDuration,
    this.curve = PiCarouselConstants.defaultCurve,
    this.autoplay = false,
    this.autoplaySpeed = PiCarouselConstants.defaultAutoplaySpeed,
    this.pauseOnHover = true,
    this.loop = true,
    this.showArrows = true,
    this.showDots = true,
    this.onPageChanged,
  });

  /// Slide widgets rendered inside the carousel.
  final List<Widget> items;

  /// Fixed carousel viewport height in logical pixels.
  final double height;

  /// Initial active slide index.
  final int initialIndex;

  /// Duration of slide-to-slide transitions (default `450ms`).
  final Duration transitionDuration;

  /// Easing curve for slide transitions.
  final Curve curve;

  /// Whether the carousel advances automatically on [autoplaySpeed].
  final bool autoplay;

  /// Interval between automatic slide advances.
  final Duration autoplaySpeed;

  /// Whether hovering pauses automatic playback.
  final bool pauseOnHover;

  /// Whether navigation wraps from last slide to first and vice versa.
  final bool loop;

  /// Whether previous/next arrow controls are shown.
  final bool showArrows;

  /// Whether bottom indicator dots are shown.
  final bool showDots;

  /// Callback invoked whenever the active slide index changes.
  final ValueChanged<int>? onPageChanged;

  @override
  State<PiCarousel> createState() => _PiCarouselState();
}

class _PiCarouselState extends State<PiCarousel> {
  late final PageController _pageController;
  late int _currentIndex;
  Timer? _autoplayTimer;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.items.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, widget.items.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
    _syncAutoplay();
  }

  @override
  void didUpdateWidget(PiCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.autoplay != widget.autoplay ||
        oldWidget.autoplaySpeed != widget.autoplaySpeed ||
        oldWidget.items.length != widget.items.length) {
      _syncAutoplay();
    }
  }

  @override
  void dispose() {
    _autoplayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _syncAutoplay() {
    _autoplayTimer?.cancel();
    _autoplayTimer = null;
    if (!widget.autoplay || widget.items.length <= 1) {
      return;
    }
    final Duration effectiveSpeed =
        widget.autoplaySpeed < const Duration(milliseconds: 1000)
        ? const Duration(milliseconds: 1000)
        : widget.autoplaySpeed;
    _autoplayTimer = Timer.periodic(effectiveSpeed, (_) {
      if (!mounted || (_hovered && widget.pauseOnHover)) {
        return;
      }
      _step(1);
    });
  }

  void _goTo(int index) {
    if (widget.items.isEmpty || !_pageController.hasClients) {
      return;
    }
    final int clamped = index.clamp(0, widget.items.length - 1);
    final Duration dur = PiMotion.resolve(context, widget.transitionDuration);
    if (dur == Duration.zero) {
      _pageController.jumpToPage(clamped);
    } else {
      unawaited(
        _pageController.animateToPage(
          clamped,
          duration: dur,
          curve: widget.curve,
        ),
      );
    }
  }

  void _step(int delta) {
    final int count = widget.items.length;
    if (count <= 1) {
      return;
    }
    int next = _currentIndex + delta;
    if (widget.loop) {
      next = (next + count) % count;
    } else {
      next = next.clamp(0, count - 1);
    }
    if (next != _currentIndex) {
      _goTo(next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final int count = widget.items.length;

    if (count == 0) {
      return SizedBox(height: widget.height);
    }

    return MouseRegion(
      onEnter: (_) => _hovered = true,
      onExit: (_) => _hovered = false,
      child: SizedBox(
        height: widget.height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(theme.radii.lg),
            border: Border.all(
              color: theme.isPixel ? c.borderStrong : c.border,
              width: theme.borders.thin,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(theme.radii.lg),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                PageView.builder(
                  controller: _pageController,
                  itemCount: count,
                  onPageChanged: (int idx) {
                    setState(() => _currentIndex = idx);
                    widget.onPageChanged?.call(idx);
                  },
                  itemBuilder: (BuildContext ctx, int idx) => widget.items[idx],
                ),
                if (widget.showArrows && count > 1) ...<Widget>[
                  Positioned(
                    left: 10,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: PiButton(
                        size: PiButtonSize.sm,
                        shape: PiButtonShape.circle,
                        variant: PiButtonVariant.outline,
                        leadingIcon: const PiIcon(PiIcons.chevronLeft),
                        semanticLabel: 'Previous slide',
                        disabled: !widget.loop && _currentIndex == 0,
                        onPressed: () => _step(-1),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: PiButton(
                        size: PiButtonSize.sm,
                        shape: PiButtonShape.circle,
                        variant: PiButtonVariant.outline,
                        leadingIcon: const PiIcon(PiIcons.chevronRight),
                        semanticLabel: 'Next slide',
                        disabled: !widget.loop && _currentIndex == count - 1,
                        onPressed: () => _step(1),
                      ),
                    ),
                  ),
                ],
                if (widget.showDots && count > 1)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 10,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        for (int i = 0; i < count; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: Semantics(
                              button: true,
                              selected: i == _currentIndex,
                              label: 'Go to slide ${i + 1}',
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: () => _goTo(i),
                                  child: AnimatedContainer(
                                    duration: PiMotion.fastOf(context),
                                    curve: PiMotion.easeStandard,
                                    width: i == _currentIndex ? 18 : 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: i == _currentIndex
                                          ? c.primary
                                          : c.textMuted.withValues(alpha: 0.45),
                                      borderRadius: BorderRadius.circular(
                                        theme.isPixel ? 0 : theme.radii.full,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
