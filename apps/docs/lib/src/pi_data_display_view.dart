import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

/// Live interactive showcase for `fl_pi_data_display`.
class PiDataDisplayView extends StatefulWidget {
  const PiDataDisplayView({super.key});

  @override
  State<PiDataDisplayView> createState() => _PiDataDisplayViewState();
}

class _PiDataDisplayViewState extends State<PiDataDisplayView> {
  bool _tagChecked = true;
  bool _accordionMode = true;
  bool _tableStriped = true;
  bool _tableBordered = true;
  bool _tableLoading = false;
  bool _tableEmpty = false;

  static const List<({String pkg, String version, int widgets, String status})>
      _packageRows = <({String pkg, String version, int widgets, String status})>[
    (pkg: 'fl_pi_base', version: '0.1.0', widgets: 10, status: 'Stable'),
    (pkg: 'fl_pi_navigation', version: '0.1.0', widgets: 7, status: 'Stable'),
    (pkg: 'fl_pi_data_entry', version: '0.1.0', widgets: 8, status: 'Stable'),
    (pkg: 'fl_pi_data_display', version: '0.1.0', widgets: 8, status: 'Stable'),
    (pkg: 'fl_pi_feedback', version: '0.1.0', widgets: 6, status: 'Stable'),
    (pkg: 'fl_pi_geo', version: '0.1.0', widgets: 3, status: 'Beta'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText('fl_pi_data_display', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Avatars with URL safety validation, semantic tags, anchored tooltips & popovers, smooth accordions, timelines, empty states, and sortable paginated tables.',
          tone: PiTextTone.secondary,
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiAvatar, PiAvatarGroup & PiTag',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const PiSpace(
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
              const SizedBox(height: PiSpacing.lg),
              const PiDivider(),
              const SizedBox(height: PiSpacing.lg),
              PiSpace(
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
                  const PiTag(
                    label: 'Danger',
                    variant: PiTagVariant.danger,
                  ),
                  const PiTag(
                    label: 'Info',
                    variant: PiTagVariant.info,
                  ),
                  PiTag(
                    label: _tagChecked ? 'Checkable (On)' : 'Checkable (Off)',
                    checkable: true,
                    checked: _tagChecked,
                    onCheckedChanged: (bool v) =>
                        setState(() => _tagChecked = v),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiTooltip & PiPopover',
          body: PiSpace(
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
                message: 'Right-aligned anchored tooltip',
                placement: PiOverlayPlacement.right,
                child: PiButton(
                  label: 'Hover Right',
                  variant: PiButtonVariant.outline,
                  onPressed: () {},
                ),
              ),
              PiPopover(
                title: 'Workspace Summary',
                content:
                    '6 core packages registered in Dart Pub Workspace with strict analyzer checks.',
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
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final Widget collapseCard = PiCard(
              title: 'PiCollapse / Accordion',
              extra: PiSwitch(
                checked: _accordionMode,
                size: PiSwitchSize.sm,
                label: 'Accordion',
                onChanged: (bool v) => setState(() => _accordionMode = v),
              ),
              body: PiCollapse(
                accordion: _accordionMode,
                initialExpandedIds: const <String>{'arch'},
                items: const <PiCollapseItem>[
                  PiCollapseItem(
                    id: 'arch',
                    header: 'Widget Layer Independence',
                    extra: 'Core',
                    icon: PiIcons.layers,
                    body: PiText(
                      'Every widget is built directly on package:flutter/widgets.dart so Modern and Pixel presets render identically on iOS, Android, macOS, Windows, Linux, and Web.',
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
            );

            const Widget timelineCard = PiCard(
              title: 'PiTimeline',
              body: PiTimeline(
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
                    title: 'Core 5 category packages built',
                    timestamp: '11:40',
                    description:
                        'Navigation, Data Entry, Data Display, Feedback, and Geo.',
                    tone: PiTimelineTone.primary,
                    status: PiTimelineStatus.process,
                  ),
                  PiTimelineItem(
                    title: 'Publish v1.0 release',
                    timestamp: 'Pending',
                    status: PiTimelineStatus.wait,
                  ),
                ],
              ),
            );

            if (constraints.maxWidth >= 760) {
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(child: collapseCard),
                    const SizedBox(width: PiSpacing.xl),
                    const Expanded(child: timelineCard),
                  ],
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                collapseCard,
                const SizedBox(height: PiSpacing.xl),
                timelineCard,
              ],
            );
          },
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiTable (Sortable & Paginated)',
          extra: PiSpace(
            wrap: true,
            gap: 3,
            children: <Widget>[
              PiSwitch(
                checked: _tableStriped,
                size: PiSwitchSize.sm,
                label: 'Striped',
                onChanged: (bool v) => setState(() => _tableStriped = v),
              ),
              PiSwitch(
                checked: _tableBordered,
                size: PiSwitchSize.sm,
                label: 'Bordered',
                onChanged: (bool v) => setState(() => _tableBordered = v),
              ),
              PiSwitch(
                checked: _tableLoading,
                size: PiSwitchSize.sm,
                label: 'Loading',
                onChanged: (bool v) => setState(() => _tableLoading = v),
              ),
              PiSwitch(
                checked: _tableEmpty,
                size: PiSwitchSize.sm,
                label: 'Empty',
                onChanged: (bool v) => setState(() => _tableEmpty = v),
              ),
            ],
          ),
          body: PiTable<({String pkg, String version, int widgets, String status})>(
            striped: _tableStriped,
            bordered: _tableBordered,
            loading: _tableLoading,
            pageSize: 4,
            emptyTitle: 'No packages matched',
            emptyDescription: 'Toggle Empty off to restore the workspace catalog.',
            rows: _tableEmpty ? const <({String pkg, String version, int widgets, String status})>[] : _packageRows,
            columns: <PiTableColumn<({String pkg, String version, int widgets, String status})>>[
              PiTableColumn<({String pkg, String version, int widgets, String status})>(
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
              PiTableColumn<({String pkg, String version, int widgets, String status})>(
                key: 'version',
                title: 'Version',
                flex: 1,
                cellBuilder: (_, row) => Text(row.version),
              ),
              PiTableColumn<({String pkg, String version, int widgets, String status})>(
                key: 'widgets',
                title: 'Widgets',
                flex: 1,
                isNumeric: true,
                sortable: true,
                sortCompare: (a, b) => a.widgets.compareTo(b.widgets),
                cellBuilder: (_, row) => Text('${row.widgets}'),
              ),
              PiTableColumn<({String pkg, String version, int widgets, String status})>(
                key: 'status',
                title: 'Status',
                flex: 2,
                cellBuilder: (_, row) => PiBadge(
                  label: row.status,
                  variant: row.status == 'Stable'
                      ? PiBadgeVariant.success
                      : PiBadgeVariant.warning,
                  showDot: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiEmpty',
          body: PiEmpty(
            title: 'No audit logs yet',
            description:
                'Events from your design system workspace will appear here once recorded.',
            action: PiButton(
              label: 'Refresh Feed',
              size: PiButtonSize.sm,
              leadingIcon: const PiIcon(PiIcons.refresh),
              onPressed: () {},
            ),
          ),
        ),
      ],
    );
  }
}
