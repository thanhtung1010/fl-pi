import 'dart:async';

import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'pi_demo_box_constants.dart';
import 'pi_demo_box_utils.dart';
import 'pi_docs_constants.dart';

/// Standard header block rendered at the top of every Docs and Component page.
class PiDocsPageHeader extends StatelessWidget {
  const PiDocsPageHeader({
    super.key,
    required this.page,
    this.extra,
  });

  final PiDocsPage page;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: PiSpacing.sm,
          runSpacing: PiSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: <Widget>[
            Wrap(
              spacing: PiSpacing.sm,
              runSpacing: PiSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.sweet,
                    borderRadius: BorderRadius.circular(
                      theme.isPixel ? theme.radii.xs : theme.radii.full,
                    ),
                    border: Border.all(
                      color: c.sweetBorder,
                      width: theme.borders.thin,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        PiIcon(page.icon, size: 13, color: c.onSweet),
                        const SizedBox(width: 6),
                        Text(
                          page.category.label,
                          textHeightBehavior: piNormalizedTextHeightBehavior,
                          style: theme.typography.caption.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: c.onSweet,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                PiBadge(
                  label: page.packageName,
                  variant: PiBadgeVariant.outline,
                ),
              ],
            ),
            if (extra != null) extra!,
          ],
        ),
        const SizedBox(height: PiSpacing.md),
        PiText(page.title, variant: PiTextVariant.h1),
        const SizedBox(height: PiSpacing.sm),
        PiText(page.subtitle, tone: PiTextTone.secondary),
        const SizedBox(height: PiSpacing.xl),
      ],
    );
  }
}

/// Interactive showcase card modeled after `@ng-pi`'s `pi-demo-box` /
/// `docs-demo-card`: renders a live interactive preview wrapped in
/// [RepaintBoundary], an expandable syntax-colored Dart code panel, and a
/// Copy Code button with [PiToast] confirmation.
class PiDemoBox extends StatefulWidget {
  const PiDemoBox({
    super.key,
    required this.title,
    required this.child,
    this.description,
    this.extra,
    this.code = '',
    this.language = 'Dart',
    this.defaultExpanded = false,
  });

  final String title;
  final String? description;
  final Widget? extra;
  final Widget child;
  final String code;
  final String language;
  final bool defaultExpanded;

  @override
  State<PiDemoBox> createState() => _PiDemoBoxState();
}

class _PiDemoBoxState extends State<PiDemoBox> {
  late bool _expanded;
  bool _copied = false;
  Timer? _copyTimer;

  @override
  void initState() {
    super.initState();
    _expanded = widget.defaultExpanded;
  }

  @override
  void dispose() {
    _copyTimer?.cancel();
    super.dispose();
  }

  Future<void> _copyCode() async {
    final String snippet = widget.code.trim();
    if (snippet.isEmpty) {
      return;
    }
    await Clipboard.setData(ClipboardData(text: snippet));
    if (!mounted) {
      return;
    }
    setState(() => _copied = true);
    PiToast.success(context, PiDemoBoxConstants.copyToastMessage);
    _copyTimer?.cancel();
    _copyTimer = Timer(PiDemoBoxConstants.copyFeedbackDuration, () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final bool hasCode = widget.code.trim().isNotEmpty;
    final BorderRadius cardRadius = BorderRadius.circular(theme.radii.lg);

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: cardRadius,
          border: Border.all(
            color: theme.isPixel ? c.borderStrong : c.border,
            width: theme.borders.thin,
          ),
          boxShadow: theme.isPixel ? theme.shadows.md : theme.shadows.sm,
        ),
        child: ClipRRect(
          borderRadius: cardRadius,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.all(theme.densityMetrics.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Wrap(
                      spacing: PiSpacing.md,
                      runSpacing: PiSpacing.sm,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        PiText(
                          widget.title,
                          variant: PiTextVariant.s1,
                        ),
                        if (widget.extra != null) widget.extra!,
                      ],
                    ),
                    if (widget.description != null &&
                        widget.description!.isNotEmpty) ...<Widget>[
                      const SizedBox(height: PiSpacing.xs),
                      PiText(
                        widget.description!,
                        variant: PiTextVariant.b3,
                        tone: PiTextTone.secondary,
                      ),
                    ],
                    const SizedBox(height: PiSpacing.lg),
                    RepaintBoundary(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.bg,
                          borderRadius: BorderRadius.circular(theme.radii.md),
                          border: Border.all(
                            color: c.border,
                            width: theme.borders.thin,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(PiSpacing.lg),
                          child: widget.child,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (hasCode) ...<Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.bgSubtle,
                    border: Border(
                      top: BorderSide(
                        color: c.border,
                        width: theme.borders.thin,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: PiSpacing.lg,
                      vertical: PiSpacing.sm,
                    ),
                    child: Wrap(
                      spacing: PiSpacing.sm,
                      runSpacing: PiSpacing.xs,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.surface,
                            borderRadius:
                                BorderRadius.circular(theme.radii.sm),
                            border: Border.all(
                              color: c.border,
                              width: theme.borders.thin,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            child: Text(
                              'Flutter · ${widget.language}',
                              textHeightBehavior:
                                  piNormalizedTextHeightBehavior,
                              style: theme.typography.code.copyWith(
                                fontSize: 11,
                                color: c.textMuted,
                              ),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            PiButton(
                              label: _copied ? 'Copied' : 'Copy Code',
                              size: PiButtonSize.sm,
                              variant: PiButtonVariant.ghost,
                              leadingIcon: PiIcon(
                                _copied ? PiIcons.check : PiIcons.copy,
                                color: _copied ? c.success : null,
                              ),
                              onPressed: () => unawaited(_copyCode()),
                            ),
                            const SizedBox(width: PiSpacing.xs),
                            PiButton(
                              label: _expanded ? 'Hide Code' : 'Dart Code',
                              size: PiButtonSize.sm,
                              variant: _expanded
                                  ? PiButtonVariant.secondary
                                  : PiButtonVariant.outline,
                              leadingIcon: const PiIcon(PiIcons.code),
                              onPressed: () =>
                                  setState(() => _expanded = !_expanded),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedCrossFade(
                  duration: theme.motion.fast,
                  crossFadeState: _expanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: const SizedBox.shrink(),
                  secondChild: _PiSyntaxCodeSurface(
                    code: widget.code.trim(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Standalone syntax-colored code snippet card with filename header and
/// Copy button + [PiToast] confirmation for guide pages.
class PiCodeBlock extends StatefulWidget {
  const PiCodeBlock({
    super.key,
    required this.code,
    this.filename = 'example.dart',
    this.language = 'Dart',
  });

  final String code;
  final String filename;
  final String language;

  @override
  State<PiCodeBlock> createState() => _PiCodeBlockState();
}

class _PiCodeBlockState extends State<PiCodeBlock> {
  bool _copied = false;
  Timer? _copyTimer;

  @override
  void dispose() {
    _copyTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code.trim()));
    if (!mounted) {
      return;
    }
    setState(() => _copied = true);
    PiToast.success(context, PiDemoBoxConstants.copyToastMessage);
    _copyTimer?.cancel();
    _copyTimer = Timer(PiDemoBoxConstants.copyFeedbackDuration, () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    final BorderRadius radius = BorderRadius.circular(theme.radii.md);

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.bgSubtle,
          borderRadius: radius,
          border: Border.all(
            color: theme.isPixel ? c.borderStrong : c.border,
            width: theme.borders.thin,
          ),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border(
                    bottom: BorderSide(
                      color: c.border,
                      width: theme.borders.thin,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: PiSpacing.md,
                    vertical: PiSpacing.xs,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          PiBadge(
                            label: widget.language,
                            variant: PiBadgeVariant.outline,
                          ),
                          const SizedBox(width: PiSpacing.sm),
                          Text(
                            widget.filename,
                            style: theme.typography.code.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      PiButton(
                        label: _copied ? 'Copied' : 'Copy',
                        size: PiButtonSize.sm,
                        variant: PiButtonVariant.ghost,
                        leadingIcon: PiIcon(
                          _copied ? PiIcons.check : PiIcons.copy,
                          color: _copied ? c.success : null,
                        ),
                        onPressed: () => unawaited(_copy()),
                      ),
                    ],
                  ),
                ),
              ),
              _PiSyntaxCodeSurface(code: widget.code.trim(), topBorder: false),
            ],
          ),
        ),
      ),
    );
  }
}

class _PiSyntaxCodeSurface extends StatelessWidget {
  const _PiSyntaxCodeSurface({
    required this.code,
    this.topBorder = true,
  });

  final String code;
  final bool topBorder;

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;

    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.bgSubtle,
          border: topBorder
              ? Border(
                  top: BorderSide(
                    color: c.border,
                    width: theme.borders.thin,
                  ),
                )
              : null,
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(PiSpacing.lg),
          child: Text.rich(
            TextSpan(
              style: theme.typography.code.copyWith(
                fontSize: PiDemoBoxConstants.codeFontSize,
                height: PiDemoBoxConstants.codeLineHeight,
                color: c.text,
              ),
              children: buildPiCodeSpans(code, theme),
            ),
          ),
        ),
      ),
    );
  }
}
