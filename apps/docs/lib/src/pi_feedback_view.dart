import 'dart:async';

import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

/// Live interactive showcase for `fl_pi_feedback`.
class PiFeedbackView extends StatefulWidget {
  const PiFeedbackView({super.key});

  @override
  State<PiFeedbackView> createState() => _PiFeedbackViewState();
}

class _PiFeedbackViewState extends State<PiFeedbackView> {
  double _progress = 68;
  bool _indeterminate = false;
  String _lastFeedback = 'Ready';

  void _openModal({required bool danger}) {
    unawaited(
      showPiDialog<bool>(
        context: context,
        builder: (BuildContext dialogContext) {
          return PiModal(
            title: danger ? 'Delete Workspace Tokens?' : 'Publish fl-pi v0.1.0',
            danger: danger,
            confirmText: danger ? 'Delete' : 'Publish',
            onCancel: () => Navigator.of(dialogContext).pop(false),
            onConfirm: () {
              Navigator.of(dialogContext).pop(true);
              setState(
                () => _lastFeedback =
                    danger ? 'Confirmed destructive modal' : 'Published v0.1.0',
              );
              PiToast.success(
                context,
                danger ? 'Workspace item deleted' : 'Release v0.1.0 published',
              );
            },
            body: PiText(
              danger
                  ? 'This action removes all custom theme overrides. Press Escape or click outside to cancel.'
                  : 'All 6 packages passed static analysis and widget tests across Modern and Pixel presets.',
            ),
          );
        },
      ),
    );
  }

  void _openDrawer(PiDrawerPlacement placement) {
    unawaited(
      showPiDrawer<void>(
        context: context,
        placement: placement,
        builder: (BuildContext drawerContext) {
          return PiDrawer(
            title: 'Drawer (${placement.name.toUpperCase()})',
            placement: placement,
            extent: placement == PiDrawerPlacement.top ||
                    placement == PiDrawerPlacement.bottom
                ? 260
                : 360,
            onClose: () => Navigator.of(drawerContext).pop(),
            body: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                PiText(
                  'Slide-in panel supporting left, right, top, and bottom placements with backdrop scrim and Escape dismissal.',
                ),
                SizedBox(height: PiSpacing.lg),
                PiInput(
                  label: 'Quick Filter',
                  placeholder: 'Type to filter...',
                  prefixIcon: PiIcons.search,
                ),
              ],
            ),
            footer: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                PiButton(
                  label: 'Close',
                  size: PiButtonSize.sm,
                  variant: PiButtonVariant.outline,
                  onPressed: () => Navigator.of(drawerContext).pop(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText('fl_pi_feedback', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Alerts, imperative toast & notification queues with pause-on-hover, accessible dialogs, multi-edge drawers, progress indicators, and popconfirms.',
          tone: PiTextTone.secondary,
        ),
        const SizedBox(height: PiSpacing.xl),
        const PiCard(
          title: 'PiAlert',
          body: PiSpace(
            direction: Axis.vertical,
            gap: 3,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PiAlert(
                type: PiAlertType.info,
                title: 'Workspace Synced',
                description: 'All 6 packages share the root Dart Pub Workspace.',
              ),
              PiAlert(
                type: PiAlertType.success,
                title: 'Parity Verified',
                description:
                    'Tokens, presets, and keyboard interactions match @ng-pi.',
                closable: true,
              ),
              PiAlert(
                type: PiAlertType.warning,
                title: 'Density Changed',
                description:
                    'Control heights scale cleanly across 32px (Compact), 40px (Default), and 48px (Comfortable).',
                closable: true,
              ),
              PiAlert(
                type: PiAlertType.danger,
                title: 'Connection Timeout',
                description: 'Retry the upstream sync when network returns.',
                closable: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiToast & PiNotification Queue (Hover to Pause)',
          extra: const PiButton(
            label: 'Clear All',
            size: PiButtonSize.sm,
            variant: PiButtonVariant.ghost,
            onPressed: PiToast.dismissAll,
          ),
          body: PiSpace(
            wrap: true,
            gap: 2,
            children: <Widget>[
              PiButton(
                label: 'Info Toast',
                variant: PiButtonVariant.outline,
                onPressed: () => PiToast.info(
                  context,
                  'Token snapshot copied to clipboard',
                ),
              ),
              PiButton(
                label: 'Success Toast',
                variant: PiButtonVariant.secondary,
                onPressed: () => PiToast.success(
                  context,
                  'Build succeeded with 0 warnings',
                ),
              ),
              PiButton(
                label: 'Warning Toast',
                variant: PiButtonVariant.outline,
                onPressed: () => PiToast.warning(
                  context,
                  'Hover over this toast to pause auto-dismiss',
                ),
              ),
              PiButton(
                label: 'Danger Toast',
                variant: PiButtonVariant.danger,
                onPressed: () => PiToast.danger(
                  context,
                  'Failed to connect to mock server',
                ),
              ),
              PiButton(
                label: 'Loading Toast',
                variant: PiButtonVariant.outline,
                onPressed: () => PiToast.loading(
                  context,
                  'Syncing design tokens...',
                  placement: PiToastPlacement.top,
                ),
              ),
              PiButton(
                label: 'Rich Notification',
                leadingIcon: const PiIcon(PiIcons.bell),
                onPressed: () => PiNotification.show(
                  context,
                  title: 'Deployment Ready',
                  description:
                      'fl_pi_docs bundle compiled cleanly. Stack limit enforces max 4 visible items.',
                  type: PiToastType.info,
                  actionLabel: 'Inspect',
                  onAction: () =>
                      setState(() => _lastFeedback = 'Notification action tapped'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiDialog / PiModal, PiDrawer & PiPopconfirm',
          extra: PiBadge(label: _lastFeedback, variant: PiBadgeVariant.outline),
          body: PiSpace(
            wrap: true,
            gap: 2,
            children: <Widget>[
              PiButton(
                label: 'Open PiDialog',
                onPressed: () => _openModal(danger: false),
              ),
              PiButton(
                label: 'Danger Modal',
                variant: PiButtonVariant.danger,
                onPressed: () => _openModal(danger: true),
              ),
              PiButton(
                label: 'Confirm Helper',
                variant: PiButtonVariant.secondary,
                onPressed: () {
                  unawaited(
                    showPiConfirmDialog(
                      context: context,
                      title: 'Confirm Workspace Sync?',
                      body: const PiText(
                        'Opened via showPiConfirmDialog() helper with Escape dismissal.',
                      ),
                    ).then((bool? confirmed) {
                      if (mounted && confirmed == true) {
                        setState(() => _lastFeedback = 'Confirm helper accepted');
                        PiToast.success(context, 'Sync confirmed');
                      }
                    }),
                  );
                },
              ),
              PiButton(
                label: 'Drawer Left',
                variant: PiButtonVariant.outline,
                onPressed: () => _openDrawer(PiDrawerPlacement.left),
              ),
              PiButton(
                label: 'Drawer Right',
                variant: PiButtonVariant.outline,
                onPressed: () => _openDrawer(PiDrawerPlacement.right),
              ),
              PiButton(
                label: 'Drawer Top',
                variant: PiButtonVariant.outline,
                onPressed: () => _openDrawer(PiDrawerPlacement.top),
              ),
              PiButton(
                label: 'Drawer Bottom',
                variant: PiButtonVariant.outline,
                onPressed: () => _openDrawer(PiDrawerPlacement.bottom),
              ),
              PiPopconfirm(
                title: 'Reset all counters?',
                description: 'This confirmation anchors cleanly to the button.',
                danger: true,
                onConfirm: () {
                  setState(() => _lastFeedback = 'Popconfirm accepted');
                  PiToast.info(context, 'Popconfirm confirmed');
                },
                onCancel: () =>
                    setState(() => _lastFeedback = 'Popconfirm cancelled'),
                child: PiButton(
                  label: 'PiPopconfirm',
                  variant: PiButtonVariant.secondary,
                  leadingIcon: const PiIcon(PiIcons.circleAlert),
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiProgress (Linear & Circular)',
          extra: PiSpace(
            gap: 2,
            children: <Widget>[
              PiSwitch(
                checked: _indeterminate,
                size: PiSwitchSize.sm,
                label: 'Indeterminate',
                onChanged: (bool v) => setState(() => _indeterminate = v),
              ),
              PiButton(
                label: '-10%',
                size: PiButtonSize.sm,
                variant: PiButtonVariant.outline,
                onPressed: () =>
                    setState(() => _progress = (_progress - 10).clamp(0, 100)),
              ),
              PiButton(
                label: '+10%',
                size: PiButtonSize.sm,
                variant: PiButtonVariant.outline,
                onPressed: () =>
                    setState(() => _progress = (_progress + 10).clamp(0, 100)),
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PiProgress(
                label: 'Workspace Coverage',
                percent: _progress,
                indeterminate: _indeterminate,
              ),
              const SizedBox(height: PiSpacing.md),
              PiProgress(
                label: 'Warning Threshold',
                percent: _progress,
                status: PiProgressStatus.warning,
                size: PiProgressSize.lg,
                indeterminate: _indeterminate,
              ),
              const SizedBox(height: PiSpacing.lg),
              PiSpace(
                wrap: true,
                gap: 6,
                children: <Widget>[
                  PiProgress(
                    type: PiProgressType.circular,
                    percent: _progress,
                    indeterminate: _indeterminate,
                  ),
                  const PiProgress(
                    type: PiProgressType.circular,
                    percent: 100,
                    status: PiProgressStatus.success,
                  ),
                  const PiProgress(
                    type: PiProgressType.circular,
                    percent: 42,
                    status: PiProgressStatus.danger,
                    size: PiProgressSize.sm,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
