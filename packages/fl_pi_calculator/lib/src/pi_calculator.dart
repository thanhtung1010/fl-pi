import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pi_calculator_constants.dart';
import 'pi_calculator_utils.dart';

/// Interactive standard & scientific calculator backed by a safe
/// recursive-descent expression parser, calculation history strip, and keyboard
/// numpad support.
class PiCalculator extends StatefulWidget {
  const PiCalculator({
    super.key,
    this.initialMode = PiCalculatorMode.standard,
    this.showModeToggle = true,
    this.showHistory = true,
    this.onEvaluated,
  });

  final PiCalculatorMode initialMode;
  final bool showModeToggle;
  final bool showHistory;
  final ValueChanged<PiCalcHistoryEntry>? onEvaluated;

  @override
  State<PiCalculator> createState() => _PiCalculatorState();
}

class _PiCalculatorState extends State<PiCalculator> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;
  late PiCalculatorMode _mode;
  String _expression = '';
  String _display = '0';
  String? _error;
  final List<PiCalcHistoryEntry> _history = <PiCalcHistoryEntry>[];

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _pressKey(String token) {
    setState(() {
      _error = null;
      if (token == 'C') {
        _expression = '';
        _display = '0';
        return;
      }
      if (token == '⌫') {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
          _display = _expression.isEmpty ? '0' : _expression;
        }
        return;
      }
      if (token == '=') {
        _evaluate();
        return;
      }
      _expression += token;
      _display = _expression;
    });
  }

  void _evaluate() {
    final String expr = _expression.trim();
    if (expr.isEmpty) {
      return;
    }
    final PiCalcEvalResult result = evaluatePiExpression(expr);
    if (!result.isOk) {
      _error = result.error;
      return;
    }
    final String formatted = formatPiCalcNumber(result.value!);
    final PiCalcHistoryEntry entry = PiCalcHistoryEntry(
      expression: expr,
      result: formatted,
    );
    _history.insert(0, entry);
    if (_history.length > PiCalculatorConstants.maxHistory) {
      _history.removeLast();
    }
    _expression = formatted;
    _display = formatted;
    widget.onEvaluated?.call(entry);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      _pressKey('=');
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.backspace) {
      _pressKey('⌫');
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      _pressKey('C');
      return KeyEventResult.handled;
    }
    final String? ch = event.character;
    if (ch != null && ch.length == 1) {
      if ('0123456789.+-*/()%^'.contains(ch)) {
        final String mapped = ch == '*' ? '×' : (ch == '/' ? '÷' : ch);
        _pressKey(mapped);
        return KeyEventResult.handled;
      }
      if (ch == '=') {
        _pressKey('=');
        return KeyEventResult.handled;
      }
      if (ch.toLowerCase() == 'c') {
        _pressKey('C');
        return KeyEventResult.handled;
      }
    }
    if (key == LogicalKeyboardKey.equal) {
      _pressKey('=');
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    return Focus(
      focusNode: _focusNode,
      onFocusChange: (bool f) => setState(() => _focused = f),
      onKeyEvent: _handleKeyEvent,
      child: GestureDetector(
        onTap: _focusNode.requestFocus,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(theme.radii.lg),
              border: _focused
                  ? Border.all(
                      color: c.primary,
                      width: theme.borders.focusRingWidth,
                    )
                  : null,
            ),
            child: PiCard(
            title: 'PiCalculator',
            extra: widget.showModeToggle
                ? PiSpace(
                    gap: 1,
                    children: <Widget>[
                      for (final PiCalculatorMode m in PiCalculatorMode.values)
                        PiButton(
                          label: m.label,
                          size: PiButtonSize.sm,
                          variant: _mode == m
                              ? PiButtonVariant.primary
                              : PiButtonVariant.ghost,
                          onPressed: () => setState(() => _mode = m),
                        ),
                    ],
                  )
                : null,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Display readout
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.bgSubtle,
                    borderRadius: BorderRadius.circular(theme.radii.md),
                    border: Border.all(
                      color: _error != null
                          ? c.error
                          : (theme.isPixel ? c.borderStrong : c.border),
                      width: theme.borders.thin,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        _expression.isEmpty ? 'Ready' : _expression,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.code.copyWith(
                          fontSize: 12,
                          color: c.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _error ?? _display,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.h2.copyWith(
                          fontFamily: PiFontFamilies.mono,
                          fontSize: _error != null ? 16 : 26,
                          color: _error != null ? c.errorText : c.text,
                        ),
                      ),
                    ],
                  ),
                ),
                // Calculation history strip
                if (widget.showHistory && _history.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 30,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _history.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 6),
                      itemBuilder: (BuildContext ctx, int idx) {
                        final PiCalcHistoryEntry item = _history[idx];
                        return MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _expression = item.result;
                              _display = item.result;
                              _error = null;
                            }),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: c.primarySubtle,
                                borderRadius:
                                    BorderRadius.circular(theme.radii.sm),
                                border: Border.all(
                                  color: c.sweetBorder,
                                  width: theme.borders.thin,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                child: Text(
                                  '${item.expression} = ${item.result}',
                                  style: theme.typography.code.copyWith(
                                    fontSize: 11,
                                    color: c.onSweet,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                if (_mode == PiCalculatorMode.scientific) ...<Widget>[
                  for (final List<String> row
                      in PiCalculatorConstants.scientificRows) ...<Widget>[
                    _buildKeyRow(row, isScientificRow: true),
                    const SizedBox(height: 6),
                  ],
                  const PiDivider(),
                  const SizedBox(height: 6),
                ],
                for (int r = 0;
                    r < PiCalculatorConstants.standardRows.length;
                    r++) ...<Widget>[
                  _buildKeyRow(PiCalculatorConstants.standardRows[r]),
                  if (r < PiCalculatorConstants.standardRows.length - 1)
                    const SizedBox(height: 6),
                ],
              ],
            ),
          ),
          ),
        ),
      ),
    );
  }

  Widget _buildKeyRow(List<String> keys, {bool isScientificRow = false}) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < keys.length; i++) ...<Widget>[
          Expanded(
            child: PiButton(
              label: keys[i],
              expanded: true,
              size: isScientificRow ? PiButtonSize.sm : PiButtonSize.md,
              variant: _resolveKeyVariant(keys[i], isScientificRow),
              onPressed: () => _pressKey(keys[i]),
            ),
          ),
          if (i < keys.length - 1) const SizedBox(width: 6),
        ],
      ],
    );
  }

  PiButtonVariant _resolveKeyVariant(String key, bool isScientificRow) {
    if (key == '=') {
      return PiButtonVariant.primary;
    }
    if (key == 'C') {
      return PiButtonVariant.danger;
    }
    if (isScientificRow || '÷×-+⌫()'.contains(key)) {
      return PiButtonVariant.secondary;
    }
    return PiButtonVariant.outline;
  }
}
