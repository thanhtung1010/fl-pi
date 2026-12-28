import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

/// Interactive showcase for `fl_pi_base` primitives:
/// [PiButton], [PiIcon], [PiSpinner], [PiSkeleton], [PiOverlay], [PiSpace],
/// [PiFlex], [PiBadge], [PiCard], [PiDivider], and [PiText].
class PiComponentsView extends StatefulWidget {
  const PiComponentsView({super.key});

  @override
  State<PiComponentsView> createState() => _PiComponentsViewState();
}

class _PiComponentsViewState extends State<PiComponentsView> {
  int _clickCount = 0;
  bool _isLoading = false;
  bool _spinnerOverlayLoading = false;
  bool _skeletonLoading = true;
  bool _portalOpen = false;

  void _incrementClicks() => setState(() => _clickCount++);

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText(
          'fl_pi_base Primitives',
          variant: PiTextVariant.h1,
        ),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Platform-independent primitives built directly on flutter/widgets.dart with tactile micro-interactions, vector icons, shimmer skeletons, and anchored overlays.',
          tone: PiTextTone.secondary,
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiButton & Tactile Micro-Interactions',
          extra: PiBadge(
            label: 'Clicks: $_clickCount',
            variant: PiBadgeVariant.primary,
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const PiText(
                'Variants',
                variant: PiTextVariant.caption,
                tone: PiTextTone.muted,
              ),
              const SizedBox(height: PiSpacing.sm),
              PiSpace(
                wrap: true,
                gap: 2,
                children: <Widget>[
                  PiButton(
                    label: 'Primary',
                    variant: PiButtonVariant.primary,
                    onPressed: _incrementClicks,
                  ),
                  PiButton(
                    label: 'Secondary',
                    variant: PiButtonVariant.secondary,
                    onPressed: _incrementClicks,
                  ),
                  PiButton(
                    label: 'Outline',
                    variant: PiButtonVariant.outline,
                    onPressed: _incrementClicks,
                  ),
                  PiButton(
                    label: 'Ghost',
                    variant: PiButtonVariant.ghost,
                    onPressed: _incrementClicks,
                  ),
                  PiButton(
                    label: 'Danger',
                    variant: PiButtonVariant.danger,
                    onPressed: _incrementClicks,
                  ),
                  PiButton(
                    label: 'Dashed',
                    variant: PiButtonVariant.dashed,
                    onPressed: _incrementClicks,
                  ),
                  PiButton(
                    label: 'Link',
                    variant: PiButtonVariant.link,
                    onPressed: _incrementClicks,
                  ),
                  PiButton(
                    label: 'Outline Danger',
                    variant: PiButtonVariant.outline,
                    danger: true,
                    onPressed: _incrementClicks,
                  ),
                  PiButton(
                    label: 'Primary Ghost',
                    variant: PiButtonVariant.primary,
                    ghost: true,
                    onPressed: _incrementClicks,
                  ),
                ],
              ),
              const SizedBox(height: PiSpacing.lg),
              const PiText(
                'Sizes, Shapes, Icons & States',
                variant: PiTextVariant.caption,
                tone: PiTextTone.muted,
              ),
              const SizedBox(height: PiSpacing.sm),
              PiSpace(
                wrap: true,
                gap: 2,
                children: <Widget>[
                  PiButton(
                    label: 'Small',
                    size: PiButtonSize.sm,
                    onPressed: _incrementClicks,
                  ),
                  PiButton(
                    label: 'Medium',
                    size: PiButtonSize.md,
                    onPressed: _incrementClicks,
                  ),
                  PiButton(
                    label: 'Large',
                    size: PiButtonSize.lg,
                    onPressed: _incrementClicks,
                  ),
                  PiButton(
                    label: 'With Icons',
                    variant: PiButtonVariant.outline,
                    leadingIcon: const PiIcon(PiIcons.sparkles),
                    trailingIcon: const PiIcon(PiIcons.arrowRight),
                    onPressed: _incrementClicks,
                  ),
                  PiButton(
                    label: 'Pill',
                    shape: PiButtonShape.round,
                    variant: PiButtonVariant.secondary,
                    onPressed: _incrementClicks,
                  ),
                  PiButton(
                    shape: PiButtonShape.circle,
                    variant: PiButtonVariant.outline,
                    leadingIcon: const PiIcon(PiIcons.plus),
                    semanticLabel: 'Add',
                    onPressed: _incrementClicks,
                  ),
                  PiButton(
                    label: _isLoading ? 'Saving...' : 'Toggle Loading',
                    loading: _isLoading,
                    onPressed: () => setState(() => _isLoading = !_isLoading),
                  ),
                  const PiButton(
                    label: 'Disabled',
                    disabled: true,
                  ),
                ],
              ),
            ],
          ),
          footer: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              const Expanded(
                child: PiText(
                  'Modern scales gently on press; Pixel shifts 2px into its hard shadow.',
                  variant: PiTextVariant.caption,
                  tone: PiTextTone.muted,
                ),
              ),
              PiButton(
                label: _isLoading ? 'Stop Loading' : 'Preview Spinner',
                size: PiButtonSize.sm,
                variant: PiButtonVariant.outline,
                onPressed: () => setState(() => _isLoading = !_isLoading),
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiSpinner & PiSkeleton',
          extra: PiSpace(
            gap: 2,
            children: <Widget>[
              PiSwitch(
                checked: _spinnerOverlayLoading,
                size: PiSwitchSize.sm,
                label: 'Overlay',
                onChanged: (bool v) =>
                    setState(() => _spinnerOverlayLoading = v),
              ),
              PiSwitch(
                checked: _skeletonLoading,
                size: PiSwitchSize.sm,
                label: 'Skeleton',
                onChanged: (bool v) => setState(() => _skeletonLoading = v),
              ),
            ],
          ),
          body: PiFlex(
            direction: Axis.vertical,
            gap: 4,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const PiSpace(
                gap: 6,
                children: <Widget>[
                  PiSpinner(size: PiSpinnerSize.sm, tip: 'SM'),
                  PiSpinner(size: PiSpinnerSize.md, tip: 'MD'),
                  PiSpinner(size: PiSpinnerSize.lg, tip: 'LG'),
                ],
              ),
              PiSpinner(
                loading: _spinnerOverlayLoading,
                tip: 'Refreshing records...',
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colors.bgSubtle,
                    borderRadius: BorderRadius.circular(theme.radii.md),
                    border: Border.all(
                      color: theme.colors.border,
                      width: theme.borders.thin,
                    ),
                  ),
                  child: const PiText(
                    'Toggle "Overlay" above to wrap this surface with a translucent loading scrim.',
                  ),
                ),
              ),
              const PiDivider(label: 'Shimmer Skeleton', variant: PiDividerVariant.dashed),
              const PiSpace(
                wrap: true,
                gap: 3,
                children: <Widget>[
                  PiSkeleton.avatar(size: 36),
                  PiSkeleton.button(width: 96, height: 32),
                  PiSkeleton.input(width: 180, height: 32),
                ],
              ),
              PiSkeleton.paragraph(
                loading: _skeletonLoading,
                rows: 3,
                showAvatar: true,
                showTitle: true,
                child: const PiAlert(
                  type: PiAlertType.success,
                  title: 'Content Loaded',
                  description:
                      'Toggle "Skeleton" back on to preview the animated shimmer placeholder.',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiOverlay / PiPortal & PiBadge',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PiPortal(
                open: _portalOpen,
                onDismiss: () => setState(() => _portalOpen = false),
                placement: PiOverlayPlacement.bottomStart,
                overlayBuilder: (
                  BuildContext overlayContext,
                  PiOverlayPlacement resolved,
                ) {
                  final PiTheme t = overlayContext.piTheme;
                  return Container(
                    width: 260,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: t.colors.surface,
                      borderRadius: BorderRadius.circular(t.radii.lg),
                      border: Border.all(
                        color: t.colors.borderStrong,
                        width: t.borders.thin,
                      ),
                      boxShadow: t.shadows.lg,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const PiText(
                          'Anchored PiPortal',
                          fontWeight: FontWeight.w600,
                        ),
                        const SizedBox(height: 4),
                        PiText(
                          'Auto-flips & clamps within viewport. Press Escape or click outside to dismiss. Resolved: ${resolved.name}.',
                          variant: PiTextVariant.caption,
                          tone: PiTextTone.secondary,
                        ),
                      ],
                    ),
                  );
                },
                child: PiButton(
                  label: _portalOpen ? 'Close PiPortal' : 'Open PiPortal',
                  leadingIcon: const PiIcon(PiIcons.layers),
                  variant: PiButtonVariant.outline,
                  onPressed: () => setState(() => _portalOpen = !_portalOpen),
                ),
              ),
              const SizedBox(height: PiSpacing.lg),
              const PiDivider(label: 'Semantic Badges'),
              const SizedBox(height: PiSpacing.md),
              PiSpace(
                wrap: true,
                gap: 2,
                children: <Widget>[
                  const PiBadge(label: 'Default', variant: PiBadgeVariant.standard),
                  const PiBadge(label: 'Primary', variant: PiBadgeVariant.primary),
                  const PiBadge(
                    label: 'Success',
                    variant: PiBadgeVariant.success,
                    showDot: true,
                  ),
                  const PiBadge(
                    label: 'Warning',
                    variant: PiBadgeVariant.warning,
                    showDot: true,
                  ),
                  const PiBadge(
                    label: 'Danger',
                    variant: PiBadgeVariant.danger,
                    showDot: true,
                  ),
                  const PiBadge(label: 'Outline', variant: PiBadgeVariant.outline),
                  PiBadge(
                    count: 5,
                    variant: PiBadgeVariant.danger,
                    child: PiButton(
                      label: 'Inbox',
                      size: PiButtonSize.sm,
                      variant: PiButtonVariant.outline,
                      onPressed: _incrementClicks,
                    ),
                  ),
                  PiBadge(
                    count: 128,
                    overflowCount: 99,
                    variant: PiBadgeVariant.primary,
                    child: PiButton(
                      label: 'Alerts',
                      size: PiButtonSize.sm,
                      variant: PiButtonVariant.outline,
                      onPressed: _incrementClicks,
                    ),
                  ),
                  PiBadge(
                    dotOnly: true,
                    variant: PiBadgeVariant.success,
                    child: PiButton(
                      label: 'Live',
                      size: PiButtonSize.sm,
                      variant: PiButtonVariant.outline,
                      onPressed: _incrementClicks,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: PiSpacing.lg),
              const PiDivider(
                label: 'Dividers & SpaceCompact',
                variant: PiDividerVariant.dotted,
              ),
              const SizedBox(height: PiSpacing.md),
              PiSpace(
                wrap: true,
                gap: 4,
                children: <Widget>[
                  PiSpaceCompact(
                    children: <Widget>[
                      PiButton(
                        label: 'Left',
                        size: PiButtonSize.sm,
                        variant: PiButtonVariant.ghost,
                        onPressed: _incrementClicks,
                      ),
                      const PiDivider(
                        orientation: PiDividerOrientation.vertical,
                        verticalLength: 24,
                      ),
                      PiButton(
                        label: 'Middle',
                        size: PiButtonSize.sm,
                        variant: PiButtonVariant.ghost,
                        onPressed: _incrementClicks,
                      ),
                      const PiDivider(
                        orientation: PiDividerOrientation.vertical,
                        verticalLength: 24,
                      ),
                      PiButton(
                        label: 'Right',
                        size: PiButtonSize.sm,
                        variant: PiButtonVariant.ghost,
                        onPressed: _incrementClicks,
                      ),
                    ],
                  ),
                  const PiSpace(
                    gap: 2,
                    split: PiDivider(
                      orientation: PiDividerOrientation.vertical,
                      verticalLength: 14,
                    ),
                    children: <Widget>[
                      PiText('Tokens', variant: PiTextVariant.s3),
                      PiText('Primitives', variant: PiTextVariant.s3),
                      PiText('Themes', variant: PiTextVariant.s3),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiCard Slots (Hoverable)',
          extra: PiBadge(
            label: theme.isPixel ? 'Pixel Frame' : 'Modern Surface',
            variant: PiBadgeVariant.success,
          ),
          elevated: true,
          hoverable: true,
          body: const PiText(
            'Cards automatically switch between rounded hairline borders with soft shadows (Modern) and sharp 0px edges with 2px strokes and hard offset shadows (Pixel).',
          ),
          footer: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              PiButton(
                label: 'Cancel',
                size: PiButtonSize.sm,
                variant: PiButtonVariant.ghost,
                onPressed: _incrementClicks,
              ),
              const SizedBox(width: PiSpacing.sm),
              PiButton(
                label: 'Confirm',
                size: PiButtonSize.sm,
                onPressed: _incrementClicks,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
