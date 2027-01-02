import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

import 'pi_demo_box.dart';
import 'pi_docs_constants.dart';

class PiAvatarPage extends StatelessWidget {
  const PiAvatarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PiDocsPageHeader(page: PiDocsPage.avatar),
        PiDemoBox(
          title: 'Initials, Shapes, Status Dots & PiAvatarGroup',
          code: '''const PiSpace(
  wrap: true,
  gap: 4,
  children: <Widget>[
    PiAvatar(text: 'Thanh Tung', size: PiAvatarSize.lg, tone: PiAvatarTone.primary, status: PiAvatarStatus.online),
    PiAvatar(text: 'Minh Anh', size: PiAvatarSize.lg, shape: PiAvatarShape.square, tone: PiAvatarTone.success, status: PiAvatarStatus.away),
    PiAvatar(icon: PiIcons.sparkles, size: PiAvatarSize.lg, tone: PiAvatarTone.info, status: PiAvatarStatus.busy),
    PiAvatarGroup(
      max: 3,
      avatars: <PiAvatar>[
        PiAvatar(text: 'AL', tone: PiAvatarTone.primary),
        PiAvatar(text: 'BN', tone: PiAvatarTone.success),
        PiAvatar(text: 'CL', tone: PiAvatarTone.warning),
        PiAvatar(text: 'DK', tone: PiAvatarTone.danger),
      ],
    ),
  ],
)''',
          child: PiSpace(
            wrap: true,
            gap: 4,
            children: <Widget>[
              PiAvatar(
                text: 'Thanh Tung',
                size: PiAvatarSize.lg,
                tone: PiAvatarTone.primary,
                status: PiAvatarStatus.online,
              ),
              PiAvatar(
                text: 'Minh Anh',
                size: PiAvatarSize.lg,
                shape: PiAvatarShape.square,
                tone: PiAvatarTone.success,
                status: PiAvatarStatus.away,
              ),
              PiAvatar(
                icon: PiIcons.sparkles,
                size: PiAvatarSize.lg,
                tone: PiAvatarTone.info,
                status: PiAvatarStatus.busy,
              ),
              PiAvatarGroup(
                max: 3,
                avatars: <PiAvatar>[
                  PiAvatar(text: 'AL', tone: PiAvatarTone.primary),
                  PiAvatar(text: 'BN', tone: PiAvatarTone.success),
                  PiAvatar(text: 'CL', tone: PiAvatarTone.warning),
                  PiAvatar(text: 'DK', tone: PiAvatarTone.danger),
                  PiAvatar(text: 'EV', tone: PiAvatarTone.info),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiBadgePage extends StatelessWidget {
  const PiBadgePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.badgeWidget),
        PiDemoBox(
          title: 'Status Pills, Counters & Corner Dots',
          code: '''PiSpace(
  wrap: true,
  gap: 3,
  children: <Widget>[
    const PiBadge(label: 'Primary', variant: PiBadgeVariant.primary),
    const PiBadge(label: 'Success', variant: PiBadgeVariant.success, showDot: true),
    const PiBadge(label: 'Warning', variant: PiBadgeVariant.warning, showDot: true),
    PiBadge(
      count: 128,
      overflowCount: 99,
      variant: PiBadgeVariant.danger,
      child: PiButton(label: 'Alerts', size: PiButtonSize.sm, variant: PiButtonVariant.outline, onPressed: () {}),
    ),
  ],
)''',
          child: PiSpace(
            wrap: true,
            gap: 3,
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
                  onPressed: () {},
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
                  onPressed: () {},
                ),
              ),
              PiBadge(
                dotOnly: true,
                variant: PiBadgeVariant.success,
                child: PiButton(
                  label: 'Live',
                  size: PiButtonSize.sm,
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

class PiTagPage extends StatefulWidget {
  const PiTagPage({super.key});

  @override
  State<PiTagPage> createState() => _PiTagPageState();
}

class _PiTagPageState extends State<PiTagPage> {
  bool _checked = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.tag),
        PiDemoBox(
          title: 'Semantic, Closable & Checkable Tags',
          code: '''PiSpace(
  wrap: true,
  gap: 2,
  children: <Widget>[
    const PiTag(label: 'Default'),
    const PiTag(label: 'Primary', variant: PiTagVariant.primary, icon: PiIcons.sparkles),
    const PiTag(label: 'Success', variant: PiTagVariant.success, closable: true),
    PiTag(
      label: _checked ? 'Checkable (On)' : 'Checkable (Off)',
      checkable: true,
      checked: _checked,
      onCheckedChanged: (bool v) => setState(() => _checked = v),
    ),
  ],
)''',
          child: PiSpace(
            wrap: true,
            gap: 2,
            children: <Widget>[
              const PiTag(label: 'Default'),
              const PiTag(
                label: 'Primary',
                variant: PiTagVariant.primary,
                icon: PiIcons.sparkles,
              ),
              const PiTag(
                label: 'Success',
                variant: PiTagVariant.success,
                closable: true,
              ),
              const PiTag(
                label: 'Warning',
                variant: PiTagVariant.warning,
                closable: true,
              ),
              const PiTag(label: 'Danger', variant: PiTagVariant.danger),
              const PiTag(label: 'Info', variant: PiTagVariant.info),
              PiTag(
                label: _checked ? 'Checkable (On)' : 'Checkable (Off)',
                checkable: true,
                checked: _checked,
                onCheckedChanged: (bool v) => setState(() => _checked = v),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiTooltipPage extends StatelessWidget {
  const PiTooltipPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.tooltip),
        PiDemoBox(
          title: 'Directional Hover & Focus Tooltips',
          code: '''PiSpace(
  wrap: true,
  gap: 3,
  children: <Widget>[
    PiTooltip(
      message: 'Top tooltip with pointer arrow',
      placement: PiOverlayPlacement.top,
      child: PiButton(label: 'Hover Top', variant: PiButtonVariant.outline, onPressed: () {}),
    ),
    PiTooltip(
      message: 'Right-aligned tooltip',
      placement: PiOverlayPlacement.right,
      child: PiButton(label: 'Hover Right', variant: PiButtonVariant.outline, onPressed: () {}),
    ),
  ],
)''',
          child: PiSpace(
            wrap: true,
            gap: 3,
            children: <Widget>[
              PiTooltip(
                message: 'Top tooltip with directional arrow',
                placement: PiOverlayPlacement.top,
                child: PiButton(
                  label: 'Hover Top',
                  variant: PiButtonVariant.outline,
                  onPressed: () {},
                ),
              ),
              PiTooltip(
                message: 'Bottom anchored tooltip',
                placement: PiOverlayPlacement.bottom,
                child: PiButton(
                  label: 'Hover Bottom',
                  variant: PiButtonVariant.outline,
                  onPressed: () {},
                ),
              ),
              PiTooltip(
                message: 'Right-aligned anchored tooltip',
                placement: PiOverlayPlacement.right,
                child: PiButton(
                  label: 'Hover Right',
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

class PiPopoverPage extends StatefulWidget {
  const PiPopoverPage({super.key});

  @override
  State<PiPopoverPage> createState() => _PiPopoverPageState();
}

class _PiPopoverPageState extends State<PiPopoverPage> {
  bool _portalOpen = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.popover),
        PiDemoBox(
          title: 'PiPopover & Low-Level PiPortal',
          code: '''PiPopover(
  title: 'Workspace Summary',
  content: '10 modular packages registered in a single Dart Pub Workspace.',
  footer: const PiText('Press Escape or click outside to close', variant: PiTextVariant.caption, tone: PiTextTone.muted),
  child: PiButton(
    label: 'Open PiPopover',
    leadingIcon: const PiIcon(PiIcons.info),
    onPressed: () {},
  ),
)''',
          child: PiSpace(
            wrap: true,
            gap: 3,
            children: <Widget>[
              PiPopover(
                title: 'Workspace Summary',
                content: '10 modular packages registered in a single Dart Pub Workspace with strict analyzer checks.',
                footer: const PiText(
                  'Click outside or press Escape to close',
                  variant: PiTextVariant.caption,
                  tone: PiTextTone.muted,
                ),
                child: PiButton(
                  label: 'Open PiPopover',
                  leadingIcon: const PiIcon(PiIcons.info),
                  onPressed: () {},
                ),
              ),
              PiPortal(
                open: _portalOpen,
                onDismiss: () => setState(() => _portalOpen = false),
                placement: PiOverlayPlacement.bottomStart,
                overlayBuilder:
                    (BuildContext overlayContext, PiOverlayPlacement resolved) {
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
                              'Custom PiPortal',
                              fontWeight: FontWeight.w600,
                            ),
                            const SizedBox(height: 4),
                            PiText(
                              'Auto-flips within viewport bounds. Resolved: ${resolved.name}.',
                              variant: PiTextVariant.caption,
                              tone: PiTextTone.secondary,
                            ),
                          ],
                        ),
                      );
                    },
                child: PiButton(
                  label: _portalOpen ? 'Close PiPortal' : 'Open PiPortal',
                  variant: PiButtonVariant.outline,
                  leadingIcon: const PiIcon(PiIcons.layers),
                  onPressed: () => setState(() => _portalOpen = !_portalOpen),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiCollapsePage extends StatefulWidget {
  const PiCollapsePage({super.key});

  @override
  State<PiCollapsePage> createState() => _PiCollapsePageState();
}

class _PiCollapsePageState extends State<PiCollapsePage> {
  bool _accordion = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.collapse),
        PiDemoBox(
          title: 'Accordion & Multi-Expand Disclosure',
          extra: PiSwitch(
            checked: _accordion,
            size: PiSwitchSize.sm,
            label: 'Accordion',
            onChanged: (bool v) => setState(() => _accordion = v),
          ),
          code: '''PiCollapse(
  accordion: _accordion,
  initialExpandedIds: const <String>{'arch'},
  items: const <PiCollapseItem>[
    PiCollapseItem(
      id: 'arch',
      header: 'Widget Layer Independence',
      extra: 'Core',
      icon: PiIcons.layers,
      body: PiText('Built directly on package:flutter/widgets.dart.'),
    ),
    PiCollapseItem(
      id: 'tokens',
      header: '4px Grid & Density Scaling',
      extra: 'Tokens',
      icon: PiIcons.palette,
      body: PiText('Compact (3.5px), Default (4.0px), Comfortable (4.5px).'),
    ),
  ],
)''',
          child: PiCollapse(
            accordion: _accordion,
            initialExpandedIds: const <String>{'arch'},
            items: const <PiCollapseItem>[
              PiCollapseItem(
                id: 'arch',
                header: 'Widget Layer Independence',
                extra: 'Core',
                icon: PiIcons.layers,
                body: PiText(
                  'Every widget is built directly on package:flutter/widgets.dart so Modern and Pixel presets render identically across all platforms.',
                ),
              ),
              PiCollapseItem(
                id: 'tokens',
                header: '4px Grid & Density Scaling',
                extra: 'Tokens',
                icon: PiIcons.palette,
                body: PiText(
                  'Spacing scales dynamically across Compact (3.5px), Default (4.0px), and Comfortable (4.5px).',
                ),
              ),
              PiCollapseItem(
                id: 'disabled',
                header: 'Legacy Preset (Disabled)',
                disabled: true,
                body: PiText('Not expandable.'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiTimelinePage extends StatelessWidget {
  const PiTimelinePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PiDocsPageHeader(page: PiDocsPage.timeline),
        PiDemoBox(
          title: 'Activity & Milestone Timeline',
          code: '''const PiTimeline(
  items: <PiTimelineItem>[
    PiTimelineItem(
      title: 'Design tokens synced from @ng-pi',
      timestamp: '09:15',
      description: 'Color palettes, radii, shadows, and density verified.',
      tone: PiTimelineTone.success,
      status: PiTimelineStatus.finish,
      icon: PiIcons.check,
    ),
    PiTimelineItem(
      title: '51 individual widget pages shipped',
      timestamp: '14:00',
      tone: PiTimelineTone.primary,
      status: PiTimelineStatus.process,
    ),
    PiTimelineItem(
      title: 'Publish v0.1.0 to pub.dev',
      timestamp: 'Pending',
      status: PiTimelineStatus.wait,
    ),
  ],
)''',
          child: PiTimeline(
            items: <PiTimelineItem>[
              PiTimelineItem(
                title: 'Design tokens synced from @ng-pi',
                timestamp: '09:15',
                description: 'Color palettes, radii, shadows, and density metrics verified.',
                tone: PiTimelineTone.success,
                status: PiTimelineStatus.finish,
                icon: PiIcons.check,
              ),
              PiTimelineItem(
                title: '51 individual widget pages shipped',
                timestamp: '14:00',
                description: 'Expandable PiDemoBox Dart snippets with RepaintBoundary optimization.',
                tone: PiTimelineTone.primary,
                status: PiTimelineStatus.process,
              ),
              PiTimelineItem(
                title: 'Publish v0.1.0 to pub.dev',
                timestamp: 'Pending',
                status: PiTimelineStatus.wait,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiTablePage extends StatefulWidget {
  const PiTablePage({super.key});

  @override
  State<PiTablePage> createState() => _PiTablePageState();
}

class _PiTablePageState extends State<PiTablePage> {
  bool _striped = true;
  bool _bordered = true;
  bool _loading = false;
  bool _empty = false;

  static const List<({String pkg, String version, int widgets, String status})>
  _rows = <({String pkg, String version, int widgets, String status})>[
    (pkg: 'fl_pi_base', version: '0.1.0', widgets: 11, status: 'Stable'),
    (pkg: 'fl_pi_navigation', version: '0.1.0', widgets: 7, status: 'Stable'),
    (pkg: 'fl_pi_data_entry', version: '0.1.0', widgets: 12, status: 'Stable'),
    (
      pkg: 'fl_pi_data_display',
      version: '0.1.0',
      widgets: 12,
      status: 'Stable',
    ),
    (pkg: 'fl_pi_feedback', version: '0.1.0', widgets: 6, status: 'Stable'),
    (pkg: 'fl_pi_geo', version: '0.1.0', widgets: 3, status: 'Stable'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.table),
        PiDemoBox(
          title: 'Sortable & Paginated Data Table',
          extra: PiSpace(
            wrap: true,
            gap: 3,
            children: <Widget>[
              PiSwitch(
                checked: _striped,
                size: PiSwitchSize.sm,
                label: 'Striped',
                onChanged: (bool v) => setState(() => _striped = v),
              ),
              PiSwitch(
                checked: _bordered,
                size: PiSwitchSize.sm,
                label: 'Bordered',
                onChanged: (bool v) => setState(() => _bordered = v),
              ),
              PiSwitch(
                checked: _loading,
                size: PiSwitchSize.sm,
                label: 'Loading',
                onChanged: (bool v) => setState(() => _loading = v),
              ),
              PiSwitch(
                checked: _empty,
                size: PiSwitchSize.sm,
                label: 'Empty',
                onChanged: (bool v) => setState(() => _empty = v),
              ),
            ],
          ),
          code: '''PiTable<PackageRow>(
  striped: _striped,
  bordered: _bordered,
  loading: _loading,
  pageSize: 4,
  rows: rows,
  columns: <PiTableColumn<PackageRow>>[
    PiTableColumn<PackageRow>(
      key: 'pkg',
      title: 'Package',
      flex: 3,
      sortable: true,
      sortCompare: (a, b) => a.pkg.compareTo(b.pkg),
      cellBuilder: (_, row) => PiText(row.pkg, variant: PiTextVariant.code),
    ),
    PiTableColumn<PackageRow>(
      key: 'widgets',
      title: 'Widgets',
      flex: 1,
      isNumeric: true,
      sortable: true,
      sortCompare: (a, b) => a.widgets.compareTo(b.widgets),
      cellBuilder: (_, row) => Text('\${row.widgets}'),
    ),
  ],
)''',
          child:
              PiTable<
                ({String pkg, String version, int widgets, String status})
              >(
                striped: _striped,
                bordered: _bordered,
                loading: _loading,
                pageSize: 4,
                emptyTitle: 'No packages matched',
                emptyDescription:
                    'Toggle Empty off to restore the workspace catalog.',
                rows: _empty
                    ? const <
                        ({
                          String pkg,
                          String version,
                          int widgets,
                          String status,
                        })
                      >[]
                    : _rows,
                columns:
                    <
                      PiTableColumn<
                        ({
                          String pkg,
                          String version,
                          int widgets,
                          String status,
                        })
                      >
                    >[
                      PiTableColumn<
                        ({
                          String pkg,
                          String version,
                          int widgets,
                          String status,
                        })
                      >(
                        key: 'pkg',
                        title: 'Package',
                        flex: 3,
                        sortable: true,
                        sortCompare: (a, b) => a.pkg.compareTo(b.pkg),
                        cellBuilder: (_, row) =>
                            PiText(row.pkg, variant: PiTextVariant.code),
                      ),
                      PiTableColumn<
                        ({
                          String pkg,
                          String version,
                          int widgets,
                          String status,
                        })
                      >(
                        key: 'version',
                        title: 'Version',
                        flex: 1,
                        cellBuilder: (_, row) => Text(row.version),
                      ),
                      PiTableColumn<
                        ({
                          String pkg,
                          String version,
                          int widgets,
                          String status,
                        })
                      >(
                        key: 'widgets',
                        title: 'Widgets',
                        flex: 1,
                        isNumeric: true,
                        sortable: true,
                        sortCompare: (a, b) => a.widgets.compareTo(b.widgets),
                        cellBuilder: (_, row) => Text('${row.widgets}'),
                      ),
                      PiTableColumn<
                        ({
                          String pkg,
                          String version,
                          int widgets,
                          String status,
                        })
                      >(
                        key: 'status',
                        title: 'Status',
                        flex: 2,
                        cellBuilder: (_, row) => PiBadge(
                          label: row.status,
                          variant: PiBadgeVariant.success,
                          showDot: true,
                        ),
                      ),
                    ],
              ),
        ),
      ],
    );
  }
}

class PiEmptyPage extends StatelessWidget {
  const PiEmptyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.empty),
        PiDemoBox(
          title: 'Zero-Data State with Recovery Action',
          code: '''PiEmpty(
  title: 'No audit logs yet',
  description: 'Events from your workspace will appear here once recorded.',
  action: PiButton(
    label: 'Refresh Feed',
    size: PiButtonSize.sm,
    leadingIcon: const PiIcon(PiIcons.refresh),
    onPressed: () {},
  ),
)''',
          child: PiEmpty(
            title: 'No audit logs yet',
            description: 'Events from your design system workspace will appear here once recorded.',
            action: PiButton(
              label: 'Refresh Feed',
              size: PiButtonSize.sm,
              leadingIcon: const PiIcon(PiIcons.refresh),
              onPressed: () => PiToast.info(context, 'Feed refreshed'),
            ),
          ),
        ),
      ],
    );
  }
}

class PiQrCodePage extends StatefulWidget {
  const PiQrCodePage({super.key});

  @override
  State<PiQrCodePage> createState() => _PiQrCodePageState();
}

class _PiQrCodePageState extends State<PiQrCodePage> {
  String _value = 'https://fl-pi.tfe.id.vn';
  PiQrErrorCorrection _ecc = PiQrErrorCorrection.medium;
  PiQrStatus _status = PiQrStatus.active;
  bool _showBadge = true;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.qrCode),
        PiDemoBox(
          title: 'Interactive QR Matrix & Status Overlays',
          extra: PiBadge(
            label: theme.isPixel ? 'Square Modules' : 'Rounded Modules',
            variant: PiBadgeVariant.primary,
          ),
          code:
              '''PiQr(
  value: '$_value',
  size: 196,
  errorCorrection: PiQrErrorCorrection.${_ecc.name},
  status: PiQrStatus.${_status.name},
  centerBadge: const PiIcon(PiIcons.sparkles, size: 20),
)''',
          child: Wrap(
            spacing: 24,
            runSpacing: 20,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              PiQr(
                value: _value.isEmpty ? 'fl-pi' : _value,
                size: 196,
                errorCorrection: _ecc,
                status: _status,
                onRefresh: () => setState(() => _status = PiQrStatus.active),
                centerBadge: _showBadge
                    ? PiIcon(
                        PiIcons.sparkles,
                        size: 20,
                        color: theme.colors.primary,
                      )
                    : null,
              ),
              SizedBox(
                width: 340,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    PiInput(
                      label: 'QR Payload',
                      initialValue: _value,
                      allowClear: true,
                      onChanged: (String v) => setState(() => _value = v),
                    ),
                    const SizedBox(height: PiSpacing.md),
                    const PiText(
                      'Error Correction Level',
                      variant: PiTextVariant.caption,
                      tone: PiTextTone.muted,
                    ),
                    const SizedBox(height: PiSpacing.xs),
                    PiRadioGroup<PiQrErrorCorrection>(
                      style: PiRadioGroupStyle.button,
                      value: _ecc,
                      onChanged: (PiQrErrorCorrection v) =>
                          setState(() => _ecc = v),
                      options: const <PiRadioOption<PiQrErrorCorrection>>[
                        PiRadioOption<PiQrErrorCorrection>(
                          value: PiQrErrorCorrection.low,
                          label: 'L (7%)',
                        ),
                        PiRadioOption<PiQrErrorCorrection>(
                          value: PiQrErrorCorrection.medium,
                          label: 'M (15%)',
                        ),
                        PiRadioOption<PiQrErrorCorrection>(
                          value: PiQrErrorCorrection.quartile,
                          label: 'Q (25%)',
                        ),
                        PiRadioOption<PiQrErrorCorrection>(
                          value: PiQrErrorCorrection.high,
                          label: 'H (30%)',
                        ),
                      ],
                    ),
                    const SizedBox(height: PiSpacing.md),
                    PiSpace(
                      wrap: true,
                      gap: 2,
                      children: <Widget>[
                        PiSwitch(
                          checked: _showBadge,
                          size: PiSwitchSize.sm,
                          label: 'Center Badge',
                          onChanged: (bool v) => setState(() => _showBadge = v),
                        ),
                        for (final PiQrStatus st in PiQrStatus.values)
                          PiButton(
                            label: st.name,
                            size: PiButtonSize.sm,
                            variant: _status == st
                                ? PiButtonVariant.secondary
                                : PiButtonVariant.ghost,
                            onPressed: () => setState(() => _status = st),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiSchedulePage extends StatefulWidget {
  const PiSchedulePage({super.key});

  @override
  State<PiSchedulePage> createState() => _PiSchedulePageState();
}

class _PiSchedulePageState extends State<PiSchedulePage> {
  String _feedback = 'Tap any event, slot, or navigation button';
  String _isoOutput = formatIsoWithOffset(DateTime.now());

  List<PiScheduleEvent> _sampleEvents() {
    final DateTime now = DateTime.now();
    final DateTime d = DateTime(now.year, now.month, now.day);
    return <PiScheduleEvent>[
      PiScheduleEvent(
        id: '0',
        title: 'Design System Sprint',
        start: DateTime(d.year, d.month, d.day),
        end: DateTime(d.year, d.month, d.day, 23, 59),
        allDay: true,
        category: 'Milestone',
        tone: PiScheduleEventTone.info,
      ),
      PiScheduleEvent(
        id: '1',
        title: 'Design System Standup',
        start: DateTime(d.year, d.month, d.day, 9, 0),
        end: DateTime(d.year, d.month, d.day, 10, 0),
        description: 'Daily cross-platform parity sync',
        category: 'Sync',
        tone: PiScheduleEventTone.primary,
      ),
      PiScheduleEvent(
        id: '2',
        title: 'Pixel Preset QA (Overlap)',
        start: DateTime(d.year, d.month, d.day, 9, 30),
        end: DateTime(d.year, d.month, d.day, 11, 0),
        description: 'Verify 2px borders & dark contrast',
        category: 'QA',
        tone: PiScheduleEventTone.warning,
      ),
      PiScheduleEvent(
        id: '3',
        title: 'Release Sync',
        start: DateTime(d.year, d.month, d.day, 13, 0),
        end: DateTime(d.year, d.month, d.day, 14, 30),
        category: 'Release',
        tone: PiScheduleEventTone.success,
      ),
      PiScheduleEvent(
        id: '4',
        title: 'Geo Reform Review',
        start: DateTime(d.year, d.month, d.day + 1, 10, 0),
        end: DateTime(d.year, d.month, d.day + 1, 12, 0),
        category: 'Geo',
        tone: PiScheduleEventTone.info,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.schedule),
        PiDemoBox(
          title: 'Day, Week, Month & Agenda Event Scheduler',
          extra: PiBadge(label: _feedback, variant: PiBadgeVariant.outline),
          code: '''PiSchedule(
  events: events,
  onEventTap: (PiScheduleEvent ev) => PiToast.info(context, ev.title),
  onSlotTap: (DateTime slot) {},
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PiSchedule(
                events: _sampleEvents(),
                valueFormat: PiDateValueFormat.iso,
                onDateChanged: (String iso) => setState(() => _isoOutput = iso),
                onEventTap: (PiScheduleEvent ev) => setState(
                  () => _feedback = ev.allDay
                      ? 'All-day: ${ev.title}'
                      : 'Event: ${ev.title} (${piFormatScheduleRange(ev.start, ev.end)})',
                ),
                onSlotTapFormatted: (String iso) => setState(() {
                  _isoOutput = iso;
                  _feedback = 'Slot ISO: $iso';
                }),
              ),
              const SizedBox(height: PiSpacing.md),
              PiBadge(
                label: 'ISO 8601: $_isoOutput',
                variant: PiBadgeVariant.outline,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiWatermarkPage extends StatefulWidget {
  const PiWatermarkPage({super.key});

  @override
  State<PiWatermarkPage> createState() => _PiWatermarkPageState();
}

class _PiWatermarkPageState extends State<PiWatermarkPage> {
  double _angle = -22;
  double _opacity = 0.16;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.watermark),
        PiDemoBox(
          title: 'Click-Through Diagonal Watermark',
          code:
              '''PiWatermark(
  lines: const <String>['fl-pi Design System', 'CONFIDENTIAL'],
  angleDegrees: ${_angle.round()},
  opacity: ${_opacity.toStringAsFixed(2)},
  child: protectedSurface,
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: 20,
                runSpacing: 12,
                children: <Widget>[
                  SizedBox(
                    width: 240,
                    child: PiSlider(
                      label: 'Angle (${_angle.round()}°)',
                      value: _angle,
                      min: -45,
                      max: 45,
                      step: 1,
                      onChanged: (double v) => setState(() => _angle = v),
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: PiSlider(
                      label: 'Opacity (${(_opacity * 100).round()}%)',
                      value: _opacity * 100,
                      min: 5,
                      max: 50,
                      step: 1,
                      onChanged: (double v) =>
                          setState(() => _opacity = v / 100),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: PiSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(theme.radii.md),
                child: PiWatermark(
                  lines: const <String>['fl-pi Design System', 'CONFIDENTIAL'],
                  angleDegrees: _angle,
                  opacity: _opacity,
                  child: Container(
                    width: double.infinity,
                    height: 200,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.colors.surface,
                      borderRadius: BorderRadius.circular(theme.radii.md),
                      border: Border.all(
                        color: theme.colors.border,
                        width: theme.borders.thin,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const PiText(
                          'Protected Specification Document',
                          variant: PiTextVariant.h3,
                        ),
                        const SizedBox(height: 8),
                        const PiText(
                          'Rendered inside IgnorePointer + RepaintBoundary so controls underneath stay interactive.',
                          tone: PiTextTone.secondary,
                        ),
                        const SizedBox(height: 12),
                        PiButton(
                          label: 'Verify Click-Through',
                          size: PiButtonSize.sm,
                          onPressed: () => PiToast.info(
                            context,
                            'Watermark did not block tap',
                          ),
                        ),
                      ],
                    ),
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

class PiPaginationPage extends StatefulWidget {
  const PiPaginationPage({super.key});

  @override
  State<PiPaginationPage> createState() => _PiPaginationPageState();
}

class _PiPaginationPageState extends State<PiPaginationPage> {
  int _page = 2;
  int _pageSize = 10;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.pagination),
        PiDemoBox(
          title: 'Responsive Breakpoint Pagination',
          code: '''PiPagination(
  currentPage: _page,
  totalItems: 128,
  pageSize: _pageSize,
  pageSizeOptions: const <int>[10, 20, 50],
  onPageChanged: (int p) => setState(() => _page = p),
  onPageSizeChanged: (int s) => setState(() { _pageSize = s; _page = 1; }),
)''',
          child: PiPagination(
            currentPage: _page,
            totalItems: 128,
            pageSize: _pageSize,
            pageSizeOptions: const <int>[10, 20, 50],
            onPageChanged: (int p) => setState(() => _page = p),
            onPageSizeChanged: (int s) => setState(() {
              _pageSize = s;
              _page = 1;
            }),
          ),
        ),
      ],
    );
  }
}

class PiCarouselPage extends StatefulWidget {
  const PiCarouselPage({super.key});

  @override
  State<PiCarouselPage> createState() => _PiCarouselPageState();
}

class _PiCarouselPageState extends State<PiCarouselPage> {
  int _activeIndex = 0;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.carousel),
        PiDemoBox(
          title: 'Smooth 450ms Slide Carousel',
          extra: PiBadge(
            label: 'Slide ${_activeIndex + 1} / 3',
            variant: PiBadgeVariant.outline,
          ),
          code: '''PiCarousel(
  height: 200,
  transitionDuration: const Duration(milliseconds: 450),
  items: slides,
  onPageChanged: (int idx) => setState(() => _activeIndex = idx),
)''',
          child: PiCarousel(
            height: 200,
            onPageChanged: (int idx) => setState(() => _activeIndex = idx),
            items: <Widget>[
              ColoredBox(
                color: c.primarySubtle,
                child: const Center(
                  child: PiText('1 · Modern & Pixel Presets', variant: PiTextVariant.h3),
                ),
              ),
              ColoredBox(
                color: c.infoBg,
                child: const Center(
                  child: PiText('2 · Exact 40px Control Heights', variant: PiTextVariant.h3),
                ),
              ),
              ColoredBox(
                color: c.successBg,
                child: const Center(
                  child: PiText('3 · Full Vietnam Geo Parity', variant: PiTextVariant.h3),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiTreePage extends StatefulWidget {
  const PiTreePage({super.key});

  @override
  State<PiTreePage> createState() => _PiTreePageState();
}

class _PiTreePageState extends State<PiTreePage> {
  bool _checkable = false;
  Set<String> _selected = <String>{'theme'};
  Set<String> _checked = <String>{'theme'};

  static const List<PiTreeNode> _nodes = <PiTreeNode>[
    PiTreeNode(
      key: 'base',
      label: 'fl_pi_base',
      icon: PiIcons.folder,
      children: <PiTreeNode>[
        PiTreeNode(key: 'theme', label: 'PiTheme & PiMotion', icon: PiIcons.fileText),
        PiTreeNode(key: 'button', label: 'PiButton (max 40px)', icon: PiIcons.fileText),
      ],
    ),
    PiTreeNode(
      key: 'geo',
      label: 'fl_pi_geo',
      icon: PiIcons.folder,
      children: <PiTreeNode>[
        PiTreeNode(key: 'countries', label: '249 ISO Countries', icon: PiIcons.globe),
        PiTreeNode(key: 'vn', label: '34 VN Provinces / 3,321 Wards', icon: PiIcons.mapPin),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.tree),
        PiDemoBox(
          title: 'Selectable & Checkable Tree View',
          extra: PiSwitch(
            checked: _checkable,
            size: PiSwitchSize.sm,
            label: 'Checkable',
            onChanged: (bool v) => setState(() => _checkable = v),
          ),
          code: '''PiTree(
  nodes: nodes,
  checkable: $_checkable,
  defaultExpandAll: true,
  selectedKeys: _selected,
  checkedKeys: _checked,
  onSelect: (Set<String> next) => setState(() => _selected = next),
  onCheck: (Set<String> next) => setState(() => _checked = next),
)''',
          child: PiTree(
            nodes: _nodes,
            checkable: _checkable,
            defaultExpandAll: true,
            selectedKeys: _selected,
            checkedKeys: _checked,
            onSelect: (Set<String> next) => setState(() => _selected = next),
            onCheck: (Set<String> next) => setState(() => _checked = next),
          ),
        ),
      ],
    );
  }
}
