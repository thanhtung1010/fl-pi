import 'package:flutter/widgets.dart';

import '../theme/pi_theme.dart';

/// 4px-grid spacing container that inserts consistent density-scaled gaps
/// between [children].
class PiSpace extends StatelessWidget {
  const PiSpace({
    super.key,
    required this.children,
    this.direction = Axis.horizontal,
    this.gap = 2,
    this.spacing,
    this.runSpacing,
    this.split,
    this.wrap = false,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.min,
    this.wrapAlignment = WrapAlignment.start,
    this.wrapCrossAlignment = WrapCrossAlignment.center,
  });

  final List<Widget> children;
  final Axis direction;

  /// Multiplier applied to active `theme.spacing(gap)` (e.g. `2` = 8px default).
  final double gap;

  /// Explicit pixel gap overriding [gap] when provided.
  final double? spacing;
  final double? runSpacing;
  final Widget? split;
  final bool wrap;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;
  final WrapAlignment wrapAlignment;
  final WrapCrossAlignment wrapCrossAlignment;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }
    final PiTheme theme = context.piTheme;
    final double resolvedGap = spacing ?? theme.spacing(gap);

    if (wrap) {
      return Wrap(
        direction: direction,
        spacing: resolvedGap,
        runSpacing: runSpacing ?? resolvedGap,
        alignment: wrapAlignment,
        crossAxisAlignment: wrapCrossAlignment,
        children: children,
      );
    }

    final List<Widget> spaced = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      spaced.add(children[i]);
      if (i < children.length - 1) {
        if (split != null) {
          spaced.add(
            direction == Axis.horizontal
                ? SizedBox(width: resolvedGap / 2)
                : SizedBox(height: resolvedGap / 2),
          );
          spaced.add(split!);
          spaced.add(
            direction == Axis.horizontal
                ? SizedBox(width: resolvedGap / 2)
                : SizedBox(height: resolvedGap / 2),
          );
        } else {
          spaced.add(
            direction == Axis.horizontal
                ? SizedBox(width: resolvedGap)
                : SizedBox(height: resolvedGap),
          );
        }
      }
    }

    return Flex(
      direction: direction,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: spaced,
    );
  }
}

/// Flex layout helper built on the 4px spacing scale with optional padding and
/// wrapping support.
class PiFlex extends StatelessWidget {
  const PiFlex({
    super.key,
    required this.children,
    this.direction = Axis.horizontal,
    this.gap = 3,
    this.spacing,
    this.wrap = false,
    this.padding,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.max,
  });

  final List<Widget> children;
  final Axis direction;
  final double gap;
  final double? spacing;
  final bool wrap;
  final EdgeInsetsGeometry? padding;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;

  @override
  Widget build(BuildContext context) {
    final Widget content = PiSpace(
      direction: direction,
      gap: gap,
      spacing: spacing,
      wrap: wrap,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: children,
    );

    if (padding != null) {
      return Padding(padding: padding!, child: content);
    }
    return content;
  }
}

/// Joins adjacent buttons or inputs into a single compact segmented group
/// mirroring `@ng-pi/base` `PiSpaceCompact`.
class PiSpaceCompact extends StatelessWidget {
  const PiSpaceCompact({
    super.key,
    required this.children,
    this.direction = Axis.horizontal,
  });

  final List<Widget> children;
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }
    final PiTheme theme = context.piTheme;
    final BorderRadius radius = BorderRadius.circular(theme.radii.md);

    return ClipRRect(
      borderRadius: radius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: theme.colors.borderStrong,
            width: theme.borders.thin,
          ),
        ),
        child: Flex(
          direction: direction,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: children,
        ),
      ),
    );
  }
}
