import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

/// Showcase view for `fl_pi_command` and `fl_pi_tour`.
class PiCommandTourView extends StatefulWidget {
  const PiCommandTourView({
    super.key,
    required this.onOpenGlobalCommand,
  });

  final VoidCallback onOpenGlobalCommand;

  @override
  State<PiCommandTourView> createState() => _PiCommandTourViewState();
}

class _PiCommandTourViewState extends State<PiCommandTourView> {
  final GlobalKey _cmdTargetKey = GlobalKey();
  final GlobalKey _badgeTargetKey = GlobalKey();
  bool _tourOpen = false;
  int _tourStep = 0;
  String _lastExecuted = 'None yet';

  @override
  Widget build(BuildContext context) {
    return PiTour(
      open: _tourOpen,
      currentStep: _tourStep,
      onStepChanged: (int idx) => setState(() => _tourStep = idx),
      onClose: () => setState(() => _tourOpen = false),
      onFinish: () => PiToast.success(context, 'Onboarding tour completed'),
      steps: <PiTourStep>[
        PiTourStep(
          title: 'Launch Command Palette',
          description:
              'Press Cmd+K / Ctrl+K anywhere or click this trigger to fuzzy-search all 17 fl-pi packages.',
          targetKey: _cmdTargetKey,
          placement: PiOverlayPlacement.bottomStart,
        ),
        PiTourStep(
          title: 'Live Execution Status',
          description:
              'Executed command feedback appears here immediately after pressing Enter or clicking a command.',
          targetKey: _badgeTargetKey,
          placement: PiOverlayPlacement.bottom,
        ),
        const PiTourStep(
          title: 'Ready to Explore',
          description:
              'When targetKey is omitted, PiTour centers smoothly in the viewport. Press Escape anytime to dismiss.',
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const PiText('Command & Tour', variant: PiTextVariant.h1),
          const SizedBox(height: PiSpacing.sm),
          const PiText(
            'Fuzzy-searchable Cmd+K command palette (fl_pi_command) and CustomPainter spotlight onboarding tour (fl_pi_tour).',
            tone: PiTextTone.secondary,
          ),
          const SizedBox(height: PiSpacing.xl),
          PiCard(
            title: 'PiCommandPalette & PiTour',
            extra: PiBadge(
              key: _badgeTargetKey,
              label: 'Last: $_lastExecuted',
              variant: PiBadgeVariant.primary,
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                PiSpace(
                  wrap: true,
                  gap: 3,
                  children: <Widget>[
                    PiButton(
                      key: _cmdTargetKey,
                      label: 'Open Command Palette (⌘K)',
                      leadingIcon: const PiIcon(PiIcons.search),
                      onPressed: widget.onOpenGlobalCommand,
                    ),
                    PiButton(
                      label: 'Start Spotlight Tour',
                      variant: PiButtonVariant.secondary,
                      leadingIcon: const PiIcon(PiIcons.sparkles),
                      onPressed: () => setState(() {
                        _tourStep = 0;
                        _tourOpen = true;
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: PiSpacing.lg),
                const PiDivider(label: 'Embedded Inline Palette Preview'),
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
      ),
    );
  }
}

/// Showcase view for `fl_pi_otp_input`, `fl_pi_rate`, and `fl_pi_transfer`.
class PiOtpRateTransferView extends StatefulWidget {
  const PiOtpRateTransferView({super.key});

  @override
  State<PiOtpRateTransferView> createState() => _PiOtpRateTransferViewState();
}

class _PiOtpRateTransferViewState extends State<PiOtpRateTransferView> {
  String _otp = '';
  bool _otpMask = false;
  bool _otpError = false;
  double _rating = 3.5;
  bool _allowHalf = true;
  bool _oneWayTransfer = false;
  List<String> _targetKeys = <String>['qr', 'tour'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText('OTP, Rate & Transfer', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Multi-box OTP verification input (fl_pi_otp_input), half-star icon rating (fl_pi_rate), and dual-list item transfer (fl_pi_transfer).',
          tone: PiTextTone.secondary,
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiOtpInput',
          extra: PiSpace(
            gap: 3,
            children: <Widget>[
              PiSwitch(
                checked: _otpMask,
                size: PiSwitchSize.sm,
                label: 'Mask',
                onChanged: (bool v) => setState(() => _otpMask = v),
              ),
              PiSwitch(
                checked: _otpError,
                size: PiSwitchSize.sm,
                label: 'Error',
                onChanged: (bool v) => setState(() => _otpError = v),
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PiOtpInput(
                label: '6-Digit Verification Code (supports full paste)',
                value: _otp,
                length: 6,
                separatorIndex: 3,
                mask: _otpMask,
                errorText: _otpError ? 'Verification code expired.' : null,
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
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiRate',
          extra: PiSwitch(
            checked: _allowHalf,
            size: PiSwitchSize.sm,
            label: 'Half Stars',
            onChanged: (bool v) => setState(() => _allowHalf = v),
          ),
          body: Column(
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
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiTransfer',
          extra: PiSwitch(
            checked: _oneWayTransfer,
            size: PiSwitchSize.sm,
            label: 'One-Way',
            onChanged: (bool v) => setState(() => _oneWayTransfer = v),
          ),
          body: PiTransfer(
            sourceTitle: 'Available Modules',
            targetTitle: 'Enabled in Bundle',
            oneWay: _oneWayTransfer,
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

/// Showcase view for `fl_pi_qr` and `fl_pi_watermark`.
class PiQrWatermarkView extends StatefulWidget {
  const PiQrWatermarkView({super.key});

  @override
  State<PiQrWatermarkView> createState() => _PiQrWatermarkViewState();
}

class _PiQrWatermarkViewState extends State<PiQrWatermarkView> {
  String _qrValue = 'https://fl-pi.dev/design-system';
  PiQrErrorCorrection _ecc = PiQrErrorCorrection.medium;
  PiQrStatus _qrStatus = PiQrStatus.active;
  bool _showQrBadge = true;
  double _wmAngle = -22;
  double _wmOpacity = 0.16;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText('QR & Watermark', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Deterministic ISO/IEC 18004 QR matrix renderer (Modern rounded vs Pixel square modules) and diagonal tiled watermark overlay.',
          tone: PiTextTone.secondary,
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiQr (Pure-Flutter CustomPainter)',
          extra: PiBadge(
            label: theme.isPixel ? 'Square Modules' : 'Rounded Modules',
            variant: PiBadgeVariant.primary,
          ),
          body: Wrap(
            spacing: 24,
            runSpacing: 20,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              PiQr(
                value: _qrValue.isEmpty ? 'fl-pi' : _qrValue,
                size: 196,
                errorCorrection: _ecc,
                status: _qrStatus,
                onRefresh: () => setState(() => _qrStatus = PiQrStatus.active),
                centerBadge: _showQrBadge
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
                      initialValue: _qrValue,
                      allowClear: true,
                      onChanged: (String v) => setState(() => _qrValue = v),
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
                          checked: _showQrBadge,
                          size: PiSwitchSize.sm,
                          label: 'Center Badge',
                          onChanged: (bool v) =>
                              setState(() => _showQrBadge = v),
                        ),
                        for (final PiQrStatus st in PiQrStatus.values)
                          PiButton(
                            label: st.name,
                            size: PiButtonSize.sm,
                            variant: _qrStatus == st
                                ? PiButtonVariant.secondary
                                : PiButtonVariant.ghost,
                            onPressed: () => setState(() => _qrStatus = st),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiWatermark',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: 20,
                runSpacing: 12,
                children: <Widget>[
                  SizedBox(
                    width: 240,
                    child: PiSlider(
                      label: 'Angle (deg)',
                      value: _wmAngle,
                      min: -45,
                      max: 45,
                      step: 1,
                      onChanged: (double v) => setState(() => _wmAngle = v),
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: PiSlider(
                      label: 'Opacity (%)',
                      value: _wmOpacity * 100,
                      min: 5,
                      max: 50,
                      step: 1,
                      onChanged: (double v) =>
                          setState(() => _wmOpacity = v / 100),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: PiSpacing.md),
              PiWatermark(
                lines: const <String>['fl-pi Design System', 'CONFIDENTIAL'],
                angleDegrees: _wmAngle,
                opacity: _wmOpacity,
                child: Container(
                  height: 200,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.colors.bgSubtle,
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
                        'The diagonal multi-line watermark renders via CustomPainter inside IgnorePointer so interactive controls underneath stay clickable.',
                        tone: PiTextTone.secondary,
                      ),
                      const SizedBox(height: 12),
                      PiButton(
                        label: 'Verify Click-Through',
                        size: PiButtonSize.sm,
                        onPressed: () =>
                            PiToast.info(context, 'Watermark did not block tap'),
                      ),
                    ],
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

/// Showcase view for `fl_pi_calculator`.
class PiCalculatorView extends StatelessWidget {
  const PiCalculatorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText('Calculator', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Standard and scientific calculator (fl_pi_calculator) powered by a safe recursive-descent parser with divide-by-zero handling, history strip, and numpad shortcuts.',
          tone: PiTextTone.secondary,
        ),
        const SizedBox(height: PiSpacing.xl),
        Align(
          alignment: Alignment.centerLeft,
          child: PiCalculator(
            initialMode: PiCalculatorMode.scientific,
            onEvaluated: (PiCalcHistoryEntry entry) => PiToast.info(
              context,
              '${entry.expression} = ${entry.result}',
            ),
          ),
        ),
      ],
    );
  }
}

/// Showcase view for `fl_pi_calendar` and `fl_pi_schedule`.
class PiCalendarScheduleView extends StatefulWidget {
  const PiCalendarScheduleView({super.key});

  @override
  State<PiCalendarScheduleView> createState() => _PiCalendarScheduleViewState();
}

class _PiCalendarScheduleViewState extends State<PiCalendarScheduleView> {
  PiCalendarSelectionMode _calMode = PiCalendarSelectionMode.range;
  bool _disableWeekends = false;
  DateTime _selectedDate = DateTime.now();
  PiDateRange _selectedRange = PiDateRange(
    start: DateTime.now(),
    end: DateTime.now().add(const Duration(days: 4)),
  );
  String _scheduleFeedback = 'Tap any event or hourly slot';

  List<PiScheduleEvent> _sampleEvents() {
    final DateTime now = DateTime.now();
    final DateTime d = DateTime(now.year, now.month, now.day);
    return <PiScheduleEvent>[
      PiScheduleEvent(
        id: '1',
        title: 'Design System Standup',
        start: DateTime(d.year, d.month, d.day, 9, 0),
        end: DateTime(d.year, d.month, d.day, 10, 0),
        tone: PiScheduleEventTone.primary,
      ),
      PiScheduleEvent(
        id: '2',
        title: 'Pixel Preset QA (Overlap)',
        start: DateTime(d.year, d.month, d.day, 9, 30),
        end: DateTime(d.year, d.month, d.day, 11, 0),
        tone: PiScheduleEventTone.warning,
      ),
      PiScheduleEvent(
        id: '3',
        title: 'Release Sync',
        start: DateTime(d.year, d.month, d.day, 13, 0),
        end: DateTime(d.year, d.month, d.day, 14, 30),
        tone: PiScheduleEventTone.success,
      ),
      PiScheduleEvent(
        id: '4',
        title: 'Geo Reform Review',
        start: DateTime(d.year, d.month, d.day + 1, 10, 0),
        end: DateTime(d.year, d.month, d.day + 1, 12, 0),
        tone: PiScheduleEventTone.info,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final String summary = _calMode == PiCalendarSelectionMode.single
        ? 'Selected: ${piFormatYmd(_selectedDate)}'
        : 'Range: ${_selectedRange.start != null ? piFormatYmd(_selectedRange.start!) : '—'} → ${_selectedRange.end != null ? piFormatYmd(_selectedRange.end!) : '—'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText('Calendar & Schedule', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Month/year calendar & date-range picker (fl_pi_calendar) and overlapping day/week schedule grid (fl_pi_schedule).',
          tone: PiTextTone.secondary,
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiCalendar',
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
                value: _calMode,
                onChanged: (PiCalendarSelectionMode v) =>
                    setState(() => _calMode = v),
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
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PiBadge(label: summary, variant: PiBadgeVariant.outline),
              const SizedBox(height: PiSpacing.md),
              PiCalendar(
                selectionMode: _calMode,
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
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiSchedule',
          extra: PiBadge(
            label: _scheduleFeedback,
            variant: PiBadgeVariant.outline,
          ),
          body: PiSchedule(
            events: _sampleEvents(),
            onEventTap: (PiScheduleEvent ev) => setState(
              () => _scheduleFeedback =
                  'Event: ${ev.title} (${piFormatScheduleRange(ev.start, ev.end)})',
            ),
            onSlotTap: (DateTime slot) => setState(
              () => _scheduleFeedback =
                  'Slot tapped: ${piFormatScheduleHour(slot.hour)}',
            ),
          ),
        ),
      ],
    );
  }
}

/// Showcase view for `fl_pi_editor`.
class PiEditorView extends StatelessWidget {
  const PiEditorView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PiText('Rich Text Editor', variant: PiTextVariant.h1),
        SizedBox(height: PiSpacing.sm),
        PiText(
          'Formatting toolbar (bold, italic, underline, strike, headings, lists, blockquote, code block, safe http/https link validator) with live HTML & Block output.',
          tone: PiTextTone.secondary,
        ),
        SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiEditor',
          body: PiEditor(
            initialValue:
                '# fl-pi Architecture\n\nBuild **crisp**, *platform-independent* UI primitives with [fl-pi docs](https://fl-pi.dev).\n\n- Zero Material dependencies in widget trees\n- Strict `*_constants.dart` vs `*_utils.dart` separation\n\n> Modern rounded surfaces & Pixel 8-bit frames from one token engine.',
          ),
        ),
      ],
    );
  }
}
