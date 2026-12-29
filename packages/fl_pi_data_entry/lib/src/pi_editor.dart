import 'package:fl_pi_base/fl_pi_base.dart';
import 'package:flutter/widgets.dart';

import 'pi_editor_constants.dart';
import 'pi_editor_utils.dart';
import 'pi_input.dart';

/// Rich-text formatting editor with formatting toolbar (bold, italic, underline,
/// strikethrough, headings, lists, blockquote, code block, safe `http:`/`https:`
/// link insertion) and structured Markdown / HTML / Block output tabs.
class PiEditor extends StatefulWidget {
  /// Creates a [PiEditor].
  const PiEditor({
    super.key,
    this.initialValue = '',
    this.onChanged,
    this.onHtmlChanged,
    this.onBlocksChanged,
    this.placeholder = PiEditorConstants.defaultPlaceholder,
    this.minHeight = PiEditorConstants.defaultMinHeight,
    this.disabled = false,
    this.readOnly = false,
    this.showOutputTabs = true,
    this.errorText,
  });

  /// Initial value used when unmanaged by an external controller.
  final String initialValue;

  /// Callback invoked whenever the value changes.
  final ValueChanged<String>? onChanged;

  /// Callback invoked when html changed occurs.
  final ValueChanged<String>? onHtmlChanged;

  /// Callback invoked when blocks changed occurs.
  final ValueChanged<List<PiEditorBlock>>? onBlocksChanged;

  /// Hint text displayed when the field is empty.
  final String placeholder;

  /// The min height configuration value.
  final double minHeight;

  /// Whether disabled is enabled.
  final bool disabled;

  /// Whether read only is enabled.
  final bool readOnly;

  /// Whether to show output tabs.
  final bool showOutputTabs;

  /// Optional validation error message shown below the control.
  final String? errorText;

  @override
  State<PiEditor> createState() => _PiEditorState();
}

class _PiEditorState extends State<PiEditor> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  final TextEditingController _linkLabelController = TextEditingController();
  final TextEditingController _linkUrlController = TextEditingController();

  PiEditorPreviewTab _tab = PiEditorPreviewTab.write;
  bool _focused = false;
  bool _showLinkBar = false;
  String? _linkError;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    _linkLabelController.dispose();
    _linkUrlController.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  void _notifyChange(String nextText) {
    widget.onChanged?.call(nextText);
    widget.onHtmlChanged?.call(piEditorToHtml(nextText));
    widget.onBlocksChanged?.call(piEditorParseBlocks(nextText));
    setState(() {});
  }

  void _applyInline(String prefix, String suffix, {String fallback = 'text'}) {
    if (widget.disabled || widget.readOnly) {
      return;
    }
    final TextEditingValue next = piEditorWrapSelection(
      _controller.value,
      prefix,
      suffix,
      fallbackText: fallback,
    );
    _controller.value = next;
    _focusNode.requestFocus();
    _notifyChange(next.text);
  }

  void _applyBlock(String prefix) {
    if (widget.disabled || widget.readOnly) {
      return;
    }
    final TextEditingValue next = piEditorPrefixLine(_controller.value, prefix);
    _controller.value = next;
    _focusNode.requestFocus();
    _notifyChange(next.text);
  }

  void _insertCodeBlock() {
    _applyInline(
      '\n```\n',
      '\n```\n',
      fallback: 'final theme = context.piTheme;',
    );
  }

  void _insertSafeLink() {
    final String url = _linkUrlController.text.trim();
    final String label = _linkLabelController.text.trim().isEmpty
        ? url
        : _linkLabelController.text.trim();

    if (!isSafePiEditorUrl(url)) {
      setState(
        () => _linkError = 'Only http:// and https:// URLs are allowed.',
      );
      return;
    }

    setState(() {
      _linkError = null;
      _showLinkBar = false;
    });
    _applyInline('[', ']($url)', fallback: label);
    _linkLabelController.clear();
    _linkUrlController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final bool canEdit = !widget.disabled && !widget.readOnly;
    final String html = piEditorToHtml(_controller.text);
    final List<PiEditorBlock> blocks = piEditorParseBlocks(_controller.text);

    final bool hasError =
        widget.errorText != null && widget.errorText!.isNotEmpty;
    final Color borderColor = hasError
        ? c.error
        : (_focused ? c.primary : c.borderStrong);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: widget.disabled ? c.bgDisabled : c.surface,
            borderRadius: BorderRadius.circular(theme.radii.md),
            border: Border.all(color: borderColor, width: theme.borders.thin),
            boxShadow: _focused && !theme.isPixel
                ? <BoxShadow>[
                    BoxShadow(
                      color: (hasError ? c.error : c.primary).withValues(
                        alpha: 0.2,
                      ),
                      spreadRadius: 2,
                    ),
                  ]
                : const <BoxShadow>[],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(theme.radii.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Formatting toolbar
                Container(
                  color: c.bgSubtle,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    children: <Widget>[
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          _toolBtn(
                            'B',
                            'Bold',
                            canEdit,
                            () => _applyInline('**', '**'),
                          ),
                          _toolBtn(
                            'I',
                            'Italic',
                            canEdit,
                            () => _applyInline('*', '*'),
                          ),
                          _toolBtn(
                            'U',
                            'Underline',
                            canEdit,
                            () => _applyInline('<u>', '</u>'),
                          ),
                          _toolBtn(
                            'S',
                            'Strikethrough',
                            canEdit,
                            () => _applyInline('~~', '~~'),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4),
                            child: PiDivider(
                              orientation: PiDividerOrientation.vertical,
                              verticalLength: 20,
                            ),
                          ),
                          _toolBtn(
                            'H1',
                            'Heading 1',
                            canEdit,
                            () => _applyBlock('# '),
                          ),
                          _toolBtn(
                            'H2',
                            'Heading 2',
                            canEdit,
                            () => _applyBlock('## '),
                          ),
                          _toolBtn(
                            'H3',
                            'Heading 3',
                            canEdit,
                            () => _applyBlock('### '),
                          ),
                          _toolBtn(
                            '• List',
                            'Bullet list',
                            canEdit,
                            () => _applyBlock('- '),
                          ),
                          _toolBtn(
                            '1. List',
                            'Numbered list',
                            canEdit,
                            () => _applyBlock('1. '),
                          ),
                          _toolBtn(
                            'Quote',
                            'Blockquote',
                            canEdit,
                            () => _applyBlock('> '),
                          ),
                          _toolBtn(
                            'Code',
                            'Code block',
                            canEdit,
                            _insertCodeBlock,
                          ),
                          PiButton(
                            label: 'Link',
                            size: PiButtonSize.sm,
                            leadingIcon: const PiIcon(PiIcons.externalLink),
                            variant: _showLinkBar
                                ? PiButtonVariant.secondary
                                : PiButtonVariant.ghost,
                            disabled: !canEdit,
                            onPressed: () => setState(() {
                              _showLinkBar = !_showLinkBar;
                              _linkError = null;
                            }),
                          ),
                        ],
                      ),
                      if (widget.showOutputTabs)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            for (final PiEditorPreviewTab t
                                in PiEditorPreviewTab.values) ...<Widget>[
                              PiButton(
                                label: t.label,
                                size: PiButtonSize.sm,
                                variant: _tab == t
                                    ? PiButtonVariant.primary
                                    : PiButtonVariant.ghost,
                                onPressed: () => setState(() => _tab = t),
                              ),
                              const SizedBox(width: 2),
                            ],
                          ],
                        ),
                    ],
                  ),
                ),
                if (_showLinkBar) ...<Widget>[
                  const PiDivider(),
                  Container(
                    color: c.bgSubtle.withValues(alpha: 0.7),
                    padding: const EdgeInsets.all(10),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.start,
                      children: <Widget>[
                        SizedBox(
                          width: 180,
                          child: PiInput(
                            controller: _linkLabelController,
                            size: PiInputSize.sm,
                            placeholder: 'Link label',
                          ),
                        ),
                        SizedBox(
                          width: 260,
                          child: PiInput(
                            controller: _linkUrlController,
                            size: PiInputSize.sm,
                            placeholder: 'https://example.com',
                            errorText: _linkError,
                          ),
                        ),
                        PiButton(
                          label: 'Insert Link',
                          size: PiButtonSize.sm,
                          onPressed: _insertSafeLink,
                        ),
                      ],
                    ),
                  ),
                ],
                const PiDivider(),
                // Main editor / output body
                ConstrainedBox(
                  constraints: BoxConstraints(minHeight: widget.minHeight),
                  child: switch (_tab) {
                    PiEditorPreviewTab.write => GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: canEdit ? _focusNode.requestFocus : null,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Stack(
                          children: <Widget>[
                            if (_controller.text.isEmpty)
                              IgnorePointer(
                                child: Text(
                                  widget.placeholder,
                                  style: theme.typography.body.copyWith(
                                    color: c.textMuted,
                                  ),
                                ),
                              ),
                            EditableText(
                              controller: _controller,
                              focusNode: _focusNode,
                              maxLines: null,
                              readOnly: !canEdit,
                              style: theme.typography.body.copyWith(
                                fontSize: 14,
                                height: 1.65,
                                color: widget.disabled
                                    ? c.textDisabled
                                    : c.text,
                              ),
                              cursorColor: c.primary,
                              backgroundCursorColor: c.bgMuted,
                              selectionColor: c.primary.withValues(alpha: 0.22),
                              onChanged: _notifyChange,
                            ),
                          ],
                        ),
                      ),
                    ),
                    PiEditorPreviewTab.html => Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        html.isEmpty ? '<!-- Empty document -->' : html,
                        style: theme.typography.code.copyWith(
                          fontSize: 12.5,
                          height: 1.6,
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                    PiEditorPreviewTab.blocks => Padding(
                      padding: const EdgeInsets.all(14),
                      child: blocks.isEmpty
                          ? Text(
                              'No structured blocks yet.',
                              style: theme.typography.caption.copyWith(
                                color: c.textMuted,
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                for (final PiEditorBlock b
                                    in blocks) ...<Widget>[
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      PiBadge(
                                        label: b.type.name,
                                        variant: PiBadgeVariant.outline,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          b.content,
                                          style: theme.typography.body.copyWith(
                                            fontSize: 13,
                                            color: c.text,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                ],
                              ],
                            ),
                    ),
                  },
                ),
              ],
            ),
          ),
        ),
        if (hasError) ...<Widget>[
          SizedBox(height: theme.spacing(1)),
          Text(
            widget.errorText!,
            style: theme.typography.caption.copyWith(color: c.errorText),
          ),
        ],
      ],
    );
  }

  Widget _toolBtn(
    String label,
    String semanticLabel,
    bool enabled,
    VoidCallback onPressed,
  ) {
    return PiButton(
      label: label,
      size: PiButtonSize.sm,
      variant: PiButtonVariant.ghost,
      disabled: !enabled,
      semanticLabel: semanticLabel,
      onPressed: onPressed,
    );
  }
}
