import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

/// Live interactive showcase for `fl_pi_data_entry`.
class PiDataEntryView extends StatefulWidget {
  const PiDataEntryView({super.key});

  @override
  State<PiDataEntryView> createState() => _PiDataEntryViewState();
}

class _PiDataEntryViewState extends State<PiDataEntryView> {
  double _qtyStacked = 4;
  double _qtySplit = 24;
  String? _selectedFramework = 'flutter';
  List<String> _selectedTags = <String>['tokens', 'pixel'];
  bool _agreeAll = false;
  List<String> _checkboxValues = <String>['email'];
  String _plan = 'pro';
  String _presetChoice = 'modern';
  bool _darkSync = true;
  bool _switchLoading = false;
  double _singleSlider = 64;
  (double, double) _rangeSlider = (20, 75);
  double? _vndAmount = 1250000;
  double? _usdAmount = 499.95;
  double? _eurAmount = 1280.50;

  @override
  Widget build(BuildContext context) {
    final bool isIndeterminate =
        _checkboxValues.isNotEmpty && _checkboxValues.length < 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiText('fl_pi_data_entry', variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        const PiText(
          'Form inputs built on EditableText and custom interactive primitives with validation rings, clear buttons, password visibility, searchable multi-select, and range sliders.',
          tone: PiTextTone.secondary,
        ),
        const SizedBox(height: PiSpacing.xl),
        const PiCard(
          title: 'PiInput & PiTextarea',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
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
                      hintText: 'Lowercase letters & hyphens recommended.',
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
              ),
              SizedBox(height: PiSpacing.lg),
              PiTextarea(
                label: 'Release Changelog (Auto-Resize)',
                placeholder: 'Describe visual tokens, widgets, and tests...',
                autoResize: true,
                showCount: true,
                maxLength: 240,
                hintText: 'Expands automatically as you add lines.',
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiCurrencyInput & PiCurrencyFormatter',
          extra: PiBadge(
            label: const PiCurrencyFormatter(
              currency: 'VND',
              notation: PiCurrencyNotation.compact,
            ).format(_vndAmount),
            variant: PiBadgeVariant.primary,
          ),
          body: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: <Widget>[
              SizedBox(
                width: 260,
                child: PiCurrencyInput(
                  label: 'VND (Format on Input)',
                  currency: 'VND',
                  value: _vndAmount,
                  allowNegative: false,
                  allowClear: true,
                  hintText:
                      'Parsed: ${_vndAmount?.toStringAsFixed(0) ?? 'null'}',
                  onChanged: (double? v) => setState(() => _vndAmount = v),
                ),
              ),
              SizedBox(
                width: 260,
                child: PiCurrencyInput(
                  label: 'USD (Format on Blur)',
                  currency: 'USD',
                  formatOn: PiCurrencyFormatOn.blur,
                  value: _usdAmount,
                  min: 0,
                  max: 100000,
                  allowClear: true,
                  hintText:
                      'Compact: ${const PiCurrencyFormatter(currency: 'USD', notation: PiCurrencyNotation.compact).format(_usdAmount)}',
                  onChanged: (double? v) => setState(() => _usdAmount = v),
                ),
              ),
              SizedBox(
                width: 260,
                child: PiCurrencyInput(
                  label: 'EUR (de-DE Separators)',
                  currency: 'EUR',
                  value: _eurAmount,
                  allowClear: true,
                  hintText:
                      'Formatted: ${const PiCurrencyFormatter(currency: 'EUR', display: PiCurrencyDisplay.code).format(_eurAmount)}',
                  onChanged: (double? v) => setState(() => _eurAmount = v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiInputNumber & PiSelect',
          body: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: <Widget>[
              SizedBox(
                width: 200,
                child: PiInputNumber(
                  label: 'Stacked (0–20)',
                  value: _qtyStacked,
                  min: 0,
                  max: 20,
                  step: 1,
                  suffix: 'px',
                  onChanged: (double v) => setState(() => _qtyStacked = v),
                ),
              ),
              SizedBox(
                width: 220,
                child: PiInputNumber(
                  label: 'Split Stepper (Step 4)',
                  value: _qtySplit,
                  min: 4,
                  max: 64,
                  step: 4,
                  controls: PiInputNumberControls.split,
                  onChanged: (double v) => setState(() => _qtySplit = v),
                ),
              ),
              SizedBox(
                width: 260,
                child: PiSelect<String>(
                  label: 'Single Searchable Select',
                  searchable: true,
                  allowClear: true,
                  value: _selectedFramework,
                  onChanged: (String? v) =>
                      setState(() => _selectedFramework = v),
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
                  values: _selectedTags,
                  onMultiChanged: (List<String> next) =>
                      setState(() => _selectedTags = next),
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
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiCheckbox, PiRadio & PiSwitch',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PiCheckbox(
                checked: _agreeAll || _checkboxValues.length == 3,
                indeterminate: isIndeterminate,
                label: 'Select All Channels (Indeterminate)',
                onChanged: (bool checked) {
                  setState(() {
                    _agreeAll = checked;
                    _checkboxValues = checked
                        ? <String>['email', 'push', 'sms']
                        : <String>[];
                  });
                },
              ),
              const SizedBox(height: PiSpacing.sm),
              Padding(
                padding: const EdgeInsets.only(left: 24),
                child: PiCheckboxGroup<String>(
                  values: _checkboxValues,
                  onChanged: (List<String> next) => setState(() {
                    _checkboxValues = next;
                    _agreeAll = next.length == 3;
                  }),
                  options: const <PiCheckboxOption<String>>[
                    PiCheckboxOption<String>(value: 'email', label: 'Email'),
                    PiCheckboxOption<String>(value: 'push', label: 'Push'),
                    PiCheckboxOption<String>(value: 'sms', label: 'SMS'),
                  ],
                ),
              ),
              const SizedBox(height: PiSpacing.lg),
              const PiDivider(),
              const SizedBox(height: PiSpacing.lg),
              Wrap(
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
                    value: _presetChoice,
                    onChanged: (String v) => setState(() => _presetChoice = v),
                    options: const <PiRadioOption<String>>[
                      PiRadioOption<String>(value: 'modern', label: 'Modern'),
                      PiRadioOption<String>(value: 'pixel', label: 'Pixel'),
                    ],
                  ),
                  PiSpace(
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
                        checked: true,
                        loading: _switchLoading,
                        label: 'Loading',
                        onChanged: (_) => setState(
                          () => _switchLoading = !_switchLoading,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.xl),
        PiCard(
          title: 'PiSlider (Single & Dual Range)',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PiSlider(
                label: 'Opacity Scale',
                value: _singleSlider,
                min: 0,
                max: 100,
                step: 2,
                marks: const <PiSliderMark>[
                  PiSliderMark(value: 0, label: '0%'),
                  PiSliderMark(value: 50, label: '50%'),
                  PiSliderMark(value: 100, label: '100%'),
                ],
                onChanged: (double v) => setState(() => _singleSlider = v),
              ),
              const SizedBox(height: PiSpacing.xl),
              PiSlider(
                label: 'Budget Range (Drag Either Thumb)',
                range: true,
                rangeValues: _rangeSlider,
                min: 0,
                max: 100,
                step: 5,
                onRangeChanged: ((double, double) next) =>
                    setState(() => _rangeSlider = next),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
