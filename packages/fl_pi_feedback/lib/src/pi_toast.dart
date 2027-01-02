import 'dart:async';

import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_toast_constants.dart';

/// Imperative toast and rich notification overlay queue with auto-dismiss
/// timers, pause-on-hover, and configurable stack limits.
abstract final class PiToast {
  static int _nextId = 0;
  static final List<_PiToastEntry> _entries = <_PiToastEntry>[];
  static OverlayEntry? _hostOverlayEntry;
  static PiTheme _latestTheme = PiTheme.light();

  /// Maximum number of concurrent toasts displayed in the active stack.
  static int maxStack = PiToastConstants.defaultMaxStack;

  /// Enqueues a toast or rich notification card in the root [Overlay].
  static String show(
    BuildContext context, {
    required String title,
    String? description,
    PiToastType type = PiToastType.info,
    PiToastPlacement placement = PiToastPlacement.topRight,
    Duration duration = PiToastConstants.defaultToastDuration,
    bool closable = true,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final OverlayState? overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      return '';
    }
    _latestTheme = context.piTheme;
    final String id = 'pi-toast-${++_nextId}';

    final _PiToastEntry item = _PiToastEntry(
      id: id,
      title: title,
      description: description,
      type: type,
      placement: placement,
      remaining: duration,
      closable: closable,
      actionLabel: actionLabel,
      onAction: onAction,
    );

    // Enforce stack limit per placement by evicting oldest active item.
    final List<_PiToastEntry> samePlacement = _entries
        .where((_PiToastEntry e) => e.placement == placement && !e.dismissing)
        .toList();
    if (samePlacement.length >= maxStack) {
      dismiss(samePlacement.first.id);
    }

    _entries.add(item);
    _startTimer(item);
    _ensureHost(overlay);
    return id;
  }

  /// Convenience helper for an info toast.
  static String info(
    BuildContext context,
    String title, {
    String? description,
    PiToastPlacement placement = PiToastPlacement.topRight,
  }) => show(
    context,
    title: title,
    description: description,
    type: PiToastType.info,
    placement: placement,
  );

  /// Convenience helper for a success toast.
  static String success(
    BuildContext context,
    String title, {
    String? description,
    PiToastPlacement placement = PiToastPlacement.topRight,
  }) => show(
    context,
    title: title,
    description: description,
    type: PiToastType.success,
    placement: placement,
  );

  /// Convenience helper for a warning toast.
  static String warning(
    BuildContext context,
    String title, {
    String? description,
    PiToastPlacement placement = PiToastPlacement.topRight,
  }) => show(
    context,
    title: title,
    description: description,
    type: PiToastType.warning,
    placement: placement,
  );

  /// Convenience helper for a danger/error toast.
  static String danger(
    BuildContext context,
    String title, {
    String? description,
    PiToastPlacement placement = PiToastPlacement.topRight,
  }) => show(
    context,
    title: title,
    description: description,
    type: PiToastType.danger,
    placement: placement,
  );

  /// Convenience helper for a loading toast.
  static String loading(
    BuildContext context,
    String title, {
    String? description,
    PiToastPlacement placement = PiToastPlacement.topRight,
    Duration duration = PiToastConstants.defaultToastDuration,
  }) => show(
    context,
    title: title,
    description: description,
    type: PiToastType.loading,
    placement: placement,
    duration: duration,
  );

  /// Dismisses a single toast by its returned id with a smooth exit animation.
  static void dismiss(String id) {
    final int idx = _entries.indexWhere((_PiToastEntry e) => e.id == id);
    if (idx == -1) {
      return;
    }
    final _PiToastEntry entry = _entries[idx];
    if (entry.dismissing) {
      return;
    }
    entry.dismissing = true;
    entry.dispose();
    _syncHost();
  }

  static void _finalizeDismiss(String id) {
    final int idx = _entries.indexWhere((_PiToastEntry e) => e.id == id);
    if (idx == -1) {
      return;
    }
    final _PiToastEntry removed = _entries.removeAt(idx);
    removed.dispose();
    _syncHost();
  }

  /// Dismisses all active toasts and cancels all timers.
  static void dismissAll() {
    for (final _PiToastEntry entry in _entries) {
      entry.dispose();
    }
    _entries.clear();
    _syncHost();
  }

  static void _startTimer(_PiToastEntry item) {
    item.timer?.cancel();
    if (item.remaining <= Duration.zero) {
      return;
    }
    item.startedAt = DateTime.now();
    item.timer = Timer(item.remaining, () => dismiss(item.id));
  }

  static void _pauseTimer(_PiToastEntry item) {
    if (item.timer == null || item.startedAt == null) {
      return;
    }
    item.timer?.cancel();
    item.timer = null;
    final Duration elapsed = DateTime.now().difference(item.startedAt!);
    final Duration next = item.remaining - elapsed;
    item.remaining = next > const Duration(milliseconds: 250)
        ? next
        : const Duration(milliseconds: 250);
  }

  static void _resumeTimer(_PiToastEntry item) {
    if (item.remaining > Duration.zero && item.timer == null) {
      _startTimer(item);
    }
  }

  static void _ensureHost(OverlayState overlay) {
    if (_hostOverlayEntry == null) {
      _hostOverlayEntry = OverlayEntry(builder: _buildHost);
      overlay.insert(_hostOverlayEntry!);
    } else {
      // Re-insert at the top of the root Overlay so PiMessage / PiNotification
      // always render above sticky headers, app bars, and other overlays.
      if (_hostOverlayEntry!.mounted) {
        _hostOverlayEntry!.remove();
      }
      overlay.insert(_hostOverlayEntry!);
      _hostOverlayEntry!.markNeedsBuild();
    }
  }

  static void _syncHost() {
    if (_entries.isEmpty) {
      _hostOverlayEntry?.remove();
      _hostOverlayEntry = null;
    } else {
      _hostOverlayEntry?.markNeedsBuild();
    }
  }

  static Widget _buildHost(BuildContext context) {
    final PiTheme theme = _latestTheme;

    Widget buildStack(
      PiToastPlacement placement,
      Alignment alignment,
      CrossAxisAlignment crossAxis,
    ) {
      final List<_PiToastEntry> items = _entries
          .where((_PiToastEntry e) => e.placement == placement)
          .toList(growable: false);
      if (items.isEmpty) {
        return const SizedBox.shrink();
      }
      return SafeArea(
        child: Align(
          alignment: alignment,
          child: Padding(
            padding: const EdgeInsets.all(PiToastConstants.edgeInset),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: crossAxis,
              children: <Widget>[
                for (final _PiToastEntry item in items)
                  _PiToastCard(
                    key: ValueKey<String>(item.id),
                    entry: item,
                    onPause: () => _pauseTimer(item),
                    onResume: () => _resumeTimer(item),
                    onClose: () => dismiss(item.id),
                    onDismissComplete: () => _finalizeDismiss(item.id),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return PiThemeScope(
      theme: theme,
      child: DefaultTextStyle(
        style: theme.typography.body.copyWith(color: theme.colors.text),
        child: Stack(
          children: <Widget>[
            buildStack(
              PiToastPlacement.topLeft,
              Alignment.topLeft,
              CrossAxisAlignment.start,
            ),
            buildStack(
              PiToastPlacement.top,
              Alignment.topCenter,
              CrossAxisAlignment.center,
            ),
            buildStack(
              PiToastPlacement.topRight,
              Alignment.topRight,
              CrossAxisAlignment.end,
            ),
            buildStack(
              PiToastPlacement.bottomLeft,
              Alignment.bottomLeft,
              CrossAxisAlignment.start,
            ),
            buildStack(
              PiToastPlacement.bottom,
              Alignment.bottomCenter,
              CrossAxisAlignment.center,
            ),
            buildStack(
              PiToastPlacement.bottomRight,
              Alignment.bottomRight,
              CrossAxisAlignment.end,
            ),
          ],
        ),
      ),
    );
  }
}

/// Rich notification helper backed by the same imperative [PiToast] overlay
/// queue with longer default duration and description/action support.
abstract final class PiNotification {
  /// Default constant for show.
  static String show(
    BuildContext context, {
    required String title,
    required String description,
    PiToastType type = PiToastType.info,
    PiToastPlacement placement = PiToastPlacement.topRight,
    Duration duration = PiToastConstants.defaultNotificationDuration,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return PiToast.show(
      context,
      title: title,
      description: description,
      type: type,
      placement: placement,
      duration: duration,
      closable: true,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Semantic informational accent color.
  static String info(
    BuildContext context, {
    required String title,
    required String description,
    PiToastPlacement placement = PiToastPlacement.topRight,
    String? actionLabel,
    VoidCallback? onAction,
  }) => show(
    context,
    title: title,
    description: description,
    type: PiToastType.info,
    placement: placement,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  /// Semantic success accent color.
  static String success(
    BuildContext context, {
    required String title,
    required String description,
    PiToastPlacement placement = PiToastPlacement.topRight,
    String? actionLabel,
    VoidCallback? onAction,
  }) => show(
    context,
    title: title,
    description: description,
    type: PiToastType.success,
    placement: placement,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  /// Semantic warning accent color.
  static String warning(
    BuildContext context, {
    required String title,
    required String description,
    PiToastPlacement placement = PiToastPlacement.topRight,
    String? actionLabel,
    VoidCallback? onAction,
  }) => show(
    context,
    title: title,
    description: description,
    type: PiToastType.warning,
    placement: placement,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  /// Default constant for danger.
  static String danger(
    BuildContext context, {
    required String title,
    required String description,
    PiToastPlacement placement = PiToastPlacement.topRight,
    String? actionLabel,
    VoidCallback? onAction,
  }) => show(
    context,
    title: title,
    description: description,
    type: PiToastType.danger,
    placement: placement,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  /// Default constant for dismiss.
  static void dismiss(String id) => PiToast.dismiss(id);

  /// Default constant for dismiss all.
  static void dismissAll() => PiToast.dismissAll();
}

/// Lightweight top-anchored message helper mirroring `@ng-pi/feedback`
/// `PiMessageService`, rendered in the root [Overlay] above sticky headers and
/// app bars with clean enter/exit motion.
abstract final class PiMessage {
  /// Displays a lightweight message toast in the root [Overlay].
  static String show(
    BuildContext context, {
    required String content,
    PiToastType type = PiToastType.info,
    PiToastPlacement placement = PiToastPlacement.top,
    Duration duration = PiToastConstants.defaultToastDuration,
    bool closable = false,
  }) {
    return PiToast.show(
      context,
      title: content,
      type: type,
      placement: placement,
      duration: duration,
      closable: closable,
    );
  }

  /// Displays an info message.
  static String info(
    BuildContext context,
    String content, {
    PiToastPlacement placement = PiToastPlacement.top,
    Duration duration = PiToastConstants.defaultToastDuration,
  }) => show(
    context,
    content: content,
    type: PiToastType.info,
    placement: placement,
    duration: duration,
  );

  /// Displays a success message.
  static String success(
    BuildContext context,
    String content, {
    PiToastPlacement placement = PiToastPlacement.top,
    Duration duration = PiToastConstants.defaultToastDuration,
  }) => show(
    context,
    content: content,
    type: PiToastType.success,
    placement: placement,
    duration: duration,
  );

  /// Displays a warning message.
  static String warning(
    BuildContext context,
    String content, {
    PiToastPlacement placement = PiToastPlacement.top,
    Duration duration = const Duration(milliseconds: 3500),
  }) => show(
    context,
    content: content,
    type: PiToastType.warning,
    placement: placement,
    duration: duration,
  );

  /// Displays an error / danger message.
  static String error(
    BuildContext context,
    String content, {
    PiToastPlacement placement = PiToastPlacement.top,
    Duration duration = const Duration(milliseconds: 4000),
  }) => show(
    context,
    content: content,
    type: PiToastType.danger,
    placement: placement,
    duration: duration,
  );

  /// Displays a persistent loading message until dismissed manually.
  static String loading(
    BuildContext context,
    String content, {
    PiToastPlacement placement = PiToastPlacement.top,
    Duration duration = Duration.zero,
  }) => show(
    context,
    content: content,
    type: PiToastType.loading,
    placement: placement,
    duration: duration,
  );

  /// Dismisses a single message by its returned id.
  static void dismiss(String id) => PiToast.dismiss(id);

  /// Dismisses all active messages and toasts.
  static void dismissAll() => PiToast.dismissAll();
}

class _PiToastEntry {
  _PiToastEntry({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.placement,
    required this.remaining,
    required this.closable,
    required this.actionLabel,
    required this.onAction,
  });

  final String id;
  final String title;
  final String? description;
  final PiToastType type;
  final PiToastPlacement placement;
  Duration remaining;
  final bool closable;
  final String? actionLabel;
  final VoidCallback? onAction;

  Timer? timer;
  DateTime? startedAt;
  bool dismissing = false;

  void dispose() {
    timer?.cancel();
    timer = null;
  }
}

class _PiToastCard extends StatefulWidget {
  const _PiToastCard({
    super.key,
    required this.entry,
    required this.onPause,
    required this.onResume,
    required this.onClose,
    required this.onDismissComplete,
  });

  final _PiToastEntry entry;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onClose;
  final VoidCallback onDismissComplete;

  @override
  State<_PiToastCard> createState() => _PiToastCardState();
}

class _PiToastCardState extends State<_PiToastCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curved;
  bool _exitStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: PiMotion.normal,
      reverseDuration: PiMotion.fast,
    );
    _curved = CurvedAnimation(
      parent: _controller,
      curve: PiMotion.easeEnter,
      reverseCurve: PiMotion.easeExit,
    );
    _controller.addStatusListener(_handleStatus);
    _controller.forward();
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && _exitStarted && mounted) {
      widget.onDismissComplete();
    }
  }

  @override
  void didUpdateWidget(_PiToastCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.entry.dismissing && !_exitStarted) {
      _exitStarted = true;
      final PiMotionTokens motion = context.piTheme.motion.resolved(context);
      _controller.reverseDuration = motion.fast;
      _curved.curve = PiMotion.easeEnter;
      _curved.reverseCurve = PiMotion.easeExit;
      if (motion.fast == Duration.zero) {
        widget.onDismissComplete();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatus);
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiMotionTokens motion = theme.motion.resolved(context);
    final _PiToastEntry entry = widget.entry;

    _controller.duration = motion.normal;
    _controller.reverseDuration = motion.fast;
    _curved.curve = PiMotion.easeEnter;
    _curved.reverseCurve = PiMotion.easeExit;

    final (Color accent, PiIconData icon) = switch (entry.type) {
      PiToastType.info => (c.info, PiIcons.info),
      PiToastType.success => (c.success, PiIcons.success),
      PiToastType.warning => (c.warning, PiIcons.circleAlert),
      PiToastType.danger => (c.error, PiIcons.error),
      PiToastType.loading => (c.primary, PiIcons.refresh),
    };

    final Offset slideBegin = switch (entry.placement) {
      PiToastPlacement.top => const Offset(0, -0.25),
      PiToastPlacement.bottom => const Offset(0, 0.25),
      PiToastPlacement.topLeft ||
      PiToastPlacement.bottomLeft => const Offset(-0.18, 0),
      PiToastPlacement.topRight ||
      PiToastPlacement.bottomRight => const Offset(0.18, 0),
    };

    final bool hasDescription =
        entry.description != null && entry.description!.isNotEmpty;

    return SizeTransition(
      sizeFactor: _curved,
      alignment: AlignmentDirectional.topCenter,
      child: FadeTransition(
        opacity: _curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: slideBegin,
            end: Offset.zero,
          ).animate(_curved),
          child: Padding(
            padding: const EdgeInsets.only(bottom: PiSpacing.sm),
            child: IgnorePointer(
              ignoring: entry.dismissing,
              child: MouseRegion(
                onEnter: (_) => widget.onPause(),
                onExit: (_) => widget.onResume(),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 240,
                    maxWidth: PiToastConstants.maxWidth,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(theme.radii.lg),
                      border: Border.all(
                        color: c.borderStrong,
                        width: theme.borders.thin,
                      ),
                      boxShadow: theme.shadows.lg,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: PiSpacing.lg,
                        vertical: PiSpacing.md,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: hasDescription
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.center,
                        children: <Widget>[
                          Padding(
                            padding: EdgeInsets.only(
                              top: hasDescription ? 2 : 0,
                            ),
                            child: entry.type == PiToastType.loading
                                ? PiSpinner(pixelSize: 16, color: accent)
                                : PiIcon(icon, size: 17, color: accent),
                          ),
                          const SizedBox(width: PiSpacing.sm),
                          Flexible(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  entry.title,
                                  textHeightBehavior:
                                      piNormalizedTextHeightBehavior,
                                  style: theme.typography.body.copyWith(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: c.text,
                                  ),
                                ),
                                if (hasDescription) ...<Widget>[
                                  const SizedBox(height: PiSpacing.xs),
                                  Text(
                                    entry.description!,
                                    textHeightBehavior:
                                        piNormalizedTextHeightBehavior,
                                    style: theme.typography.caption.copyWith(
                                      fontSize: 12.5,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                ],
                                if (entry.actionLabel != null) ...<Widget>[
                                  const SizedBox(height: PiSpacing.sm),
                                  PiButton(
                                    label: entry.actionLabel!,
                                    size: PiButtonSize.sm,
                                    variant: PiButtonVariant.secondary,
                                    onPressed: () {
                                      entry.onAction?.call();
                                      widget.onClose();
                                    },
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (entry.closable) ...<Widget>[
                            const SizedBox(width: PiSpacing.sm),
                            MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                                onTap: widget.onClose,
                                child: PiIcon(
                                  PiIcons.close,
                                  size: 14,
                                  color: c.textMuted,
                                  semanticLabel: 'Dismiss notification',
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
