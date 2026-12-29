import 'package:flutter/widgets.dart';

import '../theme/pi_theme.dart';
import 'pi_skeleton_constants.dart';

/// Animated shimmer placeholder built on `package:flutter/widgets.dart`.
///
/// Use [PiSkeleton] for a custom box/circle block, or [PiSkeleton.paragraph]
/// for a structured avatar + title + multi-line skeleton matching `@ng-pi`.
class PiSkeleton extends StatefulWidget {
  /// Creates a [PiSkeleton].
  const PiSkeleton({
    super.key,
    this.width,
    this.height = PiSkeletonConstants.lineHeight,
    this.borderRadius,
    this.shape = PiSkeletonShape.rectangle,
    this.animated = true,
    this.loading = true,
    this.child,
  }) : _isParagraph = false,
       rows = 1,
       showAvatar = false,
       showTitle = false,
       avatarSize = PiSkeletonConstants.avatarSizeMd;

  /// Creates a circular or square avatar skeleton preset.
  const PiSkeleton.avatar({
    super.key,
    double size = PiSkeletonConstants.avatarSizeMd,
    this.shape = PiSkeletonShape.circle,
    this.animated = true,
    this.loading = true,
    this.child,
  }) : _isParagraph = false,
       width = size,
       height = size,
       borderRadius = null,
       rows = 1,
       showAvatar = false,
       showTitle = false,
       avatarSize = size;

  /// Creates a button-shaped skeleton preset.
  const PiSkeleton.button({
    super.key,
    this.width = 96,
    this.height = 36,
    this.borderRadius,
    this.animated = true,
    this.loading = true,
    this.child,
  }) : _isParagraph = false,
       shape = PiSkeletonShape.rectangle,
       rows = 1,
       showAvatar = false,
       showTitle = false,
       avatarSize = PiSkeletonConstants.avatarSizeMd;

  /// Creates a form-input-shaped skeleton preset.
  const PiSkeleton.input({
    super.key,
    this.width,
    this.height = 40,
    this.borderRadius,
    this.animated = true,
    this.loading = true,
    this.child,
  }) : _isParagraph = false,
       shape = PiSkeletonShape.rectangle,
       rows = 1,
       showAvatar = false,
       showTitle = false,
       avatarSize = PiSkeletonConstants.avatarSizeMd;

  /// Creates a multi-line content skeleton with optional avatar and title.
  const PiSkeleton.paragraph({
    super.key,
    this.rows = 3,
    this.showAvatar = false,
    this.showTitle = true,
    this.avatarSize = PiSkeletonConstants.avatarSizeMd,
    this.animated = true,
    this.loading = true,
    this.child,
  }) : _isParagraph = true,
       width = null,
       height = PiSkeletonConstants.lineHeight,
       borderRadius = null,
       shape = PiSkeletonShape.rectangle;

  /// Explicit width in logical pixels.
  final double? width;

  /// Explicit height in logical pixels.
  final double height;

  /// The border radius configuration value.
  final double? borderRadius;

  /// Corner and silhouette geometry variant.
  final PiSkeletonShape shape;

  /// Whether animated is enabled.
  final bool animated;

  /// Whether loading is enabled.
  final bool loading;

  /// Primary child widget rendered inside this widget.
  final Widget? child;

  /// The rows configuration value.
  final int rows;

  /// Whether to show avatar.
  final bool showAvatar;

  /// Whether to show title.
  final bool showTitle;

  /// The avatar size configuration value.
  final double avatarSize;
  final bool _isParagraph;

  @override
  State<PiSkeleton> createState() => _PiSkeletonState();
}

class _PiSkeletonState extends State<PiSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: PiSkeletonConstants.shimmerDuration,
    );
    if (widget.animated && widget.loading) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(PiSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool shouldAnimate = widget.animated && widget.loading;
    if (shouldAnimate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!shouldAnimate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildShimmerBox({
    required PiTheme theme,
    required double progress,
    double? width,
    required double height,
    PiSkeletonShape shape = PiSkeletonShape.rectangle,
    double? radius,
  }) {
    final Color base = theme.colors.skeletonBase;
    final Color highlight = theme.colors.skeletonHighlight;
    final double resolvedRadius = theme.isPixel
        ? 0
        : (shape == PiSkeletonShape.circle
              ? theme.radii.full
              : (radius ?? theme.radii.sm));

    final double slide = -1.5 + progress * 3.0;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: widget.animated ? null : base,
        gradient: widget.animated
            ? LinearGradient(
                begin: Alignment(slide - 0.8, 0),
                end: Alignment(slide + 0.8, 0),
                colors: <Color>[base, highlight, base],
                stops: const <double>[0.1, 0.5, 0.9],
              )
            : null,
        borderRadius: BorderRadius.circular(resolvedRadius),
        border: theme.isPixel
            ? Border.all(
                color: theme.colors.border.withValues(alpha: 0.35),
                width: theme.borders.thin,
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.loading) {
      return widget.child ?? const SizedBox.shrink();
    }

    final PiTheme theme = context.piTheme;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          final double progress = _controller.value;

          if (!widget._isParagraph) {
            return _buildShimmerBox(
              theme: theme,
              progress: progress,
              width: widget.width,
              height: widget.height,
              shape: widget.shape,
              radius: widget.borderRadius,
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (widget.showAvatar) ...<Widget>[
                _buildShimmerBox(
                  theme: theme,
                  progress: progress,
                  width: widget.avatarSize,
                  height: widget.avatarSize,
                  shape: PiSkeletonShape.circle,
                ),
                SizedBox(width: theme.spacing(4)),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (widget.showTitle) ...<Widget>[
                      FractionallySizedBox(
                        widthFactor: PiSkeletonConstants.titleWidthFactor,
                        child: _buildShimmerBox(
                          theme: theme,
                          progress: progress,
                          height: PiSkeletonConstants.titleHeight,
                        ),
                      ),
                      SizedBox(height: theme.spacing(3.5)),
                    ],
                    for (int i = 0; i < widget.rows; i++) ...<Widget>[
                      FractionallySizedBox(
                        widthFactor: widget.rows > 1 && i == widget.rows - 1
                            ? PiSkeletonConstants.lastLineWidthFactor
                            : 1.0,
                        child: _buildShimmerBox(
                          theme: theme,
                          progress: progress,
                          height: PiSkeletonConstants.lineHeight,
                        ),
                      ),
                      if (i < widget.rows - 1)
                        const SizedBox(height: PiSkeletonConstants.lineGap),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
