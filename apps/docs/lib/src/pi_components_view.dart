import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

/// Interactive showcase for `fl_pi_base` primitives:
/// [PiButton], [PiBadge], [PiCard], [PiDivider], and [PiText].
class PiComponentsView extends StatefulWidget {
  const PiComponentsView({super.key});

  @override
  State<PiComponentsView> createState() => _PiComponentsViewState();
}

class _PiComponentsViewState extends State<PiComponentsView> {
  int _clickCount = 0;
  bool _isLoading = false;

  void _incrementClicks() {
    setState(() => _clickCount++);
  }

  void _toggleLoading() {
    setState(() => _isLoading = !_isLoading);
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText(
          'fl_pi_base Components',
          variant: PiTextVariant.h1,
        ),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Platform-independent primitives built directly on flutter/widgets.dart with keyboard focus rings, press states, and preset parity.',
          tone: PiTextTone.secondary,
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiButton',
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
              Wrap(
                spacing: PiSpacing.sm,
                runSpacing: PiSpacing.sm,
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
                ],
              ),
              const SizedBox(height: PiSpacing.lg),
              const PiText(
                'Sizes & States',
                variant: PiTextVariant.caption,
                tone: PiTextTone.muted,
              ),
              const SizedBox(height: PiSpacing.sm),
              Wrap(
                spacing: PiSpacing.sm,
                runSpacing: PiSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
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
                    leadingIcon: const PiText('★', variant: PiTextVariant.caption),
                    trailingIcon: const PiText('→', variant: PiTextVariant.caption),
                    onPressed: _incrementClicks,
                  ),
                  PiButton(
                    label: _isLoading ? 'Saving...' : 'Toggle Loading',
                    loading: _isLoading,
                    onPressed: _toggleLoading,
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
            children: <Widget>[
              const PiText(
                'Try pressing Tab + Space/Enter to verify keyboard focus ring.',
                variant: PiTextVariant.caption,
                tone: PiTextTone.muted,
              ),
              PiButton(
                label: _isLoading ? 'Stop Loading' : 'Preview Spinner',
                size: PiButtonSize.sm,
                variant: PiButtonVariant.outline,
                onPressed: _toggleLoading,
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        const PiCard(
          title: 'PiBadge',
          body: Wrap(
            spacing: PiSpacing.sm,
            runSpacing: PiSpacing.sm,
            children: <Widget>[
              PiBadge(label: 'Default', variant: PiBadgeVariant.standard),
              PiBadge(label: 'Primary', variant: PiBadgeVariant.primary),
              PiBadge(
                label: 'Success',
                variant: PiBadgeVariant.success,
                showDot: true,
              ),
              PiBadge(
                label: 'Warning',
                variant: PiBadgeVariant.warning,
                showDot: true,
              ),
              PiBadge(
                label: 'Danger',
                variant: PiBadgeVariant.danger,
                showDot: true,
              ),
              PiBadge(label: 'Outline', variant: PiBadgeVariant.outline),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiCard Slots',
          extra: PiBadge(
            label: theme.isPixel ? 'Pixel Frame' : 'Modern Surface',
            variant: PiBadgeVariant.success,
          ),
          elevated: true,
          body: const PiText(
            'Cards automatically switch between rounded hairline borders with soft shadows (Modern) and sharp 0px edges with 2px strokes and hard offset shadows (Pixel).',
          ),
          footer: Row(
            mainAxisAlignment: MainAxisAlignment.end,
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
        const SizedBox(height: PiSpacing.xl),
        const PiCard(
          title: 'PiDivider',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PiDivider(),
              SizedBox(height: PiSpacing.md),
              PiDivider(label: 'Centered Label'),
              SizedBox(height: PiSpacing.md),
              PiDivider(
                label: 'Start Label',
                labelAlignment: PiDividerLabelAlignment.start,
              ),
              SizedBox(height: PiSpacing.md),
              Row(
                children: <Widget>[
                  PiText('Tokens'),
                  SizedBox(width: PiSpacing.md),
                  PiDivider(orientation: PiDividerOrientation.vertical),
                  SizedBox(width: PiSpacing.md),
                  PiText('Primitives'),
                  SizedBox(width: PiSpacing.md),
                  PiDivider(orientation: PiDividerOrientation.vertical),
                  SizedBox(width: PiSpacing.md),
                  PiText('Presets'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
