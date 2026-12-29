import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Semantic severity types for [PiAlert].
enum PiAlertType {
  /// The info option for [PiAlertType].
  info,

  /// The success option for [PiAlertType].
  success,

  /// The warning option for [PiAlertType].
  warning,

  /// The danger option for [PiAlertType].
  danger,
}

/// Inline status banner / alert card with semantic tones, title, description,
/// optional icon, action slot, and closable dismiss behavior.
class PiAlert extends StatefulWidget {
  /// Creates a [PiAlert].
  const PiAlert({
    super.key,
    required this.title,
    this.description,
    this.type = PiAlertType.info,
    this.showIcon = true,
    this.icon,
    this.closable = false,
    this.onClose,
    this.banner = false,
    this.action,
  });

  /// Primary heading text.
  final String title;

  /// Supporting descriptive copy.
  final String? description;

  /// Structural or semantic variant type.
  final PiAlertType type;

  /// Whether to show icon.
  final bool showIcon;

  /// Vector icon data rendered by this widget or entry.
  final PiIconData? icon;

  /// Whether closable is enabled.
  final bool closable;

  /// Callback invoked when dismissed or closed.
  final VoidCallback? onClose;

  /// Whether banner is enabled.
  final bool banner;

  /// The action configuration value.
  final Widget? action;

  @override
  State<PiAlert> createState() => _PiAlertState();
}

class _PiAlertState extends State<PiAlert> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    if (_dismissed) {
      return const SizedBox.shrink();
    }

    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    final (
      Color bg,
      Color border,
      Color fg,
      Color iconColor,
      PiIconData defaultIcon,
    ) = switch (widget.type) {
      PiAlertType.info => (
        c.infoBg,
        c.infoBorder,
        c.infoText,
        c.info,
        PiIcons.info,
      ),
      PiAlertType.success => (
        c.successBg,
        c.successBorder,
        c.successText,
        c.success,
        PiIcons.success,
      ),
      PiAlertType.warning => (
        c.warningBg,
        c.warningBorder,
        c.warningText,
        c.warning,
        PiIcons.circleAlert,
      ),
      PiAlertType.danger => (
        c.errorBg,
        c.errorBorder,
        c.errorText,
        c.error,
        PiIcons.error,
      ),
    };

    final bool hasDescription =
        widget.description != null && widget.description!.isNotEmpty;
    final bool shouldShowIcon = widget.showIcon || widget.banner;

    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(
            widget.banner ? 0 : theme.radii.md,
          ),
          border: Border.all(
            color: theme.isPixel ? c.borderStrong : border,
            width: theme.borders.thin,
          ),
          boxShadow: theme.isPixel ? theme.shadows.sm : const <BoxShadow>[],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: PiSpacing.lg,
            vertical: PiSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: hasDescription
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: <Widget>[
              if (shouldShowIcon) ...<Widget>[
                Padding(
                  padding: EdgeInsets.only(top: hasDescription ? 2 : 0),
                  child: PiIcon(
                    widget.icon ?? defaultIcon,
                    size: hasDescription ? 18 : 16,
                    color: iconColor,
                  ),
                ),
                const SizedBox(width: PiSpacing.sm),
              ],
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      widget.title,
                      textHeightBehavior: piNormalizedTextHeightBehavior,
                      style: theme.typography.body.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                    if (hasDescription) ...<Widget>[
                      const SizedBox(height: PiSpacing.xs),
                      Text(
                        widget.description!,
                        textHeightBehavior: piNormalizedTextHeightBehavior,
                        style: theme.typography.body.copyWith(
                          fontSize: 13,
                          color: fg.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.action != null) ...<Widget>[
                const SizedBox(width: PiSpacing.sm),
                widget.action!,
              ],
              if (widget.closable) ...<Widget>[
                const SizedBox(width: PiSpacing.sm),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _dismissed = true);
                      widget.onClose?.call();
                    },
                    child: PiIcon(
                      PiIcons.close,
                      size: 15,
                      color: fg,
                      semanticLabel: 'Close alert',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
