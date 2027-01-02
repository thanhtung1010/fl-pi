import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Modal / Dialog surface with header, body, and footer slots.
class PiModal extends StatelessWidget {
  /// Creates a [PiModal].
  const PiModal({
    super.key,
    required this.body,
    this.title,
    this.header,
    this.footer,
    this.width = 480,
    this.closable = true,
    this.maskClosable = true,
    this.danger = false,
    this.confirmLoading = false,
    this.showDefaultFooter = true,
    this.confirmText = 'Confirm',
    this.cancelText = 'Cancel',
    this.onConfirm,
    this.onCancel,
  });

  /// Main body content widget.
  final Widget body;

  /// Primary heading text.
  final String? title;

  /// Optional custom header widget.
  final Widget? header;

  /// Optional custom footer widget.
  final Widget? footer;

  /// Explicit width in logical pixels.
  final double width;

  /// Whether closable is enabled.
  final bool closable;

  /// Whether clicking the modal backdrop dismisses the modal (default `true`).
  final bool maskClosable;

  /// Whether danger is enabled.
  final bool danger;

  /// Whether confirm loading is enabled.
  final bool confirmLoading;

  /// Whether to show default footer.
  final bool showDefaultFooter;

  /// The confirm text configuration value.
  final String confirmText;

  /// The cancel text configuration value.
  final String cancelText;

  /// Callback invoked when the action is confirmed.
  final VoidCallback? onConfirm;

  /// Callback invoked when the action is cancelled.
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final bool hasHeader =
        header != null || (title != null && title!.isNotEmpty);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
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
        child: ClipRRect(
          borderRadius: BorderRadius.circular(theme.radii.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                              textHeightBehavior:
                                  piNormalizedTextHeightBehavior,
                              style: theme.typography.h3.copyWith(
                                fontSize: 17,
                                color: c.text,
                              ),
                            ),
                          ),
                          if (closable)
                            PiButton(
                              leadingIcon: const PiIcon(PiIcons.close),
                              size: PiButtonSize.sm,
                              variant: PiButtonVariant.ghost,
                              semanticLabel: 'Close dialog',
                              onPressed: onCancel,
                            ),
                        ],
                      ),
                ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: DefaultTextStyle.merge(
                    style: theme.typography.body.copyWith(
                      color: c.textSecondary,
                    ),
                    child: body,
                  ),
                ),
              ),
              if (footer != null || showDefaultFooter)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: c.bgSubtle,
                    border: Border(
                      top: BorderSide(
                        color: c.border,
                        width: theme.borders.thin,
                      ),
                    ),
                  ),
                  child:
                      footer ??
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          PiButton(
                            label: cancelText,
                            size: PiButtonSize.sm,
                            variant: PiButtonVariant.outline,
                            onPressed: onCancel,
                          ),
                          const SizedBox(width: 10),
                          PiButton(
                            label: confirmText,
                            size: PiButtonSize.sm,
                            loading: confirmLoading,
                            variant: danger
                                ? PiButtonVariant.danger
                                : PiButtonVariant.primary,
                            onPressed: onConfirm,
                          ),
                        ],
                      ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Alias for [PiModal].
typedef PiDialog = PiModal;

/// Opens a centered [PiDialog]/[PiModal] route with backdrop scrim, focus
/// scoping, `maskClosable` control, and `Escape` dismissal.
Future<T?> showPiDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool? maskClosable,
  String barrierLabel = 'Dismiss dialog',
}) {
  final PiTheme theme = context.piTheme;
  final PiMotionTokens motion = theme.motion.resolved(context);
  final bool explicitMaskClosable = maskClosable ?? barrierDismissible;

  return Navigator.of(context, rootNavigator: true).push<T>(
    PageRouteBuilder<T>(
      opaque: false,
      barrierDismissible: false,
      barrierColor: null,
      barrierLabel: barrierLabel,
      transitionDuration: motion.normal,
      reverseTransitionDuration: motion.fast,
      pageBuilder:
          (
            BuildContext routeContext,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) {
            final Widget built = builder(routeContext);
            final bool modalMaskClosable = built is PiModal
                ? built.maskClosable
                : true;
            final bool effectiveMaskClosable =
                explicitMaskClosable && modalMaskClosable;

            return PiThemeScope(
              theme: theme,
              child: DefaultTextStyle(
                style: theme.typography.body.copyWith(color: theme.colors.text),
                textHeightBehavior: piNormalizedTextHeightBehavior,
                child: _PiDialogTrapHost(
                  dismissible: effectiveMaskClosable,
                  onDismiss: () => Navigator.of(routeContext).maybePop(),
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      FadeTransition(
                        opacity: CurvedAnimation(
                          parent: animation,
                          curve: PiMotion.easeEnter,
                          reverseCurve: PiMotion.easeExit,
                        ),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: effectiveMaskClosable
                              ? () => Navigator.of(routeContext).maybePop()
                              : null,
                          child: ColoredBox(color: theme.colors.scrim),
                        ),
                      ),
                      SafeArea(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: built,
                          ),
                        ),
                      ),
                    ],
                  ),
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
            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(
                  begin: motion.overlayEnterScale,
                  end: 1.0,
                ).animate(curved),
                child: child,
              ),
            );
          },
    ),
  );
}

/// Alias for [showPiDialog].
Future<T?> showPiModal<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool? maskClosable,
}) => showPiDialog<T>(
  context: context,
  builder: builder,
  barrierDismissible: barrierDismissible,
  maskClosable: maskClosable,
);

/// Convenience confirmation dialog matching `@ng-pi/feedback`
/// `PiModalService.confirm()`. Returns `true` when confirmed, `false` or
/// `null` when cancelled/dismissed.
Future<bool?> showPiConfirmDialog({
  required BuildContext context,
  required String title,
  required Widget body,
  String confirmText = 'Confirm',
  String cancelText = 'Cancel',
  bool danger = false,
  bool barrierDismissible = true,
  bool? maskClosable,
}) {
  final bool effectiveMaskClosable = maskClosable ?? barrierDismissible;
  return showPiDialog<bool>(
    context: context,
    barrierDismissible: effectiveMaskClosable,
    maskClosable: effectiveMaskClosable,
    builder: (BuildContext dialogContext) {
      return PiModal(
        title: title,
        body: body,
        confirmText: confirmText,
        cancelText: cancelText,
        danger: danger,
        maskClosable: effectiveMaskClosable,
        onCancel: () => Navigator.of(dialogContext).pop(false),
        onConfirm: () => Navigator.of(dialogContext).pop(true),
      );
    },
  );
}

class _PiDialogTrapHost extends StatefulWidget {
  const _PiDialogTrapHost({
    required this.dismissible,
    required this.onDismiss,
    required this.child,
  });

  final bool dismissible;
  final VoidCallback onDismiss;
  final Widget child;

  @override
  State<_PiDialogTrapHost> createState() => _PiDialogTrapHostState();
}

class _PiDialogTrapHostState extends State<_PiDialogTrapHost> {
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
