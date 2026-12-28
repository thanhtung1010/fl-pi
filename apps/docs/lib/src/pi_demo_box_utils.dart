import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

import 'pi_demo_box_constants.dart';

/// Builds syntax-highlighted [TextSpan] tokens for Dart/YAML snippets using
/// semantic colors resolved purely from [theme].
List<InlineSpan> buildPiCodeSpans(String code, PiTheme theme) {
  final PiColorPalette c = theme.colors;
  final TextStyle baseStyle = theme.typography.code.copyWith(
    fontSize: PiDemoBoxConstants.codeFontSize,
    height: PiDemoBoxConstants.codeLineHeight,
    color: c.text,
  );
  final TextStyle commentStyle = baseStyle.copyWith(color: c.textMuted);
  final TextStyle stringStyle = baseStyle.copyWith(color: c.successText);
  final TextStyle keywordStyle = baseStyle.copyWith(
    color: c.primary,
    fontWeight: FontWeight.w600,
  );
  final TextStyle typeStyle = baseStyle.copyWith(color: c.infoText);
  final TextStyle numberStyle = baseStyle.copyWith(color: c.warningText);
  final TextStyle annotationStyle = baseStyle.copyWith(color: c.highlight);

  final List<InlineSpan> spans = <InlineSpan>[];
  int cursor = 0;

  for (final RegExpMatch match in piDartSyntaxTokenPattern.allMatches(code)) {
    if (match.start > cursor) {
      spans.add(TextSpan(text: code.substring(cursor, match.start)));
    }
    final String token = match.group(0)!;
    TextStyle? tokenStyle;
    if (token.startsWith('//')) {
      tokenStyle = commentStyle;
    } else if (token.startsWith("'") || token.startsWith('"')) {
      tokenStyle = stringStyle;
    } else if (token.startsWith('@')) {
      tokenStyle = annotationStyle;
    } else if (token.codeUnitAt(0) >= 48 && token.codeUnitAt(0) <= 57) {
      tokenStyle = numberStyle;
    } else if (piDartSyntaxKeywords.contains(token)) {
      tokenStyle = keywordStyle;
    } else if (token.codeUnitAt(0) >= 65 && token.codeUnitAt(0) <= 90) {
      tokenStyle = typeStyle;
    }
    spans.add(TextSpan(text: token, style: tokenStyle));
    cursor = match.end;
  }

  if (cursor < code.length) {
    spans.add(TextSpan(text: code.substring(cursor)));
  }

  return spans;
}
