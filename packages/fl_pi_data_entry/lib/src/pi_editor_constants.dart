import 'package:flutter/widgets.dart';

/// Structured document block types emitted by [PiEditor].
enum PiEditorBlockType {
  paragraph,
  heading1,
  heading2,
  heading3,
  bulletList,
  orderedList,
  blockquote,
  codeBlock,
}

/// Output preview tab modes inside [PiEditor].
enum PiEditorPreviewTab {
  write('Write'),
  html('HTML'),
  blocks('Blocks');

  const PiEditorPreviewTab(this.label);

  final String label;
}

/// Structured content block node representing parsed editor content.
@immutable
class PiEditorBlock {
  const PiEditorBlock({
    required this.type,
    required this.content,
  });

  final PiEditorBlockType type;
  final String content;
}

/// Constants, allowed link schemes, and sanitization patterns for [PiEditor].
abstract final class PiEditorConstants {
  static const String defaultPlaceholder = 'Write formatted content...';
  static const double defaultMinHeight = 160;
  static const Set<String> allowedLinkSchemes = <String>{'http', 'https'};
}

/// Regex matching ASCII control characters stripped before URL validation.
final RegExp piEditorControlCharPattern = RegExp(r'[\u0000-\u001f\u007f]+');

/// Regex matching Markdown ordered list items (`1. item`).
final RegExp piEditorOrderedListPattern = RegExp(r'^\d+\.\s+');

/// Regex matching Markdown links (`[label](url)`).
final RegExp piEditorLinkPattern = RegExp(r'\[([^\]]+)\]\(([^)]+)\)');

/// Regex matching bold (`**text**`), italic (`*text*`), strike (`~~text~~`),
/// inline code (`` `code` ``), and underline (`<u>text</u>`).
final RegExp piEditorBoldPattern = RegExp(r'\*\*([^*]+)\*\*');
final RegExp piEditorItalicPattern = RegExp(r'\*([^*]+)\*');
final RegExp piEditorStrikePattern = RegExp(r'~~([^~]+)~~');
final RegExp piEditorInlineCodePattern = RegExp(r'`([^`]+)`');
final RegExp piEditorUnderlinePattern = RegExp(r'<u>([^<]+)</u>');
