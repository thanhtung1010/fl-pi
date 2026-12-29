import 'package:flutter/widgets.dart';

import '../theme/pi_theme.dart';

/// 4px-grid spacing container that inserts consistent density-scaled gaps
/// between [children].
class PiSpace extends StatelessWidget {
  /// Creates a [PiSpace].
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

  /// Child widgets arranged inside this container.
  final List<Widget> children;

  /// Primary layout axis direction.
  final Axis direction;

  /// Multiplier applied to active `theme.spacing(gap)` (e.g. `2` = 8px default).
  final double gap;

  /// Explicit pixel gap overriding [gap] when provided.
  final double? spacing;

  /// The run spacing configuration value.
  final double? runSpacing;

  /// The split configuration value.
  final Widget? split;

  /// Whether wrap is enabled.
  final bool wrap;

  /// The main axis alignment configuration value.
  final MainAxisAlignment mainAxisAlignment;

  /// The cross axis alignment configuration value.
  final CrossAxisAlignment crossAxisAlignment;

  /// The main axis size configuration value.
  final MainAxisSize mainAxisSize;

  /// The wrap alignment configuration value.
  final WrapAlignment wrapAlignment;

  /// The wrap cross alignment configuration value.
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
  /// Creates a [PiFlex].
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

  /// Child widgets arranged inside this container.
  final List<Widget> children;

  /// Primary layout axis direction.
  final Axis direction;

  /// Density-scaled spacing multiplier between adjacent children.
  final double gap;

  /// The spacing configuration value.
  final double? spacing;

  /// Whether wrap is enabled.
  final bool wrap;

  /// Interior padding around the content.
  final EdgeInsetsGeometry? padding;

  /// The main axis alignment configuration value.
  final MainAxisAlignment mainAxisAlignment;

  /// The cross axis alignment configuration value.
  final CrossAxisAlignment crossAxisAlignment;

  /// The main axis size configuration value.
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
  /// Creates a [PiSpaceCompact].
  const PiSpaceCompact({
    super.key,
    required this.children,
    this.direction = Axis.horizontal,
  });

  /// Child widgets arranged inside this container.
  final List<Widget> children;

  /// Primary layout axis direction.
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

/// Responsive CSS-Grid-style layout primitive on the 4px spacing scale.
///
/// Automatically adjusts column counts across mobile, tablet (`>= 600px`), and
/// desktop (`>= 960px`) widths without depending on Material widgets.
class PiGrid extends StatelessWidget {
  /// Creates a [PiGrid].
  const PiGrid({
    super.key,
    required this.children,
    this.columns = 1,
    this.smColumns,
    this.mdColumns,
    this.lgColumns,
    this.gap = 3,
    this.runGap,
    this.spacing,
    this.runSpacing,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  /// Child widgets arranged inside this container.
  final List<Widget> children;

  /// Base column count for narrow widths (`< 600px`).
  final int columns;

  /// Optional column count at `>= 600px`.
  final int? smColumns;

  /// Optional column count at `>= 840px`.
  final int? mdColumns;

  /// Optional column count at `>= 1080px`.
  final int? lgColumns;

  /// Horizontal gap multiplier applied to `theme.spacing(gap)`.
  final double gap;

  /// Optional vertical row gap multiplier (defaults to [gap]).
  final double? runGap;

  /// Explicit horizontal gap in pixels overriding [gap].
  final double? spacing;

  /// Explicit vertical row gap in pixels overriding [runGap].
  final double? runSpacing;

  /// The cross axis alignment configuration value.
  final CrossAxisAlignment crossAxisAlignment;

  int _resolveColumns(double width) {
    int count = columns;
    if (width >= 600 && smColumns != null) {
      count = smColumns!;
    }
    if (width >= 840 && mdColumns != null) {
      count = mdColumns!;
    }
    if (width >= 1080 && lgColumns != null) {
      count = lgColumns!;
    }
    return count < 1 ? 1 : count;
  }

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }
    final PiTheme theme = context.piTheme;
    final double hGap = spacing ?? theme.spacing(gap);
    final double vGap = runSpacing ?? theme.spacing(runGap ?? gap);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int cols = _resolveColumns(constraints.maxWidth);
        if (cols == 1) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = 0; i < children.length; i++) ...<Widget>[
                children[i],
                if (i < children.length - 1) SizedBox(height: vGap),
              ],
            ],
          );
        }

        final int rowCount = (children.length + cols - 1) ~/ cols;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int r = 0; r < rowCount; r++) ...<Widget>[
              Row(
                crossAxisAlignment: crossAxisAlignment,
                children: <Widget>[
                  for (int c = 0; c < cols; c++) ...<Widget>[
                    Expanded(
                      child: (r * cols + c) < children.length
                          ? children[r * cols + c]
                          : const SizedBox.shrink(),
                    ),
                    if (c < cols - 1) SizedBox(width: hGap),
                  ],
                ],
              ),
              if (r < rowCount - 1) SizedBox(height: vGap),
            ],
          ],
        );
      },
    );
  }
}
