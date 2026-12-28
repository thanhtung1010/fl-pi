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

class PiEditorPage extends StatelessWidget {
  const PiEditorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PiDocsPageHeader(page: PiDocsPage.editor),
        PiDemoBox(
          title: 'Rich Text Formatting Editor',
          code: '''const PiEditor(
  initialValue: '# fl-pi Architecture\\n\\nBuild **crisp**, *platform-independent* UI primitives.',
)''',
          child: PiEditor(
            initialValue:
                '# fl-pi Architecture\n\nBuild **crisp**, *platform-independent* UI primitives with [fl-pi docs](https://fl-pi.tfe.id.vn).\n\n- Zero Material dependencies in widget trees\n- Strict `*_constants.dart` vs `*_utils.dart` separation\n\n> Modern rounded surfaces & Pixel 8-bit frames from one token engine.',
          ),
        ),
      ],
    );
  }
}

class PiOtpInputPage extends StatefulWidget {
  const PiOtpInputPage({super.key});

  @override
  State<PiOtpInputPage> createState() => _PiOtpInputPageState();
}

class _PiOtpInputPageState extends State<PiOtpInputPage> {
  String _otp = '';
  bool _mask = false;
  bool _error = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.otpInput),
        PiDemoBox(
          title: '6-Digit Verification Input',
          extra: PiSpace(
            gap: 3,
            children: <Widget>[
              PiSwitch(
                checked: _mask,
                size: PiSwitchSize.sm,
                label: 'Mask',
                onChanged: (bool v) => setState(() => _mask = v),
              ),
              PiSwitch(
                checked: _error,
                size: PiSwitchSize.sm,
                label: 'Error',
                onChanged: (bool v) => setState(() => _error = v),
              ),
            ],
          ),
          code: '''PiOtpInput(
  label: '6-Digit Verification Code',
  value: _otp,
  length: 6,
  separatorIndex: 3,
  mask: _mask,
  onChanged: (String v) => setState(() => _otp = v),
  onCompleted: (String code) => PiToast.success(context, 'OTP: \$code'),
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PiOtpInput(
                label: '6-Digit Verification Code (supports full paste)',
                value: _otp,
                length: 6,
                separatorIndex: 3,
                mask: _mask,
                errorText: _error ? 'Verification code expired.' : null,
                onChanged: (String v) => setState(() => _otp = v),
                onCompleted: (String code) =>
                    PiToast.success(context, 'OTP Completed: $code'),
              ),
              const SizedBox(height: PiSpacing.md),
              PiSpace(
                gap: 2,
                children: <Widget>[
                  PiButton(
                    label: 'Fill 482910',
                    size: PiButtonSize.sm,
                    variant: PiButtonVariant.outline,
                    onPressed: () => setState(() => _otp = '482910'),
                  ),
                  PiButton(
                    label: 'Clear',
                    size: PiButtonSize.sm,
                    variant: PiButtonVariant.ghost,
                    onPressed: () => setState(() => _otp = ''),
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

class PiRatePage extends StatefulWidget {
  const PiRatePage({super.key});

  @override
  State<PiRatePage> createState() => _PiRatePageState();
}

class _PiRatePageState extends State<PiRatePage> {
  double _rating = 3.5;
  bool _allowHalf = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.rate),
        PiDemoBox(
          title: 'Half-Star Rating & Read-Only Display',
          extra: PiSwitch(
            checked: _allowHalf,
            size: PiSwitchSize.sm,
            label: 'Half Stars',
            onChanged: (bool v) => setState(() => _allowHalf = v),
          ),
          code: '''PiRate(
  value: _rating,
  allowHalf: _allowHalf,
  size: PiRateSize.lg,
  showLabel: true,
  tooltips: const <String>['Needs work', 'Fair', 'Good', 'Great', 'Outstanding'],
  onChanged: (double v) => setState(() => _rating = v),
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PiRate(
                value: _rating,
                allowHalf: _allowHalf,
                size: PiRateSize.lg,
                showLabel: true,
                tooltips: const <String>[
                  'Needs work',
                  'Fair',
                  'Good',
                  'Great',
                  'Outstanding',
                ],
                onChanged: (double v) => setState(() => _rating = v),
              ),
              const SizedBox(height: PiSpacing.md),
              const PiRate(
                value: 4.5,
                allowHalf: true,
                readOnly: true,
                size: PiRateSize.sm,
                showLabel: true,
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
  List<String> _targetKeys = <String>['qr', 'tour'];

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
    PiTransferItem(key: 'qr', title: 'fl_pi_qr', description: 'Pure-Flutter QR'),
    PiTransferItem(key: 'tour', title: 'fl_pi_tour', description: 'Spotlight guide'),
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
                key: 'otp',
                title: 'fl_pi_otp_input',
                description: 'Multi-box PIN verification',
              ),
              PiTransferItem(
                key: 'qr',
                title: 'fl_pi_qr',
                description: 'Pure-Flutter QR generator',
              ),
              PiTransferItem(
                key: 'tour',
                title: 'fl_pi_tour',
                description: 'Spotlight onboarding guide',
              ),
              PiTransferItem(
                key: 'editor',
                title: 'fl_pi_editor',
                description: 'Rich text formatting editor',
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
          code: '''PiQr(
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
                          onChanged: (bool v) =>
                              setState(() => _showBadge = v),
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

class PiCalendarPage extends StatefulWidget {
  const PiCalendarPage({super.key});

  @override
  State<PiCalendarPage> createState() => _PiCalendarPageState();
}

class _PiCalendarPageState extends State<PiCalendarPage> {
  PiCalendarSelectionMode _mode = PiCalendarSelectionMode.range;
  bool _disableWeekends = false;
  DateTime _selectedDate = DateTime.now();
  PiDateRange _selectedRange = PiDateRange(
    start: DateTime.now(),
    end: DateTime.now().add(const Duration(days: 4)),
  );

  @override
  Widget build(BuildContext context) {
    final String summary = _mode == PiCalendarSelectionMode.single
        ? 'Selected: ${piFormatYmd(_selectedDate)}'
        : 'Range: ${_selectedRange.start != null ? piFormatYmd(_selectedRange.start!) : '—'} → ${_selectedRange.end != null ? piFormatYmd(_selectedRange.end!) : '—'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.calendar),
        PiDemoBox(
          title: 'Single Date & Range Picker',
          extra: PiSpace(
            wrap: true,
            gap: 2,
            children: <Widget>[
              PiSwitch(
                checked: _disableWeekends,
                size: PiSwitchSize.sm,
                label: 'Disable Weekends',
                onChanged: (bool v) => setState(() => _disableWeekends = v),
              ),
              PiRadioGroup<PiCalendarSelectionMode>(
                style: PiRadioGroupStyle.button,
                value: _mode,
                onChanged: (PiCalendarSelectionMode v) =>
                    setState(() => _mode = v),
                options: const <PiRadioOption<PiCalendarSelectionMode>>[
                  PiRadioOption<PiCalendarSelectionMode>(
                    value: PiCalendarSelectionMode.single,
                    label: 'Single',
                  ),
                  PiRadioOption<PiCalendarSelectionMode>(
                    value: PiCalendarSelectionMode.range,
                    label: 'Range',
                  ),
                ],
              ),
            ],
          ),
          code: '''PiCalendar(
  selectionMode: PiCalendarSelectionMode.${_mode.name},
  selectedDate: _selectedDate,
  selectedRange: _selectedRange,
  onDateSelected: (DateTime d) => setState(() => _selectedDate = d),
  onRangeSelected: (PiDateRange r) => setState(() => _selectedRange = r),
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PiBadge(label: summary, variant: PiBadgeVariant.outline),
              const SizedBox(height: PiSpacing.md),
              PiCalendar(
                selectionMode: _mode,
                selectedDate: _selectedDate,
                selectedRange: _selectedRange,
                disabledDate: _disableWeekends
                    ? (DateTime d) =>
                        d.weekday == DateTime.saturday ||
                        d.weekday == DateTime.sunday
                    : null,
                onDateSelected: (DateTime d) =>
                    setState(() => _selectedDate = d),
                onRangeSelected: (PiDateRange r) =>
                    setState(() => _selectedRange = r),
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
  String _feedback = 'Tap any event or hourly slot';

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
          child: PiSchedule(
            events: _sampleEvents(),
            onEventTap: (PiScheduleEvent ev) => setState(
              () => _feedback = ev.allDay
                  ? 'All-day: ${ev.title}'
                  : 'Event: ${ev.title} (${piFormatScheduleRange(ev.start, ev.end)})',
            ),
            onSlotTap: (DateTime slot) => setState(
              () =>
                  _feedback = 'Slot tapped: ${piFormatScheduleHour(slot.hour)}',
            ),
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
          code: '''PiWatermark(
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

class PiCalculatorPage extends StatelessWidget {
  const PiCalculatorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.calculator),
        PiDemoBox(
          title: 'Standard & Scientific Calculator',
          code: '''PiCalculator(
  initialMode: PiCalculatorMode.scientific,
  onEvaluated: (PiCalcHistoryEntry entry) {
    PiToast.info(context, '\${entry.expression} = \${entry.result}');
  },
)''',
          child: Align(
            alignment: Alignment.centerLeft,
            child: PiCalculator(
              initialMode: PiCalculatorMode.scientific,
              onEvaluated: (PiCalcHistoryEntry entry) => PiToast.info(
                context,
                '${entry.expression} = ${entry.result}',
              ),
            ),
          ),
        ),
      ],
    );
  }
}
