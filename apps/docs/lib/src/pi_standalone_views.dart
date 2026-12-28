import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

/// Dedicated showcase view for `fl_pi_command`.
class PiCommandView extends StatefulWidget {
  const PiCommandView({
    super.key,
    required this.onOpenGlobalCommand,
  });

  final VoidCallback onOpenGlobalCommand;

  @override
  State<PiCommandView> createState() => _PiCommandViewState();
}

class _PiCommandViewState extends State<PiCommandView> {
  String _lastExecuted = 'None yet';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText('fl_pi_command', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Fuzzy-searchable Cmd+K / Ctrl+K command palette with grouped items, keyboard arrow navigation, and global shortcut registration.',
          tone: PiTextTone.secondary,
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiCommandPalette',
          extra: PiBadge(
            label: 'Last: $_lastExecuted',
            variant: PiBadgeVariant.primary,
          ),
          body: Column(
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

/// Dedicated showcase view for `fl_pi_tour`.
class PiTourView extends StatefulWidget {
  const PiTourView({super.key});

  @override
  State<PiTourView> createState() => _PiTourViewState();
}

class _PiTourViewState extends State<PiTourView> {
  final GlobalKey _startTargetKey = GlobalKey();
  final GlobalKey _statusTargetKey = GlobalKey();
  bool _tourOpen = false;
  int _tourStep = 0;
  int _completions = 0;

  @override
  Widget build(BuildContext context) {
    return PiTour(
      open: _tourOpen,
      currentStep: _tourStep,
      onStepChanged: (int idx) => setState(() => _tourStep = idx),
      onClose: () => setState(() => _tourOpen = false),
      onFinish: () {
        setState(() => _completions++);
        PiToast.success(context, 'Onboarding tour completed');
      },
      steps: <PiTourStep>[
        PiTourStep(
          title: 'Start Interactive Tour',
          description:
              'PiTour highlights any target widget via GlobalKey cutout mask with smooth animated transitions.',
          targetKey: _startTargetKey,
          placement: PiOverlayPlacement.bottomStart,
        ),
        PiTourStep(
          title: 'Clickable Step Dots & Status',
          description:
              'Click any progress dot, use Left/Right arrows, or press Escape to exit at any time.',
          targetKey: _statusTargetKey,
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
          const PiText('fl_pi_tour', variant: PiTextVariant.h1),
          const SizedBox(height: PiSpacing.sm),
          const PiText(
            'Spotlight cutout onboarding walkthrough built on CustomPainter with anchored step cards, clickable progress dots, and keyboard navigation.',
            tone: PiTextTone.secondary,
          ),
          const SizedBox(height: PiSpacing.xl),
          PiCard(
            title: 'PiTour',
            extra: PiBadge(
              key: _statusTargetKey,
              label: 'Completions: $_completions',
              variant: PiBadgeVariant.primary,
            ),
            body: PiSpace(
              wrap: true,
              gap: 3,
              children: <Widget>[
                PiButton(
                  key: _startTargetKey,
                  label: 'Start Spotlight Tour',
                  leadingIcon: const PiIcon(PiIcons.sparkles),
                  onPressed: () => setState(() {
                    _tourStep = 0;
                    _tourOpen = true;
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

/// Dedicated showcase view for `fl_pi_otp_input`.
class PiOtpInputView extends StatefulWidget {
  const PiOtpInputView({super.key});

  @override
  State<PiOtpInputView> createState() => _PiOtpInputViewState();
}

class _PiOtpInputViewState extends State<PiOtpInputView> {
  String _otp = '';
  bool _otpMask = false;
  bool _otpError = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText('fl_pi_otp_input', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Multi-box OTP/PIN verification input with auto-advance focus, overwrite-in-place, full-code paste distribution, and masking.',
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
      ],
    );
  }
}

/// Dedicated showcase view for `fl_pi_rate`.
class PiRateView extends StatefulWidget {
  const PiRateView({super.key});

  @override
  State<PiRateView> createState() => _PiRateViewState();
}

class _PiRateViewState extends State<PiRateView> {
  double _rating = 3.5;
  bool _allowHalf = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText('fl_pi_rate', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Interactive star rating control with half-star precision, hover previews, tooltips, clear-on-reclick, and full keyboard support.',
          tone: PiTextTone.secondary,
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
      ],
    );
  }
}

/// Dedicated showcase view for `fl_pi_transfer`.
class PiTransferView extends StatefulWidget {
  const PiTransferView({super.key});

  @override
  State<PiTransferView> createState() => _PiTransferViewState();
}

class _PiTransferViewState extends State<PiTransferView> {
  bool _oneWayTransfer = false;
  List<String> _targetKeys = <String>['qr', 'tour'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText('fl_pi_transfer', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Dual-list item transfer selector with independent search filters, indeterminate select-all, one-way removal mode, and responsive stacking.',
          tone: PiTextTone.secondary,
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

/// Dedicated showcase view for `fl_pi_qr`.
class PiQrView extends StatefulWidget {
  const PiQrView({super.key});

  @override
  State<PiQrView> createState() => _PiQrViewState();
}

class _PiQrViewState extends State<PiQrView> {
  String _qrValue = 'https://fl-pi.dev/design-system';
  PiQrErrorCorrection _ecc = PiQrErrorCorrection.medium;
  PiQrStatus _qrStatus = PiQrStatus.active;
  bool _showQrBadge = true;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText('fl_pi_qr', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Deterministic ISO/IEC 18004 QR matrix renderer using CustomPainter (rounded modules in Modern, crisp square modules in Pixel) with ECC levels and status overlays.',
          tone: PiTextTone.secondary,
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiQr',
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
      ],
    );
  }
}

/// Dedicated showcase view for `fl_pi_watermark`.
class PiWatermarkView extends StatefulWidget {
  const PiWatermarkView({super.key});

  @override
  State<PiWatermarkView> createState() => _PiWatermarkViewState();
}

class _PiWatermarkViewState extends State<PiWatermarkView> {
  double _wmAngle = -22;
  double _wmOpacity = 0.16;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText('fl_pi_watermark', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Click-through diagonal repeating watermark overlay using CustomPainter with theme-aware ink color, angle, and opacity controls.',
          tone: PiTextTone.secondary,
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
              ClipRRect(
                borderRadius: BorderRadius.circular(theme.radii.md),
                child: PiWatermark(
                  lines: const <String>['fl-pi Design System', 'CONFIDENTIAL'],
                  angleDegrees: _wmAngle,
                  opacity: _wmOpacity,
                  child: Container(
                    width: double.infinity,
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

/// Dedicated showcase view for `fl_pi_calculator`.
class PiCalculatorView extends StatelessWidget {
  const PiCalculatorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText('fl_pi_calculator', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Standard and scientific calculator powered by a safe recursive-descent parser with divide-by-zero handling, history strip, and keyboard shortcuts.',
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

/// Dedicated showcase view for `fl_pi_calendar`.
class PiCalendarView extends StatefulWidget {
  const PiCalendarView({super.key});

  @override
  State<PiCalendarView> createState() => _PiCalendarViewState();
}

class _PiCalendarViewState extends State<PiCalendarView> {
  PiCalendarSelectionMode _calMode = PiCalendarSelectionMode.range;
  bool _disableWeekends = false;
  DateTime _selectedDate = DateTime.now();
  PiDateRange _selectedRange = PiDateRange(
    start: DateTime.now(),
    end: DateTime.now().add(const Duration(days: 4)),
  );

  @override
  Widget build(BuildContext context) {
    final String summary = _calMode == PiCalendarSelectionMode.single
        ? 'Selected: ${piFormatYmd(_selectedDate)}'
        : 'Range: ${_selectedRange.start != null ? piFormatYmd(_selectedRange.start!) : '—'} → ${_selectedRange.end != null ? piFormatYmd(_selectedRange.end!) : '—'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText('fl_pi_calendar', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Month/year calendar and date-range picker with disabled dates, Today shortcut, DST-safe grids, and keyboard navigation.',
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
      ],
    );
  }
}

/// Dedicated showcase view for `fl_pi_schedule`.
class PiScheduleDocsView extends StatefulWidget {
  const PiScheduleDocsView({super.key});

  @override
  State<PiScheduleDocsView> createState() => _PiScheduleDocsViewState();
}

class _PiScheduleDocsViewState extends State<PiScheduleDocsView> {
  String _scheduleFeedback = 'Tap any event or hourly slot';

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
        const PiText('fl_pi_schedule', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Multi-view event scheduler supporting Day, Week, Month, and Agenda layouts with all-day strips, overlapping column packing, and live current-time line.',
          tone: PiTextTone.secondary,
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
              () => _scheduleFeedback = ev.allDay
                  ? 'All-day: ${ev.title}'
                  : 'Event: ${ev.title} (${piFormatScheduleRange(ev.start, ev.end)})',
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

/// Dedicated showcase view for `fl_pi_editor`.
class PiEditorView extends StatelessWidget {
  const PiEditorView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PiText('fl_pi_editor', variant: PiTextVariant.h1),
        SizedBox(height: PiSpacing.sm),
        PiText(
          'Rich text editor with formatting toolbar (bold, italic, underline, strike, headings, lists, blockquote, code block, safe http/https link validator) and live HTML/Block output.',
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
