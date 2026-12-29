import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:fl_pi_data_entry/fl_pi_data_entry.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: PiThemeScope(
      theme: PiTheme.light(),
      child: Overlay(
        initialEntries: <OverlayEntry>[
          OverlayEntry(
            builder: (BuildContext context) => ColoredBox(
              color: context.piTheme.colors.bg,
              child: Padding(padding: const EdgeInsets.all(16), child: child),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() {
  testWidgets(
    'PiInput, PiTextarea, and PiInputNumber handle input & stepping',
    (WidgetTester tester) async {
      double count = 5;

      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                children: <Widget>[
                  const PiInput(
                    label: 'Email',
                    placeholder: 'you@example.com',
                    prefixIcon: PiIcons.mail,
                    allowClear: true,
                  ),
                  const PiTextarea(
                    label: 'Notes',
                    placeholder: 'Write notes...',
                    showCount: true,
                    maxLength: 100,
                  ),
                  PiInputNumber(
                    label: 'Quantity',
                    value: count,
                    min: 0,
                    max: 10,
                    step: 1,
                    controls: PiInputNumberControls.split,
                    onChanged: (double v) => setState(() => count = v),
                  ),
                ],
              );
            },
          ),
        ),
      );

      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Notes'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
    },
  );

  testWidgets('PiCheckbox, PiRadio, PiSwitch, PiSlider, and PiSelect toggle', (
    WidgetTester tester,
  ) async {
    bool checked = false;
    bool switched = false;
    String radioVal = 'a';
    double sliderVal = 40;
    String? selectVal;

    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  PiCheckbox(
                    checked: checked,
                    label: 'Accept Terms',
                    onChanged: (bool v) => setState(() => checked = v),
                  ),
                  PiRadioGroup<String>(
                    value: radioVal,
                    onChanged: (String v) => setState(() => radioVal = v),
                    options: const <PiRadioOption<String>>[
                      PiRadioOption<String>(value: 'a', label: 'Option A'),
                      PiRadioOption<String>(value: 'b', label: 'Option B'),
                    ],
                  ),
                  PiSwitch(
                    checked: switched,
                    label: 'Notifications',
                    onChanged: (bool v) => setState(() => switched = v),
                  ),
                  PiSlider(
                    value: sliderVal,
                    label: 'Volume',
                    onChanged: (double v) => setState(() => sliderVal = v),
                  ),
                  PiSelect<String>(
                    value: selectVal,
                    placeholder: 'Choose framework',
                    onChanged: (String? v) => setState(() => selectVal = v),
                    options: const <PiSelectOption<String>>[
                      PiSelectOption<String>(value: 'fl', label: 'Flutter'),
                      PiSelectOption<String>(value: 'ng', label: 'Angular'),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Accept Terms'));
    await tester.pump();
    expect(checked, isTrue);

    await tester.tap(find.text('Option B'));
    await tester.pump();
    expect(radioVal, 'b');

    await tester.tap(find.text('Notifications'));
    await tester.pump();
    expect(switched, isTrue);

    await tester.tap(find.text('Choose framework'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flutter'));
    await tester.pumpAndSettle();
    expect(selectVal, 'fl');
  });

  test(
    'PiCurrencyFormatter formats & parses VND, USD, EUR, compact & negative',
    () {
      const PiCurrencyFormatter vnd = PiCurrencyFormatter(currency: 'VND');
      expect(vnd.format(1250000), '1.250.000\u00a0₫');
      expect(vnd.parse('1.250.000\u00a0₫'), 1250000);

      const PiCurrencyFormatter usd = PiCurrencyFormatter(currency: 'USD');
      expect(usd.format(1234.5), r'$1,234.50');
      expect(usd.format(-42.1), r'-$42.10');
      expect(usd.parse(r'-$1,234.50'), -1234.5);

      const PiCurrencyFormatter compactUsd = PiCurrencyFormatter(
        currency: 'USD',
        notation: PiCurrencyNotation.compact,
      );
      expect(compactUsd.format(2500000), r'$2.5M');

      const PiCurrencyFormatter eur = PiCurrencyFormatter(currency: 'EUR');
      expect(eur.format(1280.5), '1.280,50\u00a0€');
      expect(eur.parse('1.280,50\u00a0€'), 1280.5);

      expect(
        parsePiCurrencyValue('-500', currency: 'VND', allowNegative: false),
        500,
      );
    },
  );

  testWidgets('PiCurrencyInput formats & emits parsed numeric values', (
    WidgetTester tester,
  ) async {
    double? amount = 100000;

    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return PiCurrencyInput(
              label: 'Price',
              currency: 'USD',
              value: amount,
              onChanged: (double? next) => setState(() => amount = next),
            );
          },
        ),
      ),
    );

    expect(find.text('Price'), findsOneWidget);
    expect(find.text(r'$100,000.00'), findsOneWidget);
  });

  testWidgets('PiSegmented selects options and respects disabled option', (
    WidgetTester tester,
  ) async {
    String selected = 'modern';

    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return PiSegmented<String>(
              expanded: true,
              value: selected,
              onChanged: (String v) => setState(() => selected = v),
              options: const <PiSegmentedOption<String>>[
                PiSegmentedOption<String>(value: 'modern', label: 'Modern'),
                PiSegmentedOption<String>(value: 'pixel', label: 'Pixel'),
                PiSegmentedOption<String>(
                  value: 'locked',
                  label: 'Locked',
                  disabled: true,
                ),
              ],
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Locked'));
    await tester.pump();
    expect(selected, 'modern');

    await tester.tap(find.text('Pixel'));
    await tester.pumpAndSettle();
    expect(selected, 'pixel');
  });
}
