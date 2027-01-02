import 'dart:async';
import 'dart:convert';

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
                description: 'Control heights scale cleanly across 32px (Compact), 40px (Default), and 48px (Comfortable).',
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
                onPressed: () =>
                    PiToast.info(context, 'Token snapshot copied to clipboard'),
              ),
              PiButton(
                label: 'Success Toast',
                variant: PiButtonVariant.secondary,
                onPressed: () =>
                    PiToast.success(context, 'Build succeeded with 0 warnings'),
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
                onPressed: () =>
                    PiToast.danger(context, 'Failed to connect to mock server'),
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
                label: 'Top PiMessage',
                variant: PiButtonVariant.outline,
                onPressed: () => PiMessage.success(
                  context,
                  'Rendered above sticky header in root Overlay',
                ),
              ),
              PiButton(
                label: 'Rich Notification',
                leadingIcon: const PiIcon(PiIcons.bell),
                onPressed: () => PiNotification.show(
                  context,
                  title: 'Deployment Ready',
                  description: 'fl_pi_docs bundle compiled cleanly. Stack limit enforces max 4 visible items.',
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
  bool _maskClosable = true;

  void _openModal({required bool danger}) {
    unawaited(
      showPiDialog<bool>(
        context: context,
        maskClosable: _maskClosable,
        builder: (BuildContext dialogContext) {
          return PiModal(
            title: danger ? 'Delete Workspace Tokens?' : 'Publish fl-pi v0.1.4',
            danger: danger,
            maskClosable: _maskClosable,
            confirmText: danger ? 'Delete' : 'Publish',
            onCancel: () => Navigator.of(dialogContext).pop(false),
            onConfirm: () {
              Navigator.of(dialogContext).pop(true);
              setState(
                () => _status = danger
                    ? 'Confirmed danger modal'
                    : 'Published v0.1.4',
              );
              PiToast.success(
                context,
                danger ? 'Workspace item deleted' : 'Release v0.1.4 published',
              );
            },
            body: PiText(
              danger
                  ? 'This action removes all custom theme overrides. Press Escape or click outside (when maskClosable is true) to cancel.'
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
          extra: PiSpace(
            gap: 2,
            children: <Widget>[
              PiSwitch(
                checked: _maskClosable,
                size: PiSwitchSize.sm,
                label: 'maskClosable',
                onChanged: (bool v) => setState(() => _maskClosable = v),
              ),
              PiBadge(label: _status, variant: PiBadgeVariant.outline),
            ],
          ),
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
            extent:
                placement == PiDrawerPlacement.top ||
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
                description: 'This confirmation anchors cleanly to the button.',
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
                  description: 'Toggle "Skeleton" back on to preview the RepaintBoundary-isolated shimmer placeholder.',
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

// ── Geo (5): Country Select, Nationality Select, Phone Input, Address,
// ── VN Address Converter

const JsonEncoder _piGeoJsonEncoder = JsonEncoder.withIndent('  ');

class PiCountrySelectPage extends StatefulWidget {
  const PiCountrySelectPage({super.key});

  @override
  State<PiCountrySelectPage> createState() => _PiCountrySelectPageState();
}

class _PiCountrySelectPageState extends State<PiCountrySelectPage> {
  PiGeoLocale _locale = PiGeoLocale.en;
  String? _countryCode = 'VN';
  bool _showFlag = true;
  bool _showDialCode = true;
  bool _clearable = true;

  @override
  Widget build(BuildContext context) {
    final PiCountry? selected = findPiCountryByCode(_countryCode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.countrySelect),
        PiDemoBox(
          title: 'Searchable Country Selector (249 ISO-3166-1 Countries)',
          extra: PiSpace(
            wrap: true,
            gap: 2,
            children: <Widget>[
              PiRadioGroup<PiGeoLocale>(
                style: PiRadioGroupStyle.button,
                value: _locale,
                onChanged: (PiGeoLocale v) => setState(() => _locale = v),
                options: const <PiRadioOption<PiGeoLocale>>[
                  PiRadioOption<PiGeoLocale>(value: PiGeoLocale.vi, label: 'VI'),
                  PiRadioOption<PiGeoLocale>(value: PiGeoLocale.en, label: 'EN'),
                ],
              ),
              PiSwitch(
                checked: _showFlag,
                size: PiSwitchSize.sm,
                label: 'Flag',
                onChanged: (bool v) => setState(() => _showFlag = v),
              ),
              PiSwitch(
                checked: _showDialCode,
                size: PiSwitchSize.sm,
                label: 'Dial Code',
                onChanged: (bool v) => setState(() => _showDialCode = v),
              ),
              PiSwitch(
                checked: _clearable,
                size: PiSwitchSize.sm,
                label: 'Clearable',
                onChanged: (bool v) => setState(() => _clearable = v),
              ),
            ],
          ),
          code: '''PiCountrySelect(
  label: 'Country / Region',
  value: _countryCode,
  locale: PiGeoLocale.${_locale.name},
  preferredCountries: const <String>['VN', 'SG', 'US', 'JP'],
  showFlag: $_showFlag,
  showDialCode: $_showDialCode,
  clearable: $_clearable,
  onChanged: (String? code) => setState(() => _countryCode = code),
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: PiCountrySelect(
                  label: PiGeoStrings.text(_locale, 'countryLabel'),
                  value: _countryCode,
                  locale: _locale,
                  preferredCountries: const <String>['VN', 'SG', 'US', 'JP'],
                  showFlag: _showFlag,
                  showDialCode: _showDialCode,
                  clearable: _clearable,
                  onChanged: (String? code) =>
                      setState(() => _countryCode = code),
                ),
              ),
              const SizedBox(height: PiSpacing.md),
              PiSpace(
                wrap: true,
                gap: 2,
                children: <Widget>[
                  PiBadge(
                    label: selected != null
                        ? '${selected.flag} ${selected.localizedName(_locale)} (${selected.code})'
                        : 'No country selected',
                    variant: selected != null
                        ? PiBadgeVariant.primary
                        : PiBadgeVariant.outline,
                  ),
                  if (selected != null)
                    PiBadge(
                      label: 'Dial: ${selected.dialCode}',
                      variant: PiBadgeVariant.outline,
                    ),
                  PiBadge(
                    label: '${piCountries.length} ISO entries',
                    variant: PiBadgeVariant.outline,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiDemoBox(
          title: 'Validation, Read-Only & Disabled States',
          code: '''PiCountrySelect(
  label: 'Billing Country',
  value: null,
  errorText: 'Country selection is required.',
  onChanged: (_) {},
)''',
          child: Wrap(
            spacing: PiSpacing.lg,
            runSpacing: PiSpacing.lg,
            children: <Widget>[
              SizedBox(
                width: 260,
                child: PiCountrySelect(
                  label: 'Error State',
                  value: null,
                  locale: _locale,
                  errorText: _locale == PiGeoLocale.vi
                      ? 'Vui lòng chọn quốc gia.'
                      : 'Country selection is required.',
                  onChanged: (_) {},
                ),
              ),
              SizedBox(
                width: 260,
                child: PiCountrySelect(
                  label: 'Read-Only',
                  value: 'SG',
                  locale: _locale,
                  readOnly: true,
                  onChanged: (_) {},
                ),
              ),
              SizedBox(
                width: 260,
                child: PiCountrySelect(
                  label: 'Disabled',
                  value: 'JP',
                  locale: _locale,
                  disabled: true,
                  onChanged: (_) {},
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiNationalitySelectPage extends StatefulWidget {
  const PiNationalitySelectPage({super.key});

  @override
  State<PiNationalitySelectPage> createState() =>
      _PiNationalitySelectPageState();
}

class _PiNationalitySelectPageState extends State<PiNationalitySelectPage> {
  PiGeoLocale _locale = PiGeoLocale.en;
  String? _nationalityCode = 'VN';
  bool _useAlpha3 = false;
  bool _clearable = true;

  @override
  Widget build(BuildContext context) {
    final PiCountry? selected = findPiCountryByCode(
      _nationalityCode,
      useAlpha3: _useAlpha3,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.nationalitySelect),
        PiDemoBox(
          title: 'Searchable Nationality & Demonym Selector (EN / VI)',
          extra: PiSpace(
            wrap: true,
            gap: 2,
            children: <Widget>[
              PiRadioGroup<PiGeoLocale>(
                style: PiRadioGroupStyle.button,
                value: _locale,
                onChanged: (PiGeoLocale v) => setState(() => _locale = v),
                options: const <PiRadioOption<PiGeoLocale>>[
                  PiRadioOption<PiGeoLocale>(value: PiGeoLocale.vi, label: 'VI'),
                  PiRadioOption<PiGeoLocale>(value: PiGeoLocale.en, label: 'EN'),
                ],
              ),
              PiSwitch(
                checked: _useAlpha3,
                size: PiSwitchSize.sm,
                label: 'Alpha-3',
                onChanged: (bool next) {
                  final PiCountry? current = findPiCountryByCode(
                    _nationalityCode,
                    useAlpha3: _useAlpha3,
                  );
                  setState(() {
                    _useAlpha3 = next;
                    if (current != null) {
                      _nationalityCode = next
                          ? (current.alpha3 ?? current.code)
                          : current.code;
                    }
                  });
                },
              ),
              PiSwitch(
                checked: _clearable,
                size: PiSwitchSize.sm,
                label: 'Clearable',
                onChanged: (bool v) => setState(() => _clearable = v),
              ),
            ],
          ),
          code: '''PiNationalitySelect(
  label: 'Nationality',
  value: _nationalityCode,
  locale: PiGeoLocale.${_locale.name},
  useAlpha3: $_useAlpha3,
  preferredCountries: const <String>['VN', 'SG', 'US', 'JP'],
  clearable: $_clearable,
  onChanged: (String? code) => setState(() => _nationalityCode = code),
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: PiNationalitySelect(
                  label: PiGeoStrings.text(_locale, 'nationalityLabel'),
                  value: _nationalityCode,
                  locale: _locale,
                  useAlpha3: _useAlpha3,
                  preferredCountries: const <String>['VN', 'SG', 'US', 'JP'],
                  clearable: _clearable,
                  onChanged: (String? code) =>
                      setState(() => _nationalityCode = code),
                ),
              ),
              const SizedBox(height: PiSpacing.md),
              PiSpace(
                wrap: true,
                gap: 2,
                children: <Widget>[
                  PiBadge(
                    label: selected != null
                        ? '${selected.flag} ${selected.localizedNationality(_locale)} (${_nationalityCode ?? ''})'
                        : 'No nationality selected',
                    variant: selected != null
                        ? PiBadgeVariant.primary
                        : PiBadgeVariant.outline,
                  ),
                  PiBadge(
                    label: '${getPiNationalities().length} nationalities',
                    variant: PiBadgeVariant.outline,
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

class PiPhoneInputPage extends StatefulWidget {
  const PiPhoneInputPage({super.key});

  @override
  State<PiPhoneInputPage> createState() => _PiPhoneInputPageState();
}

class _PiPhoneInputPageState extends State<PiPhoneInputPage> {
  PiGeoLocale _locale = PiGeoLocale.vi;
  bool _showFlag = true;
  String? _e164 = '+84901234567';
  PiPhoneValue _meta = parsePiPhoneNumber('0901234567', defaultCountryCode: 'VN');

  void _applyPreset(String raw, String country) {
    final PiPhoneValue parsed = parsePiPhoneNumber(
      raw,
      defaultCountryCode: country,
    );
    setState(() {
      _e164 = parsed.e164;
      _meta = parsed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final String jsonPreview = _piGeoJsonEncoder.convert(_meta.toJson());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.phoneInput),
        PiDemoBox(
          title: 'Offline AsYouType International Phone Input & Live Metadata',
          extra: PiSpace(
            wrap: true,
            gap: 2,
            children: <Widget>[
              PiRadioGroup<PiGeoLocale>(
                style: PiRadioGroupStyle.button,
                value: _locale,
                onChanged: (PiGeoLocale v) => setState(() => _locale = v),
                options: const <PiRadioOption<PiGeoLocale>>[
                  PiRadioOption<PiGeoLocale>(value: PiGeoLocale.vi, label: 'VI'),
                  PiRadioOption<PiGeoLocale>(value: PiGeoLocale.en, label: 'EN'),
                ],
              ),
              PiSwitch(
                checked: _showFlag,
                size: PiSwitchSize.sm,
                label: 'Flag',
                onChanged: (bool v) => setState(() => _showFlag = v),
              ),
            ],
          ),
          code: '''PiPhoneInput(
  label: 'Phone Number',
  value: _e164,
  defaultCountry: 'VN',
  locale: PiGeoLocale.${_locale.name},
  showFlag: $_showFlag,
  allowClear: true,
  onChanged: (String? e164) => setState(() => _e164 = e164),
  onPhoneMetaChanged: (PiPhoneValue meta) => setState(() => _meta = meta),
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: PiPhoneInput(
                  label: PiGeoStrings.text(_locale, 'phoneLabel'),
                  value: _e164,
                  defaultCountry: 'VN',
                  locale: _locale,
                  showFlag: _showFlag,
                  allowClear: true,
                  status: (_meta.e164.isNotEmpty && !_meta.isValid)
                      ? PiGeoStatus.warning
                      : PiGeoStatus.standard,
                  hintText: _meta.isValid
                      ? 'Valid ${_meta.countryCode} number (${_meta.e164})'
                      : (_meta.e164.isEmpty
                            ? 'Enter a domestic or +E.164 number'
                            : 'Incomplete or unrecognized ${_meta.countryCode} number'),
                  onChanged: (String? e164) => setState(() => _e164 = e164),
                  onPhoneMetaChanged: (PiPhoneValue meta) =>
                      setState(() => _meta = meta),
                ),
              ),
              const SizedBox(height: PiSpacing.md),
              PiSpace(
                wrap: true,
                gap: 2,
                children: <Widget>[
                  PiButton(
                    label: 'VN Mobile (0901234567)',
                    size: PiButtonSize.sm,
                    variant: PiButtonVariant.outline,
                    onPressed: () => _applyPreset('0901234567', 'VN'),
                  ),
                  PiButton(
                    label: 'VN Landline (02838234567)',
                    size: PiButtonSize.sm,
                    variant: PiButtonVariant.outline,
                    onPressed: () => _applyPreset('02838234567', 'VN'),
                  ),
                  PiButton(
                    label: 'SG (+65 9123 4567)',
                    size: PiButtonSize.sm,
                    variant: PiButtonVariant.outline,
                    onPressed: () => _applyPreset('+6591234567', 'SG'),
                  ),
                  PiButton(
                    label: 'US (+1 415 555 2671)',
                    size: PiButtonSize.sm,
                    variant: PiButtonVariant.outline,
                    onPressed: () => _applyPreset('+14155552671', 'US'),
                  ),
                ],
              ),
              const SizedBox(height: PiSpacing.lg),
              PiCodeBlock(
                filename: 'PiPhoneValue.json',
                language: 'JSON',
                code: jsonPreview,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiAddressPage extends StatefulWidget {
  const PiAddressPage({super.key});

  @override
  State<PiAddressPage> createState() => _PiAddressPageState();
}

class _PiAddressPageState extends State<PiAddressPage> {
  PiGeoLocale _locale = PiGeoLocale.vi;
  bool _showCountry = false;
  bool _showAddressLine2 = false;
  PiAddressValue _address = const PiAddressValue(
    countryCode: 'VN',
    provinceCode: '79',
    provinceName: 'Thành phố Hồ Chí Minh',
    wardCode: '26740',
    wardName: 'Phường Sài Gòn',
    street: '45 Lê Lợi',
  );
  String _formatted =
      '45 Lê Lợi, Phường Sài Gòn, Thành phố Hồ Chí Minh, Việt Nam';
  PiGeoCoordinate _coordinate = const PiGeoCoordinate(
    latitude: 10.7769,
    longitude: 106.7009,
  );

  @override
  Widget build(BuildContext context) {
    final String jsonPreview = _piGeoJsonEncoder.convert(_address.toJson());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.address),
        PiDemoBox(
          title: 'PiAddressInput (All 34 Post-2025 VN Provinces & 3,321 Wards)',
          extra: PiSpace(
            wrap: true,
            gap: 2,
            children: <Widget>[
              PiRadioGroup<PiGeoLocale>(
                style: PiRadioGroupStyle.button,
                value: _locale,
                onChanged: (PiGeoLocale v) => setState(() => _locale = v),
                options: const <PiRadioOption<PiGeoLocale>>[
                  PiRadioOption<PiGeoLocale>(value: PiGeoLocale.vi, label: 'VI'),
                  PiRadioOption<PiGeoLocale>(value: PiGeoLocale.en, label: 'EN'),
                ],
              ),
              PiSwitch(
                checked: _showCountry,
                size: PiSwitchSize.sm,
                label: 'Country Switcher',
                onChanged: (bool v) => setState(() => _showCountry = v),
              ),
              PiSwitch(
                checked: _showAddressLine2,
                size: PiSwitchSize.sm,
                label: 'Line 2',
                onChanged: (bool v) => setState(() => _showAddressLine2 = v),
              ),
            ],
          ),
          code: '''PiAddressInput(
  value: _address,
  locale: PiGeoLocale.${_locale.name},
  showCountry: $_showCountry,
  showAddressLine2: $_showAddressLine2,
  onChanged: (PiAddressValue next) => setState(() => _address = next),
  onFormattedAddressChanged: (String text) => setState(() => _formatted = text),
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PiAddressInput(
                value: _address,
                locale: _locale,
                showCountry: _showCountry,
                showAddressLine2: _showAddressLine2,
                onChanged: (PiAddressValue next) =>
                    setState(() => _address = next),
                onFormattedAddressChanged: (String text) =>
                    setState(() => _formatted = text),
              ),
              const SizedBox(height: PiSpacing.md),
              PiSpace(
                wrap: true,
                gap: 2,
                children: <Widget>[
                  PiBadge(
                    label: '${piVnNewProvinceCatalog.length} Provinces',
                    variant: PiBadgeVariant.primary,
                  ),
                  const PiBadge(
                    label: '3,321 Wards / Communes',
                    variant: PiBadgeVariant.outline,
                  ),
                  if (_formatted.isNotEmpty)
                    PiBadge(
                      label: _formatted,
                      variant: PiBadgeVariant.outline,
                    ),
                ],
              ),
              const SizedBox(height: PiSpacing.md),
              PiCodeBlock(
                filename: 'PiAddressValue.json',
                language: 'JSON',
                code: jsonPreview,
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiDemoBox(
          title: 'PiGeoPicker (34-Province Vietnam Coordinate Selector)',
          code: '''PiGeoPicker(
  coordinate: _coordinate,
  locale: PiGeoLocale.${_locale.name},
  onCoordinateChanged: (PiGeoCoordinate next) =>
      setState(() => _coordinate = next),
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

class PiVnAddressConverterPage extends StatefulWidget {
  const PiVnAddressConverterPage({super.key});

  @override
  State<PiVnAddressConverterPage> createState() =>
      _PiVnAddressConverterPageState();
}

class _PiVnAddressConverterPageState extends State<PiVnAddressConverterPage> {
  PiGeoLocale _locale = PiGeoLocale.vi;
  bool _showStreet = true;
  bool _showDefaultResult = false;
  bool _loading = false;
  PiAddressValue? _appliedAddress;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.vnAddressConverter),
        PiDemoBox(
          title:
              'Legacy 3-Tier (63 Provinces / 10,035 Wards) → Post-2025 2-Tier Converter',
          extra: PiSpace(
            wrap: true,
            gap: 2,
            children: <Widget>[
              PiRadioGroup<PiGeoLocale>(
                style: PiRadioGroupStyle.button,
                value: _locale,
                onChanged: (PiGeoLocale v) => setState(() => _locale = v),
                options: const <PiRadioOption<PiGeoLocale>>[
                  PiRadioOption<PiGeoLocale>(value: PiGeoLocale.vi, label: 'VI'),
                  PiRadioOption<PiGeoLocale>(value: PiGeoLocale.en, label: 'EN'),
                ],
              ),
              PiSwitch(
                checked: _showStreet,
                size: PiSwitchSize.sm,
                label: 'Street Field',
                onChanged: (bool v) => setState(() => _showStreet = v),
              ),
              PiSwitch(
                checked: _showDefaultResult,
                size: PiSwitchSize.sm,
                label: 'Default Result',
                onChanged: (bool v) => setState(() => _showDefaultResult = v),
              ),
              PiSwitch(
                checked: _loading,
                size: PiSwitchSize.sm,
                label: 'Loading',
                onChanged: (bool v) => setState(() => _loading = v),
              ),
            ],
          ),
          code: '''PiVnAddressConverter(
  initialOldPath: const <String>['79', '760', '26740'],
  initialStreet: '68 Nguyễn Huệ',
  locale: PiGeoLocale.${_locale.name},
  showStreet: $_showStreet,
  showDefaultResult: $_showDefaultResult,
  loading: $_loading,
  onApplied: (PiAddressValue mapped) => setState(() => _appliedAddress = mapped),
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PiVnAddressConverter(
                key: ValueKey<bool>(_showDefaultResult),
                initialOldPath: const <String>['79', '760', '26740'],
                initialStreet: '68 Nguyễn Huệ',
                locale: _locale,
                showStreet: _showStreet,
                showDefaultResult: _showDefaultResult,
                loading: _loading,
                onApplied: (PiAddressValue mapped) {
                  setState(() => _appliedAddress = mapped);
                  PiToast.success(
                    context,
                    'Applied ${mapped.wardName}, ${mapped.provinceName}',
                  );
                },
              ),
              if (_appliedAddress != null) ...<Widget>[
                const SizedBox(height: PiSpacing.lg),
                const PiDivider(label: 'Applied 2-Tier PiAddressInput'),
                const SizedBox(height: PiSpacing.md),
                PiAddressInput(
                  value: _appliedAddress!,
                  locale: _locale,
                  onChanged: (PiAddressValue next) =>
                      setState(() => _appliedAddress = next),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
