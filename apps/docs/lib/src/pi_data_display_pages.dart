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
  content: '17 modular packages registered in a single Dart Pub Workspace.',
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
                content:
                    '17 modular packages registered in a single Dart Pub Workspace with strict analyzer checks.',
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
      title: '53 individual component pages shipped',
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
                description:
                    'Color palettes, radii, shadows, and density metrics verified.',
                tone: PiTimelineTone.success,
                status: PiTimelineStatus.finish,
                icon: PiIcons.check,
              ),
              PiTimelineItem(
                title: '53 individual component pages shipped',
                timestamp: '14:00',
                description:
                    'Expandable PiDemoBox Dart snippets with RepaintBoundary optimization.',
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
    (pkg: 'fl_pi_data_entry', version: '0.1.0', widgets: 9, status: 'Stable'),
    (pkg: 'fl_pi_data_display', version: '0.1.0', widgets: 8, status: 'Stable'),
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
          child: PiTable<({String pkg, String version, int widgets, String status})>(
            striped: _striped,
            bordered: _bordered,
            loading: _loading,
            pageSize: 4,
            emptyTitle: 'No packages matched',
            emptyDescription:
                'Toggle Empty off to restore the workspace catalog.',
            rows: _empty
                ? const <({String pkg, String version, int widgets, String status})>[]
                : _rows,
            columns: <PiTableColumn<
                ({String pkg, String version, int widgets, String status})>>[
              PiTableColumn<
                  ({String pkg, String version, int widgets, String status})>(
                key: 'pkg',
                title: 'Package',
                flex: 3,
                sortable: true,
                sortCompare: (a, b) => a.pkg.compareTo(b.pkg),
                cellBuilder: (_, row) => PiText(
                  row.pkg,
                  variant: PiTextVariant.code,
                ),
              ),
              PiTableColumn<
                  ({String pkg, String version, int widgets, String status})>(
                key: 'version',
                title: 'Version',
                flex: 1,
                cellBuilder: (_, row) => Text(row.version),
              ),
              PiTableColumn<
                  ({String pkg, String version, int widgets, String status})>(
                key: 'widgets',
                title: 'Widgets',
                flex: 1,
                isNumeric: true,
                sortable: true,
                sortCompare: (a, b) => a.widgets.compareTo(b.widgets),
                cellBuilder: (_, row) => Text('${row.widgets}'),
              ),
              PiTableColumn<
                  ({String pkg, String version, int widgets, String status})>(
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
            description:
                'Events from your design system workspace will appear here once recorded.',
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
