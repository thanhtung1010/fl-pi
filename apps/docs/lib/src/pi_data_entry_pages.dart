import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

import 'pi_demo_box.dart';
import 'pi_docs_constants.dart';

class PiInputPage extends StatelessWidget {
  const PiInputPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PiDocsPageHeader(page: PiDocsPage.input),
        PiDemoBox(
          title: 'Variants, Icons, Password Toggle & Validation',
          description:
              'Built on EditableText with focus rings, clear buttons, character counters, and crisp unclipped helper captions.',
          code: '''Wrap(
  spacing: 16,
  runSpacing: 16,
  children: const <Widget>[
    SizedBox(
      width: 280,
      child: PiInput(
        label: 'Workspace Name',
        placeholder: 'Enter workspace...',
        prefixIcon: PiIcons.search,
        allowClear: true,
        showCount: true,
        maxLength: 32,
        hintText: 'Lowercase letters and hyphens recommended.',
      ),
    ),
    SizedBox(
      width: 280,
      child: PiInput(
        label: 'API Secret',
        initialValue: 'pi_live_948201',
        prefixIcon: PiIcons.lock,
        obscureText: true,
        passwordToggle: true,
        variant: PiInputVariant.filled,
      ),
    ),
    SizedBox(
      width: 280,
      child: PiInput(
        label: 'Validation Error',
        initialValue: 'invalid@',
        prefixIcon: PiIcons.mail,
        errorText: 'Please provide a valid email address.',
      ),
    ),
  ],
)''',
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: <Widget>[
              SizedBox(
                width: 280,
                child: PiInput(
                  label: 'Workspace Name',
                  placeholder: 'Enter workspace...',
                  prefixIcon: PiIcons.search,
                  allowClear: true,
                  showCount: true,
                  maxLength: 32,
                  hintText: 'Lowercase letters and hyphens recommended.',
                ),
              ),
              SizedBox(
                width: 280,
                child: PiInput(
                  label: 'API Secret',
                  initialValue: 'pi_live_948201',
                  prefixIcon: PiIcons.lock,
                  obscureText: true,
                  passwordToggle: true,
                  variant: PiInputVariant.filled,
                ),
              ),
              SizedBox(
                width: 280,
                child: PiInput(
                  label: 'Validation Error',
                  initialValue: 'invalid@',
                  prefixIcon: PiIcons.mail,
                  errorText: 'Please provide a valid email address.',
                ),
              ),
              SizedBox(
                width: 280,
                child: PiInput(
                  label: 'Disabled Input',
                  initialValue: 'Read-only preset',
                  disabled: true,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiTextareaPage extends StatelessWidget {
  const PiTextareaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PiDocsPageHeader(page: PiDocsPage.textarea),
        PiDemoBox(
          title: 'Auto-Resizing Textarea with Counter',
          code: '''const PiTextarea(
  label: 'Release Changelog (Auto-Resize)',
  placeholder: 'Describe visual tokens, widgets, and tests...',
  autoResize: true,
  showCount: true,
  maxLength: 240,
  hintText: 'Expands automatically as you add lines.',
)''',
          child: PiTextarea(
            label: 'Release Changelog (Auto-Resize)',
            placeholder: 'Describe visual tokens, widgets, and tests...',
            autoResize: true,
            showCount: true,
            maxLength: 240,
            hintText: 'Expands automatically as you add lines.',
          ),
        ),
      ],
    );
  }
}

class PiInputNumberPage extends StatefulWidget {
  const PiInputNumberPage({super.key});

  @override
  State<PiInputNumberPage> createState() => _PiInputNumberPageState();
}

class _PiInputNumberPageState extends State<PiInputNumberPage> {
  double _stacked = 4;
  double _split = 24;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.inputNumber),
        PiDemoBox(
          title: 'Stacked & Split Numeric Steppers',
          code: '''Wrap(
  spacing: 16,
  runSpacing: 16,
  children: <Widget>[
    SizedBox(
      width: 210,
      child: PiInputNumber(
        label: 'Stacked (0–20)',
        value: _stacked,
        min: 0,
        max: 20,
        step: 1,
        suffix: 'px',
        onChanged: (double v) => setState(() => _stacked = v),
      ),
    ),
    SizedBox(
      width: 220,
      child: PiInputNumber(
        label: 'Split Stepper (Step 4)',
        value: _split,
        min: 4,
        max: 64,
        step: 4,
        controls: PiInputNumberControls.split,
        onChanged: (double v) => setState(() => _split = v),
      ),
    ),
  ],
)''',
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: <Widget>[
              SizedBox(
                width: 210,
                child: PiInputNumber(
                  label: 'Stacked (0–20)',
                  value: _stacked,
                  min: 0,
                  max: 20,
                  step: 1,
                  suffix: 'px',
                  onChanged: (double v) => setState(() => _stacked = v),
                ),
              ),
              SizedBox(
                width: 220,
                child: PiInputNumber(
                  label: 'Split Stepper (Step 4)',
                  value: _split,
                  min: 4,
                  max: 64,
                  step: 4,
                  controls: PiInputNumberControls.split,
                  onChanged: (double v) => setState(() => _split = v),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiCurrencyInputPage extends StatefulWidget {
  const PiCurrencyInputPage({super.key});

  @override
  State<PiCurrencyInputPage> createState() => _PiCurrencyInputPageState();
}

class _PiCurrencyInputPageState extends State<PiCurrencyInputPage> {
  double? _vnd = 1250000;
  double? _usd = 499.95;
  double? _eur = 1280.50;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.currencyInput),
        PiDemoBox(
          title: 'VND, USD & EUR Presets (Input vs Blur Formatting)',
          extra: PiBadge(
            label: const PiCurrencyFormatter(
              currency: 'VND',
              notation: PiCurrencyNotation.compact,
            ).format(_vnd),
            variant: PiBadgeVariant.primary,
          ),
          code: '''Wrap(
  spacing: 16,
  runSpacing: 16,
  children: <Widget>[
    SizedBox(
      width: 260,
      child: PiCurrencyInput(
        label: 'VND (Format on Input)',
        currency: 'VND',
        value: _vnd,
        allowNegative: false,
        allowClear: true,
        hintText: 'Parsed: \${_vnd?.toStringAsFixed(0) ?? 'null'}',
        onChanged: (double? v) => setState(() => _vnd = v),
      ),
    ),
    SizedBox(
      width: 260,
      child: PiCurrencyInput(
        label: 'USD (Format on Blur)',
        currency: 'USD',
        formatOn: PiCurrencyFormatOn.blur,
        value: _usd,
        min: 0,
        max: 100000,
        allowClear: true,
        onChanged: (double? v) => setState(() => _usd = v),
      ),
    ),
  ],
)''',
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: <Widget>[
              SizedBox(
                width: 260,
                child: PiCurrencyInput(
                  label: 'VND (Format on Input)',
                  currency: 'VND',
                  value: _vnd,
                  allowNegative: false,
                  allowClear: true,
                  hintText: 'Parsed: ${_vnd?.toStringAsFixed(0) ?? 'null'}',
                  onChanged: (double? v) => setState(() => _vnd = v),
                ),
              ),
              SizedBox(
                width: 260,
                child: PiCurrencyInput(
                  label: 'USD (Format on Blur)',
                  currency: 'USD',
                  formatOn: PiCurrencyFormatOn.blur,
                  value: _usd,
                  min: 0,
                  max: 100000,
                  allowClear: true,
                  hintText:
                      'Compact: ${const PiCurrencyFormatter(currency: 'USD', notation: PiCurrencyNotation.compact).format(_usd)}',
                  onChanged: (double? v) => setState(() => _usd = v),
                ),
              ),
              SizedBox(
                width: 260,
                child: PiCurrencyInput(
                  label: 'EUR (de-DE Separators)',
                  currency: 'EUR',
                  value: _eur,
                  allowClear: true,
                  hintText:
                      'Formatted: ${const PiCurrencyFormatter(currency: 'EUR', display: PiCurrencyDisplay.code).format(_eur)}',
                  onChanged: (double? v) => setState(() => _eur = v),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiSelectPage extends StatefulWidget {
  const PiSelectPage({super.key});

  @override
  State<PiSelectPage> createState() => _PiSelectPageState();
}

class _PiSelectPageState extends State<PiSelectPage> {
  String? _framework = 'flutter';
  List<String> _tags = <String>['tokens', 'pixel'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.select),
        PiDemoBox(
          title: 'Single Searchable & Multi-Select Tag Chips',
          code: '''PiSelect<String>(
  label: 'Framework',
  searchable: true,
  allowClear: true,
  value: _framework,
  onChanged: (String? v) => setState(() => _framework = v),
  options: const <PiSelectOption<String>>[
    PiSelectOption<String>(value: 'flutter', label: 'Flutter (fl-pi)', group: 'UI Toolkits'),
    PiSelectOption<String>(value: 'angular', label: 'Angular (@ng-pi)', group: 'UI Toolkits'),
    PiSelectOption<String>(value: 'dart', label: 'Dart Workspace', group: 'Runtime'),
  ],
)''',
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: <Widget>[
              SizedBox(
                width: 260,
                child: PiSelect<String>(
                  label: 'Single Searchable Select',
                  searchable: true,
                  allowClear: true,
                  value: _framework,
                  onChanged: (String? v) => setState(() => _framework = v),
                  options: const <PiSelectOption<String>>[
                    PiSelectOption<String>(
                      value: 'flutter',
                      label: 'Flutter (fl-pi)',
                      group: 'UI Toolkits',
                    ),
                    PiSelectOption<String>(
                      value: 'angular',
                      label: 'Angular (@ng-pi)',
                      group: 'UI Toolkits',
                    ),
                    PiSelectOption<String>(
                      value: 'dart',
                      label: 'Dart Workspace',
                      group: 'Runtime',
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 300,
                child: PiSelect<String>(
                  label: 'Multi-Select Tag Chips',
                  multiple: true,
                  searchable: true,
                  allowClear: true,
                  values: _tags,
                  onMultiChanged: (List<String> next) =>
                      setState(() => _tags = next),
                  options: const <PiSelectOption<String>>[
                    PiSelectOption<String>(
                      value: 'tokens',
                      label: 'Design Tokens',
                    ),
                    PiSelectOption<String>(
                      value: 'pixel',
                      label: 'Pixel Preset',
                    ),
                    PiSelectOption<String>(
                      value: 'a11y',
                      label: 'Accessibility',
                    ),
                    PiSelectOption<String>(
                      value: 'geo',
                      label: 'Vietnam Geo',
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

class PiCheckboxPage extends StatefulWidget {
  const PiCheckboxPage({super.key});

  @override
  State<PiCheckboxPage> createState() => _PiCheckboxPageState();
}

class _PiCheckboxPageState extends State<PiCheckboxPage> {
  bool _all = false;
  List<String> _values = <String>['email'];

  @override
  Widget build(BuildContext context) {
    final bool indeterminate = _values.isNotEmpty && _values.length < 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.checkbox),
        PiDemoBox(
          title: 'Indeterminate Select-All & Checkbox Group',
          code: '''PiCheckbox(
  checked: _values.length == 3,
  indeterminate: _values.isNotEmpty && _values.length < 3,
  label: 'Select All Channels',
  onChanged: (bool checked) {
    setState(() {
      _values = checked ? <String>['email', 'push', 'sms'] : <String>[];
    });
  },
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PiCheckbox(
                checked: _all || _values.length == 3,
                indeterminate: indeterminate,
                label: 'Select All Channels (Indeterminate)',
                onChanged: (bool checked) {
                  setState(() {
                    _all = checked;
                    _values = checked
                        ? <String>['email', 'push', 'sms']
                        : <String>[];
                  });
                },
              ),
              const SizedBox(height: PiSpacing.sm),
              Padding(
                padding: const EdgeInsets.only(left: 24),
                child: PiCheckboxGroup<String>(
                  values: _values,
                  onChanged: (List<String> next) => setState(() {
                    _values = next;
                    _all = next.length == 3;
                  }),
                  options: const <PiCheckboxOption<String>>[
                    PiCheckboxOption<String>(value: 'email', label: 'Email'),
                    PiCheckboxOption<String>(value: 'push', label: 'Push'),
                    PiCheckboxOption<String>(value: 'sms', label: 'SMS'),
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

class PiRadioPage extends StatefulWidget {
  const PiRadioPage({super.key});

  @override
  State<PiRadioPage> createState() => _PiRadioPageState();
}

class _PiRadioPageState extends State<PiRadioPage> {
  String _plan = 'pro';
  String _preset = 'modern';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.radio),
        PiDemoBox(
          title: 'Standard Radio & Segmented Button Group',
          code: '''PiRadioGroup<String>(
  style: PiRadioGroupStyle.button,
  value: _preset,
  onChanged: (String v) => setState(() => _preset = v),
  options: const <PiRadioOption<String>>[
    PiRadioOption<String>(value: 'modern', label: 'Modern'),
    PiRadioOption<String>(value: 'pixel', label: 'Pixel'),
  ],
)''',
          child: Wrap(
            spacing: 32,
            runSpacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              PiRadioGroup<String>(
                value: _plan,
                onChanged: (String v) => setState(() => _plan = v),
                options: const <PiRadioOption<String>>[
                  PiRadioOption<String>(
                    value: 'starter',
                    label: 'Starter',
                    description: 'Free forever',
                  ),
                  PiRadioOption<String>(
                    value: 'pro',
                    label: 'Pro',
                    description: 'Full parity',
                  ),
                ],
              ),
              PiRadioGroup<String>(
                style: PiRadioGroupStyle.button,
                value: _preset,
                onChanged: (String v) => setState(() => _preset = v),
                options: const <PiRadioOption<String>>[
                  PiRadioOption<String>(value: 'modern', label: 'Modern'),
                  PiRadioOption<String>(value: 'pixel', label: 'Pixel'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiSwitchPage extends StatefulWidget {
  const PiSwitchPage({super.key});

  @override
  State<PiSwitchPage> createState() => _PiSwitchPageState();
}

class _PiSwitchPageState extends State<PiSwitchPage> {
  bool _darkSync = true;
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.switchControl),
        PiDemoBox(
          title: 'Labels, Sizes & Loading State',
          code: '''PiSwitch(
  checked: _darkSync,
  checkedLabel: 'ON',
  uncheckedLabel: 'OFF',
  label: 'Sync System Theme',
  onChanged: (bool v) => setState(() => _darkSync = v),
)''',
          child: PiSpace(
            wrap: true,
            gap: 4,
            children: <Widget>[
              PiSwitch(
                checked: _darkSync,
                checkedLabel: 'ON',
                uncheckedLabel: 'OFF',
                label: 'Sync Theme',
                onChanged: (bool v) => setState(() => _darkSync = v),
              ),
              PiSwitch(
                checked: _darkSync,
                size: PiSwitchSize.sm,
                label: 'Compact',
                onChanged: (bool v) => setState(() => _darkSync = v),
              ),
              PiSwitch(
                checked: true,
                loading: _loading,
                label: 'Loading',
                onChanged: (_) => setState(() => _loading = !_loading),
              ),
              const PiSwitch(
                checked: false,
                disabled: true,
                label: 'Disabled',
                onChanged: null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PiSliderPage extends StatefulWidget {
  const PiSliderPage({super.key});

  @override
  State<PiSliderPage> createState() => _PiSliderPageState();
}

class _PiSliderPageState extends State<PiSliderPage> {
  double _single = 64;
  (double, double) _range = (20, 75);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.slider),
        PiDemoBox(
          title: 'Single Thumb & Dual Range Slider',
          code: '''PiSlider(
  label: 'Opacity Scale',
  value: _single,
  min: 0,
  max: 100,
  step: 2,
  marks: const <PiSliderMark>[
    PiSliderMark(value: 0, label: '0%'),
    PiSliderMark(value: 50, label: '50%'),
    PiSliderMark(value: 100, label: '100%'),
  ],
  onChanged: (double v) => setState(() => _single = v),
)''',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PiSlider(
                label: 'Opacity Scale (${_single.round()}%)',
                value: _single,
                min: 0,
                max: 100,
                step: 2,
                marks: const <PiSliderMark>[
                  PiSliderMark(value: 0, label: '0%'),
                  PiSliderMark(value: 50, label: '50%'),
                  PiSliderMark(value: 100, label: '100%'),
                ],
                onChanged: (double v) => setState(() => _single = v),
              ),
              const SizedBox(height: PiSpacing.xl),
              PiSlider(
                label:
                    'Budget Range (${_range.$1.round()} – ${_range.$2.round()})',
                range: true,
                rangeValues: _range,
                min: 0,
                max: 100,
                step: 5,
                onRangeChanged: ((double, double) next) =>
                    setState(() => _range = next),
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
