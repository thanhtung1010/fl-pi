import 'package:flutter/widgets.dart';

/// Structured document block types emitted by [PiEditor].
enum PiEditorBlockType {
  /// The paragraph option for [PiEditorBlockType].
  paragraph,

  /// The heading1 option for [PiEditorBlockType].
  heading1,

  /// The heading2 option for [PiEditorBlockType].
  heading2,

  /// The heading3 option for [PiEditorBlockType].
  heading3,

  /// The bullet list option for [PiEditorBlockType].
  bulletList,

  /// The ordered list option for [PiEditorBlockType].
  orderedList,

  /// The blockquote option for [PiEditorBlockType].
  blockquote,

  /// The code block option for [PiEditorBlockType].
  codeBlock,
}

/// Output preview tab modes inside [PiEditor].
enum PiEditorPreviewTab {
  /// The write option for [PiEditorPreviewTab].
  write('Write'),

  /// The html option for [PiEditorPreviewTab].
  html('HTML'),

  /// The blocks option for [PiEditorPreviewTab].
  blocks('Blocks');

  /// Creates a [PiEditorPreviewTab].
  const PiEditorPreviewTab(this.label);

  /// Display text label.
  final String label;
}

/// Structured content block node representing parsed editor content.
@immutable
class PiEditorBlock {
  /// Creates a [PiEditorBlock].
  const PiEditorBlock({required this.type, required this.content});

  /// Structural or semantic variant type.
  final PiEditorBlockType type;

  /// Optional panel content rendered when active.
  final String content;
}

/// Constants, allowed link schemes, and sanitization patterns for [PiEditor].
abstract final class PiEditorConstants {
  /// Default constant for default placeholder.
  static const String defaultPlaceholder = 'Write formatted content...';

  /// Default constant for default min height.
  static const double defaultMinHeight = 160;

  /// Default constant for allowed link schemes.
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

/// Default constant definition for editor italic pattern.
final RegExp piEditorItalicPattern = RegExp(r'\*([^*]+)\*');

/// Default constant definition for editor strike pattern.
final RegExp piEditorStrikePattern = RegExp(r'~~([^~]+)~~');

/// Default constant definition for editor inline code pattern.
final RegExp piEditorInlineCodePattern = RegExp(r'`([^`]+)`');

/// Default constant definition for editor underline pattern.
final RegExp piEditorUnderlinePattern = RegExp(r'<u>([^<]+)</u>');
