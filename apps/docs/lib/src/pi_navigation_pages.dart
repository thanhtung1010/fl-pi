import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

import 'pi_demo_box.dart';
import 'pi_docs_constants.dart';

class PiTabsPage extends StatefulWidget {
  const PiTabsPage({super.key});

  @override
  State<PiTabsPage> createState() => _PiTabsPageState();
}

class _PiTabsPageState extends State<PiTabsPage> {
  String _activeTab = 'overview';
  PiTabsVariant _variant = PiTabsVariant.underline;
  Axis _orientation = Axis.horizontal;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.tabs),
        PiDemoBox(
          title: 'Underline & Pill Tabs',
          description: 'Supports horizontal/vertical orientations, icons, badges, disabled tabs, and keyboard arrows.',
          extra: PiSpace(
            wrap: true,
            gap: 2,
            children: <Widget>[
              PiRadioGroup<PiTabsVariant>(
                style: PiRadioGroupStyle.button,
                value: _variant,
                onChanged: (PiTabsVariant v) => setState(() => _variant = v),
                options: const <PiRadioOption<PiTabsVariant>>[
                  PiRadioOption<PiTabsVariant>(
                    value: PiTabsVariant.underline,
                    label: 'Underline',
                  ),
                  PiRadioOption<PiTabsVariant>(
                    value: PiTabsVariant.pill,
                    label: 'Pill',
                  ),
                ],
              ),
              PiRadioGroup<Axis>(
                style: PiRadioGroupStyle.button,
                value: _orientation,
                onChanged: (Axis v) => setState(() => _orientation = v),
                options: const <PiRadioOption<Axis>>[
                  PiRadioOption<Axis>(
                    value: Axis.horizontal,
                    label: 'Horizontal',
                  ),
                  PiRadioOption<Axis>(value: Axis.vertical, label: 'Vertical'),
                ],
              ),
            ],
          ),
          code:
              '''PiTabs(
  variant: PiTabsVariant.${_variant.name},
  orientation: Axis.${_orientation.name},
  activeId: _activeTab,
  onChanged: (String id) => setState(() => _activeTab = id),
  items: const <PiTabItem>[
    PiTabItem(id: 'overview', label: 'Overview', icon: PiIcons.compass, content: PiText('Overview panel')),
    PiTabItem(id: 'releases', label: 'Releases', icon: PiIcons.tag, badge: '4', content: PiText('Release notes')),
    PiTabItem(id: 'settings', label: 'Settings', icon: PiIcons.settings, content: PiText('Preferences')),
  ],
)''',
          child: PiTabs(
            variant: _variant,
            orientation: _orientation,
            activeId: _activeTab,
            onChanged: (String id) => setState(() => _activeTab = id),
            items: const <PiTabItem>[
              PiTabItem(
                id: 'overview',
                label: 'Overview',
                icon: PiIcons.compass,
                content: PiText(
                  'Overview panel — focus any tab and use Left/Right arrows or Home/End for roving keyboard focus.',
                ),
              ),
              PiTabItem(
                id: 'releases',
                label: 'Releases',
                icon: PiIcons.tag,
                badge: '4',
                content: PiText(
                  'Published packages across fl_pi_base, core categories, and standalone modules.',
                ),
              ),
              PiTabItem(
                id: 'locked',
                label: 'Disabled',
                icon: PiIcons.lock,
                disabled: true,
              ),
              PiTabItem(
                id: 'settings',
                label: 'Settings',
                icon: PiIcons.settings,
                content: PiText('Workspace preferences and preset defaults.'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiBreadcrumbPage extends StatelessWidget {
  const PiBreadcrumbPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.breadcrumb),
        PiDemoBox(
          title: 'Collapsible Breadcrumb Trail',
          description: 'Automatically collapses intermediate ancestors when maxItems is exceeded.',
          code: '''PiBreadcrumb(
  maxItems: 3,
  items: <PiBreadcrumbItem>[
    PiBreadcrumbItem(label: 'Home', icon: PiIcons.home, onTap: () {}),
    PiBreadcrumbItem(label: 'Workspace', onTap: () {}),
    PiBreadcrumbItem(label: 'Design System', onTap: () {}),
    const PiBreadcrumbItem(label: 'Breadcrumb', icon: PiIcons.compass),
  ],
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PiBreadcrumb(
                items: <PiBreadcrumbItem>[
                  PiBreadcrumbItem(
                    label: 'Home',
                    icon: PiIcons.home,
                    onTap: () => PiToast.info(context, 'Navigated to Home'),
                  ),
                  PiBreadcrumbItem(
                    label: 'Widgets',
                    onTap: () => PiToast.info(context, 'Navigated to Widgets'),
                  ),
                  const PiBreadcrumbItem(
                    label: 'Breadcrumb',
                    icon: PiIcons.compass,
                  ),
                ],
              ),
              const SizedBox(height: PiSpacing.lg),
              const PiDivider(label: 'Collapsed (maxItems: 3)'),
              const SizedBox(height: PiSpacing.md),
              PiBreadcrumb(
                maxItems: 3,
                items: <PiBreadcrumbItem>[
                  PiBreadcrumbItem(
                    label: 'Home',
                    icon: PiIcons.home,
                    onTap: () {},
                  ),
                  PiBreadcrumbItem(label: 'Workspace', onTap: () {}),
                  PiBreadcrumbItem(label: 'Packages', onTap: () {}),
                  PiBreadcrumbItem(label: 'Navigation', onTap: () {}),
                  const PiBreadcrumbItem(label: 'Breadcrumb'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiDropdownPage extends StatefulWidget {
  const PiDropdownPage({super.key});

  @override
  State<PiDropdownPage> createState() => _PiDropdownPageState();
}

class _PiDropdownPageState extends State<PiDropdownPage> {
  String _selected = 'None';
  String _cascadingSelected = 'None';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.dropdown),
        PiDemoBox(
          title: 'Anchored Action Dropdown',
          extra: PiBadge(
            label: 'Last: $_selected',
            variant: PiBadgeVariant.outline,
          ),
          code: '''PiDropdown(
  onSelect: (PiDropdownItem item) => setState(() => _selected = item.label),
  items: const <PiDropdownItem>[
    PiDropdownItem(id: 'edit', label: 'Edit Token', icon: PiIcons.edit, shortcut: '⌘E'),
    PiDropdownItem(id: 'copy', label: 'Duplicate', icon: PiIcons.copy, shortcut: '⌘D'),
    PiDropdownItem(id: 'archive', label: 'Archive', icon: PiIcons.folder, disabled: true),
    PiDropdownItem(id: 'delete', label: 'Delete', icon: PiIcons.trash, danger: true, dividerBefore: true),
  ],
  child: PiButton(
    label: 'Actions Menu',
    variant: PiButtonVariant.outline,
    trailingIcon: const PiDropdownChevron(),
    onPressed: () {},
  ),
)''',
          child: PiDropdown(
            onSelect: (PiDropdownItem item) {
              setState(() => _selected = item.label);
              PiToast.info(context, 'Selected: ${item.label}');
            },
            items: const <PiDropdownItem>[
              PiDropdownItem(
                id: 'edit',
                label: 'Edit Token',
                icon: PiIcons.edit,
                shortcut: '⌘E',
              ),
              PiDropdownItem(
                id: 'copy',
                label: 'Duplicate',
                icon: PiIcons.copy,
                shortcut: '⌘D',
              ),
              PiDropdownItem(
                id: 'archive',
                label: 'Archive (Disabled)',
                icon: PiIcons.folder,
                disabled: true,
              ),
              PiDropdownItem(
                id: 'delete',
                label: 'Delete Package',
                icon: PiIcons.trash,
                danger: true,
                dividerBefore: true,
              ),
            ],
            child: PiButton(
              label: 'Actions Menu',
              variant: PiButtonVariant.outline,
              trailingIcon: const PiDropdownChevron(),
              onPressed: () {},
            ),
          ),
        ),
        const SizedBox(height: PiSpacing.lg),
        PiDemoBox(
          title: 'Cascading Menu',
          description:
              'Nested submenus via PiDropdownItem.children with 120ms hover-intent, tap toggle, automatic viewport flip, ArrowRight/ArrowLeft keyboard navigation, and disabled submenu guards.',
          extra: PiBadge(
            label: 'Last: $_cascadingSelected',
            variant: PiBadgeVariant.outline,
          ),
          code: '''PiDropdown(
  onSelect: (PiDropdownItem item) =>
      setState(() => _cascadingSelected = item.label),
  items: const <PiDropdownItem>[
    PiDropdownItem(id: '1', label: '1st menu item'),
    PiDropdownItem(id: '2', label: '2nd menu item'),
    PiDropdownItem(
      id: 'sub',
      label: 'sub menu',
      children: <PiDropdownItem>[
        PiDropdownItem(id: '3', label: '3rd menu item'),
        PiDropdownItem(id: '4', label: '4th menu item'),
      ],
    ),
    PiDropdownItem(
      id: 'disabled-sub',
      label: 'disabled sub menu',
      disabled: true,
      children: <PiDropdownItem>[
        PiDropdownItem(id: '5', label: '5th menu item'),
        PiDropdownItem(id: '6', label: '6th menu item'),
      ],
    ),
  ],
  child: PiButton(
    label: 'Cascading Menu',
    variant: PiButtonVariant.outline,
    trailingIcon: const PiDropdownChevron(),
    onPressed: () {},
  ),
)''',
          child: PiDropdown(
            onSelect: (PiDropdownItem item) {
              setState(() => _cascadingSelected = item.label);
              PiToast.info(context, 'Selected: ${item.label}');
            },
            items: const <PiDropdownItem>[
              PiDropdownItem(id: '1', label: '1st menu item'),
              PiDropdownItem(id: '2', label: '2nd menu item'),
              PiDropdownItem(
                id: 'sub',
                label: 'sub menu',
                children: <PiDropdownItem>[
                  PiDropdownItem(id: '3', label: '3rd menu item'),
                  PiDropdownItem(id: '4', label: '4th menu item'),
                ],
              ),
              PiDropdownItem(
                id: 'disabled-sub',
                label: 'disabled sub menu',
                disabled: true,
                children: <PiDropdownItem>[
                  PiDropdownItem(id: '5', label: '5th menu item'),
                  PiDropdownItem(id: '6', label: '6th menu item'),
                ],
              ),
            ],
            child: PiButton(
              label: 'Cascading Menu',
              variant: PiButtonVariant.outline,
              trailingIcon: const PiDropdownChevron(),
              onPressed: () {},
            ),
          ),
        ),
      ],
    );
  }
}

class PiMenuPage extends StatefulWidget {
  const PiMenuPage({super.key});

  @override
  State<PiMenuPage> createState() => _PiMenuPageState();
}

class _PiMenuPageState extends State<PiMenuPage> {
  String _selectedId = 'dashboard';
  bool _collapsed = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.menu),
        PiDemoBox(
          title: 'Collapsible Sidebar Tree Menu',
          description: 'Includes 9px clean spacing between the active vertical bar and item icon, expandable groups, and icon-rail collapse mode.',
          extra: PiSwitch(
            checked: _collapsed,
            size: PiSwitchSize.sm,
            label: 'Icon Rail',
            onChanged: (bool v) => setState(() => _collapsed = v),
          ),
          code: '''PiMenu(
  collapsed: _collapsed,
  selectedId: _selectedId,
  onSelect: (String id) => setState(() => _selectedId = id),
  items: const <PiMenuItem>[
    PiMenuItem(id: 'dashboard', label: 'Dashboard', icon: PiIcons.home),
    PiMenuItem(
      id: 'widgets',
      label: 'Widgets',
      icon: PiIcons.layers,
      badge: '51',
      children: <PiMenuItem>[
        PiMenuItem(id: 'buttons', label: 'Buttons'),
        PiMenuItem(id: 'overlays', label: 'Overlays'),
      ],
    ),
    PiMenuItem(id: 'team', label: 'Team', icon: PiIcons.users),
  ],
)''',
          child: Align(
            alignment: Alignment.centerLeft,
            child: PiMenu(
              collapsed: _collapsed,
              selectedId: _selectedId,
              onSelect: (String id) => setState(() => _selectedId = id),
              items: const <PiMenuItem>[
                PiMenuItem(
                  id: 'dashboard',
                  label: 'Dashboard',
                  icon: PiIcons.home,
                ),
                PiMenuItem(
                  id: 'widgets',
                  label: 'Widgets',
                  icon: PiIcons.layers,
                  badge: '51',
                  children: <PiMenuItem>[
                    PiMenuItem(id: 'buttons', label: 'Buttons'),
                    PiMenuItem(id: 'overlays', label: 'Overlays'),
                  ],
                ),
                PiMenuItem(id: 'team', label: 'Team', icon: PiIcons.users),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class PiPageHeaderPage extends StatelessWidget {
  const PiPageHeaderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.pageHeader),
        PiDemoBox(
          title: 'Page Header with Back Action, Tags & Footer',
          code: '''PiPageHeader(
  title: 'Release Pipeline',
  subTitle: 'Inspect workspace packages and verify parity',
  showBack: true,
  onBack: () {},
  tags: const PiBadge(label: 'Healthy', variant: PiBadgeVariant.success, showDot: true),
  extra: PiSpace(
    gap: 2,
    children: <Widget>[
      PiButton(label: 'Export', size: PiButtonSize.sm, variant: PiButtonVariant.outline, onPressed: () {}),
      PiButton(label: 'Deploy', size: PiButtonSize.sm, onPressed: () {}),
    ],
  ),
  footer: const PiText('Last verified 2 minutes ago', variant: PiTextVariant.caption, tone: PiTextTone.muted),
)''',
          child: PiPageHeader(
            title: 'Release Pipeline',
            subTitle: 'Inspect workspace packages and verify parity',
            showBack: true,
            onBack: () => PiToast.info(context, 'Back action triggered'),
            tags: const PiBadge(
              label: 'Healthy',
              variant: PiBadgeVariant.success,
              showDot: true,
            ),
            extra: PiSpace(
              gap: 2,
              children: <Widget>[
                PiButton(
                  label: 'Export',
                  size: PiButtonSize.sm,
                  variant: PiButtonVariant.outline,
                  leadingIcon: const PiIcon(PiIcons.externalLink),
                  onPressed: () => PiToast.info(context, 'Export queued'),
                ),
                PiButton(
                  label: 'Deploy',
                  size: PiButtonSize.sm,
                  onPressed: () => PiToast.success(context, 'Deploy triggered'),
                ),
              ],
            ),
            footer: const PiText(
              'Last verified 2 minutes ago · 10 workspace packages active',
              variant: PiTextVariant.caption,
              tone: PiTextTone.muted,
            ),
          ),
        ),
      ],
    );
  }
}

class PiAnchorPage extends StatefulWidget {
  const PiAnchorPage({super.key});

  @override
  State<PiAnchorPage> createState() => _PiAnchorPageState();
}

class _PiAnchorPageState extends State<PiAnchorPage> {
  String _activeId = 'getting-started';
  PiAnchorVariant _variant = PiAnchorVariant.line;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.anchor),
        PiDemoBox(
          title: 'Anchor Outline Variants',
          extra: PiRadioGroup<PiAnchorVariant>(
            style: PiRadioGroupStyle.button,
            value: _variant,
            onChanged: (PiAnchorVariant v) => setState(() => _variant = v),
            options: const <PiRadioOption<PiAnchorVariant>>[
              PiRadioOption<PiAnchorVariant>(
                value: PiAnchorVariant.line,
                label: 'Line',
              ),
              PiRadioOption<PiAnchorVariant>(
                value: PiAnchorVariant.pill,
                label: 'Pill',
              ),
              PiRadioOption<PiAnchorVariant>(
                value: PiAnchorVariant.dot,
                label: 'Dot',
              ),
            ],
          ),
          code:
              '''PiAnchor(
  variant: PiAnchorVariant.${_variant.name},
  activeId: _activeId,
  onSelect: (String id) => setState(() => _activeId = id),
  items: const <PiAnchorItem>[
    PiAnchorItem(
      id: 'getting-started',
      title: 'Getting Started',
      children: <PiAnchorItem>[
        PiAnchorItem(id: 'install', title: 'Installation'),
        PiAnchorItem(id: 'theme', title: 'Theme Setup'),
      ],
    ),
    PiAnchorItem(id: 'tokens', title: 'Design Tokens'),
    PiAnchorItem(id: 'a11y', title: 'Accessibility'),
  ],
)''',
          child: PiAnchor(
            variant: _variant,
            activeId: _activeId,
            onSelect: (String id) => setState(() => _activeId = id),
            items: const <PiAnchorItem>[
              PiAnchorItem(
                id: 'getting-started',
                title: 'Getting Started',
                children: <PiAnchorItem>[
                  PiAnchorItem(id: 'install', title: 'Installation'),
                  PiAnchorItem(id: 'theme', title: 'Theme Setup'),
                ],
              ),
              PiAnchorItem(id: 'tokens', title: 'Design Tokens'),
              PiAnchorItem(id: 'a11y', title: 'Accessibility'),
            ],
          ),
        ),
      ],
    );
  }
}

class PiContextMenuPage extends StatefulWidget {
  const PiContextMenuPage({super.key});

  @override
  State<PiContextMenuPage> createState() => _PiContextMenuPageState();
}

class _PiContextMenuPageState extends State<PiContextMenuPage> {
  String _lastAction = 'Right-click or long-press the card below';

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.contextMenu),
        PiDemoBox(
          title: 'Right-Click / Long-Press Context Menu',
          extra: PiBadge(label: _lastAction, variant: PiBadgeVariant.outline),
          code: '''PiContextMenu(
  onSelect: (PiDropdownItem item) => PiMessage.info(context, item.label),
  items: const <PiDropdownItem>[
    PiDropdownItem(id: 'copy', label: 'Copy Token', icon: PiIcons.copy, shortcut: '⌘C'),
    PiDropdownItem(id: 'edit', label: 'Inspect', icon: PiIcons.edit, shortcut: '⌘I'),
    PiDropdownItem(id: 'delete', label: 'Delete', icon: PiIcons.trash, danger: true, dividerBefore: true),
  ],
  child: surface,
)''',
          child: PiContextMenu(
            onSelect: (PiDropdownItem item) {
              setState(() => _lastAction = 'Selected: ${item.label}');
              PiMessage.info(context, 'Context menu: ${item.label}');
            },
            items: const <PiDropdownItem>[
              PiDropdownItem(
                id: 'copy',
                label: 'Copy Token',
                icon: PiIcons.copy,
                shortcut: '⌘C',
              ),
              PiDropdownItem(
                id: 'edit',
                label: 'Inspect Element',
                icon: PiIcons.edit,
                shortcut: '⌘I',
              ),
              PiDropdownItem(
                id: 'delete',
                label: 'Delete Item',
                icon: PiIcons.trash,
                danger: true,
                dividerBefore: true,
              ),
            ],
            child: Container(
              height: 120,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.colors.bgSubtle,
                borderRadius: BorderRadius.circular(theme.radii.md),
                border: Border.all(
                  color: theme.colors.borderStrong,
                  width: theme.borders.thin,
                ),
              ),
              child: const PiText(
                'Right-click (or long-press on touch) anywhere inside this box',
                tone: PiTextTone.secondary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
