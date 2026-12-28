import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Semantic tones for [PiTimelineItem].
enum PiTimelineTone {
  neutral,
  primary,
  success,
  warning,
  danger,
}

/// Lifecycle status for [PiTimelineItem].
enum PiTimelineStatus {
  wait,
  process,
  finish,
  error,
}

/// Single event node inside [PiTimeline].
@immutable
class PiTimelineItem {
  const PiTimelineItem({
    required this.title,
    this.timestamp,
    this.description,
    this.tone = PiTimelineTone.primary,
    this.status = PiTimelineStatus.finish,
    this.icon,
  });

  final String title;
  final String? timestamp;
  final String? description;
  final PiTimelineTone tone;
  final PiTimelineStatus status;
  final PiIconData? icon;
}

/// Chronological event list with status nodes, process halo ring, and
/// connecting progress rail.
class PiTimeline extends StatelessWidget {
  const PiTimeline({
    super.key,
    required this.items,
  });

  final List<PiTimelineItem> items;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < items.length; i++)
          _buildRow(
            theme: theme,
            colors: c,
            item: items[i],
            isLast: i == items.length - 1,
          ),
      ],
    );
  }

  Widget _buildRow({
    required PiTheme theme,
    required PiColorPalette colors,
    required PiTimelineItem item,
    required bool isLast,
  }) {
    final Color nodeColor = switch (item.status) {
      PiTimelineStatus.error => colors.error,
      PiTimelineStatus.wait => colors.borderStrong,
      PiTimelineStatus.process || PiTimelineStatus.finish => switch (item.tone) {
          PiTimelineTone.neutral => colors.textMuted,
          PiTimelineTone.primary => colors.primary,
          PiTimelineTone.success => colors.success,
          PiTimelineTone.warning => colors.warning,
          PiTimelineTone.danger => colors.error,
        },
    };

    final double radius = theme.isPixel ? 0 : theme.radii.full;
    final bool hasIcon = item.icon != null;
    final double dotSize = hasIcon ? 24 : 12;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: 28,
            child: Column(
              children: <Widget>[
                Container(
                  width: dotSize,
                  height: dotSize,
                  margin: EdgeInsets.only(top: hasIcon ? 0 : 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: hasIcon ? colors.surface : nodeColor,
                    borderRadius: BorderRadius.circular(radius),
                    border: Border.all(
                      color: nodeColor,
                      width: hasIcon ? 1.5 : 2,
                    ),
                    boxShadow: item.status == PiTimelineStatus.process
                        ? <BoxShadow>[
                            BoxShadow(
                              color: nodeColor.withValues(alpha: 0.28),
                              spreadRadius: 4,
                            ),
                          ]
                        : const <BoxShadow>[],
                  ),
                  child: hasIcon
                      ? PiIcon(item.icon!, size: 13, color: nodeColor)
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: item.status == PiTimelineStatus.finish
                          ? nodeColor.withValues(alpha: 0.45)
                          : colors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          item.title,
                          style: theme.typography.body.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.text,
                          ),
                        ),
                      ),
                      if (item.timestamp != null) ...<Widget>[
                        const SizedBox(width: 8),
                        Text(
                          item.timestamp!,
                          style: theme.typography.caption.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (item.description != null &&
                      item.description!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      item.description!,
                      style: theme.typography.body.copyWith(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
