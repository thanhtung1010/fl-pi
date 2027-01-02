import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Slide-in edge placement for [PiDrawer].
enum PiDrawerPlacement {
  /// The left option for [PiDrawerPlacement].
  left,

  /// The right option for [PiDrawerPlacement].
  right,

  /// The top option for [PiDrawerPlacement].
  top,

  /// The bottom option for [PiDrawerPlacement].
  bottom,
}

/// Slide-in drawer panel surface with header, body, and footer slots.
class PiDrawer extends StatelessWidget {
  /// Creates a [PiDrawer].
  const PiDrawer({
    super.key,
    required this.body,
    this.title,
    this.extra,
    this.header,
    this.footer,
    this.placement = PiDrawerPlacement.right,
    this.extent = 380,
    this.closable = true,
    this.onClose,
  });

  /// Main body content widget.
  final Widget body;

  /// Primary heading text.
  final String? title;

  /// Optional trailing widget rendered opposite the header title.
  final Widget? extra;

  /// Optional custom header widget.
  final Widget? header;

  /// Optional custom footer widget.
  final Widget? footer;

  /// Preferred anchor placement for the overlay.
  final PiDrawerPlacement placement;

  /// The extent configuration value.
  final double extent;

  /// Whether closable is enabled.
  final bool closable;

  /// Callback invoked when dismissed or closed.
  final VoidCallback? onClose;

  bool get _isHorizontal =>
      placement == PiDrawerPlacement.left ||
      placement == PiDrawerPlacement.right;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final bool hasHeader =
        header != null || (title != null && title!.isNotEmpty);

    final Border border = switch (placement) {
      PiDrawerPlacement.left => Border(
        right: BorderSide(color: c.borderStrong, width: theme.borders.thin),
      ),
      PiDrawerPlacement.right => Border(
        left: BorderSide(color: c.borderStrong, width: theme.borders.thin),
      ),
      PiDrawerPlacement.top => Border(
        bottom: BorderSide(color: c.borderStrong, width: theme.borders.thin),
      ),
      PiDrawerPlacement.bottom => Border(
        top: BorderSide(color: c.borderStrong, width: theme.borders.thin),
      ),
    };

    return Container(
      width: _isHorizontal ? extent : double.infinity,
      height: _isHorizontal ? double.infinity : extent,
      decoration: BoxDecoration(
        color: c.surface,
        border: border,
        boxShadow: theme.shadows.lg,
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (hasHeader)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: c.border,
                      width: theme.borders.thin,
                    ),
                  ),
                ),
                child:
                    header ??
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            title!,
                            textHeightBehavior: piNormalizedTextHeightBehavior,
                            style: theme.typography.h3.copyWith(
                              fontSize: 17,
                              color: c.text,
                            ),
                          ),
                        ),
                        if (extra != null) ...<Widget>[
                          const SizedBox(width: PiSpacing.sm),
                          extra!,
                        ],
                        if (closable) ...<Widget>[
                          const SizedBox(width: PiSpacing.sm),
                          PiButton(
                            leadingIcon: const PiIcon(PiIcons.close),
                            size: PiButtonSize.sm,
                            variant: PiButtonVariant.ghost,
                            semanticLabel: 'Close drawer',
                            onPressed: onClose,
                          ),
                        ],
                      ],
                    ),
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: DefaultTextStyle.merge(
                  style: theme.typography.body.copyWith(color: c.textSecondary),
                  child: body,
                ),
              ),
            ),
            if (footer != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: c.bgSubtle,
                  border: Border(
                    top: BorderSide(color: c.border, width: theme.borders.thin),
                  ),
                ),
                child: footer,
              ),
          ],
        ),
      ),
    );
  }
}

/// Opens a slide-in [PiDrawer] from `left`, `right`, `top`, or `bottom` with
/// synchronized backdrop + panel enter/exit animation (zero screen flash) and
/// `Escape` dismissal.
Future<T?> showPiDrawer<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  PiDrawerPlacement placement = PiDrawerPlacement.right,
  bool barrierDismissible = true,
  bool? maskClosable,
}) {
  final PiTheme theme = context.piTheme;
  final PiMotionTokens motion = theme.motion.resolved(context);
  final bool effectiveDismissible = maskClosable ?? barrierDismissible;

  final Alignment alignment = switch (placement) {
    PiDrawerPlacement.left => Alignment.centerLeft,
    PiDrawerPlacement.right => Alignment.centerRight,
    PiDrawerPlacement.top => Alignment.topCenter,
    PiDrawerPlacement.bottom => Alignment.bottomCenter,
  };

  final Offset beginOffset = switch (placement) {
    PiDrawerPlacement.left => const Offset(-1, 0),
    PiDrawerPlacement.right => const Offset(1, 0),
    PiDrawerPlacement.top => const Offset(0, -1),
    PiDrawerPlacement.bottom => const Offset(0, 1),
  };

  return Navigator.of(context, rootNavigator: true).push<T>(
    PageRouteBuilder<T>(
      opaque: false,
      barrierDismissible: false,
      barrierColor: null,
      barrierLabel: 'Dismiss drawer',
      transitionDuration: motion.slow,
      reverseTransitionDuration: motion.normal,
      pageBuilder:
          (
            BuildContext routeContext,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) {
            return PiThemeScope(
              theme: theme,
              child: DefaultTextStyle(
                style: theme.typography.body.copyWith(color: theme.colors.text),
                textHeightBehavior: piNormalizedTextHeightBehavior,
                child: _PiDrawerEscapeHost(
                  dismissible: effectiveDismissible,
                  onDismiss: () => Navigator.of(routeContext).maybePop(),
                  child: builder(routeContext),
                ),
              ),
            );
          },
      transitionsBuilder:
          (
            BuildContext ctx,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) {
            final CurvedAnimation curved = CurvedAnimation(
              parent: animation,
              curve: PiMotion.easeEnter,
              reverseCurve: PiMotion.easeExit,
            );
            final Animation<Offset> slide = Tween<Offset>(
              begin: beginOffset,
              end: Offset.zero,
            ).animate(curved);

            return Stack(
              fit: StackFit.expand,
              children: <Widget>[
                FadeTransition(
                  opacity: curved,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: effectiveDismissible
                        ? () => Navigator.of(ctx).maybePop()
                        : null,
                    child: ColoredBox(color: theme.colors.scrim),
                  ),
                ),
                Align(
                  alignment: alignment,
                  child: SlideTransition(position: slide, child: child),
                ),
              ],
            );
          },
    ),
  );
}

class _PiDrawerEscapeHost extends StatefulWidget {
  const _PiDrawerEscapeHost({
    required this.dismissible,
    required this.onDismiss,
    required this.child,
  });

  final bool dismissible;
  final VoidCallback onDismiss;
  final Widget child;

  @override
  State<_PiDrawerEscapeHost> createState() => _PiDrawerEscapeHostState();
}

class _PiDrawerEscapeHostState extends State<_PiDrawerEscapeHost> {
  final FocusScopeNode _scopeNode = FocusScopeNode();

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKey);
    _scopeNode.dispose();
    super.dispose();
  }

  bool _handleKey(KeyEvent event) {
    if (widget.dismissible &&
        event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      widget.onDismiss();
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return FocusScope(node: _scopeNode, autofocus: true, child: widget.child);
  }
}
