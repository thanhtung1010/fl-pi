import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

import 'pi_demo_box.dart';
import 'pi_docs_constants.dart';

class PiCommandPage extends StatefulWidget {
  const PiCommandPage({
    super.key,
    required this.onOpenGlobalCommand,
  });

  final VoidCallback onOpenGlobalCommand;

  @override
  State<PiCommandPage> createState() => _PiCommandPageState();
}

class _PiCommandPageState extends State<PiCommandPage> {
  String _lastExecuted = 'None yet';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.command),
        PiDemoBox(
          title: 'Global Shortcut & Inline PiCommandPalette',
          extra: PiBadge(
            label: 'Last: $_lastExecuted',
            variant: PiBadgeVariant.primary,
          ),
          code: '''PiCommandPalette(
  autofocus: false,
  onSelect: (PiCommandItem item) => PiToast.info(context, item.label),
  items: const <PiCommandItem>[
    PiCommandItem(
      id: 'new-token',
      label: 'Create Semantic Token',
      description: 'Add a new color or spacing metric',
      icon: PiIcons.palette,
      group: 'Design System',
      shortcut: '⌘N',
    ),
    PiCommandItem(
      id: 'analyze',
      label: 'Run Workspace Analyze',
      icon: PiIcons.code,
      group: 'Tooling',
      shortcut: '⌘⇧A',
    ),
  ],
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PiButton(
                label: 'Open Global Command Palette (⌘K)',
                leadingIcon: const PiIcon(PiIcons.search),
                onPressed: widget.onOpenGlobalCommand,
              ),
              const SizedBox(height: PiSpacing.lg),
              const PiDivider(label: 'Embedded Inline Palette'),
              const SizedBox(height: PiSpacing.md),
              PiCommandPalette(
                autofocus: false,
                onSelect: (PiCommandItem item) {
                  setState(() => _lastExecuted = item.label);
                  PiToast.info(context, 'Executed: ${item.label}');
                },
                items: const <PiCommandItem>[
                  PiCommandItem(
                    id: 'new-token',
                    label: 'Create Semantic Token',
                    description: 'Add a new color or spacing metric',
                    icon: PiIcons.palette,
                    group: 'Design System',
                    shortcut: '⌘N',
                  ),
                  PiCommandItem(
                    id: 'run-analyze',
                    label: 'Run Workspace Analyze',
                    description: 'Verify strict types and lint rules',
                    icon: PiIcons.code,
                    group: 'Tooling',
                    shortcut: '⌘⇧A',
                  ),
                  PiCommandItem(
                    id: 'locked',
                    label: 'Publish to pub.dev (Disabled)',
                    icon: PiIcons.lock,
                    group: 'Tooling',
                    disabled: true,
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

class PiTransferPage extends StatefulWidget {
  const PiTransferPage({super.key});

  @override
  State<PiTransferPage> createState() => _PiTransferPageState();
}

class _PiTransferPageState extends State<PiTransferPage> {
  bool _oneWay = false;
  List<String> _targetKeys = <String>['command', 'tour'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.transfer),
        PiDemoBox(
          title: 'Dual-List Searchable Module Transfer',
          extra: PiSwitch(
            checked: _oneWay,
            size: PiSwitchSize.sm,
            label: 'One-Way',
            onChanged: (bool v) => setState(() => _oneWay = v),
          ),
          code: '''PiTransfer(
  sourceTitle: 'Available Modules',
  targetTitle: 'Enabled in Bundle',
  oneWay: _oneWay,
  targetKeys: _targetKeys,
  onChanged: (List<String> next) => setState(() => _targetKeys = next),
  dataSource: const <PiTransferItem>[
    PiTransferItem(key: 'command', title: 'fl_pi_command', description: 'Cmd+K palette'),
    PiTransferItem(key: 'tour', title: 'fl_pi_tour', description: 'Spotlight guide'),
    PiTransferItem(key: 'transfer', title: 'fl_pi_transfer', description: 'Dual-list transfer'),
  ],
)''',
          child: PiTransfer(
            sourceTitle: 'Available Modules',
            targetTitle: 'Enabled in Bundle',
            oneWay: _oneWay,
            targetKeys: _targetKeys,
            onChanged: (List<String> next) =>
                setState(() => _targetKeys = next),
            dataSource: const <PiTransferItem>[
              PiTransferItem(
                key: 'command',
                title: 'fl_pi_command',
                description: 'Cmd+K command palette',
              ),
              PiTransferItem(
                key: 'tour',
                title: 'fl_pi_tour',
                description: 'Spotlight onboarding guide',
              ),
              PiTransferItem(
                key: 'transfer',
                title: 'fl_pi_transfer',
                description: 'Dual-list searchable transfer',
              ),
              PiTransferItem(
                key: 'geo',
                title: 'fl_pi_geo',
                description: 'VN address & coordinate picker',
              ),
              PiTransferItem(
                key: 'feedback',
                title: 'fl_pi_feedback',
                description: 'Alerts, toasts, modals & drawers',
              ),
              PiTransferItem(
                key: 'legacy',
                title: 'legacy_adapter',
                description: 'Deprecated (disabled)',
                disabled: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiTourPage extends StatefulWidget {
  const PiTourPage({super.key});

  @override
  State<PiTourPage> createState() => _PiTourPageState();
}

class _PiTourPageState extends State<PiTourPage> {
  final GlobalKey _startKey = GlobalKey();
  final GlobalKey _statusKey = GlobalKey();
  bool _open = false;
  int _step = 0;
  int _completions = 0;

  @override
  Widget build(BuildContext context) {
    return PiTour(
      open: _open,
      currentStep: _step,
      onStepChanged: (int idx) => setState(() => _step = idx),
      onClose: () => setState(() => _open = false),
      onFinish: () {
        setState(() => _completions++);
        PiToast.success(context, 'Onboarding tour completed');
      },
      steps: <PiTourStep>[
        PiTourStep(
          title: 'Start Interactive Tour',
          description:
              'PiTour highlights any target widget via GlobalKey cutout mask with smooth RectTween transitions.',
          targetKey: _startKey,
          placement: PiOverlayPlacement.bottomStart,
        ),
        PiTourStep(
          title: 'Clickable Step Dots & Status',
          description:
              'Click any progress dot, use Left/Right arrows, or press Escape to exit.',
          targetKey: _statusKey,
          placement: PiOverlayPlacement.bottom,
        ),
        const PiTourStep(
          title: 'Centered Modal Step',
          description:
              'When targetKey is omitted, PiTour centers gracefully inside the viewport.',
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const PiDocsPageHeader(page: PiDocsPage.tour),
          PiDemoBox(
            title: 'Spotlight Onboarding Walkthrough',
            extra: PiBadge(
              key: _statusKey,
              label: 'Completions: $_completions',
              variant: PiBadgeVariant.primary,
            ),
            code: '''PiTour(
  open: _open,
  currentStep: _step,
  onStepChanged: (int i) => setState(() => _step = i),
  onClose: () => setState(() => _open = false),
  steps: <PiTourStep>[
    PiTourStep(title: 'Step 1', description: 'Highlight a target widget.', targetKey: _startKey),
    const PiTourStep(title: 'Finished', description: 'Centered modal step.'),
  ],
  child: child,
)''',
            child: PiSpace(
              wrap: true,
              gap: 3,
              children: <Widget>[
                PiButton(
                  key: _startKey,
                  label: 'Start Spotlight Tour',
                  leadingIcon: const PiIcon(PiIcons.sparkles),
                  onPressed: () => setState(() {
                    _step = 0;
                    _open = true;
                  }),
                ),
                const PiText(
                  '3 steps: 2 anchored spotlight cutouts + 1 centered finish step.',
                  variant: PiTextVariant.caption,
                  tone: PiTextTone.muted,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
