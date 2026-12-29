import 'dart:async';

import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

import 'pi_docs_constants.dart';
import 'pi_docs_footer_constants.dart';
import 'pi_docs_url_launcher.dart';

/// Sanitizes user-supplied feedback text by stripping control characters,
/// redacting accidental local filesystem paths, and clamping to [maxLength].
String sanitizePiFeedbackText(String raw, {required int maxLength}) {
  final String cleaned = raw
      .replaceAll(PiDocsFooterConstants.controlCharPattern, '')
      .replaceAll(PiDocsFooterConstants.localPathPattern, '[redacted-path]')
      .trim();
  if (cleaned.length <= maxLength) {
    return cleaned;
  }
  return cleaned.substring(0, maxLength);
}

/// Builds a pre-populated GitHub Issue URL strictly via [Uri.https] containing
/// sanitized feedback details, active [PiPreset], and `fl-pi` package version
/// metadata.
String buildPiFeedbackGitHubUrl({
  required String category,
  required double rating,
  required String summary,
  required String details,
  required PiPreset preset,
  required PiDensity density,
  required Brightness brightness,
}) {
  final String safeCategory = sanitizePiFeedbackText(category, maxLength: 60);
  final String safeSummary = sanitizePiFeedbackText(
    summary,
    maxLength: PiDocsFooterConstants.maxSummaryLength,
  );
  final String safeDetails = sanitizePiFeedbackText(
    details,
    maxLength: PiDocsFooterConstants.maxDetailsLength,
  );
  final String clampedRating = rating.clamp(0.0, 5.0).toStringAsFixed(1);
  final String title =
      '[Feedback] $safeCategory: ${safeSummary.isEmpty ? 'General feedback' : safeSummary}';
  final String body =
      '''
### Feedback Summary
- **Category:** $safeCategory
- **Rating:** $clampedRating / 5.0
- **Package Version:** ${PiDocsLayoutConstants.appVersion}
- **Active Preset:** PiPreset.${preset.name}
- **Active Density:** PiDensity.${density.name}
- **Color Mode:** ${brightness.name}

### Details
${safeDetails.isEmpty ? '_No additional details provided._' : safeDetails}
''';
  return Uri.https(
    PiDocsFooterConstants.githubHost,
    PiDocsFooterConstants.githubIssuesPath,
    <String, String>{'title': title, 'body': body},
  ).toString();
}

/// Builds a pre-populated `mailto:` URI strictly via `Uri(scheme: 'mailto')`
/// containing sanitized feedback details and active theme metadata.
String buildPiFeedbackMailtoUrl({
  required String category,
  required double rating,
  required String summary,
  required String details,
  required PiPreset preset,
  required PiDensity density,
  required Brightness brightness,
}) {
  final String safeCategory = sanitizePiFeedbackText(category, maxLength: 60);
  final String safeSummary = sanitizePiFeedbackText(
    summary,
    maxLength: PiDocsFooterConstants.maxSummaryLength,
  );
  final String safeDetails = sanitizePiFeedbackText(
    details,
    maxLength: PiDocsFooterConstants.maxDetailsLength,
  );
  final String clampedRating = rating.clamp(0.0, 5.0).toStringAsFixed(1);
  final String subject =
      'fl-pi ${PiDocsLayoutConstants.appVersion} Feedback ($safeCategory)';
  final String body =
      '''
Category: $safeCategory
Rating: $clampedRating / 5.0
Package Version: ${PiDocsLayoutConstants.appVersion}
Active Preset: PiPreset.${preset.name}
Active Density: PiDensity.${density.name}
Color Mode: ${brightness.name}

Summary: ${safeSummary.isEmpty ? 'General feedback' : safeSummary}

Details:
${safeDetails.isEmpty ? '(none)' : safeDetails}
''';
  return Uri(
    scheme: 'mailto',
    path: PiDocsFooterConstants.feedbackEmail,
    queryParameters: <String, String>{'subject': subject, 'body': body},
  ).toString();
}

/// Opens the `fl-pi` Feedback modal built with [PiDialog], [PiSelect],
/// [PiRate], and [PiInput].
Future<void> showPiDocsFeedbackDialog(BuildContext context) {
  return showPiDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) {
      return const _PiDocsFeedbackDialog();
    },
  );
}

class _PiDocsFeedbackDialog extends StatefulWidget {
  const _PiDocsFeedbackDialog();

  @override
  State<_PiDocsFeedbackDialog> createState() => _PiDocsFeedbackDialogState();
}

class _PiDocsFeedbackDialogState extends State<_PiDocsFeedbackDialog> {
  final TextEditingController _summaryController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();
  String _category = 'Feature Request';
  double _rating = 5.0;
  String? _summaryError;

  @override
  void dispose() {
    _summaryController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  bool _validate() {
    final String summary = _summaryController.text.trim();
    if (summary.length < PiDocsFooterConstants.minSummaryLength) {
      setState(() {
        _summaryError =
            'Please enter a short summary (at least ${PiDocsFooterConstants.minSummaryLength} characters).';
      });
      return false;
    }
    if (_summaryError != null) {
      setState(() => _summaryError = null);
    }
    return true;
  }

  Future<void> _submitGitHub() async {
    if (!_validate()) {
      return;
    }
    final PiTheme theme = context.piTheme;
    final String url = buildPiFeedbackGitHubUrl(
      category: _category,
      rating: _rating,
      summary: _summaryController.text,
      details: _detailsController.text,
      preset: theme.preset,
      density: theme.density,
      brightness: theme.brightness,
    );
    await launchPiDocsExternalUrl(context, url);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _submitEmail() async {
    if (!_validate()) {
      return;
    }
    final PiTheme theme = context.piTheme;
    final String url = buildPiFeedbackMailtoUrl(
      category: _category,
      rating: _rating,
      summary: _summaryController.text,
      details: _detailsController.text,
      preset: theme.preset,
      density: theme.density,
      brightness: theme.brightness,
    );
    await launchPiDocsExternalUrl(context, url);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    return PiDialog(
      title: 'Send Feedback',
      width: 520,
      onCancel: () => Navigator.of(context).pop(),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const PiText(
            'Share ideas, report issues, or rate your experience with fl-pi. Metadata about your active preset and package version is attached automatically.',
            variant: PiTextVariant.b3,
            tone: PiTextTone.secondary,
          ),
          const SizedBox(height: PiSpacing.lg),
          PiSelect<String>(
            label: 'Category',
            value: _category,
            options: PiDocsFooterConstants.feedbackCategories,
            onChanged: (String? next) {
              if (next != null) {
                setState(() => _category = next);
              }
            },
          ),
          const SizedBox(height: PiSpacing.md),
          const PiText(
            'Experience Rating',
            variant: PiTextVariant.caption,
            fontWeight: FontWeight.w600,
          ),
          const SizedBox(height: PiSpacing.xs),
          Row(
            children: <Widget>[
              PiRate(
                value: _rating,
                allowHalf: true,
                onChanged: (double v) => setState(() => _rating = v),
              ),
              const SizedBox(width: PiSpacing.sm),
              PiBadge(
                label: '${_rating.toStringAsFixed(1)} / 5',
                variant: PiBadgeVariant.primary,
              ),
            ],
          ),
          const SizedBox(height: PiSpacing.md),
          PiInput(
            controller: _summaryController,
            label: 'Summary',
            placeholder: 'Short title for your feedback...',
            errorText: _summaryError,
            allowClear: true,
            onChanged: (_) {
              if (_summaryError != null) {
                setState(() => _summaryError = null);
              }
            },
          ),
          const SizedBox(height: PiSpacing.md),
          PiInput(
            controller: _detailsController,
            label: 'Details',
            placeholder: 'Steps, widget names, or suggestions...',
            allowClear: true,
          ),
          const SizedBox(height: PiSpacing.md),
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.bgSubtle,
              borderRadius: BorderRadius.circular(theme.radii.md),
              border: Border.all(color: c.border, width: theme.borders.thin),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: PiSpacing.md,
                vertical: PiSpacing.sm,
              ),
              child: Wrap(
                spacing: PiSpacing.sm,
                runSpacing: PiSpacing.xs,
                children: <Widget>[
                  const PiTag(
                    label: PiDocsLayoutConstants.appVersion,
                    size: PiTagSize.sm,
                    variant: PiTagVariant.primary,
                  ),
                  PiTag(
                    label: 'Preset: ${theme.preset.label}',
                    size: PiTagSize.sm,
                  ),
                  PiTag(
                    label: 'Density: ${theme.density.label}',
                    size: PiTagSize.sm,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      footer: Wrap(
        spacing: PiSpacing.sm,
        runSpacing: PiSpacing.sm,
        alignment: WrapAlignment.end,
        children: <Widget>[
          PiButton(
            label: 'Cancel',
            size: PiButtonSize.sm,
            variant: PiButtonVariant.ghost,
            onPressed: () => Navigator.of(context).pop(),
          ),
          PiButton(
            label: 'Send via Email',
            size: PiButtonSize.sm,
            variant: PiButtonVariant.outline,
            leadingIcon: const PiIcon(PiIcons.mail),
            onPressed: () => unawaited(_submitEmail()),
          ),
          PiButton(
            label: 'Open GitHub Issue',
            size: PiButtonSize.sm,
            leadingIcon: const PiIcon(PiIcons.externalLink),
            onPressed: () => unawaited(_submitGitHub()),
          ),
        ],
      ),
    );
  }
}

/// Responsive NG-ZORRO-style 3-column footer (`Resources` | `Contact` | `Help`)
/// followed by a centered bottom bar, built 100% with `fl_pi` widgets.
class PiDocsFooter extends StatelessWidget {
  const PiDocsFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(
            top: BorderSide(
              color: theme.isPixel ? c.borderStrong : c.border,
              width: theme.borders.thin,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(
            top: PiSpacing.xxl,
            bottom: PiSpacing.xl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: PiDocsLayoutConstants.maxContentWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: PiSpacing.x20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    PiGrid(
                      columns: 1,
                      smColumns: 3,
                      gap: 6,
                      children: <Widget>[
                        for (final PiDocsFooterColumn col
                            in PiDocsFooterConstants.columns)
                          _PiFooterColumnSection(column: col),
                      ],
                    ),
                    const SizedBox(height: PiSpacing.xxl),
                    const PiDivider(),
                    const SizedBox(height: PiSpacing.lg),
                    const Center(
                      child: PiText(
                        PiDocsFooterConstants.copyrightLine,
                        variant: PiTextVariant.b3,
                        tone: PiTextTone.secondary,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PiFooterColumnSection extends StatelessWidget {
  const _PiFooterColumnSection({required this.column});

  final PiDocsFooterColumn column;

  @override
  Widget build(BuildContext context) {
    final PiColorPalette c = context.piTheme.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            PiIcon(column.icon, size: 15, color: c.primary),
            const SizedBox(width: PiSpacing.sm),
            PiText(
              column.title,
              variant: PiTextVariant.s2,
              fontWeight: FontWeight.w700,
            ),
          ],
        ),
        const SizedBox(height: PiSpacing.md),
        for (final PiDocsFooterLink link in column.links) ...<Widget>[
          _PiFooterLinkRow(link: link),
          const SizedBox(height: PiSpacing.xs),
        ],
      ],
    );
  }
}

class _PiFooterLinkRow extends StatefulWidget {
  const _PiFooterLinkRow({required this.link});

  final PiDocsFooterLink link;

  @override
  State<_PiFooterLinkRow> createState() => _PiFooterLinkRowState();
}

class _PiFooterLinkRowState extends State<_PiFooterLinkRow> {
  bool _hovered = false;
  bool _focused = false;

  void _activate() {
    if (widget.link.opensFeedback) {
      unawaited(showPiDocsFeedbackDialog(context));
    } else if (widget.link.url != null) {
      unawaited(launchPiDocsExternalUrl(context, widget.link.url!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final PiDocsFooterLink link = widget.link;

    return Semantics(
      button: link.opensFeedback,
      link: !link.opensFeedback,
      label: link.subtitle != null
          ? '${link.label} — ${link.subtitle}'
          : link.label,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (bool hovered) {
          if (_hovered != hovered) {
            setState(() => _hovered = hovered);
          }
        },
        onShowFocusHighlight: (bool focused) {
          if (_focused != focused) {
            setState(() => _focused = focused);
          }
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _activate,
          child: AnimatedContainer(
            duration: theme.motion.fast,
            curve: theme.motion.easeOut,
            padding: const EdgeInsets.symmetric(
              horizontal: PiSpacing.xs,
              vertical: PiSpacing.xs,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(theme.radii.xs),
              border: _focused
                  ? Border.all(
                      color: c.primary,
                      width: theme.borders.focusRingWidth,
                    )
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Flexible(
                  child: Text.rich(
                    TextSpan(
                      style: theme.typography.body.copyWith(
                        fontSize: 13.5,
                        color: _hovered ? c.primary : c.textSecondary,
                      ),
                      children: <InlineSpan>[
                        TextSpan(
                          text: link.label,
                          style: TextStyle(
                            fontWeight: _hovered
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                        if (link.subtitle != null) ...<InlineSpan>[
                          TextSpan(
                            text: ' — ',
                            style: TextStyle(color: c.textMuted),
                          ),
                          TextSpan(
                            text: link.subtitle,
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              color: c.textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                    textHeightBehavior: piNormalizedTextHeightBehavior,
                  ),
                ),
                const SizedBox(width: PiSpacing.xs),
                PiIcon(
                  link.opensFeedback ? PiIcons.sparkles : PiIcons.externalLink,
                  size: 12,
                  color: _hovered ? c.primary : c.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
