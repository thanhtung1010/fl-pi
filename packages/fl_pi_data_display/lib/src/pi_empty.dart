import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Empty-state placeholder matching `@ng-pi` `PiResult(status: 'empty')`.
class PiEmpty extends StatelessWidget {
  const PiEmpty({
    super.key,
    this.title = 'No data available',
    this.description,
    this.icon = PiIcons.inbox,
    this.action,
    this.compact = false,
  });

  final String title;
  final String? description;
  final PiIconData icon;
  final Widget? action;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing(4),
        vertical: compact ? theme.spacing(5) : theme.spacing(8),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: compact ? 44 : 56,
              height: compact ? 44 : 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.bgSubtle,
                borderRadius: BorderRadius.circular(
                  theme.isPixel ? 0 : theme.radii.full,
                ),
                border: Border.all(
                  color: c.border,
                  width: theme.borders.thin,
                ),
              ),
              child: PiIcon(
                icon,
                size: compact ? 20 : 26,
                color: c.textMuted,
              ),
            ),
            SizedBox(height: theme.spacing(3)),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.typography.body.copyWith(
                fontWeight: FontWeight.w600,
                color: c.text,
              ),
            ),
            if (description != null && description!.isNotEmpty) ...<Widget>[
              SizedBox(height: theme.spacing(1)),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(
                  description!,
                  textAlign: TextAlign.center,
                  style: theme.typography.caption.copyWith(
                    color: c.textMuted,
                  ),
                ),
              ),
            ],
            if (action != null) ...<Widget>[
              SizedBox(height: theme.spacing(4)),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
