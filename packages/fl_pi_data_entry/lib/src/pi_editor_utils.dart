import 'package:flutter/widgets.dart';

import 'pi_editor_constants.dart';

/// Validates that a link URL strictly uses `http:` or `https:` with a valid
/// host (rejects `javascript:`, `data:`, `vbscript:`, protocol-relative `//`).
bool isSafePiEditorUrl(String raw) {
  final String cleaned = raw.replaceAll(piEditorControlCharPattern, '').trim();
  if (cleaned.isEmpty || cleaned.startsWith('//')) {
    return false;
  }
  final Uri? uri = Uri.tryParse(cleaned);
  if (uri == null || !uri.hasScheme) {
    return false;
  }
  return PiEditorConstants.allowedLinkSchemes
          .contains(uri.scheme.toLowerCase()) &&
      uri.host.isNotEmpty;
}

/// Escapes raw HTML special characters.
String escapePiEditorHtml(String text) {
  return text
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&#39;');
}

/// Parses Markdown-formatted editor text into structured [PiEditorBlock] nodes.
List<PiEditorBlock> piEditorParseBlocks(String source) {
  final List<String> lines = source.split('\n');
  final List<PiEditorBlock> blocks = <PiEditorBlock>[];
  bool inCodeBlock = false;
  final List<String> codeBuffer = <String>[];

  for (final String line in lines) {
    final String trimmed = line.trim();
    if (trimmed.startsWith('```')) {
      if (inCodeBlock) {
        blocks.add(
          PiEditorBlock(
            type: PiEditorBlockType.codeBlock,
            content: codeBuffer.join('\n'),
          ),
        );
        codeBuffer.clear();
        inCodeBlock = false;
      } else {
        inCodeBlock = true;
      }
      continue;
    }

    if (inCodeBlock) {
      codeBuffer.add(line);
      continue;
    }

    if (trimmed.isEmpty) {
      continue;
    }

    if (trimmed.startsWith('### ')) {
      blocks.add(
        PiEditorBlock(
          type: PiEditorBlockType.heading3,
          content: trimmed.substring(4),
        ),
      );
    } else if (trimmed.startsWith('## ')) {
      blocks.add(
        PiEditorBlock(
          type: PiEditorBlockType.heading2,
          content: trimmed.substring(3),
        ),
      );
    } else if (trimmed.startsWith('# ')) {
      blocks.add(
        PiEditorBlock(
          type: PiEditorBlockType.heading1,
          content: trimmed.substring(2),
        ),
      );
    } else if (trimmed.startsWith('> ')) {
      blocks.add(
        PiEditorBlock(
          type: PiEditorBlockType.blockquote,
          content: trimmed.substring(2),
        ),
      );
    } else if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
      blocks.add(
        PiEditorBlock(
          type: PiEditorBlockType.bulletList,
          content: trimmed.substring(2),
        ),
      );
    } else if (piEditorOrderedListPattern.hasMatch(trimmed)) {
      blocks.add(
        PiEditorBlock(
          type: PiEditorBlockType.orderedList,
          content: trimmed.replaceFirst(piEditorOrderedListPattern, ''),
        ),
      );
    } else {
      blocks.add(
        PiEditorBlock(
          type: PiEditorBlockType.paragraph,
          content: trimmed,
        ),
      );
    }
  }

  if (inCodeBlock && codeBuffer.isNotEmpty) {
    blocks.add(
      PiEditorBlock(
        type: PiEditorBlockType.codeBlock,
        content: codeBuffer.join('\n'),
      ),
    );
  }

  return blocks;
}

/// Renders structured editor content to sanitized HTML with safe `http:`/`https:`
/// links (`rel="noopener noreferrer"`).
String piEditorToHtml(String source) {
  final List<PiEditorBlock> blocks = piEditorParseBlocks(source);
  final StringBuffer out = StringBuffer();
  int i = 0;

  while (i < blocks.length) {
    final PiEditorBlock b = blocks[i];
    if (b.type == PiEditorBlockType.bulletList) {
      out.write('<ul>');
      while (i < blocks.length &&
          blocks[i].type == PiEditorBlockType.bulletList) {
        out.write('<li>${_renderInlineHtml(blocks[i].content)}</li>');
        i++;
      }
      out.write('</ul>');
      continue;
    }
    if (b.type == PiEditorBlockType.orderedList) {
      out.write('<ol>');
      while (i < blocks.length &&
          blocks[i].type == PiEditorBlockType.orderedList) {
        out.write('<li>${_renderInlineHtml(blocks[i].content)}</li>');
        i++;
      }
      out.write('</ol>');
      continue;
    }

    switch (b.type) {
      case PiEditorBlockType.heading1:
        out.write('<h1>${_renderInlineHtml(b.content)}</h1>');
      case PiEditorBlockType.heading2:
        out.write('<h2>${_renderInlineHtml(b.content)}</h2>');
      case PiEditorBlockType.heading3:
        out.write('<h3>${_renderInlineHtml(b.content)}</h3>');
      case PiEditorBlockType.blockquote:
        out.write('<blockquote>${_renderInlineHtml(b.content)}</blockquote>');
      case PiEditorBlockType.codeBlock:
        out.write('<pre><code>${escapePiEditorHtml(b.content)}</code></pre>');
      case PiEditorBlockType.paragraph:
        out.write('<p>${_renderInlineHtml(b.content)}</p>');
      case PiEditorBlockType.bulletList:
      case PiEditorBlockType.orderedList:
        break;
    }
    i++;
  }

  return out.toString();
}

String _renderInlineHtml(String raw) {
  // Tokenize safe links and underline spans BEFORE HTML-escaping so query
  // params (`?a=1&b=2`) are not double-escaped and literal token strings cannot
  // inject raw HTML.
  final List<String> placeholders = <String>[];
  String nextToken(String htmlSnippet) {
    final String token = '\u0000PI_TOKEN_${placeholders.length}\u0000';
    placeholders.add(htmlSnippet);
    return token;
  }

  String working = raw.replaceAllMapped(
    piEditorLinkPattern,
    (Match m) {
      final String label = escapePiEditorHtml(m.group(1)!);
      final String url = m.group(2)!;
      if (!isSafePiEditorUrl(url)) {
        return nextToken(label);
      }
      return nextToken(
        '<a href="${escapePiEditorHtml(url)}" rel="noopener noreferrer">$label</a>',
      );
    },
  );
  working = working.replaceAllMapped(
    piEditorUnderlinePattern,
    (Match m) => nextToken('<u>${escapePiEditorHtml(m.group(1)!)}</u>'),
  );

  String html = escapePiEditorHtml(working);
  html = html.replaceAllMapped(
    piEditorBoldPattern,
    (Match m) => '<strong>${m.group(1)}</strong>',
  );
  html = html.replaceAllMapped(
    piEditorItalicPattern,
    (Match m) => '<em>${m.group(1)}</em>',
  );
  html = html.replaceAllMapped(
    piEditorStrikePattern,
    (Match m) => '<s>${m.group(1)}</s>',
  );
  html = html.replaceAllMapped(
    piEditorInlineCodePattern,
    (Match m) => '<code>${m.group(1)}</code>',
  );

  for (int i = 0; i < placeholders.length; i++) {
    html = html.replaceFirst('\u0000PI_TOKEN_$i\u0000', placeholders[i]);
  }
  return html;
}

/// Wraps the current selection in [value] with [prefix] and [suffix].
TextEditingValue piEditorWrapSelection(
  TextEditingValue value,
  String prefix,
  String suffix, {
  String fallbackText = 'text',
}) {
  final TextSelection sel = value.selection;
  final String text = value.text;
  if (!sel.isValid) {
    final String inserted = '$prefix$fallbackText$suffix';
    final String next = text.isEmpty ? inserted : '$text$inserted';
    return TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
  }
  final int start = sel.start;
  final int end = sel.end;
  final String selected =
      start == end ? fallbackText : text.substring(start, end);
  final String replacement = '$prefix$selected$suffix';
  final String next = text.replaceRange(start, end, replacement);
  return TextEditingValue(
    text: next,
    selection: TextSelection(
      baseOffset: start + prefix.length,
      extentOffset: start + prefix.length + selected.length,
    ),
  );
}

/// Prepends a block-level [linePrefix] to the active line in [value].
TextEditingValue piEditorPrefixLine(
  TextEditingValue value,
  String linePrefix,
) {
  final String text = value.text;
  final int cursor =
      value.selection.isValid ? value.selection.start : text.length;
  final int lineStart =
      cursor == 0 ? 0 : text.lastIndexOf('\n', cursor - 1) + 1;
  final String next = text.replaceRange(lineStart, lineStart, linePrefix);
  return TextEditingValue(
    text: next,
    selection: TextSelection.collapsed(offset: cursor + linePrefix.length),
  );
}
