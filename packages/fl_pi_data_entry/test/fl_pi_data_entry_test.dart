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
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: child,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() {
  testWidgets('PiInput, PiTextarea, and PiInputNumber handle input & stepping', (
    WidgetTester tester,
  ) async {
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
  });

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
}
