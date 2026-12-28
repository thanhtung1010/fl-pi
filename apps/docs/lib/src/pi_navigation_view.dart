import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

/// Live interactive showcase for `fl_pi_navigation`.
class PiNavigationView extends StatefulWidget {
  const PiNavigationView({super.key});

  @override
  State<PiNavigationView> createState() => _PiNavigationViewState();
}

class _PiNavigationViewState extends State<PiNavigationView> {
  String _activeTab = 'overview';
  PiTabsVariant _tabsVariant = PiTabsVariant.underline;
  Axis _tabsOrientation = Axis.horizontal;
  String _selectedDropdown = 'None';
  String _selectedMenu = 'dashboard';
  bool _menuCollapsed = false;
  String _activeAnchor = 'getting-started';
  PiAnchorVariant _anchorVariant = PiAnchorVariant.line;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText('fl_pi_navigation', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Tabs, breadcrumbs, anchored dropdown menus, collapsible sidebar trees, page headers, floating action buttons, and anchor rails.',
          tone: PiTextTone.secondary,
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiTabs',
          extra: PiSpace(
            wrap: true,
            gap: 2,
            children: <Widget>[
              PiRadioGroup<PiTabsVariant>(
                style: PiRadioGroupStyle.button,
                value: _tabsVariant,
                onChanged: (PiTabsVariant v) => setState(() => _tabsVariant = v),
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
                value: _tabsOrientation,
                onChanged: (Axis v) => setState(() => _tabsOrientation = v),
                options: const <PiRadioOption<Axis>>[
                  PiRadioOption<Axis>(
                    value: Axis.horizontal,
                    label: 'Horizontal',
                  ),
                  PiRadioOption<Axis>(
                    value: Axis.vertical,
                    label: 'Vertical',
                  ),
                ],
              ),
            ],
          ),
          body: PiTabs(
            variant: _tabsVariant,
            orientation: _tabsOrientation,
            activeId: _activeTab,
            onChanged: (String id) => setState(() => _activeTab = id),
            items: const <PiTabItem>[
              PiTabItem(
                id: 'overview',
                label: 'Overview',
                icon: PiIcons.compass,
                content: PiText(
                  'Overview panel — focus any tab and press Left/Right arrow keys or Home/End to test roving keyboard navigation.',
                ),
              ),
              PiTabItem(
                id: 'releases',
                label: 'Releases',
                icon: PiIcons.tag,
                badge: '4',
                content: PiText(
                  'Release artifacts for fl_pi_base and all 5 core packages.',
                ),
              ),
              PiTabItem(
                id: 'locked',
                label: 'Enterprise (Disabled)',
                icon: PiIcons.lock,
                disabled: true,
              ),
              PiTabItem(
                id: 'settings',
                label: 'Settings',
                icon: PiIcons.settings,
                content: PiText(
                  'Workspace preferences and preset configuration.',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiBreadcrumb & PiPageHeader',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PiBreadcrumb(
                maxItems: 3,
                items: <PiBreadcrumbItem>[
                  PiBreadcrumbItem(
                    label: 'Home',
                    icon: PiIcons.home,
                    onTap: () {},
                  ),
                  PiBreadcrumbItem(label: 'Workspace', onTap: () {}),
                  PiBreadcrumbItem(label: 'Design System', onTap: () {}),
                  const PiBreadcrumbItem(
                    label: 'Navigation',
                    icon: PiIcons.compass,
                  ),
                ],
              ),
              const SizedBox(height: PiSpacing.lg),
              PiPageHeader(
                title: 'Release Pipeline',
                subTitle: 'Inspect workspace packages and verify parity',
                showBack: true,
                onBack: () {},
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
                      onPressed: () {},
                    ),
                    PiButton(
                      label: 'Deploy',
                      size: PiButtonSize.sm,
                      onPressed: () {},
                    ),
                  ],
                ),
                footer: const PiText(
                  'Last verified 2 minutes ago · 6 workspace packages active',
                  variant: PiTextVariant.caption,
                  tone: PiTextTone.muted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiDropdown & PiFloatButton',
          extra: PiBadge(
            label: 'Last action: $_selectedDropdown',
            variant: PiBadgeVariant.outline,
          ),
          body: Wrap(
            spacing: 24,
            runSpacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              PiDropdown(
                onSelect: (PiDropdownItem item) =>
                    setState(() => _selectedDropdown = item.label),
                items: const <PiDropdownItem>[
                  PiDropdownItem(
                    id: 'edit',
                    label: 'Edit Design',
                    icon: PiIcons.edit,
                    shortcut: '⌘E',
                  ),
                  PiDropdownItem(
                    id: 'copy',
                    label: 'Duplicate Token',
                    icon: PiIcons.copy,
                    shortcut: '⌘D',
                  ),
                  PiDropdownItem(
                    id: 'disabled',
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
              PiSpace(
                gap: 3,
                children: <Widget>[
                  PiFloatButton(
                    icon: PiIcons.sparkles,
                    type: PiFloatButtonType.primary,
                    tooltip: 'AI Assistant',
                    onPressed: () =>
                        setState(() => _selectedDropdown = 'Float Primary'),
                  ),
                  PiFloatButton(
                    icon: PiIcons.bell,
                    type: PiFloatButtonType.sweet,
                    badgeCount: 12,
                    tooltip: 'Notifications',
                    onPressed: () =>
                        setState(() => _selectedDropdown = 'Float Bell'),
                  ),
                  PiFloatButtonGroup(
                    tooltip: 'Quick Actions',
                    children: <Widget>[
                      PiFloatButton(
                        icon: PiIcons.edit,
                        size: PiFloatButtonSize.sm,
                        tooltip: 'New Note',
                        onPressed: () =>
                            setState(() => _selectedDropdown = 'New Note'),
                      ),
                      PiFloatButton(
                        icon: PiIcons.search,
                        size: PiFloatButtonSize.sm,
                        tooltip: 'Quick Find',
                        onPressed: () =>
                            setState(() => _selectedDropdown = 'Quick Find'),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final Widget menuCard = PiCard(
              title: 'PiMenu (Collapsible)',
              extra: PiSwitch(
                checked: _menuCollapsed,
                size: PiSwitchSize.sm,
                label: 'Collapse',
                onChanged: (bool v) => setState(() => _menuCollapsed = v),
              ),
              body: PiMenu(
                collapsed: _menuCollapsed,
                selectedId: _selectedMenu,
                onSelect: (String id) => setState(() => _selectedMenu = id),
                items: const <PiMenuItem>[
                  PiMenuItem(
                    id: 'dashboard',
                    label: 'Dashboard',
                    icon: PiIcons.home,
                  ),
                  PiMenuItem(
                    id: 'components',
                    label: 'Components',
                    icon: PiIcons.layers,
                    badge: '34',
                    children: <PiMenuItem>[
                      PiMenuItem(id: 'buttons', label: 'Buttons'),
                      PiMenuItem(id: 'overlays', label: 'Overlays'),
                    ],
                  ),
                  PiMenuItem(
                    id: 'team',
                    label: 'Team',
                    icon: PiIcons.users,
                  ),
                ],
              ),
            );

            final Widget anchorCard = PiCard(
              title: 'PiAnchor',
              extra: PiRadioGroup<PiAnchorVariant>(
                style: PiRadioGroupStyle.button,
                value: _anchorVariant,
                onChanged: (PiAnchorVariant v) =>
                    setState(() => _anchorVariant = v),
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
              body: PiAnchor(
                variant: _anchorVariant,
                activeId: _activeAnchor,
                onSelect: (String id) => setState(() => _activeAnchor = id),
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
                  PiAnchorItem(id: 'accessibility', title: 'Accessibility'),
                ],
              ),
            );

            if (constraints.maxWidth >= 720) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: menuCard),
                  const SizedBox(width: PiSpacing.xl),
                  Expanded(child: anchorCard),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                menuCard,
                const SizedBox(height: PiSpacing.xl),
                anchorCard,
              ],
            );
          },
        ),
      ],
    );
  }
}
