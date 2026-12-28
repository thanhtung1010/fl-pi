import 'dart:async';

import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

import 'pi_demo_box.dart';
import 'pi_docs_constants.dart';

// ── Feedback (7): Alert, Toast, Dialog, Drawer, Progress, Popconfirm, Skeleton

class PiAlertPage extends StatelessWidget {
  const PiAlertPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PiDocsPageHeader(page: PiDocsPage.alert),
        PiDemoBox(
          title: 'Semantic Banners & Closable Alerts',
          code: '''const PiSpace(
  direction: Axis.vertical,
  gap: 3,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: <Widget>[
    PiAlert(type: PiAlertType.info, title: 'Workspace Synced', description: 'All 10 packages share the root Dart Pub Workspace.'),
    PiAlert(type: PiAlertType.success, title: 'Parity Verified', description: 'Tokens, presets, and keyboard interactions match @ng-pi.', closable: true),
    PiAlert(type: PiAlertType.warning, title: 'Density Changed', description: 'Control heights scale across 32px, 40px, and 48px.', closable: true),
    PiAlert(type: PiAlertType.danger, title: 'Connection Timeout', description: 'Retry upstream sync when network returns.', closable: true),
  ],
)''',
          child: PiSpace(
            direction: Axis.vertical,
            gap: 3,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PiAlert(
                type: PiAlertType.info,
                title: 'Workspace Synced',
                description:
                    'All 10 packages share the root Dart Pub Workspace.',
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
      ],
    );
  }
}

class PiToastPage extends StatefulWidget {
  const PiToastPage({super.key});

  @override
  State<PiToastPage> createState() => _PiToastPageState();
}

class _PiToastPageState extends State<PiToastPage> {
  String _lastAction = 'Ready';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.toast),
        PiDemoBox(
          title: 'PiToast & PiNotification Queue (Hover to Pause)',
          extra: PiSpace(
            gap: 2,
            children: <Widget>[
              PiBadge(label: _lastAction, variant: PiBadgeVariant.outline),
              const PiButton(
                label: 'Clear All',
                size: PiButtonSize.sm,
                variant: PiButtonVariant.ghost,
                onPressed: PiToast.dismissAll,
              ),
            ],
          ),
          code: '''PiToast.success(context, 'Build succeeded with 0 warnings');

PiNotification.show(
  context,
  title: 'Deployment Ready',
  description: 'Bundle compiled cleanly.',
  type: PiToastType.info,
  actionLabel: 'Inspect',
  onAction: () {},
);''',
          child: PiSpace(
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
                      setState(() => _lastAction = 'Notification tapped'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiDialogPage extends StatefulWidget {
  const PiDialogPage({super.key});

  @override
  State<PiDialogPage> createState() => _PiDialogPageState();
}

class _PiDialogPageState extends State<PiDialogPage> {
  String _status = 'Closed';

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
                () => _status =
                    danger ? 'Confirmed danger modal' : 'Published v0.1.0',
              );
              PiToast.success(
                context,
                danger ? 'Workspace item deleted' : 'Release v0.1.0 published',
              );
            },
            body: PiText(
              danger
                  ? 'This action removes all custom theme overrides. Press Escape or click outside to cancel.'
                  : 'All 10 packages passed static analysis and widget tests across Modern and Pixel presets.',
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
        const PiDocsPageHeader(page: PiDocsPage.dialog),
        PiDemoBox(
          title: 'PiModal & showPiConfirmDialog',
          extra: PiBadge(label: _status, variant: PiBadgeVariant.outline),
          code: '''showPiDialog<bool>(
  context: context,
  builder: (BuildContext dialogContext) => PiModal(
    title: 'Publish fl-pi v0.1.0',
    confirmText: 'Publish',
    onCancel: () => Navigator.of(dialogContext).pop(false),
    onConfirm: () => Navigator.of(dialogContext).pop(true),
    body: const PiText('All packages passed analysis and widget tests.'),
  ),
);''',
          child: PiSpace(
            wrap: true,
            gap: 2,
            children: <Widget>[
              PiButton(
                label: 'Open Standard Modal',
                onPressed: () => _openModal(danger: false),
              ),
              PiButton(
                label: 'Open Danger Modal',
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
                        'Opened via showPiConfirmDialog() with Escape dismissal.',
                      ),
                    ).then((bool? confirmed) {
                      if (mounted && confirmed == true) {
                        setState(() => _status = 'Confirm helper accepted');
                        PiToast.success(context, 'Sync confirmed');
                      }
                    }),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiDrawerPage extends StatelessWidget {
  const PiDrawerPage({super.key});

  void _open(BuildContext context, PiDrawerPlacement placement) {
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
        const PiDocsPageHeader(page: PiDocsPage.drawer),
        PiDemoBox(
          title: 'Multi-Edge Drawers (Left, Right, Top, Bottom)',
          code: '''showPiDrawer<void>(
  context: context,
  placement: PiDrawerPlacement.right,
  builder: (BuildContext drawerContext) => PiDrawer(
    title: 'Inspector Panel',
    placement: PiDrawerPlacement.right,
    extent: 360,
    onClose: () => Navigator.of(drawerContext).pop(),
    body: const PiText('Drawer body content'),
  ),
);''',
          child: PiSpace(
            wrap: true,
            gap: 2,
            children: <Widget>[
              for (final PiDrawerPlacement placement
                  in PiDrawerPlacement.values)
                PiButton(
                  label:
                      'Open ${placement.name[0].toUpperCase()}${placement.name.substring(1)}',
                  variant: PiButtonVariant.outline,
                  onPressed: () => _open(context, placement),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiProgressPage extends StatefulWidget {
  const PiProgressPage({super.key});

  @override
  State<PiProgressPage> createState() => _PiProgressPageState();
}

class _PiProgressPageState extends State<PiProgressPage> {
  double _progress = 68;
  bool _indeterminate = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.progress),
        PiDemoBox(
          title: 'Linear & Circular Progress',
          extra: PiSpace(
            wrap: true,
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
          code: '''Column(
  children: <Widget>[
    PiProgress(label: 'Workspace Coverage', percent: _progress, indeterminate: _indeterminate),
    const SizedBox(height: 16),
    PiProgress(type: PiProgressType.circular, percent: _progress, indeterminate: _indeterminate),
  ],
)''',
          child: Column(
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

class PiPopconfirmPage extends StatefulWidget {
  const PiPopconfirmPage({super.key});

  @override
  State<PiPopconfirmPage> createState() => _PiPopconfirmPageState();
}

class _PiPopconfirmPageState extends State<PiPopconfirmPage> {
  String _result = 'Waiting';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.popconfirm),
        PiDemoBox(
          title: 'Anchored Confirmation Popover',
          extra: PiBadge(label: _result, variant: PiBadgeVariant.outline),
          code: '''PiPopconfirm(
  title: 'Reset all counters?',
  description: 'This confirmation anchors cleanly to the trigger button.',
  danger: true,
  onConfirm: () => PiToast.info(context, 'Confirmed'),
  child: PiButton(
    label: 'Reset Counters',
    variant: PiButtonVariant.danger,
    leadingIcon: const PiIcon(PiIcons.circleAlert),
    onPressed: () {},
  ),
)''',
          child: PiSpace(
            wrap: true,
            gap: 3,
            children: <Widget>[
              PiPopconfirm(
                title: 'Reset all counters?',
                description:
                    'This confirmation anchors cleanly to the button.',
                danger: true,
                onConfirm: () {
                  setState(() => _result = 'Confirmed destructive action');
                  PiToast.info(context, 'Popconfirm confirmed');
                },
                onCancel: () => setState(() => _result = 'Cancelled'),
                child: PiButton(
                  label: 'Delete Item',
                  variant: PiButtonVariant.danger,
                  leadingIcon: const PiIcon(PiIcons.trash),
                  onPressed: () {},
                ),
              ),
              PiPopconfirm(
                title: 'Publish draft release?',
                description: 'All consumers will receive the new token bundle.',
                onConfirm: () {
                  setState(() => _result = 'Published draft');
                  PiToast.success(context, 'Draft published');
                },
                child: PiButton(
                  label: 'Publish Draft',
                  variant: PiButtonVariant.outline,
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiSkeletonPage extends StatefulWidget {
  const PiSkeletonPage({super.key});

  @override
  State<PiSkeletonPage> createState() => _PiSkeletonPageState();
}

class _PiSkeletonPageState extends State<PiSkeletonPage> {
  bool _loading = true;
  bool _spinnerOverlay = false;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.skeleton),
        PiDemoBox(
          title: 'Shimmer Skeleton & PiSpinner Overlay',
          extra: PiSpace(
            gap: 2,
            children: <Widget>[
              PiSwitch(
                checked: _loading,
                size: PiSwitchSize.sm,
                label: 'Skeleton',
                onChanged: (bool v) => setState(() => _loading = v),
              ),
              PiSwitch(
                checked: _spinnerOverlay,
                size: PiSwitchSize.sm,
                label: 'Spinner Overlay',
                onChanged: (bool v) => setState(() => _spinnerOverlay = v),
              ),
            ],
          ),
          code: '''PiSkeleton.paragraph(
  loading: _loading,
  rows: 3,
  showAvatar: true,
  showTitle: true,
  child: const PiAlert(
    type: PiAlertType.success,
    title: 'Content Loaded',
    description: 'Shimmer placeholder smoothly reveals loaded content.',
  ),
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const PiSpace(
                wrap: true,
                gap: 3,
                children: <Widget>[
                  PiSkeleton.avatar(size: 36),
                  PiSkeleton.button(width: 96, height: 32),
                  PiSkeleton.input(width: 180, height: 32),
                  PiSpinner(size: PiSpinnerSize.sm, tip: 'SM'),
                  PiSpinner(size: PiSpinnerSize.md, tip: 'MD'),
                ],
              ),
              const SizedBox(height: PiSpacing.lg),
              PiSkeleton.paragraph(
                loading: _loading,
                rows: 3,
                showAvatar: true,
                showTitle: true,
                child: const PiAlert(
                  type: PiAlertType.success,
                  title: 'Content Loaded',
                  description:
                      'Toggle "Skeleton" back on to preview the RepaintBoundary-isolated shimmer placeholder.',
                ),
              ),
              const SizedBox(height: PiSpacing.lg),
              PiSpinner(
                loading: _spinnerOverlay,
                tip: 'Refreshing records...',
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colors.surface,
                    borderRadius: BorderRadius.circular(theme.radii.md),
                    border: Border.all(
                      color: theme.colors.border,
                      width: theme.borders.thin,
                    ),
                  ),
                  child: const PiText(
                    'Toggle "Spinner Overlay" above to wrap this surface with a translucent loading scrim.',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Geo (2): Address Picker (VN), Geo Picker ─────────────────────────────────

class PiAddressPickerPage extends StatefulWidget {
  const PiAddressPickerPage({super.key});

  @override
  State<PiAddressPickerPage> createState() => _PiAddressPickerPageState();
}

class _PiAddressPickerPageState extends State<PiAddressPickerPage> {
  PiGeoLocale _locale = PiGeoLocale.vi;
  PiAddressValue _address = const PiAddressValue(
    provinceCode: '79',
    provinceName: 'Thành phố Hồ Chí Minh',
    wardCode: '26734',
    wardName: 'Phường Sài Gòn',
    street: '45 Lê Lợi',
  );
  List<String> _cascaderPath = <String>['79', '760', '26734'];

  List<PiCascaderOption> get _legacyOptions => piVnOldProvinces
      .map(
        (PiVnOldProvince p) => PiCascaderOption(
          value: p.code,
          label: p.name,
          children: p.districts
              .map(
                (PiVnOldDistrict d) => PiCascaderOption(
                  value: d.code,
                  label: d.name,
                  children: d.wards
                      .map(
                        (PiVnOldWard w) => PiCascaderOption(
                          value: w.code,
                          label: w.name,
                        ),
                      )
                      .toList(growable: false),
                ),
              )
              .toList(growable: false),
        ),
      )
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final PiVnAddressMapping? mapping = _cascaderPath.length == 3
        ? findPiVnMapping(
            oldProvinceCode: _cascaderPath[0],
            oldDistrictCode: _cascaderPath[1],
            oldWardCode: _cascaderPath[2],
          )
        : null;
    final PiVnProvince? mappedProv =
        mapping != null ? findPiVnProvince(mapping.newProvinceCode) : null;
    final PiVnWard? mappedWard = mapping != null && mappedProv != null
        ? mappedProv.wards
            .where((PiVnWard w) => w.code == mapping.newWardCode)
            .cast<PiVnWard?>()
            .firstOrNull
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.addressPicker),
        PiDemoBox(
          title: 'PiAddressPicker (Vietnam Post-2025 2-Tier)',
          extra: PiRadioGroup<PiGeoLocale>(
            style: PiRadioGroupStyle.button,
            value: _locale,
            onChanged: (PiGeoLocale v) => setState(() => _locale = v),
            options: const <PiRadioOption<PiGeoLocale>>[
              PiRadioOption<PiGeoLocale>(value: PiGeoLocale.vi, label: 'VI'),
              PiRadioOption<PiGeoLocale>(value: PiGeoLocale.en, label: 'EN'),
            ],
          ),
          code: '''PiAddressPicker(
  value: _address,
  locale: PiGeoLocale.${_locale.name},
  onChanged: (PiAddressValue next) => setState(() => _address = next),
)''',
          child: PiAddressPicker(
            value: _address,
            locale: _locale,
            onChanged: (PiAddressValue next) => setState(() => _address = next),
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiDemoBox(
          title: 'PiVnAddressConverter & PiCascader (Legacy 3-Tier → 2-Tier)',
          code: '''PiVnAddressConverter(
  locale: PiGeoLocale.${_locale.name},
  onConverted: (PiAddressValue converted) => setState(() => _address = converted),
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PiVnAddressConverter(
                locale: _locale,
                onConverted: (PiAddressValue converted) {
                  setState(() {
                    _address = _address.copyWith(
                      provinceCode: converted.provinceCode,
                      provinceName: converted.provinceName,
                      wardCode: converted.wardCode,
                      wardName: converted.wardName,
                    );
                  });
                  PiToast.success(context, 'Converted to 2-tier address');
                },
              ),
              const SizedBox(height: PiSpacing.lg),
              const PiDivider(label: 'PiCascader (3-Tier Hierarchy)'),
              const SizedBox(height: PiSpacing.md),
              PiCascader(
                label: 'Old Province / District / Ward',
                options: _legacyOptions,
                valuePath: _cascaderPath,
                allowClear: true,
                onChanged: (List<String> next) =>
                    setState(() => _cascaderPath = next),
              ),
              if (mappedProv != null && mappedWard != null) ...<Widget>[
                const SizedBox(height: PiSpacing.md),
                PiAlert(
                  type: PiAlertType.info,
                  title:
                      'Mapped 2-Tier Unit: ${mappedWard.name}, ${mappedProv.name}',
                  description: mapping?.note ??
                      'Retained administrative boundary (${mappedProv.code}/${mappedWard.code}).',
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class PiGeoPickerPage extends StatefulWidget {
  const PiGeoPickerPage({super.key});

  @override
  State<PiGeoPickerPage> createState() => _PiGeoPickerPageState();
}

class _PiGeoPickerPageState extends State<PiGeoPickerPage> {
  PiGeoLocale _locale = PiGeoLocale.vi;
  PiGeoCoordinate _coordinate = const PiGeoCoordinate(
    latitude: 10.7769,
    longitude: 106.7009,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.geoPicker),
        PiDemoBox(
          title: 'Interactive Vietnam Coordinate Picker',
          extra: PiRadioGroup<PiGeoLocale>(
            style: PiRadioGroupStyle.button,
            value: _locale,
            onChanged: (PiGeoLocale v) => setState(() => _locale = v),
            options: const <PiRadioOption<PiGeoLocale>>[
              PiRadioOption<PiGeoLocale>(value: PiGeoLocale.vi, label: 'VI'),
              PiRadioOption<PiGeoLocale>(value: PiGeoLocale.en, label: 'EN'),
            ],
          ),
          code: '''PiGeoPicker(
  coordinate: _coordinate,
  locale: PiGeoLocale.${_locale.name},
  onCoordinateChanged: (PiGeoCoordinate next) => setState(() => _coordinate = next),
)''',
          child: PiGeoPicker(
            coordinate: _coordinate,
            locale: _locale,
            onCoordinateChanged: (PiGeoCoordinate next) =>
                setState(() => _coordinate = next),
          ),
        ),
      ],
    );
  }
}
